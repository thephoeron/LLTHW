<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-hash-tables/">Hash Tables</a></li>
  <li class="active">Extra Credit: One Reference for Every Structure: GENERALIZED-REFERENCE</li>
</ol>

## Extra Credit Exercise 1.14.17

# One Reference for Every Structure: GENERALIZED-REFERENCE

So far, every structure you've used has its own way to look something up: `gethash` for hash tables, `assoc` and `cdr` for alists, `getf` for plists, and `aref` for vectors.  Real data often mixes them, and then you have to remember what's inside what.  *GENERALIZED-REFERENCE* is a small library that gives you one operator for all of them.

`ref` takes a structure and any number of keys.  It looks at what kind of structure it has, finds the first key in whichever way suits, and then does the same with the result and the next key.  `$` is a shorter name for the same thing.  The package comes with a short nickname of its own, `gref`, so you don't have to define one.

This exercise needs version 1.1.0 or later.  Quicklisp's main dist may still have an older one, but Ultralisp, which you added in Exercise 1.12.17, has the latest.  With ocicl, run `ocicl install generalized-reference` in your project's folder instead.

<!-- To be verified (2026-12-23): Quicklisp's dist of 2026-11-29 carries 1.0.3, which has no SETF; the transcript below is from 1.2.0. Once a later dist carries 1.1.0 or newer, simplify the paragraph above. The ocicl command has not been run here, though ocicl's registry lists the library at the 1.2.0 commit. -->

### In the REPL

```lisp
(ql:quickload "generalized-reference" :silent t)

(defparameter *station* (make-hash-table :test 'equal))

(setf (gethash "crew" *station*) (list (cons 'matt 3) (cons 'tex 1)))

(setf (gethash "docks" *station*) (vector :empty (list :ship "Astarte" :fuel 40)))

(cdr (assoc 'matt (gethash "crew" *station*)))

(gref:ref *station* "crew" 'matt)

(getf (aref (gethash "docks" *station*) 1) :fuel)

(gref:$ *station* "docks" 1 :fuel)

(setf (gref:$ *station* "docks" 1 :fuel) 100)

(gref:$ *station* "docks" 1)

(setf (gref:$ *station* "crew" 'oscar) 2)

(gethash "crew" *station*)

(gref:$ *station* "lounge")

(gref:$ *station* "crew" 'pete)

(setf (gethash "airlock" *station*) nil)

(gref:$ *station* "airlock")
```

### What You Should See

```lisp
* (ql:quickload "generalized-reference" :silent t)
("generalized-reference")

* (defparameter *station* (make-hash-table :test 'equal))
*STATION*

* (setf (gethash "crew" *station*) (list (cons 'matt 3) (cons 'tex 1)))
((MATT . 3) (TEX . 1))

* (setf (gethash "docks" *station*) (vector :empty (list :ship "Astarte" :fuel 40)))
#(:EMPTY (:SHIP "Astarte" :FUEL 40))

* (cdr (assoc 'matt (gethash "crew" *station*)))
3

* (gref:ref *station* "crew" 'matt)
3

* (getf (aref (gethash "docks" *station*) 1) :fuel)
40

* (gref:$ *station* "docks" 1 :fuel)
40

* (setf (gref:$ *station* "docks" 1 :fuel) 100)
100

* (gref:$ *station* "docks" 1)
(:SHIP "Astarte" :FUEL 100)

* (setf (gref:$ *station* "crew" 'oscar) 2)
2

* (gethash "crew" *station*)
((OSCAR . 2) (MATT . 3) (TEX . 1))
T

* (gref:$ *station* "lounge")
:NOT-FOUND

* (gref:$ *station* "crew" 'pete)
NIL

* (setf (gethash "airlock" *station*) nil)
NIL

* (gref:$ *station* "airlock")
NIL
```

`*station*` is a hash table that holds an alist of the crew and a vector of docks, and the second dock holds a plist.  Reaching the fuel with the standard operators takes three of them, nested inside each other.  With `$`, you just list the keys, from the outside in.

`ref` and `$` both work with `setf`.  Changing the fuel stored a new value in the plist.  Adding Oscar did a little more: a new key goes at the front of an alist, which makes a new list, so the library also stored that new list back into the table, under `"crew"`.

Missing keys need some care.  When a key isn't in a hash table, `ref` returns the keyword `:NOT-FOUND`, rather than `NIL` with a second value.  That tells a missing lounge apart from an airlock whose value is `NIL`, which is the same problem you solved with `multiple-value-bind` in Exercise 1.14.2.  In an alist or a plist, though, a missing key gives you plain `NIL`, as `assoc` and `getf` would.  And because `:NOT-FOUND` is an ordinary keyword, and counts as true, don't use `ref` by itself as the test in an `if`; compare its result with `:not-found` instead.

`href` from the last exercise is the better choice when everything is a hash table, since it gives you `gethash`'s second value.  `ref` is for when your data is a mixture.  It's also open to new kinds of data: `ref` is built on a *generic function*, which you can teach about types of your own, once you've learned how in Chapter 2.5.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-16-serapeum/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-15-00-text-adventure/">Next &raquo;</a><li>
</ul>
