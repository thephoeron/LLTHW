<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-25-00-binary-octets-bits/">Binary Streams, Octet-Vectors, and Bit-Vectors</a></li>
  <li class="active">An Assembler</li>
</ol>

## Extra Credit Exercise 1.25.18

# An Assembler

An *assembler* is a program that does for you what you did by hand in the last exercise.  You write the names of the instructions, and give names to the places that you want to jump to, and it looks up the numbers and works out the addresses.

In most languages, you'd start by writing a parser for it.  You don't need one.  An instruction is just a list.

### In the File

Create `assembler.lisp`:

```lisp
(defpackage :assembler
  (:use :cl :octets)
  (:export #:assemble)
  (:documentation "Write programs for the COMPUTER package."))

(in-package :assembler)

(defparameter *operations*
  '(:halt :set :copy :add :sub :load :store :jump :jumpz :print :write)
  "The names of the instructions, in order of their numbers.")

(defun find-labels (source)
  "Return an alist of the labels in SOURCE and their addresses."
  (let ((address 0)
        (labels '()))
    (dolist (item source labels)
      (if (symbolp item)
          (push (cons item address) labels)
          (incf address 3)))))

(defun operand (value labels)
  "Return VALUE as an octet, looking it up in LABELS if it's a symbol."
  (cond ((characterp value) (char-code value))
        ((integerp value) value)
        ((cdr (assoc value labels)))
        (t (error "There's no label called ~S." value))))

(defun assemble-instruction (instruction labels)
  "Return the three octets for INSTRUCTION, such as (:SET 0 5)."
  (destructuring-bind (name &optional (a 0) (b 0)) instruction
    (octets (or (position name *operations*)
                (error "There's no instruction called ~S." name))
            (operand a labels)
            (operand b labels))))

(defun assemble (source)
  "Turn SOURCE, a list of labels and instructions, into octets."
  (let ((labels (find-labels source)))
    (join (loop for item in source
                unless (symbolp item)
                  collect (assemble-instruction item labels)))))
```

### In the REPL

```lisp
(load "octets.lisp")

(load "computer.lisp")

(load "assembler.lisp")

(defparameter *countdown*
  '((:set 0 5)
    (:set 1 1)
    again
    (:print 0)
    (:sub 0 1)
    (:jumpz 0 done)
    (:jump 0 again)
    done
    (:halt)))

(assembler:assemble *countdown*)

(computer:run (assembler:assemble *countdown*))

(computer:run (assembler:assemble (cons '(:copy 2 2) *countdown*)))

(defun say (text)
  "Return the source of a program that writes TEXT."
  (append (loop for character across text
                append `((:set 0 ,character) (:write 0)))
          '((:halt))))

(say "Hi")

(computer:run (assembler:assemble (say "Meow!")))

(assembler:assemble '((:jump 0 nowhere)))
```

### What You Should See

```lisp
* (load "octets.lisp")
T

* (load "computer.lisp")
T

* (load "assembler.lisp")
T

* (defparameter *countdown*
    '((:set 0 5)
      (:set 1 1)
      again
      (:print 0)
      (:sub 0 1)
      (:jumpz 0 done)
      (:jump 0 again)
      done
      (:halt)))
*COUNTDOWN*

* (assembler:assemble *countdown*)
#(1 0 5 1 1 1 9 0 0 4 0 1 8 0 18 7 0 6 0 0 0)

* (computer:run (assembler:assemble *countdown*))
5
4
3
2
1
21

* (computer:run (assembler:assemble (cons '(:copy 2 2) *countdown*)))
5
4
3
2
1
22

* (defun say (text)
    "Return the source of a program that writes TEXT."
    (append (loop for character across text
                  append `((:set 0 ,character) (:write 0)))
            '((:halt))))
SAY

* (say "Hi")
((:SET 0 #\H) (:WRITE 0) (:SET 0 #\i) (:WRITE 0) (:HALT))

* (computer:run (assembler:assemble (say "Meow!")))
Meow!
10

* (assembler:assemble '((:jump 0 nowhere)))
;; Error (SIMPLE-ERROR): There's no label called NOWHERE.
```

The assembler gave you the same 21 octets that you worked out by hand.  And when you put another instruction in front, it still works, because `again` and `done` are names, and the assembler finds out where they are every time.

It goes through the program twice.  The first pass counts the instructions, and notes the address of each label.  The second turns the instructions into octets.  It needs two, because `done` is used before the place where it's defined.  Real assemblers have the same problem, and many of them solve it in the same way.

Now look at `say`.  It's an ordinary function, and what it returns is a *program*.  The source is only a list, so anything that you can do to a list, you can do to a program for this machine: generate it, search it, take it apart, or make it shorter.  You've written the back half of a compiler.

This is a small language, which describes programs for a machine, and it's made of S-expressions.  In Chapter 1.29, you'll learn how to design languages like it on purpose.  And in Project 3.7.1, you can go the other way, from the octets back to the instructions, for a computer that people really used.

<ul class="pager">
  <li class="previous"><a href="/book/1-25-17-hand-compile/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-25-19-hardware/">Next &raquo;</a><li>
</ul>
