<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-11-00-interactive/">Interactive Programming</a></li>
  <li class="active">Redefined Structures</li>
</ol>

## Exercise 2.11.15

# Redefined Structures


Structures, from Exercise 2.5.2, are faster than classes, because their layout is fixed when they're defined, and code that uses their accessors can be compiled to read a slot at a known offset.  That speed is exactly what makes them hard to change: the Standard says that the consequences of redefining a structure are undefined, and an implementation doesn't have to update the existing instances, or the code compiled for the old layout.

SBCL is careful about it: redefining a structure the same way is harmless, but a different layout signals an error, with restarts that let you choose.

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(load "catapult.lisp")

(defstruct pallet
  "A pallet that carries part of a load."
  (contents "nothing")
  (tonnes 0))

(defparameter *pallet* (make-pallet :contents "wheat" :tonnes 1))

(defstruct pallet
  "A pallet that carries part of a load."
  (contents "nothing")
  (tonnes 0))

(defstruct pallet
  "A pallet that carries part of a load, with a label."
  (contents "nothing")
  (tonnes 0)
  (label "unlabelled"))

(pallet-tonnes *pallet*)

(typep *pallet* 'pallet)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (load "catapult.lisp")
T

* (defstruct pallet
    "A pallet that carries part of a load."
    (contents "nothing")
    (tonnes 0))
PALLET

* (defparameter *pallet* (make-pallet :contents "wheat" :tonnes 1))
*PALLET*

* (defstruct pallet
    "A pallet that carries part of a load."
    (contents "nothing")
    (tonnes 0))
PALLET

* (defstruct pallet
    "A pallet that carries part of a load, with a label."
    (contents "nothing")
    (tonnes 0)
    (label "unlabelled"))
;; Error (SIMPLE-ERROR): attempt to redefine the STRUCTURE-OBJECT class PALLET incompatibly with the current definition

* (pallet-tonnes *pallet*)
1

* (typep *pallet* 'pallet)
T
```

Defining `pallet` again with the same slots was fine, but adding a slot was an error: the new layout is incompatible with the one the existing pallet was made with.  In SBCL's debugger, this error offers two restarts besides the usual ones: `continue`, which uses the new definition and makes the existing instances and the code compiled for the old layout invalid, and `recklessly-continue`, which uses it as if the layouts were compatible.  The REPL here took neither, so the old `pallet` is still in place, and the old pallet still works with it.

For data that will change while a program runs, use classes instead, which the Standard requires to be redefinable, with the updating of instances you saw in Exercises 2.11.6 and 2.11.7.  Keep structures for data whose shape is settled, where their speed matters.  If you do need to change a structure, the safe way is to restart the program from source files with the new definition, which is the subject of Exercise 2.11.18.

<ul class="pager">
  <li class="previous"><a href="/book/2-11-14-macros/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-16-patch-language/">Next &raquo;</a><li>
</ul>
