<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-constraint/">Constraint Programming</a></li>
  <li class="active">Constraint Variables with Screamer</li>
</ol>

## Exercise 2.17.13

# Constraint Variables with Screamer


Screamer's constraint side works with *variables* in the constraint sense: objects that stand for a value not yet known, with a domain.  `an-integer-betweenv` makes one whose domain is a range of integers, `a-member-ofv` one whose domain is a list.  The functions whose names end in `v`, such as `+v`, `*v`, `=v`, `<v` and `/=v`, take such variables, or ordinary values, and return new variables that stand for the result; `(=v x y)` is a variable whose value is true or false, depending on whether x and y turn out to be equal.  `assert!` says that such a variable is true, and that's what posts a constraint: Screamer at once narrows the domains of the variables involved, by propagating through the constraint.

When propagation isn't enough, `solution` searches for values, nondeterministically, so it goes inside `one-value` or `all-values`.  Its second argument says how to search: `(static-ordering #'linear-force)` tries the variables in order, giving each value of its domain in turn, which is the backtracking of Exercise 2.17.5, on narrowed domains.

### In the REPL

```lisp
(ql:quickload "screamer" :silent t)

(defpackage :narrowing
  (:use :common-lisp :screamer)
  (:shadowing-import-from :screamer #:defun))

(in-package :narrowing)

(defparameter *x* (an-integer-betweenv 1 9))

(defparameter *y* (an-integer-betweenv 1 9))

(assert! (=v (*v *x* *y*) 12))

(list *x* *y*)

(assert! (<v *x* *y*))

(list *x* *y*)

(all-values (solution (list *x* *y*) (static-ordering #'linear-force)))

(let ((lapis (an-integer-betweenv 1 6))
      (lorelei (an-integer-betweenv 1 6))
      (galahad (an-integer-betweenv 1 6)))
  (assert! (=v (+v lapis 1) lorelei))
  (assert! (=v (+v lapis lorelei galahad) 12))
  (assert! (<v galahad lapis))
  (all-values (solution (list lapis lorelei galahad) (static-ordering #'linear-force))))

(in-package :cl-user)
```

### What You Should See

```lisp
* (ql:quickload "screamer" :silent t)
("screamer")

* (defpackage :narrowing
    (:use :common-lisp :screamer)
    (:shadowing-import-from :screamer #:defun))
#<PACKAGE "NARROWING">

* (in-package :narrowing)
#<PACKAGE "NARROWING">

* (defparameter *x* (an-integer-betweenv 1 9))
*X*

* (defparameter *y* (an-integer-betweenv 1 9))
*Y*

* (assert! (=v (*v *x* *y*) 12))
NIL

* (list *x* *y*)
([1 integer 2:6 enumerated-domain:(2 3 4 5 6)]
 [4 integer 2:6 enumerated-domain:(2 3 4 5 6)])

* (assert! (<v *x* *y*))
NIL

* (list *x* *y*)
([1 integer 2:4 enumerated-domain:(2 3 4)]
 [4 integer 3:6 enumerated-domain:(3 4 5 6)])

* (all-values (solution (list *x* *y*) (static-ordering #'linear-force)))
((2 6) (3 4))

* (let ((lapis (an-integer-betweenv 1 6))
        (lorelei (an-integer-betweenv 1 6))
        (galahad (an-integer-betweenv 1 6)))
    (assert! (=v (+v lapis 1) lorelei))
    (assert! (=v (+v lapis lorelei galahad) 12))
    (assert! (<v galahad lapis))
    (all-values (solution (list lapis lorelei galahad) (static-ordering #'linear-force))))
((4 5 3) (5 6 1))

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">
```

Each variable prints in square brackets, with a number Screamer gives it, its type, its bounds and, for small ranges, the list of its values.  After the first constraint, that the product is 12, both have narrowed to the range 2 to 6, since 1 would need a partner of 12, and anything above 6 a partner below 2.  Screamer reasons here about bounds, not divisibility, so 5, which divides nothing into 12, stays until the search tries it.  The second constraint, that x is less than y, narrows both again, x to at most 4 and y to at least 3, and `solution` finds the two pairs left.

The last problem, seats for the twins and Galahad where Lorelei sits just after Lapis, the three numbers add up to 12, and Galahad's number is less than Lapis's, has two answers, found by Screamer's propagation and search together.  Screamer's propagation reasons about bounds of numbers as well as values, which handles arithmetic like this better than the arc consistency of this chapter's solver, written for constraints given as functions it can only call, not look inside.

Screamer's variables work best with numbers.  Its `=v`, `/=v`, `<v` and arithmetic are numeric; for other values there are `equalv` and `notv`, and Screamer's documentation says how far they propagate.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-12-screamer/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-14-language/">Next &raquo;</a><li>
</ul>
