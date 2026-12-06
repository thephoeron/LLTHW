<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-13-00-namespaces/">Namespaces, Symbols, Packages, and Systems</a></li>
  <li class="active">More Packages: Nicknames</li>
</ol>

## Exercise 1.13.7

# More Packages: Nicknames

Typing a long package name every time gets tedious, so a package can have *nicknames*: shorter names that work anywhere the package name does.  You have used one already: `cl` is a nickname of the `COMMON-LISP` package.  You give your own packages nicknames with the `:nicknames` option of `defpackage`.

### In the REPL

```lisp
(defpackage :syrtis-major
  (:nicknames :syrtis :sm))

(in-package :syrtis-major)

(cl:defparameter *hello-world*
  (cl:format cl:nil "Hello ~A!" 'frank))

(cl:in-package :cl-user)

syrtis-major::*hello-world*

syrtis::*hello-world*

sm::*hello-world*

(package-nicknames :syrtis-major)

(defpackage :strymon
  (:nicknames :sm))
```

### What You Should See

```lisp
* (defpackage :syrtis-major
    (:nicknames :syrtis :sm))
#<PACKAGE "SYRTIS-MAJOR">

* (in-package :syrtis-major)
#<COMMON-LISP:PACKAGE "SYRTIS-MAJOR">

* (cl:defparameter *hello-world*
    (cl:format cl:nil "Hello ~A!" 'frank))
*HELLO-WORLD*

* (cl:in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">

* syrtis-major::*hello-world*
"Hello FRANK!"

* syrtis::*hello-world*
"Hello FRANK!"

* sm::*hello-world*
"Hello FRANK!"

* (package-nicknames :syrtis-major)
("SYRTIS" "SM")

* (defpackage :strymon
    (:nicknames :sm))
;; Error (PACKAGE-ERROR): Another package is already accessible via name "SM"
```

The package name and both nicknames all refer to the same package, so all three prefixes find the same `*hello-world*`.  This time it wasn't exported, so each prefix needs two colons.  `package-nicknames` lists the nicknames, as strings.

The last form is the counterexample.  Package names and nicknames share one global namespace, so every name and nickname must be unique.  `SM` already belongs to `SYRTIS-MAJOR`, so SBCL refuses to give it to another package and signals a `PACKAGE-ERROR`.  Short nicknames are convenient, but they are also the most likely to collide with someone else's, so choose them with care in libraries you share.

<ul class="pager">
  <li class="previous"><a href="/book/1-13-06-packages/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-13-08-exporting/">Next &raquo;</a><li>
</ul>
