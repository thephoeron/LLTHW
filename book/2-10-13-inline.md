<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-interactive/">Interactive Programming</a></li>
  <li class="active">Inlined Functions</li>
</ol>

## Exercise 2.10.13

# Inlined Functions


An `inline` declaration, from Exercise 1.20.6, tells the compiler that it may copy a function's body into each call, saving the cost of a call.  The cost of that is the subject of this exercise: a caller compiled with the body copied into it doesn't call the function by name any more, so redefining the function doesn't change the caller.  The old body lives on, inside every caller compiled before the change.

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(load "catapult.lisp")

(declaim (inline tonnes-to-kilograms))

(defun tonnes-to-kilograms (tonnes)
  "Return TONNES in kilograms."
  (* 1000 tonnes))

(defun kilograms (cargo)
  "Return CARGO's mass in kilograms."
  (tonnes-to-kilograms (mass cargo)))

(defparameter *wheat* (make-instance 'cargo :what "wheat" :mass 100))

(kilograms *wheat*)

(defun tonnes-to-kilograms (tonnes)
  "Return TONNES in kilograms, counting the pallet each tonne needs as 20 kg more."
  (* 1020 tonnes))

(list (tonnes-to-kilograms 100) (kilograms *wheat*))

(defun kilograms (cargo)
  "Return CARGO's mass in kilograms."
  (tonnes-to-kilograms (mass cargo)))

(kilograms *wheat*)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (load "catapult.lisp")
T

* (declaim (inline tonnes-to-kilograms))
NIL

* (defun tonnes-to-kilograms (tonnes)
    "Return TONNES in kilograms."
    (* 1000 tonnes))
TONNES-TO-KILOGRAMS

* (defun kilograms (cargo)
    "Return CARGO's mass in kilograms."
    (tonnes-to-kilograms (mass cargo)))
KILOGRAMS

* (defparameter *wheat* (make-instance 'cargo :what "wheat" :mass 100))
*WHEAT*

* (kilograms *wheat*)
100000

* (defun tonnes-to-kilograms (tonnes)
    "Return TONNES in kilograms, counting the pallet each tonne needs as 20 kg more."
    (* 1020 tonnes))
TONNES-TO-KILOGRAMS

* (list (tonnes-to-kilograms 100) (kilograms *wheat*))
(102000 100000)

* (defun kilograms (cargo)
    "Return CARGO's mass in kilograms."
    (tonnes-to-kilograms (mass cargo)))
KILOGRAMS

* (kilograms *wheat*)
102000
```

After the redefinition, `tonnes-to-kilograms` itself gave the new answer, 102,000, but `kilograms` still gave the old one, 100,000, because the old body had been copied into it.  Only when `kilograms` was compiled again, by evaluating its `defun` again, did it pick up the new body.

Whether a compiler actually inlines a function declared `inline` is up to the compiler, and SBCL does, when it has the function's definition; the Standard allows an implementation to ignore the declaration altogether, so on another Lisp, `kilograms` might have changed at once.  The rule for a running program is the same either way: after changing an inline function, compile its callers again, which in practice means loading every file that calls it.  For that reason, keep `inline` for small, stable functions whose speed you've measured, and leave out anything you expect to change while the program runs.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-12-looking-inside/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-14-macros/">Next &raquo;</a><li>
</ul>
