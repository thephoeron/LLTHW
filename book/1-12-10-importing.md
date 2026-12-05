<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-12-00-namespaces/">Namespaces, Symbols, Packages, and Systems</a></li>
  <li class="active">More Packages: Importing Specific Symbols</li>
</ol>

## Exercise 1.12.10

# More Packages: Importing Specific Symbols

You won't always want everything a package exports.  More often you need only a handful of its symbols, and *importing* them makes just those symbols accessible in your package, without a prefix, while leaving the rest of the library's interface out of your way.  `import` does it on the spot, and the `:import-from` option does it when you define a package.

Writing out full package prefixes while you develop makes this choice easier: you can search your code for a package's prefix, see how much of it you really use, and decide whether to use the whole package or import a few symbols.

### In the REPL

```lisp
(defpackage :south-colony
  (:use :cl)
  (:export #:migrate #:*season*))

(in-package :south-colony)

(defparameter *season* :winter)

(defun migrate () "Heading south to Charax.")

(in-package :cl-user)

(import 'south-colony:migrate)

(migrate)

(find-symbol "MIGRATE")

(defpackage :marlowe-house
  (:use :cl)
  (:import-from :south-colony #:*season*))

(find-symbol "*SEASON*" :marlowe-house)

*season*

(import 'south-colony:*season*)
```

### What You Should See

```lisp
* (defpackage :south-colony
    (:use :cl)
    (:export #:migrate #:*season*))
#<PACKAGE "SOUTH-COLONY">

* (in-package :south-colony)
#<PACKAGE "SOUTH-COLONY">

* (defparameter *season* :winter)
*SEASON*

* (defun migrate () "Heading south to Charax.")
MIGRATE

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">

* (import 'south-colony:migrate)
T

* (migrate)
"Heading south to Charax."

* (find-symbol "MIGRATE")
MIGRATE
:INTERNAL

* (defpackage :marlowe-house
    (:use :cl)
    (:import-from :south-colony #:*season*))
#<PACKAGE "MARLOWE-HOUSE">

* (find-symbol "*SEASON*" :marlowe-house)
SOUTH-COLONY:*SEASON*
:INTERNAL

* *season*
;; Error (UNBOUND-VARIABLE): The variable *SEASON* is unbound.

* (import 'south-colony:*season*)
;; Error (PACKAGE-ERROR): IMPORT (SOUTH-COLONY:*SEASON*) causes name-conflicts in #<PACKAGE "COMMON-LISP-USER"> between the following symbols: COMMON-LISP-USER::*SEASON*, SOUTH-COLONY:*SEASON*
```

After `(import 'south-colony:migrate)`, the symbol `MIGRATE` from `SOUTH-COLONY` is present in `COMMON-LISP-USER` too, so you can call `(migrate)` without a prefix.  `find-symbol` reports it as `:INTERNAL`: importing a symbol doesn't export it from your package.  `:import-from` did the same for `*season*` in `MARLOWE-HOUSE`, and `find-symbol` shows that it's the very symbol from `SOUTH-COLONY`.

The last two forms are a counterexample with a twist.  Typing `*season*` in `COMMON-LISP-USER`, before importing it, made the reader create a new symbol, `COMMON-LISP-USER::*SEASON*`, which has no value.  Now `import` can't bring in `SOUTH-COLONY:*SEASON*`, because two different symbols with the same name can't both be accessible in one package.  The Standard calls this a *name conflict*, and requires `import` to signal a correctable `PACKAGE-ERROR`.  SBCL's debugger offers restarts that let you choose which symbol to keep; the next exercise shows how to settle such conflicts in your package definition instead.

<ul class="pager">
  <li class="previous"><a href="/book/1-12-09-using/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-12-11-shadowing/">Next &raquo;</a><li>
</ul>
