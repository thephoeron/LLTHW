<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">Loading Series</li>
</ol>

## Exercise 2.8.2

# Loading Series


Series is unusual among libraries in what it needs from your package.  Its macros work best when they can see every operation on series in an expression, including the variable bindings, so it provides its own versions of `let`, `let*`, `multiple-value-bind`, `funcall` and `defun`, which understand series and otherwise behave exactly like the standard ones.  A package that wants them has to *shadow* the standard symbols, as Chapter 1.12 described, so that `let` in that package means `series:let`.

`sisu.lisp` does it in the `defpackage`, with `:shadowing-import-from`.  Then it calls `series::install`, which installs the `#Z` and `#M` reader macros in the current readtable, and sorts out two names that clash with `loop` keywords.  The entry point is an internal symbol, with two colons, because it was written before the conventions for library entry points settled, and nobody has changed it since.

### In the REPL

```lisp
(ql:quickload "series" :silent t)

(load "sisu.lisp")

(in-package :sisu)

(list (eq 'let 'cl:let) (symbol-package 'let) (symbol-package 'defun))

(package-shadowing-symbols :sisu)

(get-dispatch-macro-character #\# #\Z)

(let ((names (scan '("Thorby" "Baslim" "Krausa"))))
  (collect (map-fn 'integer #'length names)))

(in-package :cl-user)

(let ((x 1)) x)
```

### What You Should See

```lisp
* (ql:quickload "series" :silent t)
("series")

* (load "sisu.lisp")
T

* (in-package :sisu)
#<PACKAGE "SISU">

* (list (eq 'let 'cl:let) (symbol-package 'let) (symbol-package 'defun))
(NIL #<PACKAGE "SERIES"> #<PACKAGE "SERIES">)

* (package-shadowing-symbols :sisu)
(LET LET* MULTIPLE-VALUE-BIND FUNCALL DEFUN)

* (get-dispatch-macro-character #\# #\Z)
#<FUNCTION SERIES::SERIES-READER>

* (let ((names (scan '("Thorby" "Baslim" "Krausa"))))
    (collect (map-fn 'integer #'length names)))
(6 6 6)

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">

* (let ((x 1)) x)
1
```

In the `sisu` package, `let` isn't the standard `let`: it and `defun` belong to the `series` package, which keeps them internal, so they can only be reached by shadowing them like this, or as `series::let`.  `package-shadowing-symbols` lists the five symbols that hide the standard ones.  The `#Z` reader macro is installed, as `get-dispatch-macro-character` shows; the function it names is internal to Series.

The `let` that binds `names` is `series:let`, so it can bind a variable to a series, and the `map-fn` below it, which you'll meet properly in Exercise 2.8.4, maps `length` over the names, all of which Series can see as one expression.  Back in `cl-user`, `let` is the standard one again; shadowing only affects the package that asked for it.

`install` changed the readtable you were using when you loaded the file, which is the REPL's, not the standard readtable, so it obeys the rule from Exercise 2.7.11.  In a project of your own, a file that uses Series would say `(in-package :sisu)` at the top, and the system would load Series first, as a dependency, before any file that uses its reader macros is read.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-01-what-is-a-series/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-03-scanners/">Next &raquo;</a><li>
</ul>
