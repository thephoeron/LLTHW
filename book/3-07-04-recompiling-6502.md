<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-07-00-binary-analysis/">Binary Analysis and Emulation</a></li>
  <li class="active">Recompiling 6502 Code into Lisp</li>
</ol>

## Extra Credit Project 3.7.4

# Recompiling 6502 Code into Lisp

<!-- Replayed on 2026-12-31 with SBCL 2.7.0 and the 2026-12-26 Quicklisp dist, on Ubuntu 24.04 with cc65 2.19 and Capstone 5.0.9, as an ordinary user, against a snapshot of the finished project, with Klaus Dormann's functional tests at commit 7954e2d.  The times are this computer's, and will be different on yours; the threshold that works best will be too. -->

Lorenzo is an interpreter: every time the 6502 runs an instruction, Lorenzo reads its opcode, looks up two functions in a table, and calls them.  A loop that runs a million times is decoded a million times, and makes two million calls through the table, although the octets never change.  A *recompiler* decodes each piece of the program once, translates it into the host computer's own code, and keeps the translation, so that the next time the program gets there, it runs the translation instead.  QEMU does that for whole operating systems, with its Tiny Code Generator, and the JIT compilers in Java's and JavaScript's virtual machines do it for their bytecode.

In Lisp, a recompiler is unusually easy to write, because the host's compiler is always there: translate a piece of 6502 code into a Lisp form, and `compile` turns it into machine code, which SBCL runs as fast as any other compiled Lisp, with the declarations and the optimization settings that Chapter 2.24 used to speed up its catapult simulator.  In this Extra Credit Project, you'll write one for Lorenzo, and run the functional test on it again.

### Blocks, Hot Ones, and Code That Changes

A recompiler translates the program a *block* at a time: a run of instructions that starts at one address and goes on until the first instruction that can jump, since the next instruction to run after that depends on what happens at run time.  Within a block, everything is known in advance: the address of every instruction, and every operand, so an immediate operand can be a constant in the Lisp form, a branch's target can be a number, and nothing has to be decoded again.

Two things make it harder than it sounds.  The first is that compiling takes time: SBCL's compiler takes milliseconds to compile a block that the interpreter would run in microseconds, so compiling every block, the first time it's reached, is slower than interpreting a program that only runs most of its code once, as the functional test does.  Lorenzo's recompiler only compiles a block once the program has reached its first address a number of times, its *threshold*, and interprets it until then; JIT compilers in virtual machines do the same, and call such code *hot*.

The second is that a 6502 program can write over its own code, and some programs do, since it's a quick way to change an instruction's operand when there are only three registers to keep anything in.  The functional test does it too: it tests each immediate-mode instruction by writing the operand into a copy of the instruction in RAM, and calling it.  A recompiler that kept a translation of the old code would run the wrong instruction.  So Lorenzo's recompiler counts, for every address, how many compiled blocks it's part of; every store that a compiled block makes checks that count, and so does every store that the interpreter makes, before it runs it; and a store to an address that's part of a block makes the recompiler forget the block, and never compile it again, leaving it to the interpreter.  If the block that made the store is one that it covers, the block stops at once, and the interpreter carries on from the next instruction, with the new code.

### In the File

Add `(:file "recompiler")` after `(:file "penny")` in both systems' components in `lorenzo.asd`, and the new exports at the end of the list in `src/package.lisp`:

```lisp
   ;; The recompiler
   #:make-recompiler
   #:recompiler-compiled
   #:recompiler-invalidated
   #:run-recompiled-until-trap
   #:run-sim65-recompiled))
```

Create `src/recompiler.lisp`.  `instruction-form` translates one instruction into a Lisp form.  The common instructions are translated into the same code as their functions in `src/cpu.lisp`, with the address worked out in advance, where the addressing mode allows; the rest call the same functions as the interpreter does.  `block-form` puts a block's forms together into a lambda, with SBCL's fastest settings, and a `block` named `run`, from which a jump, or a store over code, returns early.  The compiled blocks are kept in a vector of 65,536 entries, one for each address, so that finding one is as quick as the interpreter's lookup of an opcode.

```lisp
;;;; src/recompiler.lisp
;;;;
;;;; A recompiler for Lorenzo: each block of 6502 instructions that runs
;;;; often enough is translated into a Lisp form, up to the next jump,
;;;; which SBCL compiles into machine code, and which is kept by the
;;;; address that it starts at, until the program writes over it.

(in-package #:lorenzo)

(defstruct (recompiler (:constructor make-recompiler (&key (threshold 256))))
  "A recompiler's state: the compiled block for each address, how many compiled blocks cover each address, the instructions in each block, how often each address has been reached, and whether a block has just written over code."
  (blocks (make-array 65536 :initial-element nil) :type simple-vector)
  (coverage (make-array 65536 :element-type 'fixnum :initial-element 0)
   :type (simple-array fixnum (65536)))
  (extents (make-hash-table) :type hash-table)
  (counts (make-array 65536 :element-type 'fixnum :initial-element 0)
   :type (simple-array fixnum (65536)))
  (threshold 256 :type fixnum)
  (dirty nil)
  (compiled 0 :type fixnum)
  (invalidated 0 :type fixnum))

(defparameter *block-ends* '(:jmp :jsr :rts :rti :brk :bcc :bcs :beq :bmi :bne :bpl :bvc :bvs)
  "The instructions that end a block, since the next instruction to run depends on them.")

(defparameter *memory-writers* '(:sta :stx :sty :inc :dec :asl :lsr :rol :ror)
  "The instructions that can write to memory outside the stack, and so over code.")

(defparameter *maximum-block-length* 16
  "The most instructions that one block holds.")

(defun forget-block (recompiler start)
  "Forget the compiled block at START, since the program has written over it, and never compile it again: code that writes over itself is left to the interpreter."
  (let ((extent (gethash start (recompiler-extents recompiler))))
    (when extent
      (loop for address from (car extent) below (cdr extent)
            do (decf (aref (recompiler-coverage recompiler) (logand address #xffff))))
      (remhash start (recompiler-extents recompiler))
      (setf (svref (recompiler-blocks recompiler) start) nil
            (aref (recompiler-counts recompiler) start) most-negative-fixnum)
      (incf (recompiler-invalidated recompiler)))))

(defun note-write (recompiler address)
  "Note that ADDRESS has been written to.  If a compiled block covers it, forget every block that does, and mark RECOMPILER dirty, so that the block running now stops."
  (when (plusp (aref (recompiler-coverage recompiler) address))
    (loop for start in (loop for start being the hash-keys of (recompiler-extents recompiler)
                                 using (hash-value (from . to))
                             when (and (<= from address) (< address to))
                               collect start)
          do (forget-block recompiler start))
    (setf (recompiler-dirty recompiler) t)))

(defun address-form (mode operand)
  "Return a form that computes the address that an instruction works on in addressing MODE, with OPERAND, as the instruction's addressing mode function would."
  (ecase mode
    ((:implied :accumulator) nil)
    ((:zero-page :absolute :relative) operand)
    (:zero-page-x `(logand (+ ,operand (cpu-x cpu)) #xff))
    (:zero-page-y `(logand (+ ,operand (cpu-y cpu)) #xff))
    (:absolute-x `(logand (+ ,operand (cpu-x cpu)) #xffff))
    (:absolute-y `(logand (+ ,operand (cpu-y cpu)) #xffff))
    (:indirect `(logior (peek cpu ,operand)
                        (ash (peek cpu ,(logior (logand operand #xff00)
                                                (logand (1+ operand) #xff)))
                             8)))
    (:indexed-indirect `(zero-page-word cpu (logand (+ ,operand (cpu-x cpu)) #xff)))
    (:indirect-indexed `(logand (+ (zero-page-word cpu ,operand) (cpu-y cpu)) #xffff))))

(defun instruction-form (recompiler mnemonic mode operand address next)
  "Return a form that runs one instruction, MNEMONIC in addressing MODE with OPERAND, at ADDRESS, whose next instruction is at NEXT.  The form runs inside a block named RUN, which it leaves after writing over code."
  (let* ((place (case mode
                  (:immediate (logand (1+ address) #xffff))
                  (:relative (branch-target address operand))
                  (t (address-form mode operand))))
         (value (if (eq mode :immediate) operand `(peek cpu ,place)))
         (function (getf *instruction-functions* mnemonic)))
    (flet ((store (place value)
             `(let ((place ,place))
                (poke cpu place ,value)
                (note-write ,recompiler place)
                (when (recompiler-dirty ,recompiler)
                  (setf (cpu-pc cpu) ,next)
                  (return-from run))))
           (branch (condition)
             `(progn (setf (cpu-pc cpu) (if ,condition ,place ,next))
                     (return-from run))))
      (case mnemonic
        (:lda `(setf (cpu-a cpu) (set-nz cpu ,value)))
        (:ldx `(setf (cpu-x cpu) (set-nz cpu ,value)))
        (:ldy `(setf (cpu-y cpu) (set-nz cpu ,value)))
        (:sta (store place '(cpu-a cpu)))
        (:stx (store place '(cpu-x cpu)))
        (:sty (store place '(cpu-y cpu)))
        (:and `(setf (cpu-a cpu) (set-nz cpu (logand (cpu-a cpu) ,value))))
        (:ora `(setf (cpu-a cpu) (set-nz cpu (logior (cpu-a cpu) ,value))))
        (:eor `(setf (cpu-a cpu) (set-nz cpu (logxor (cpu-a cpu) ,value))))
        (:adc `(add-with-carry cpu ,value))
        (:sbc `(subtract-with-borrow cpu ,value))
        (:cmp `(compare cpu (cpu-a cpu) ,value))
        (:cpx `(compare cpu (cpu-x cpu) ,value))
        (:cpy `(compare cpu (cpu-y cpu) ,value))
        (:inc (store place `(set-nz cpu (logand (1+ (peek cpu ,place)) #xff))))
        (:dec (store place `(set-nz cpu (logand (1- (peek cpu ,place)) #xff))))
        (:inx '(setf (cpu-x cpu) (set-nz cpu (logand (1+ (cpu-x cpu)) #xff))))
        (:iny '(setf (cpu-y cpu) (set-nz cpu (logand (1+ (cpu-y cpu)) #xff))))
        (:dex '(setf (cpu-x cpu) (set-nz cpu (logand (1- (cpu-x cpu)) #xff))))
        (:dey '(setf (cpu-y cpu) (set-nz cpu (logand (1- (cpu-y cpu)) #xff))))
        (:tax '(setf (cpu-x cpu) (set-nz cpu (cpu-a cpu))))
        (:tay '(setf (cpu-y cpu) (set-nz cpu (cpu-a cpu))))
        (:txa '(setf (cpu-a cpu) (set-nz cpu (cpu-x cpu))))
        (:tya '(setf (cpu-a cpu) (set-nz cpu (cpu-y cpu))))
        (:clc `(set-flag cpu +carry+ nil))
        (:sec `(set-flag cpu +carry+ t))
        (:bcc (branch `(zerop (flag cpu +carry+))))
        (:bcs (branch `(plusp (flag cpu +carry+))))
        (:beq (branch `(plusp (flag cpu +zero+))))
        (:bne (branch `(zerop (flag cpu +zero+))))
        (:bmi (branch `(plusp (flag cpu +negative+))))
        (:bpl (branch `(zerop (flag cpu +negative+))))
        (:bvc (branch `(zerop (flag cpu +overflow+))))
        (:bvs (branch `(plusp (flag cpu +overflow+))))
        (:jmp `(progn (setf (cpu-pc cpu) ,place)
                      (return-from run)))
        ((:jsr :rts :rti :brk)
         ;; These need the program counter that they would see in the
         ;; interpreter, just past the instruction.
         `(progn (setf (cpu-pc cpu) ,next)
                 (funcall ,function cpu ,place)
                 (return-from run)))
        ((:asl :lsr :rol :ror)
         (if (eq mode :accumulator)
             `(funcall ,function cpu nil)
             `(let ((place ,place))
                (funcall ,function cpu place)
                (note-write ,recompiler place)
                (when (recompiler-dirty ,recompiler)
                  (setf (cpu-pc cpu) ,next)
                  (return-from run)))))
        (t
         ;; Everything else runs as the interpreter runs it.
         `(funcall ,function cpu ,place))))))

(defun block-form (recompiler memory start)
  "Return a lambda form for the block of instructions in MEMORY at START, up to the next instruction that jumps, and the address just past the block.  Return NIL if the instruction at START is undocumented."
  (let ((forms '())
        (address start))
    (loop repeat *maximum-block-length*
          do (multiple-value-bind (mnemonic mode operand size) (decode memory address)
               (when (null mnemonic)
                 (return))
               (let ((next (logand (+ address size) #xffff)))
                 (push '(incf (cpu-instructions cpu)) forms)
                 (push (instruction-form recompiler mnemonic mode operand address next) forms)
                 (setf address next)
                 (when (member mnemonic *block-ends*)
                   (return)))))
    (when forms
      (values `(lambda (cpu)
                 (declare (type cpu cpu)
                          (optimize (speed 3) (safety 0) (debug 0))
                          (sb-ext:muffle-conditions sb-ext:compiler-note))
                 (block run
                   ,@(reverse forms)
                   (setf (cpu-pc cpu) ,address)))
              (if (< address start) #x10000 address)))))

(defun compile-block (recompiler cpu start)
  "Compile the block at START in CPU's memory, keep it, and return it, or return NIL if it can't be compiled."
  (multiple-value-bind (form end) (block-form recompiler (cpu-memory cpu) start)
    (when form
      (let ((function (compile nil form)))
        (setf (svref (recompiler-blocks recompiler) start) function
              (gethash start (recompiler-extents recompiler)) (cons start end))
        (loop for address from start below end
              do (incf (aref (recompiler-coverage recompiler) address)))
        (incf (recompiler-compiled recompiler))
        function))))

(defun store-address (cpu)
  "Return the address that the instruction at CPU's program counter will write to, if it writes to memory outside the stack, or NIL if it doesn't."
  (multiple-value-bind (mnemonic mode operand) (decode (cpu-memory cpu) (cpu-pc cpu))
    (when (and (member mnemonic *memory-writers*)
               (not (member mode '(:accumulator :immediate))))
      (ecase mode
        ((:zero-page :absolute) operand)
        (:zero-page-x (logand (+ operand (cpu-x cpu)) #xff))
        (:zero-page-y (logand (+ operand (cpu-y cpu)) #xff))
        (:absolute-x (logand (+ operand (cpu-x cpu)) #xffff))
        (:absolute-y (logand (+ operand (cpu-y cpu)) #xffff))
        (:indexed-indirect (zero-page-word cpu (logand (+ operand (cpu-x cpu)) #xff)))
        (:indirect-indexed (logand (+ (zero-page-word cpu operand) (cpu-y cpu)) #xffff))))))

(defun recompiled-step (recompiler cpu)
  "Run CPU's program for one compiled block, or one instruction if the block at the program counter isn't hot enough to compile yet."
  (let* ((pc (cpu-pc cpu))
         (block (svref (recompiler-blocks recompiler) pc)))
    (cond (block
           (setf (recompiler-dirty recompiler) nil)
           (funcall (the function block) cpu))
          ((and (>= (incf (aref (recompiler-counts recompiler) pc))
                    (recompiler-threshold recompiler))
                (compile-block recompiler cpu pc))
           (recompiled-step recompiler cpu))
          (t
           (let ((address (store-address cpu)))
             (step-cpu cpu)
             (when address
               (note-write recompiler address)))))))

(defun self-jump-p (memory address)
  "Return true if the instruction at ADDRESS in MEMORY is a branch or a JMP to its own address, which is a trap if it's taken."
  (multiple-value-bind (mnemonic mode operand) (decode memory address)
    (case mode
      (:relative (= address (branch-target address operand)))
      (:absolute (and (eq mnemonic :jmp) (= address operand))))))

(defun run-recompiled-until-trap (cpu &key (recompiler (make-recompiler)) (limit 200000000))
  "Run CPU with RECOMPILER until an instruction jumps or branches to itself, or until it has run LIMIT instructions.  Return the address of the trap, or NIL, and the recompiler.  A compiled block can end at its own start, as a loop does, so the program counter's staying put is only a trap if the instruction there jumps to itself."
  (loop while (< (cpu-instructions cpu) limit)
        do (let ((pc (cpu-pc cpu)))
             (recompiled-step recompiler cpu)
             (when (and (= pc (cpu-pc cpu))
                        (self-jump-p (cpu-memory cpu) pc))
               (return (values pc recompiler))))
        finally (return (values nil recompiler))))

(defun run-sim65-recompiled (path &key arguments (input *standard-input*) (output *standard-output*)
                                       (recompiler (make-recompiler)))
  "Run the sim65 program at PATH as RUN-SIM65 does, but with RECOMPILER.  Return its exit code, the number of instructions it ran, and the recompiler."
  (let* ((sim (start-sim65 path :arguments arguments :input input :output output))
         (cpu (sim65-cpu sim)))
    (loop
      (if (>= (cpu-pc cpu) +paravirt-base+)
          (let ((exit-code (step-sim65 sim)))
            (when exit-code
              (return (values exit-code (cpu-instructions cpu) recompiler))))
          (recompiled-step recompiler cpu)))))

(defmethod print-object ((recompiler recompiler) stream)
  (print-unreadable-object (recompiler stream :type t)
    (format stream "~d block~:p compiled, ~d forgotten"
            (recompiler-compiled recompiler) (recompiler-invalidated recompiler))))
```

Create `tests/recompiler.lisp`, and add `(:file "recompiler")` to the test system's components.  The first test runs a loop that writes over its own `LDA`, with a threshold of 1, so that the block is compiled before it's run, and checks that it ends exactly as it does in the interpreter:

```lisp
;;;; tests/recompiler.lisp

(in-package #:lorenzo/tests)

(in-suite lorenzo)

(defparameter *self-modifying*
  ;; $0200: lda #$00 / inc $0201 / cmp #$FF / bne $0200 / $0209: jmp $0209
  #(#xa9 #x00 #xee #x01 #x02 #xc9 #xff #xd0 #xf7 #x4c #x09 #x02)
  "A loop that counts by writing over the operand of its own LDA.")

(test recompiled-self-modifying
  "Code that writes over itself runs as it does in the interpreter, even when it's compiled at once."
  (let ((interpreted (cpu-with *self-modifying*))
        (recompiled (cpu-with *self-modifying*)))
    (is (= #x0209 (run-until-trap interpreted)))
    (is (= #x0209 (run-recompiled-until-trap recompiled
                                             :recompiler (make-recompiler :threshold 1))))
    (is (= #xff (cpu-a recompiled)))
    (is (= (cpu-instructions interpreted) (cpu-instructions recompiled)))
    (is (equalp (cpu-memory interpreted) (cpu-memory recompiled)))))

(test recompiled-functional-test
  "Klaus Dormann's functional test passes on the recompiler too, even when it compiles every block at once."
  (if (not (probe-file *functional-test*))
      (skip "Klaus Dormann's functional test isn't in ~a." *functional-test*)
      (progn
        (is (= #x3469 (run-recompiled-until-trap (load-image *functional-test*))))
        (is (= #x3469 (run-recompiled-until-trap (load-image *functional-test*)
                                                 :recompiler (make-recompiler :threshold 1)))))))

(test recompiled-sieve
  "sieve.c prints the same on the recompiler as on the interpreter."
  (if (not (program-available-p "cl65"))
      (skip "cc65 isn't installed.")
      (let ((program (compile-sample "sieve"))
            (output (make-string-output-stream)))
        (is (= 0 (run-sim65-recompiled program :output output)))
        (is (string= (format nil "1028 primes below 8192~%") (get-output-stream-string output))))))
```

### In the REPL

Look at the Lisp form for the block of a small loop, then run the functional test on the interpreter and on the recompiler, with several thresholds, and both on the sieve from Stage 6:

```lisp
(ql:quickload "lorenzo")

(in-package :lorenzo)

(defparameter *samples* (asdf:system-relative-pathname "lorenzo" "samples/"))

(defparameter *functional-test*
  (merge-pathnames "6502_65C02_functional_tests/bin_files/6502_functional_test.bin"
                   (user-homedir-pathname)))

(defparameter *loop* (load-octets (make-memory) #(#xa2 #x05 #xca #xd0 #xfd #x00) #x0200))

(block-form (make-recompiler) *loop* #x0202)

(time (format t "Trapped at $~4,'0x~%" (run-until-trap (load-image *functional-test*))))

(time (multiple-value-bind (trap recompiler)
          (run-recompiled-until-trap (load-image *functional-test*))
        (format t "Trapped at $~4,'0x, with ~d blocks compiled and ~d forgotten~%"
                trap (recompiler-compiled recompiler) (recompiler-invalidated recompiler))))

(dolist (threshold '(1 32 256 4096))
  (let ((start (get-internal-real-time)))
    (multiple-value-bind (trap recompiler)
        (run-recompiled-until-trap (load-image *functional-test*)
                                   :recompiler (make-recompiler :threshold threshold))
      (format t "~5d: trapped at $~4,'0x, ~4d blocks compiled, ~4d forgotten, ~,2f seconds~%"
              threshold trap (recompiler-compiled recompiler) (recompiler-invalidated recompiler)
              (/ (- (get-internal-real-time) start) internal-time-units-per-second)))))

(time (run-sim65 (merge-pathnames "sieve.sim" *samples*)))

(time (run-sim65-recompiled (merge-pathnames "sieve.sim" *samples*)))
```

Find the code that the functional test writes over, in its listing:

```bash
$ grep -n -A3 '^0208 : 2900' ~/6502_65C02_functional_tests/bin_files/6502_functional_test.lst
```

```lisp
(ql:quickload "lorenzo/tests")

(asdf:test-system "lorenzo")
```

### What You Should See

```
* (ql:quickload "lorenzo")
To load "lorenzo":
  Load 1 ASDF system:
    lorenzo
; Loading "lorenzo"
..................................................
[package lorenzo]...........
("lorenzo")

* (in-package :lorenzo)
#<PACKAGE "LORENZO">

* (defparameter *samples* (asdf:system-relative-pathname "lorenzo" "samples/"))
*SAMPLES*

* (defparameter *functional-test*
    (merge-pathnames "6502_65C02_functional_tests/bin_files/6502_functional_test.bin"
                     (user-homedir-pathname)))
*FUNCTIONAL-TEST*

* (defparameter *loop* (load-octets (make-memory) #(#xa2 #x05 #xca #xd0 #xfd #x00) #x0200))
*LOOP*

* (block-form (make-recompiler) *loop* #x0202)
(LAMBDA (CPU)
  (DECLARE (TYPE CPU CPU)
           (OPTIMIZE (SPEED 3) (SAFETY 0) (DEBUG 0))
           (SB-EXT:MUFFLE-CONDITIONS SB-EXT:COMPILER-NOTE))
  (BLOCK RUN
    (INCF (CPU-INSTRUCTIONS CPU))
    (SETF (CPU-X CPU) (SET-NZ CPU (LOGAND (1- (CPU-X CPU)) 255)))
    (INCF (CPU-INSTRUCTIONS CPU))
    (PROGN
     (SETF (CPU-PC CPU)
             (IF (ZEROP (FLAG CPU +ZERO+))
                 514
                 517))
     (RETURN-FROM RUN))
    (SETF (CPU-PC CPU) 517)))
517

* (time (format t "Trapped at $~4,'0x~%" (run-until-trap (load-image *functional-test*))))
Trapped at $3469
Evaluation took:
  0.380 seconds of real time
  0.380166 seconds of total run time (0.380166 user, 0.000000 system)
  100.00% CPU
  1,026,797,310 processor cycles
  76,288 bytes consed
  
NIL

* (time (multiple-value-bind (trap recompiler)
            (run-recompiled-until-trap (load-image *functional-test*))
          (format t "Trapped at $~4,'0x, with ~d blocks compiled and ~d forgotten~%"
                  trap (recompiler-compiled recompiler) (recompiler-invalidated recompiler))))
Trapped at $3469, with 96 blocks compiled and 3 forgotten
Evaluation took:
  0.308 seconds of real time
  0.308970 seconds of total run time (0.308963 user, 0.000007 system)
  [ Real times consist of 0.006 seconds GC time, and 0.302 seconds non-GC time. ]
  [ Run times consist of 0.006 seconds GC time, and 0.303 seconds non-GC time. ]
  100.32% CPU
  1,670 lambdas converted
  833,970,656 processor cycles
  73,382,592 bytes consed
  
NIL

* (dolist (threshold '(1 32 256 4096))
    (let ((start (get-internal-real-time)))
      (multiple-value-bind (trap recompiler)
          (run-recompiled-until-trap (load-image *functional-test*)
                                     :recompiler (make-recompiler :threshold threshold))
        (format t "~5d: trapped at $~4,'0x, ~4d blocks compiled, ~4d forgotten, ~,2f seconds~%"
                threshold trap (recompiler-compiled recompiler) (recompiler-invalidated recompiler)
                (/ (- (get-internal-real-time) start) internal-time-units-per-second)))))
    1: trapped at $3469, 1806 blocks compiled,   21 forgotten, 4.83 seconds
   32: trapped at $3469,  334 blocks compiled,   18 forgotten, 2.13 seconds
  256: trapped at $3469,   96 blocks compiled,    3 forgotten, 0.30 seconds
 4096: trapped at $3469,   91 blocks compiled,    2 forgotten, 0.43 seconds
NIL

* (time (run-sim65 (merge-pathnames "sieve.sim" *samples*)))
1028 primes below 8192
Evaluation took:
  0.930 seconds of real time
  0.930692 seconds of total run time (0.930692 user, 0.000000 system)
  100.11% CPU
  2,512,945,486 processor cycles
  19,600 bytes consed
  
0
57573361

* (time (run-sim65-recompiled (merge-pathnames "sieve.sim" *samples*)))
1028 primes below 8192
Evaluation took:
  0.268 seconds of real time
  0.268206 seconds of total run time (0.268206 user, 0.000000 system)
  100.00% CPU
  439 lambdas converted
  724,150,150 processor cycles
  21,806,784 bytes consed
  
0
57573361
#<RECOMPILER 27 blocks compiled, 0 forgotten>

$ grep -n -A3 '^0208 : 2900' ~/6502_65C02_functional_tests/bin_files/6502_functional_test.lst
687:0208 : 2900             ex_andi and #0              ;execute immediate opcodes
688-020a : 60                       rts
689-020b : 4900             ex_eori eor #0              ;execute immediate opcodes
690-020d : 60                       rts

* (ql:quickload "lorenzo/tests")
To load "lorenzo/tests":
  Load 1 ASDF system:
    lorenzo/tests
; Loading "lorenzo/tests"
..................................................
[package lorenzo/tests]..
("lorenzo/tests")

* (asdf:test-system "lorenzo")

Running test suite LORENZO
 Running test HEXDUMP-FORMAT .
 Running test NOT-ELF .
 Running test READ-SPEECH ...
 Running test DISASSEMBLE-COUNT-WORDS ..
 Running test INSTRUCTION-SET-COUNTS ...
 Running test AGREES-WITH-DA65 .......................................................................................................................................................
 Running test COUNTDOWN ...
 Running test SUBROUTINE .....
 Running test DECIMAL-MODE ..
 Running test INDIRECT-JUMP-BUG .
 Running test STACK-WRAPS .
 Running test BREAK-AND-RETURN ...
 Running test UNDOCUMENTED .
 Running test FUNCTIONAL-TEST .
 Running test HELLO-ARGUMENTS ..
 Running test WORDS-INPUT ..
 Running test FRAME-POINTERS ....
 Running test CC65-RUNTIME ....
 Running test PENNY-BREAKPOINT ...
 Running test PENNY-WATCH ...
 Running test RECOMPILED-SELF-MODIFYING .....
 Running test RECOMPILED-FUNCTIONAL-TEST ..
 Running test RECOMPILED-SIEVE ..
 Did 205 checks.
    Pass: 205 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The block at `$0202` is the loop's `DEX` and `BNE`: one form for each instruction, with the branch's two targets, `$0202` and `$0205`, as the numbers 514 and 517, and no decoding left to do when it runs.

On the functional test, the recompiler only just beats the interpreter, and only with the right threshold.  With a threshold of 1, it compiles 1,806 blocks, nearly all of which run once or a few times, and spends more than four seconds compiling them, where the interpreter takes under half a second to run the whole test; with a threshold of 256, it compiles only the 96 blocks that run often, and finishes a little sooner than the interpreter.  The handful of blocks that it forgets are the test's own self-modifying code, at `$0208` and after, where each immediate-mode instruction is followed by an `RTS`, and the test writes a new operand into it before every call.

On the sieve, the picture is different: the program spends almost all of its 57 million instructions in a few small loops, so the recompiler compiles 27 blocks, never has to forget one, and runs the program more than three times as fast as the interpreter, a little faster than sim65 did in Stage 6.  That's the lesson of every JIT compiler: compiling pays for code that runs many times, and costs for code that runs once, and the threshold decides which is which.

Some ways to take it further:

* **Chain the blocks.**  Every block returns to `recompiled-step`, which looks up the next one.  A block whose last instruction is a `JMP` or a branch to a known address could call the next block's function directly, once it's been compiled, which is what QEMU calls *chaining*.
* **Compile in the background.**  Compiling a block in another thread, with bordeaux-threads, from Chapter 2.9, would let the interpreter keep running it until its translation is ready.
* **Keep the flags lazily.**  Most instructions set `N` and `Z`, and the next instruction usually sets them again before anything reads them.  A recompiler that sees a whole block can leave out the flags that nothing in the block reads before they're set again, as long as it sets them at the end of the block.

<ul class="pager">
  <li class="previous"><a href="/book/3-07-03-lorenzo/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-08-00-graphics/">Next &raquo;</a><li>
</ul>
