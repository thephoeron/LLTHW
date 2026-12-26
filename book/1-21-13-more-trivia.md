<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-regex/">Regular Expressions and Pattern Matching</a></li>
  <li class="active">More Trivia</li>
</ol>

## Exercise 1.21.13

# More Trivia

Shape isn't always enough.  Sometimes it matters what the values are, or there are two shapes that mean the same thing, or the data isn't a plain list.

### In the REPL

```lisp
(ql:quickload "trivia" :silent t)

(defpackage :flexible-frank
  (:use :cl :trivia))

(in-package :flexible-frank)

(defun check-order (order)
  (match order
    ((plist :item item :count (guard count (and count (> count 100))))
     (format nil "~D of the ~A?  Ask Dan first." count item))
    ((plist :item item :count (type integer))
     (format nil "One order of the ~A, coming up." item))
    ((plist :item item)
     (format nil "How many of the ~A?" item))))

(check-order '(:item "motor" :count 500))

(check-order '(:count 5 :item "motor"))

(check-order '(:item "motor"))

(defun seconds (time)
  (ematch time
    ((or (list hours minutes) (vector hours minutes))
     (* 60 (+ minutes (* 60 hours))))
    ((and (type integer) (guard seconds (<= 0 seconds)))
     seconds)))

(seconds '(1 30))

(seconds #(1 30))

(seconds 90)

(handler-case (seconds -90)
  (match-error () :nonsense))

(match '((:name . "Frank") (:weight . 110) (:owner . "Dan"))
  ((alist (:owner . owner) (:name . name))
   (list owner name)))

(match '(1 2 3)
  ((plist :item item) item))

(in-package :cl-user)
```

### What You Should See

```lisp
* (ql:quickload "trivia" :silent t)
("trivia")

* (defpackage :flexible-frank
    (:use :cl :trivia))
#<PACKAGE "FLEXIBLE-FRANK">

* (in-package :flexible-frank)
#<PACKAGE "FLEXIBLE-FRANK">

* (defun check-order (order)
    (match order
      ((plist :item item :count (guard count (and count (> count 100))))
       (format nil "~D of the ~A?  Ask Dan first." count item))
      ((plist :item item :count (type integer))
       (format nil "One order of the ~A, coming up." item))
      ((plist :item item)
       (format nil "How many of the ~A?" item))))
CHECK-ORDER

* (check-order '(:item "motor" :count 500))
"500 of the motor?  Ask Dan first."

* (check-order '(:count 5 :item "motor"))
"One order of the motor, coming up."

* (check-order '(:item "motor"))
"How many of the motor?"

* (defun seconds (time)
    (ematch time
      ((or (list hours minutes) (vector hours minutes))
       (* 60 (+ minutes (* 60 hours))))
      ((and (type integer) (guard seconds (<= 0 seconds)))
       seconds)))
SECONDS

* (seconds '(1 30))
5400

* (seconds #(1 30))
5400

* (seconds 90)
90

* (handler-case (seconds -90)
    (match-error () :nonsense))
:NONSENSE

* (match '((:name . "Frank") (:weight . 110) (:owner . "Dan"))
    ((alist (:owner . owner) (:name . name))
     (list owner name)))
("Dan" "Frank")

* (match '(1 2 3)
    ((plist :item item) item))
;; Error (TYPE-ERROR): malformed property list: (1 2 3).

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">
```

`(guard pattern test)` matches if the pattern does and the test is true.  The test can use any variable that the pattern has bound.  `(type integer)` matches any object of that type.  `(or ...)` matches if any of its patterns do, and `(and ...)` if all of them do.  Every choice in an `or` should bind the same variables, or you'd never know which ones you had.

`plist` and `alist` patterns look for particular keys, wherever they are, and ignore the others.  If a key is missing from a plist, its value is `NIL`, as it is with `getf`, and the pattern can still match.  That's why the guard asks whether there's a `count` before it compares it with 100.  Without that, an order with no count would end in an error.

`ematch` is to `match` what `ecase` is to `case`, in Exercise 1.13.14: if nothing matches, it signals an error, a `match-error`, instead of returning `NIL`.  A time of -90 seconds is nonsense, and `seconds` says so at once.  Use `ematch` whenever you believe that your clauses cover everything.  You've met that kind of belief before.

The last form is the counterexample.  `(1 2 3)` isn't a property list, but the pattern didn't check.  It simply went looking for `:item`, and ran into trouble when the list had an odd number of elements.  Use `plist` only on data that you know to be a plist.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-12-trivia/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-14-command-parser/">Next &raquo;</a><li>
</ul>
