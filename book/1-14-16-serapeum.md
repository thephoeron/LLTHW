<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-hash-tables/">Hash Tables</a></li>
  <li class="active">Extra Credit: Serapeum: Building and Walking Tables</li>
</ol>

## Extra Credit Exercise 1.14.16

# Serapeum: Building and Walking Tables

*Serapeum* is a utility library that picks up where Alexandria leaves off, and hash tables are one of the things it does best.  It gives you a short way to build a table, and a short way to reach into tables that are inside other tables, which is how you'll often end up storing anything complicated.

If you use ocicl instead of Quicklisp, run `ocicl install serapeum` in your project's folder first.  The first time you load Serapeum, it takes a little while, because it brings several other libraries with it.

<!-- To be verified (2026-12-23): serapeum is in ocicl's registry, but the ocicl command above has not been run here. -->

Serapeum has no short nickname, either, so this exercise gives it a package-local one, `sera`, as in the last exercise.

### In the REPL

```lisp
(ql:quickload "serapeum" :silent t)

(defpackage :ship-records
  (:use :cl)
  (:local-nicknames (:sera :serapeum)))

(in-package :ship-records)

(defparameter *ship*
  (sera:dict :name "Aes Triplex"
             :crew (sera:dict "Matt" :pilot "Tex" :radio)))

(hash-table-test *ship*)

(gethash "Matt" (gethash :crew *ship*))

(sera:href *ship* :crew "Matt")

(setf (sera:href *ship* :crew "Oscar") :engines)

(sera:href *ship* :crew "Oscar")

(sera:href *ship* :crew "Pete")

(sera:href *ship* :cargo "Pete")

(sera:href-default :none *ship* :cargo "Pete")

(sera:pophash "Tex" (sera:href *ship* :crew))

(sera:href *ship* :crew "Tex")

(defparameter *merged*
  (sera:merge-tables (sera:dict :fuel 10 :air 8)
                     (sera:dict :air 12)))

(sera:pretty-print-hash-table *merged*)

(sera:do-hash-table (item amount *merged*)
  (format t "~A: ~D~%" item amount))

(in-package :cl-user)
```

### What You Should See

```lisp
* (ql:quickload "serapeum" :silent t)
("serapeum")

* (defpackage :ship-records
    (:use :cl)
    (:local-nicknames (:sera :serapeum)))
#<PACKAGE "SHIP-RECORDS">

* (in-package :ship-records)
#<PACKAGE "SHIP-RECORDS">

* (defparameter *ship*
    (sera:dict :name "Aes Triplex"
               :crew (sera:dict "Matt" :pilot "Tex" :radio)))
*SHIP*

* (hash-table-test *ship*)
EQUAL

* (gethash "Matt" (gethash :crew *ship*))
:PILOT
T

* (sera:href *ship* :crew "Matt")
:PILOT
T

* (setf (sera:href *ship* :crew "Oscar") :engines)
:ENGINES

* (sera:href *ship* :crew "Oscar")
:ENGINES
T

* (sera:href *ship* :crew "Pete")
NIL
NIL

* (sera:href *ship* :cargo "Pete")
;; Error (TYPE-ERROR): The value NIL is not of type HASH-TABLE

* (sera:href-default :none *ship* :cargo "Pete")
:NONE
NIL

* (sera:pophash "Tex" (sera:href *ship* :crew))
:RADIO
T

* (sera:href *ship* :crew "Tex")
NIL
NIL

* (defparameter *merged*
    (sera:merge-tables (sera:dict :fuel 10 :air 8)
                       (sera:dict :air 12)))
*MERGED*

* (sera:pretty-print-hash-table *merged*)
(SERA:DICT
  :FUEL 10
  :AIR 12
 ) 
#<HASH-TABLE :TEST EQUAL :COUNT 2 {12032C1873}>

* (sera:do-hash-table (item amount *merged*)
    (format t "~A: ~D~%" item amount))
FUEL: 10
AIR: 12
NIL

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">
```

`dict` takes keys and values in turn, like a plist, and builds a table from them.  Its test is `equal` unless you say otherwise, so string keys work without any fuss.

`href` looks up a key, and then looks up the next key in the result, and so on, for as many keys as you give it.  Compare it with the nested `gethash` calls above it, which you have to read from the inside out.  It works with `setf`, and it returns the same second value as `gethash`, so a missing crew member gives you `NIL` and `NIL`.  A missing table along the way is another matter.  There's no `:cargo`, so `href` tries to look up `"Pete"` in `NIL`, and that's an error.  `href-default` returns its first argument instead, wherever along the way the lookup fails.

The others save you a few lines each.  `pophash` returns a key's value and removes the entry, both at once.  `merge-tables` makes a new table from several, and when they share a key, the last one wins, so there are 12 units of air.  `pretty-print-hash-table` prints a table as a call to `dict`, so you can read what's in it, and then returns it.  And `do-hash-table` is to `maphash` what `dolist` is to a function that walks a list: the same walk, without the `lambda`.  Like `maphash`, it makes no promise about the order.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-15-alexandria/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-17-generalized-reference/">Next &raquo;</a><li>
</ul>
