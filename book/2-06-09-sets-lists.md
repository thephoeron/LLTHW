<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-06-00-extended-types/">Extended Types</a></li>
  <li class="active">Sets as Lists</li>
</ol>

## Exercise 2.6.9

# Sets as Lists


Common Lisp has no set type, but it has a family of functions that treat lists as sets.  `adjoin` adds an element if it isn't there already; `union`, `intersection`, `set-difference` and `set-exclusive-or` combine two sets; and `subsetp` asks whether one is inside another.  They all compare elements with `eql` unless you give them `:test`, and take a `:key` to compare by part of each element.

The Standard leaves the order of their results unspecified, and allows them to share structure with their arguments, so treat the results as sets: don't rely on the order of elements, and don't change them destructively.

### In the REPL

```lisp
(defparameter *bridge-crew* '("Lazarus" "Ira" "Minerva"))

(defparameter *engine-crew* '("Ira" "Dora" "Hamadryad"))

(adjoin "Ira" *bridge-crew* :test #'string=)

(adjoin "Laz" *bridge-crew* :test #'string=)

(union *bridge-crew* *engine-crew* :test #'string=)

(intersection *bridge-crew* *engine-crew* :test #'string=)

(set-difference *bridge-crew* *engine-crew* :test #'string=)

(set-exclusive-or *bridge-crew* *engine-crew* :test #'string=)

(subsetp '("Ira") *engine-crew* :test #'string=)

(intersection *bridge-crew* *engine-crew*)

(union '((ira . bridge)) '((ira . engine) (dora . engine)) :key #'car)
```

### What You Should See

```lisp
* (defparameter *bridge-crew* '("Lazarus" "Ira" "Minerva"))
*BRIDGE-CREW*

* (defparameter *engine-crew* '("Ira" "Dora" "Hamadryad"))
*ENGINE-CREW*

* (adjoin "Ira" *bridge-crew* :test #'string=)
("Lazarus" "Ira" "Minerva")

* (adjoin "Laz" *bridge-crew* :test #'string=)
("Laz" "Lazarus" "Ira" "Minerva")

* (union *bridge-crew* *engine-crew* :test #'string=)
("Hamadryad" "Dora" "Lazarus" "Ira" "Minerva")

* (intersection *bridge-crew* *engine-crew* :test #'string=)
("Ira")

* (set-difference *bridge-crew* *engine-crew* :test #'string=)
("Minerva" "Lazarus")

* (set-exclusive-or *bridge-crew* *engine-crew* :test #'string=)
("Hamadryad" "Dora" "Minerva" "Lazarus")

* (subsetp '("Ira") *engine-crew* :test #'string=)
T

* (intersection *bridge-crew* *engine-crew*)
NIL

* (union '((ira . bridge)) '((ira . engine) (dora . engine)) :key #'car)
((DORA . ENGINE) (IRA . BRIDGE))
```

With `:test #'string=`, the names compare as strings, so "Ira" is found in both crews and isn't added twice.  The order of each result is whatever SBCL's algorithm happened to produce, which is why it looks arbitrary.

The second-to-last form leaves out the `:test`, and the intersection is empty: the strings "Ira" in the two lists are different objects, and `eql` compares identity, not contents.  That's the commonest mistake with these functions.  The last form uses `:key` to compare by the `car` of each pair, so the two entries for `ira` count as the same element, and only one of them survives the union.

The list functions are fine for small sets, but each operation compares every element of one list with every element of the other, so they slow down quadratically as the sets grow.  For larger sets, use a hash table with the elements as keys, or FSet's persistent sets from Exercise 2.4.8; for small sets of small integers, the next exercise has a faster representation still.

<ul class="pager">
  <li class="previous"><a href="/book/2-06-08-specialized-arrays/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-06-10-sets-bits/">Next &raquo;</a><li>
</ul>
