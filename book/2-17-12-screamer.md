<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-constraint/">Constraint Programming</a></li>
  <li class="active">Nondeterminism with Screamer</li>
</ol>

## Exercise 2.17.12

# Nondeterminism with Screamer


Screamer, by Jeffrey Mark Siskind and David McAllester, from 1993, adds *nondeterminism* to Common Lisp.  A form like `(either 1 2 3)` returns one of its values, and if a later computation calls `(fail)`, control goes back to the most recent such *choice point*, which returns its next value instead, and the computation carries on from there.  Backtracking, which this chapter wrote by hand with recursion and loops, becomes a feature of the language: ordinary-looking Lisp code describes one guess at a time, and Screamer tries the guesses in turn.

`all-values` runs its body and collects every value it returns, over all the choices; `one-value` returns the first, or a default if every path fails.  `an-integer-between` and `a-member-of` are choice points over a range and a list.  A function that makes choices and returns to its caller still inside them, such as a function that returns a guess, must be defined with Screamer's own `defun`, which rewrites the function so that its choices survive the return; Screamer exports it, so a package that uses Screamer shadows `cl:defun` with it.

Screamer is in Quicklisp, and Chapter 3.19 uses it for program synthesis.

### In the REPL

```lisp
(ql:quickload "screamer" :silent t)

(defpackage :guesses
  (:use :common-lisp :screamer)
  (:shadowing-import-from :screamer #:defun))

(in-package :guesses)

(all-values (either 'tea 'coffee 'water))

(one-value (let ((age (an-integer-between 20 3000)))
             (unless (and (zerop (mod age 77)) (= (mod age 13) 5) (> age 2000))
               (fail))
             age))

(defun a-seat-pair (seats)
  "Return, nondeterministically, two different seats from 1 to SEATS that are next to each other."
  (let ((a (an-integer-between 1 seats))
        (b (an-integer-between 1 seats)))
    (unless (= (abs (- a b)) 1)
      (fail))
    (list a b)))

(all-values (a-seat-pair 4))

(one-value (a-seat-pair 1) :no-seats)

(all-values (let ((twin (a-member-of '(lapis lorelei)))
                  (floor (a-member-of '(ground first second))))
              (when (and (eq twin 'lorelei) (eq floor 'ground))
                (fail))
              (list twin floor)))

(in-package :cl-user)
```

### What You Should See

```lisp
* (ql:quickload "screamer" :silent t)
("screamer")

* (defpackage :guesses
    (:use :common-lisp :screamer)
    (:shadowing-import-from :screamer #:defun))
#<PACKAGE "GUESSES">

* (in-package :guesses)
#<PACKAGE "GUESSES">

* (all-values (either 'tea 'coffee 'water))
(TEA COFFEE WATER)

* (one-value (let ((age (an-integer-between 20 3000)))
               (unless (and (zerop (mod age 77)) (= (mod age 13) 5) (> age 2000))
                 (fail))
               age))
2618

* (defun a-seat-pair (seats)
    "Return, nondeterministically, two different seats from 1 to SEATS that are next to each other."
    (let ((a (an-integer-between 1 seats))
          (b (an-integer-between 1 seats)))
      (unless (= (abs (- a b)) 1)
        (fail))
      (list a b)))
A-SEAT-PAIR

* (all-values (a-seat-pair 4))
((1 2) (2 1) (2 3) (3 2) (3 4) (4 3))

* (one-value (a-seat-pair 1) :no-seats)
:NO-SEATS

* (all-values (let ((twin (a-member-of '(lapis lorelei)))
                    (floor (a-member-of '(ground first second))))
                (when (and (eq twin 'lorelei) (eq floor 'ground))
                  (fail))
                (list twin floor)))
((LAPIS GROUND) (LAPIS FIRST) (LAPIS SECOND) (LORELEI FIRST) (LORELEI SECOND))

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">
```

The first `all-values` collects the three values of one choice point.  The age puzzle from Exercise 2.17.1 becomes one guess and one test: `an-integer-between` guesses, the test fails every wrong guess, and `one-value` returns the first guess that survives.  `a-seat-pair` returns from inside its two choice points, so `all-values` around a call to it still sees every pair, which is what Screamer's `defun` makes possible; with only one seat, every path fails, and `one-value` returns its default.

This is chronological backtracking, the same search as Exercise 2.17.5, without the bookkeeping: no assignment to pass around, and no loops over domains.  It's also no faster, because a failed test only goes back to the most recent choice, whatever caused the failure.  Screamer's other half, the subject of the next exercise, is constraints that narrow domains before the guessing starts.

Screamer's `defun` works by transforming the function's body into a form in which each choice point receives the rest of the computation as a function, its *continuation*.  It's the one definer this chapter uses that isn't from Common Lisp itself, and a library's, not this book's.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-11-constraints-logic/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-13-screamer-constraints/">Next &raquo;</a><li>
</ul>
