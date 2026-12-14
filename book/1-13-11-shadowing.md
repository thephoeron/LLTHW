<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-13-00-namespaces/">Namespaces, Symbols, Packages, and Systems</a></li>
  <li class="active">More Packages: Shadowing</li>
</ol>

## Exercise 1.13.11

# More Packages: Shadowing

Sometimes two libraries you want to use both export a symbol with the same name.  Using both packages would make two different symbols accessible under one name, which is a name conflict, and Lisp won't allow it.  But you don't have to give up and import everything else symbol by symbol.

Instead, you can make one symbol a *shadowing symbol* of your package, which takes precedence over any inherited symbol with the same name.  The `:shadowing-import-from` option of `defpackage` picks the symbol you want from one of the packages, and the `:shadow` option creates a new symbol of your own that hides both.  The functions `shadowing-import` and `shadow` do the same things at the REPL.

### In the REPL

```lisp
(defpackage :mars-company
  (:use :cl)
  (:export #:rules))

(defun mars-company:rules () "No pets in the dormitory.")

(defpackage :colonists
  (:use :cl)
  (:export #:rules))

(defun colonists:rules () "Migrate before winter.")

(defpackage :lowell-dormitory
  (:use :cl :mars-company :colonists))

(defpackage :frank-sutton
  (:use :cl :mars-company :colonists)
  (:shadowing-import-from :colonists #:rules))

(find-symbol "RULES" :frank-sutton)

(package-shadowing-symbols :frank-sutton)

(defpackage :mr-howe
  (:use :cl :mars-company :colonists)
  (:shadow #:rules))

(find-symbol "RULES" :mr-howe)
```

### What You Should See

```lisp
* (defpackage :mars-company
    (:use :cl)
    (:export #:rules))
#<PACKAGE "MARS-COMPANY">

* (defun mars-company:rules () "No pets in the dormitory.")
MARS-COMPANY:RULES

* (defpackage :colonists
    (:use :cl)
    (:export #:rules))
#<PACKAGE "COLONISTS">

* (defun colonists:rules () "Migrate before winter.")
COLONISTS:RULES

* (defpackage :lowell-dormitory
    (:use :cl :mars-company :colonists))
;; Error (PACKAGE-ERROR): USE-PACKAGE (MARS-COMPANY:RULES COLONISTS:RULES) causes name-conflicts in #<PACKAGE "LOWELL-DORMITORY"> between the following symbols: MARS-COMPANY:RULES, COLONISTS:RULES

* (defpackage :frank-sutton
    (:use :cl :mars-company :colonists)
    (:shadowing-import-from :colonists #:rules))
#<PACKAGE "FRANK-SUTTON">

* (find-symbol "RULES" :frank-sutton)
COLONISTS:RULES
:INTERNAL

* (package-shadowing-symbols :frank-sutton)
(COLONISTS:RULES)

* (defpackage :mr-howe
    (:use :cl :mars-company :colonists)
    (:shadow #:rules))
#<PACKAGE "MR-HOWE">

* (find-symbol "RULES" :mr-howe)
MR-HOWE::RULES
:INTERNAL
```

`MARS-COMPANY` and `COLONISTS` both export a symbol named `RULES`, so `LOWELL-DORMITORY` can't use both: the Standard requires a correctable `PACKAGE-ERROR` for the name conflict.  If you choose `ABORT`, SBCL leaves `LOWELL-DORMITORY` behind, half-defined, which is one more reason to settle conflicts in the package definition.

`FRANK-SUTTON` settles it in favour of the colonists: `:shadowing-import-from` imports `COLONISTS:RULES` and makes it a shadowing symbol, so `rules` written in that package means the colonists' rules, and `package-shadowing-symbols` lists it.  `MR-HOWE` takes neither side.  `:shadow` creates a brand-new symbol, `MR-HOWE::RULES`, that hides both inherited ones, so the package can define its own `rules` and still reach the others as `mars-company:rules` and `colonists:rules`.  You will often see `:shadow` used to replace a symbol from `COMMON-LISP` itself with a package's own version.

<ul class="pager">
  <li class="previous"><a href="/book/1-13-10-importing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-13-12-asdf/">Next &raquo;</a><li>
</ul>
