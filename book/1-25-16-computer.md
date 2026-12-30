<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-25-00-binary-octets-bits/">Binary Streams, Octet-Vectors, and Bit-Vectors</a></li>
  <li class="active">A Small Computer</li>
</ol>

## Exercise 1.25.16

# A Small Computer

There's one more kind of binary file, and it's the most important of all.  A program is a file, too.  When you compile something, what comes out is octets, and your processor reads them, one after another, and does what they say.

It isn't magic, and the best way to prove it is to build one.  This computer has 256 octets of memory, and four *registers*, which hold one octet each, and are numbered from 0 to 3.  Every instruction is three octets long.  The first says what to do, and the other two, *a* and *b*, say what to do it to:

| Octet | Name | What it does |
|---|---|---|
| 0 | `HALT` | Stop. |
| 1 | `SET` | Put the number *b* in register *a*. |
| 2 | `COPY` | Copy register *b* to register *a*. |
| 3 | `ADD` | Add register *b* to register *a*. |
| 4 | `SUB` | Subtract register *b* from register *a*. |
| 5 | `LOAD` | Register *b* holds an address.  Copy what's there to register *a*. |
| 6 | `STORE` | Register *b* holds an address.  Copy register *a* there. |
| 7 | `JUMP` | Go to the instruction at address *b*. |
| 8 | `JUMPZ` | Go to address *b*, but only if register *a* is zero. |
| 9 | `PRINT` | Print register *a*, as a number. |
| 10 | `WRITE` | Print register *a*, as a character. |

### In the File

Create `computer.lisp`:

```lisp
(defpackage :computer
  (:use :cl :octets)
  (:export #:run)
  (:documentation "A computer with 256 octets of memory."))

(in-package :computer)

(defun run (program &key (limit 10000))
  "Run PROGRAM, a vector of octets, and return how many steps it took.
Signal an error for an unknown instruction, or after LIMIT steps."
  (let ((memory (make-octets 256))
        (registers (make-octets 4))
        (counter 0))
    (replace memory program)
    (flet ((wrap (number)
             (ldb (byte 8 0) number))
           (fetch ()
             (prog1 (aref memory counter)
               (setf counter (ldb (byte 8 0) (1+ counter))))))
      (dotimes (step limit (error "Still running after ~D steps." limit))
        (let* ((address counter)
               (operation (fetch))
               (a (fetch))
               (b (fetch)))
          (symbol-macrolet ((ra (aref registers (ldb (byte 2 0) a)))
                            (rb (aref registers (ldb (byte 2 0) b))))
            (case operation
              (0 (return step))
              (1 (setf ra b))
              (2 (setf ra rb))
              (3 (setf ra (wrap (+ ra rb))))
              (4 (setf ra (wrap (- ra rb))))
              (5 (setf ra (aref memory rb)))
              (6 (setf (aref memory rb) ra))
              (7 (setf counter b))
              (8 (when (zerop ra) (setf counter b)))
              (9 (format t "~D~%" ra))
              (10 (write-char (code-char ra)))
              (t (error "I don't know instruction ~D, at address ~D."
                        operation address)))))))))
```

### In the REPL

```lisp
(load "octets.lisp")

(load "computer.lisp")

(computer:run (octets:octets 1 0 42
                             9 0 0
                             0 0 0))

(computer:run (octets:octets 1 0 200
                             1 1 100
                             3 0 1
                             9 0 0
                             0 0 0))

(computer:run (octets:octets 1 0 42
                             99 0 0))

(computer:run (octets:octets 7 0 0))
```

### What You Should See

```lisp
* (load "octets.lisp")
T

* (load "computer.lisp")
T

* (computer:run (octets:octets 1 0 42
                               9 0 0
                               0 0 0))
42
2

* (computer:run (octets:octets 1 0 200
                               1 1 100
                               3 0 1
                               9 0 0
                               0 0 0))
44
4

* (computer:run (octets:octets 1 0 42
                               99 0 0))
;; Error (SIMPLE-ERROR): I don't know instruction 99, at address 3.

* (computer:run (octets:octets 7 0 0))
;; Error (SIMPLE-ERROR): Still running after 10000 steps.
```

The heart of it is a loop that never changes: fetch the next instruction, work out what it means, do it, and go round again.  Your real processor does the same thing, a few billion times a second.  `counter` is how it knows where it is.  To jump, all that you do is put another number there.

Look at the first program.  `1 0 42` puts 42 in register 0, `9 0 0` prints it, and `0 0 0` stops.

The second adds 200 and 100, and gets 44.  An octet can't hold 300, so it wrapped around, as you saw in Exercise 1.25.3.  Real computers do this as well, at 32 or 64 bits.  It's why Lisp's integers, which don't, are such a luxury.

The other two are counterexamples.  99 isn't an instruction, and `run` says so, and where.  The last program jumps to itself, forever.  There's no way to look at a program, in general, and know if it'll ever stop, so `run` gives up after a while.  You'll hear more about that in Chapter 2.23.

Notice that programs and data live in the same memory.  A program could `STORE` an octet on top of its own next instruction.  Lispers aren't the only ones who think that code is data.  Your computer thinks so, too.

<ul class="pager">
  <li class="previous"><a href="/book/1-25-15-picture/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-25-17-hand-compile/">Next &raquo;</a><li>
</ul>
