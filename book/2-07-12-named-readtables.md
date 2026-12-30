<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-07-00-metaprogramming/">Metaprogramming</a></li>
  <li class="active">Named Readtables</li>
</ol>

## Exercise 2.7.12

# Named Readtables


The named-readtables library, in Quicklisp, gives readtables names, the way packages have names, and a way for a file to say which one it's written in.  `named-readtables:defreadtable` defines a readtable by merging existing ones and adding macro characters, and `named-readtables:in-readtable` at the top of a file sets `*readtable*` for the rest of that file only, as `in-package` does for packages.  Exercise 2.1.28 used it once; this exercise puts the `#[` syntax from the last exercise into a named readtable, and a file of its own.

Create `ranges.lisp`:

```lisp
;;;; ranges.lisp -- the #[start end] syntax, as a named readtable

(defun read-range (stream sub-character argument)
  "Read [start end] from STREAM after #, and return the list of integers from START to END."
  (declare (ignore sub-character argument))
  (destructuring-bind (start end) (read-delimited-list #\] stream t)
    (loop for i from start to end collect i)))

(named-readtables:defreadtable ranges
  (:merge :standard)
  (:dispatch-macro-char #\# #\[ #'read-range)
  (:macro-char #\] (get-macro-character #\) nil)))
```

Create `inventory.lisp`:

```lisp
;;;; inventory.lisp -- a file written with the ranges readtable

(named-readtables:in-readtable ranges)

(defun shelf-numbers ()
  "Return the numbers of the shelves in Minerva's pantry."
  '#[1 8])

(defun total-of-first (n)
  "Return the sum of the integers from 1 to N, read with #[ for small N."
  (if (<= n 10)
      (reduce #'+ '#[1 10] :end n)
      (/ (* n (1+ n)) 2)))
```

### In the REPL

```lisp
(ql:quickload "named-readtables" :silent t)

(load "ranges.lisp")

(load "inventory.lisp")

(shelf-numbers)

(total-of-first 4)

(eq *readtable* (named-readtables:find-readtable 'ranges))

(read-from-string "#[1 3]")

(named-readtables:in-readtable ranges)

(read-from-string "#[1 3]")

(named-readtables:in-readtable :standard)
```

### What You Should See

```lisp
* (ql:quickload "named-readtables" :silent t)
("named-readtables")

* (load "ranges.lisp")
T

* (load "inventory.lisp")
T

* (shelf-numbers)
(1 2 3 4 5 6 7 8)

* (total-of-first 4)
10

* (eq *readtable* (named-readtables:find-readtable 'ranges))
NIL

* (read-from-string "#[1 3]")
;; Error (READER-ERROR): no dispatch function defined for #\[

* (named-readtables:in-readtable ranges)
#<NAMED-READTABLE RANGES {1201BB8EF3}>

* (read-from-string "#[1 3]")
(1 2 3)
6

* (named-readtables:in-readtable :standard)
#<NAMED-READTABLE :CURRENT {120004A2E3}>
```

`inventory.lisp` starts with `in-readtable`, so the rest of it is read with the `ranges` readtable, and `'#[1 8]` in its source becomes a quoted list of eight shelf numbers.  `load` binds `*readtable*` around the file, so when the file is done, the REPL's readtable is the one it was before: `eq` says it isn't `ranges`, and reading `#[1 3]` at the REPL is still an error.

`in-readtable` at the REPL itself switches the REPL's readtable, which is how you'd work interactively on a file that uses the syntax; `in-readtable :standard` switches back.  SLIME and Sly recognize `in-readtable` at the top of a file, and use that readtable when they send code from the file to Lisp.

`'#[1 8]` is quoted in the file, because the reader macro returns a list, and an unquoted list would be evaluated as a call to the function `1`.  A reader macro that returns code instead of data could return `(quote ...)` itself; which to do is part of designing the syntax.  Either way, the syntax lives in a named readtable, and only the files that ask for it are read with it, which is what makes changing Lisp's syntax safe.

<ul class="pager">
  <li class="previous"><a href="/book/2-07-11-reader-macros/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-13-environments/">Next &raquo;</a><li>
</ul>
