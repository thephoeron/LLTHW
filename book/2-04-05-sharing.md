<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-04-00-pure-functional/">Pure Functional Programming</a></li>
  <li class="active">Sharing Structure</li>
</ol>

## Exercise 2.4.5

# Sharing Structure


Consing onto a list makes a new list without touching the old one: the new cons holds the new element, and its `cdr` points to the old list.  The two lists share every cons of the old one.  In Exercise 1.4.18, shared structure was a hazard, because changing one list changed the other.  In the pure frame, nothing is ever changed, so sharing is safe, and it's what makes building new data cheap: you only make the conses that differ.

`eq` tells you whether two things are the same object, so it's the tool for seeing what's shared.

### In the REPL

```lisp
(defparameter *watch* (list 'jill 'mike 'duke)
  "The people Anne is watching.")

(defparameter *more* (cons 'jubal *watch*))

(defparameter *fewer* (rest *watch*))

(list *more* *fewer*)

(eq (rest *more*) *watch*)

(eq *fewer* (cdr *watch*))

(defparameter *newcomers* (list 'anne))

(defparameter *appended* (append *watch* *newcomers*))

(eq (last *appended*) *newcomers*)

(eq *appended* *watch*)

(defparameter *replaced* (substitute 'patty 'mike *watch*))

(list *replaced* (eq (cddr *replaced*) (cddr *watch*)))
```

### What You Should See

```lisp
* (defparameter *watch* (list 'jill 'mike 'duke)
    "The people Anne is watching.")
*WATCH*

* (defparameter *more* (cons 'jubal *watch*))
*MORE*

* (defparameter *fewer* (rest *watch*))
*FEWER*

* (list *more* *fewer*)
((JUBAL JILL MIKE DUKE) (MIKE DUKE))

* (eq (rest *more*) *watch*)
T

* (eq *fewer* (cdr *watch*))
T

* (defparameter *newcomers* (list 'anne))
*NEWCOMERS*

* (defparameter *appended* (append *watch* *newcomers*))
*APPENDED*

* (eq (last *appended*) *newcomers*)
T

* (eq *appended* *watch*)
NIL

* (defparameter *replaced* (substitute 'patty 'mike *watch*))
*REPLACED*

* (list *replaced* (eq (cddr *replaced*) (cddr *watch*)))
((JILL PATTY DUKE) NIL)
```

`*more*` is one new cons in front of `*watch*`, so its rest is `*watch*` itself, the same object.  `*fewer*` is just a tail of `*watch*`, with no new conses at all.  Both of these are free, which is why lists are the natural data structure of the pure frame: adding at the front and dropping from the front cost nothing but the one cons.

`append` has to copy every cons of its first argument, because the last cons of the copy has to point somewhere new, so `*appended*` shares nothing with `*watch*`, though it does share its last argument: the last cons of `*appended*` is `*newcomers*` itself.  `substitute` is allowed to share the part of the list after the last change, but SBCL copies the whole list, as the `NIL` shows.  The Standard allows either, so a pure program never relies on sharing for its correctness, only for its speed.

Adding at the end, or changing something in the middle, costs a copy of everything in front of the change.  That cost is the reason for the next three exercises, which look at data structures designed so that every operation shares nearly everything.

<ul class="pager">
  <li class="previous"><a href="/book/2-04-04-immutable/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-04-06-queue/">Next &raquo;</a><li>
</ul>
