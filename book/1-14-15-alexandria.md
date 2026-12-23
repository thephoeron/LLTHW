<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-hash-tables/">Hash Tables</a></li>
  <li class="active">Extra Credit: Alexandria's Hash Table Utilities</li>
</ol>

## Extra Credit Exercise 1.14.15

# Alexandria's Hash Table Utilities

You wrote `alist-to-table` and `table-to-alist` yourself in Exercise 1.14.12, because the Standard doesn't have them.  Alexandria does, along with quite a few other functions for hash tables.  You loaded it in Exercise 1.12.17; if you use ocicl instead of Quicklisp, run `ocicl install alexandria` in your project's folder first.

<!-- To be verified (2026-12-23): alexandria is in ocicl's registry, but the ocicl command above has not been run here. -->

Typing `alexandria:` in front of every name gets tedious, and Alexandria has no short nickname of its own.  You can give it one, just for your own package, with the `:local-nicknames` option of `defpackage`.  Unlike the nicknames in Exercise 1.12.7, a *package-local nickname* means something only inside the package that defines it, so it can't collide with anyone else's.  It isn't part of the Standard, but SBCL and most other current implementations support it.

### In the REPL

```lisp
(ql:quickload "alexandria" :silent t)

(defpackage :cadet-records
  (:use :cl)
  (:local-nicknames (:alex :alexandria)))

(in-package :cadet-records)

(defparameter *ranks*
  '(("Matt" . :cadet) ("Wong" . :lieutenant) ("Matt" . :candidate)))

(defparameter *rank-table*
  (alex:alist-hash-table *ranks* :test 'equal))

(gethash "Matt" *rank-table*)

(sort (alex:hash-table-keys *rank-table*) #'string<)

(length (alex:hash-table-values *rank-table*))

(sort (alex:hash-table-alist *rank-table*) #'string< :key #'car)

(alex:ensure-gethash "Tex" *rank-table* :cadet)

(alex:ensure-gethash "Tex" *rank-table* :admiral)

(gethash "Tex" *rank-table*)

(defparameter *backup* (alex:copy-hash-table *rank-table*))

(remhash "Tex" *rank-table*)

(gethash "Tex" *backup*)

(in-package :cl-user)
```

### What You Should See

```lisp
* (ql:quickload "alexandria" :silent t)
("alexandria")

* (defpackage :cadet-records
    (:use :cl)
    (:local-nicknames (:alex :alexandria)))
#<PACKAGE "CADET-RECORDS">

* (in-package :cadet-records)
#<PACKAGE "CADET-RECORDS">

* (defparameter *ranks*
    '(("Matt" . :cadet) ("Wong" . :lieutenant) ("Matt" . :candidate)))
*RANKS*

* (defparameter *rank-table*
    (alex:alist-hash-table *ranks* :test 'equal))
*RANK-TABLE*

* (gethash "Matt" *rank-table*)
:CADET
T

* (sort (alex:hash-table-keys *rank-table*) #'string<)
("Matt" "Wong")

* (length (alex:hash-table-values *rank-table*))
2

* (sort (alex:hash-table-alist *rank-table*) #'string< :key #'car)
(("Matt" . :CADET) ("Wong" . :LIEUTENANT))

* (alex:ensure-gethash "Tex" *rank-table* :cadet)
:CADET
NIL

* (alex:ensure-gethash "Tex" *rank-table* :admiral)
:CADET
T

* (gethash "Tex" *rank-table*)
:CADET
T

* (defparameter *backup* (alex:copy-hash-table *rank-table*))
*BACKUP*

* (remhash "Tex" *rank-table*)
T

* (gethash "Tex" *backup*)
:CADET
T

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">
```

`alist-hash-table` agrees with `assoc` about which Matt to keep, as yours did, and it passes any other arguments, like `:test`, along to `make-hash-table`.  `hash-table-keys`, `hash-table-values` and `hash-table-alist` each return a new list, in no particular order, so it's safe to give the result to `sort`.

`ensure-gethash` is the most useful of them.  It looks a key up, and if the key isn't there, it stores the default you gave and returns that.  The first call added Tex as a cadet.  The second found him already there, so it returned `:CADET` and ignored `:ADMIRAL`.  Compare that with the default you can give to `gethash`, which is only returned, never stored.  The second value works as `gethash`'s does, telling you whether the key was there *before* the call.  It's a macro, so the default form is evaluated only when it's needed, which matters when working it out is slow.

`copy-hash-table` makes a new table with the same entries, so removing Tex from one leaves him in the other.  Only the table is copied, though, not the keys and values inside it.

The last form goes back to `CL-USER`, where `alex` no longer means anything.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-14-writing-your-own/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-16-serapeum/">Next &raquo;</a><li>
</ul>
