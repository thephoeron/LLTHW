<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-24-00-compiler/">The Compiler</a></li>
  <li class="active">DISASSEMBLE</li>
</ol>

## Exercise 2.24.13

# DISASSEMBLE


`disassemble` prints the machine code a function was compiled to, which is the final word on what the compiler did with your declarations.  The standard requires it to exist, and leaves its output to the implementation, which, for a native compiler like SBCL's or LispWorks', is assembly language for the processor it runs on; the output below is for x86-64, and on an ARM processor, such as an Apple Silicon Mac, it will look different, with the same shape.

You don't have to read assembly fluently to learn from it.  Its length alone says a lot: a generic `+` compiles to a call to the implementation's generic addition routine, with the moving of arguments around it, while a fixnum `+` compiles to an add instruction and a check for overflow.  `lines-of-code` counts the lines `disassemble` prints, as a rough measure.

### In the REPL

```lisp
(defun lines-of-code (function)
  "Return the number of lines DISASSEMBLE prints for FUNCTION."
  (count #\Newline (with-output-to-string (*standard-output*) (disassemble function))))

(defun add-generic (a b)
  "Return the sum of A and B."
  (+ a b))

(defun add-fixnums (a b)
  "Return the sum of A and B, fixnums whose sum is a fixnum."
  (declare (fixnum a b) (optimize speed))
  (the fixnum (+ a b)))

(defun add-doubles (a b)
  "Return the sum of A and B, double-floats."
  (declare (double-float a b) (optimize speed))
  (+ a b))

(list (lines-of-code 'add-generic) (lines-of-code 'add-fixnums) (lines-of-code 'add-doubles))

(disassemble 'add-fixnums)

(disassemble 'add-generic)
```

### What You Should See

```lisp
* (defun lines-of-code (function)
    "Return the number of lines DISASSEMBLE prints for FUNCTION."
    (count #\Newline (with-output-to-string (*standard-output*) (disassemble function))))
LINES-OF-CODE

* (defun add-generic (a b)
    "Return the sum of A and B."
    (+ a b))
ADD-GENERIC

* (defun add-fixnums (a b)
    "Return the sum of A and B, fixnums whose sum is a fixnum."
    (declare (fixnum a b) (optimize speed))
    (the fixnum (+ a b)))
ADD-FIXNUMS

* (defun add-doubles (a b)
    "Return the sum of A and B, double-floats."
    (declare (double-float a b) (optimize speed))
    (+ a b))
ADD-DOUBLES

* (list (lines-of-code 'add-generic) (lines-of-code 'add-fixnums) (lines-of-code 'add-doubles))
(13 10 24)

* (disassemble 'add-fixnums)
; disassembly for ADD-FIXNUMS
; Size: 13 bytes. Origin: #xB800D552CD                        ; ADD-FIXNUMS
; CD:       4801F7           ADD RDI, RSI
; D0:       7005             JO L0
; D2:       C9               LEAVE
; D3:       F8               CLC
; D4:       C3               RET
; D5:       CC0F             INT3 15                          ; Invalid argument count trap
; D7: L0:   CC2F             INT3 47                          ; ADD-SUB-OVERFLOW-ERROR
; D9:       1C               BYTE #X1C                        ; RDI(d)
NIL

* (disassemble 'add-generic)
; disassembly for ADD-GENERIC
; Size: 35 bytes. Origin: #xB800D5523A                        ; ADD-GENERIC
; 3A:       498B4D10         MOV RCX, [R13+16]                ; thread.binding-stack-pointer
; 3E:       48894DF8         MOV [RBP-8], RCX
; 42:       488BFA           MOV RDI, RDX
; 45:       488BF0           MOV RSI, RAX
; 48:       41FF9424C9FAFFFF CALL [R12-1335]                  ; [#x5200000FFA60] = #xB800001120 ; GENERIC-+
; 50:       488B45E8         MOV RAX, [RBP-24]
; 54:       488B55F0         MOV RDX, [RBP-16]
; 58:       C9               LEAVE
; 59:       F8               CLC
; 5A:       C3               RET
; 5B:       CC0F             INT3 15                          ; Invalid argument count trap
NIL
```

`add-fixnums` is a handful of instructions: an `ADD`, a jump if it overflowed to a trap that signals the error the `the` declaration asserts, and a return.  The checks that the arguments really are fixnums aren't in this listing; at `safety` 1 SBCL still makes them, and what matters here is how little is left once it knows.

`add-generic` is a call to `GENERIC-+`, the routine that handles every kind of number, with the moving of arguments and results around it; at the default `speed`, SBCL didn't even try the fixnum case inline, and left all of it to the routine.  `add-doubles` is longer again, though its arithmetic is one instruction, because its result is a float returned to an unknown caller, and has to be boxed, which means allocating, which is several instructions of its own: the same cost Exercise 2.24.9's efficiency note reported.

Reading the disassembly of the inner loop of a program, after declaring its types, is the way to be sure the declarations did what you meant; a call to a `GENERIC-` routine, or an allocation, in the middle of code you thought was typed, shows where a type wasn't known.

<ul class="pager">
  <li class="previous"><a href="/book/2-24-12-eval-when/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-24-14-inlining/">Next &raquo;</a><li>
</ul>
