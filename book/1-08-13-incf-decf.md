<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-08-00-variables/">Variables, Parameters, and Constants</a></li>
  <li class="active">INCF and DECF</li>
</ol>

## Exercise 1.8.13

# INCF and DECF

Adding to a number stored in a place is so common that Common Lisp has operators for it: `incf` adds to a place, and `decf` subtracts from it.  They take the place and an optional amount, the *delta*, which defaults to 1, and they return the new value.  You already used `incf` to sum products in Exercise 1.7.12.

### In the REPL

```lisp
(defparameter *air* 10)

(decf *air* 3)

(incf *air*)

*air*

(defparameter *tanks* (vector 10 10))

(incf (aref *tanks* 1) 5)

*tanks*

(defparameter *suit* "Oscar")

(incf *suit*)
```

### What You Should See

```lisp
* (defparameter *air* 10)
*AIR*

* (decf *air* 3)
7

* (incf *air*)
8

* *air*
8

* (defparameter *tanks* (vector 10 10))
*TANKS*

* (incf (aref *tanks* 1) 5)
15

* *tanks*
#(10 15)

* (defparameter *suit* "Oscar")
*SUIT*

* (incf *suit*)
;; Error (TYPE-ERROR): The value "Oscar" is not of type NUMBER
```

`decf` subtracts 3 from `*air*`, and `incf` with no delta adds 1, so `*air*` ends up at 8.  Like `setf`, they work on any place, so `incf` can add 5 to element 1 of `*tanks*` without you having to write `(setf (aref *tanks* 1) (+ (aref *tanks* 1) 5))`.

They add and subtract with `+` and `-`, so the place has to hold a number.  `*suit*` holds a string, and `+` won't add 1 to a string; SBCL signals a type error, as most implementations do, though the Standard only says that `+` might.

<ul class="pager">
  <li class="previous"><a href="/book/1-08-12-setq-setf/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-08-14-defconstant/">Next &raquo;</a><li>
</ul>
