<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-regex/">Regular Expressions and Pattern Matching</a></li>
  <li class="active">Matching Data with Trivia</li>
</ol>

## Exercise 1.21.12

# Matching Data with Trivia

Regexes are for text.  Once your text has become lists and numbers, you'll still want to say "if it looks like *this*, do *that*".  You could take the data apart with `first` and `second`, and test each part with `cond`, but it's the same story as `find-year`: instructions, where a description would do.

`trivia` is a library for matching data.  Its `match` works like `case`, but each clause starts with a pattern that *looks like* the data it matches.

### In the REPL

```lisp
(ql:quickload "trivia" :silent t)

(defpackage :hired-girl
  (:use :cl :trivia))

(in-package :hired-girl)

(defun obey (order)
  (match order
    (:stop "Stopping.")
    ((list :clean room)
     (format nil "Cleaning the ~(~A~)." room))
    ((list :clean room :with tool)
     (format nil "Cleaning the ~(~A~) with a ~(~A~)." room tool))
    ((list* :fetch things)
     (format nil "Fetching ~D things." (length things)))
    ((cons :sing _)
     "I can't sing.")
    (_ "I don't understand.")))

(obey :stop)

(obey '(:clean kitchen))

(obey '(:clean kitchen :with mop))

(obey '(:fetch slippers paper cat))

(obey '(:sing "Daisy Bell" loudly))

(obey '(:clean))

(obey 42)

(destructuring-bind (action room) '(:clean kitchen)
  (list action room))

(destructuring-bind (action room) '(:clean)
  (list action room))

(match '(kitchen (window (12 34)))
  ((list room (list _ (list width height)))
   (list room :area (* width height))))

(in-package :cl-user)
```

### What You Should See

```lisp
* (ql:quickload "trivia" :silent t)
("trivia")

* (defpackage :hired-girl
    (:use :cl :trivia))
#<PACKAGE "HIRED-GIRL">

* (in-package :hired-girl)
#<PACKAGE "HIRED-GIRL">

* (defun obey (order)
    (match order
      (:stop "Stopping.")
      ((list :clean room)
       (format nil "Cleaning the ~(~A~)." room))
      ((list :clean room :with tool)
       (format nil "Cleaning the ~(~A~) with a ~(~A~)." room tool))
      ((list* :fetch things)
       (format nil "Fetching ~D things." (length things)))
      ((cons :sing _)
       "I can't sing.")
      (_ "I don't understand.")))
OBEY

* (obey :stop)
"Stopping."

* (obey '(:clean kitchen))
"Cleaning the kitchen."

* (obey '(:clean kitchen :with mop))
"Cleaning the kitchen with a mop."

* (obey '(:fetch slippers paper cat))
"Fetching 3 things."

* (obey '(:sing "Daisy Bell" loudly))
"I can't sing."

* (obey '(:clean))
"I don't understand."

* (obey 42)
"I don't understand."

* (destructuring-bind (action room) '(:clean kitchen)
    (list action room))
(:CLEAN KITCHEN)

* (destructuring-bind (action room) '(:clean)
    (list action room))
;; Error (PROGRAM-ERROR): Error while parsing arguments to DESTRUCTURING-BIND: too few elements in (:CLEAN) to satisfy lambda list (ACTION ROOM): exactly 2 expected, but got 1

* (match '(kitchen (window (12 34)))
    ((list room (list _ (list width height)))
     (list room :area (* width height))))
(KITCHEN :AREA 408)

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">
```

`match` compares the order with each pattern in turn, and evaluates the body of the first clause that fits.  These are the patterns you'll need most:

* A keyword, a number, a string, or a quoted symbol matches itself.
* A symbol, such as `room`, matches anything, and becomes a variable with that value in the body of the clause.
* `_` matches anything, and forgets it.
* `(list a b)` matches a list of exactly two elements, and each of `a` and `b` can be a pattern as well.
* `(list* a rest)` and `(cons a rest)` match a list with at least one element, and `rest` is whatever's left.

Compare that with `destructuring-bind`, from Exercise 1.9.15.  It takes a list apart in the same way, but it only knows one shape, and signals an error for any other.  `match` moves on to the next clause, so it can choose between shapes.  If nothing fits, it returns `NIL`.

Patterns can go as deep as your data does.  The last one reaches two lists down to get the size of a window, and you can see at a glance what it expects to find there.  With `first` and `second`, it would have been a puzzle.

The package uses `trivia`, as well as `cl`, because the names of the patterns are symbols too, and some of those in the next exercise belong to the library.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-11-gone-wrong/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-13-more-trivia/">Next &raquo;</a><li>
</ul>
