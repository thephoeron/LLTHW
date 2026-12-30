<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-12-00-namespaces/">Namespaces, Symbols, Packages, and Systems</a></li>
  <li class="active">More Packages: Exporting Symbols</li>
</ol>

## Exercise 1.12.8

# More Packages: Exporting Symbols

Any symbol in a package that has been loaded can be reached with two colons, as in `syrtis::*hello-world*`.  But two colons are a sign that you're reaching into a package's internals.  A package's *exported* symbols are its public interface: they can be referred to with a single colon, imported into other packages, or inherited by packages that *use* it, as you'll see in the next few exercises.

You can export symbols one at a time with `export`, as you did in Exercise 1.12.6, or list them all in the `:export` option of `defpackage`.

### In the REPL

```lisp
(defpackage :charax
  (:export #:*hello-world*))

(in-package :charax)

(cl:defparameter *hello-world*
  (cl:format cl:nil "Hello ~A!" 'willis))

(cl:in-package :cl-user)

charax:*hello-world*

(export 'charax:*hello-world* :charax)

(find-symbol "*HELLO-WORLD*" :charax)

charax:*goodbye*
```

### What You Should See

```lisp
* (defpackage :charax
    (:export #:*hello-world*))
#<PACKAGE "CHARAX">

* (in-package :charax)
#<COMMON-LISP:PACKAGE "CHARAX">

* (cl:defparameter *hello-world*
    (cl:format cl:nil "Hello ~A!" 'willis))
*HELLO-WORLD*

* (cl:in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">

* charax:*hello-world*
"Hello WILLIS!"

* (export 'charax:*hello-world* :charax)
T

* (find-symbol "*HELLO-WORLD*" :charax)
CHARAX:*HELLO-WORLD*
:EXTERNAL

* charax:*goodbye*
;; Error (READER-ERROR): Symbol "*GOODBYE*" not found in the CHARAX package.
```

`#:*hello-world*` is an *uninterned* symbol: it gives `defpackage` the name to export without creating a symbol in the current package along the way.  Because the symbol was exported when the package was defined, a single colon is enough from `COMMON-LISP-USER`.  Exporting it again with `export` does no harm; it's already external, and `export` simply returns `T`.  `find-symbol` confirms that the symbol is `:EXTERNAL` in `CHARAX`.

The last form is the counterexample.  With a single colon, the reader only looks for an external symbol, and there is no `*goodbye*` in `CHARAX` at all, so SBCL signals a reader error before anything is evaluated.

Listing every export in `defpackage` keeps your library's whole interface in one place, where its users can read it at a glance.  That is why most Lisp programmers prefer it to scattering `export` forms through their code.

<ul class="pager">
  <li class="previous"><a href="/book/1-12-07-nicknames/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-12-09-using/">Next &raquo;</a><li>
</ul>
