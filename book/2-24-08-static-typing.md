<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-24-00-compiler/">The Compiler</a></li>
  <li class="active">Static Typing</li>
</ol>

## Exercise 2.24.8

# Static Typing


Common Lisp is *dynamically typed*: every object knows its type, every operation checks the types of its arguments when it runs, and a variable can hold anything.  It also lets you declare types, which is *static typing*, the kind a compiler can use before the program runs, but optional, and only where you choose.  A type declaration says that a variable will only ever hold values of a type, `(declare (type double-float x))`, or, for the common types, just `(declare (double-float x))`; `the` says the same of a single expression's value, `(the fixnum (+ a b))`.

What a declaration *means* depends on the `safety` quality from Exercise 1.20.4.  In principle, the standard says that if a declared variable ever holds a value of the wrong type, the consequences are undefined, so a declaration is a promise, and the compiler may generate code that only works if the promise is kept.  In practice, SBCL treats declarations as *assertions* at any `safety` above 0, checking them where it can't prove them, and signalling a `type-error` when they're broken, and only at `safety` 0 trusts them without checking, where a broken promise can return garbage or crash the image.  LispWorks makes a similar distinction.  So the same declaration is a check while you develop, and can become a promise you rely on where you've measured that the checks matter.

`check-type` is different: it's not a declaration but a run-time check that's always made, at any `safety`, and signals a correctable error, with a restart to supply a new value.  It's for arguments a user of your code might get wrong, where a declaration is for what your own code guarantees.

### In the REPL

```lisp
(defun average-load (total count)
  "Return the average of TOTAL tonnes shared among COUNT loads."
  (declare (type (integer 0) total)
           (type (integer 1) count))
  (/ total count))

(average-load 100 4)

(average-load 100 0)

(defun half (x)
  "Return half of X, a double-float."
  (declare (double-float x))
  (/ x 2))

(half 3d0)

(half 3)

(the fixnum (+ 1 2))

(the fixnum "three")

(defun load-mass (kilograms)
  "Return KILOGRAMS, after checking that it's a mass a catapult can throw."
  (check-type kilograms (real 0 100000))
  kilograms)

(load-mass 2000)

(load-mass -5)
```

### What You Should See

```lisp
* (defun average-load (total count)
    "Return the average of TOTAL tonnes shared among COUNT loads."
    (declare (type (integer 0) total)
             (type (integer 1) count))
    (/ total count))
AVERAGE-LOAD

* (average-load 100 4)
25

* (average-load 100 0)
;; Error (TYPE-ERROR): The value 0 is not of type (INTEGER 1)

* (defun half (x)
    "Return half of X, a double-float."
    (declare (double-float x))
    (/ x 2))
HALF

* (half 3d0)
1.5d0

* (half 3)
;; Error (TYPE-ERROR): The value 3 is not of type DOUBLE-FLOAT

* (the fixnum (+ 1 2))
3

* (the fixnum "three")
;; Error (TYPE-ERROR): Value of "three" in (THE FIXNUM "three") is "three", not a FIXNUM.

* (defun load-mass (kilograms)
    "Return KILOGRAMS, after checking that it's a mass a catapult can throw."
    (check-type kilograms (real 0 100000))
    kilograms)
LOAD-MASS

* (load-mass 2000)
2000

* (load-mass -5)
;; Error (TYPE-ERROR): The value of KILOGRAMS is -5, which is not of type (OR (FLOAT 0.0 100000.0) (RATIONAL 0 100000)).
```

Every broken declaration was caught, at run time, with a `type-error` naming the value and the type it should have been: a count of 0 isn't an integer of at least 1, 3 isn't a double-float, and "three" isn't a fixnum.  Without the declarations, `average-load` would have signalled a division by zero, which is a less useful error, further from the mistake, and `half` would have happily returned 3/2.

`check-type` named the place and the type in its message, and in the debugger it would offer the `store-value` restart, to give `kilograms` a better value and carry on.  These checks cost time, a comparison or two at each declared variable, which is nothing for `half` and something in the inner loop of a simulator.  The next exercise shows how the compiler weighs that cost against the others.

<ul class="pager">
  <li class="previous"><a href="/book/2-24-07-even-less/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-24-09-declare/">Next &raquo;</a><li>
</ul>
