<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-05-00-lookups-trees/">Look-up Lists and Trees</a></li>
  <li class="active">ALISTs</li>
</ol>

## Exercise 1.5.5

# ALISTs

Each entry in an alist is a single cons-cell: its car holds a key and its cdr holds the value.  `assoc` searches an alist for a key and returns the whole cons-cell it finds---not just the value.

To add a new entry to the front of an alist, you can use `acons`, which takes a key, a value, and an alist.  To build an alist from a list of keys and a list of values, use `pairlis`.

### In the REPL

```lisp
(defparameter *capitals* (list (cons 'canada "Ottawa") (cons 'france "Paris")))

(assoc 'france *capitals*)

(cdr (assoc 'france *capitals*))

(assoc 'japan *capitals*)

(cdr (assoc 'japan *capitals*))

(acons 'japan "Tokyo" *capitals*)

*capitals*

(pairlis '(a b c) '(1 2 3))

(assoc 'canada '((canada "Ottawa" "Toronto" "Montreal")))
```

### What You Should See

```lisp
* (defparameter *capitals* (list (cons 'canada "Ottawa") (cons 'france "Paris")))
*CAPITALS*

* (assoc 'france *capitals*)
(FRANCE . "Paris")

* (cdr (assoc 'france *capitals*))
"Paris"

* (assoc 'japan *capitals*)
NIL

* (cdr (assoc 'japan *capitals*))
NIL

* (acons 'japan "Tokyo" *capitals*)
((JAPAN . "Tokyo") (CANADA . "Ottawa") (FRANCE . "Paris"))

* *capitals*
((CANADA . "Ottawa") (FRANCE . "Paris"))

* (pairlis '(a b c) '(1 2 3))
((C . 3) (B . 2) (A . 1))

* (assoc 'canada '((canada "Ottawa" "Toronto" "Montreal")))
(CANADA "Ottawa" "Toronto" "Montreal")
```

`(assoc 'france *capitals*)` returns the whole pair, `(FRANCE . "Paris")`, and its `cdr` is the value.  Returning the pair is more useful than it might seem: if `assoc` returns `NIL`, you know the key isn't there, whereas a pair whose cdr is `NIL` tells you the key is present with an empty value.  Taking the `cdr` of `NIL` just gives you `NIL` again, so `(cdr (assoc 'japan *capitals*))` doesn't fail; but it doesn't tell you whether Japan was missing, either.

`acons` returns a new alist with `(JAPAN . "Tokyo")` on the front, but `*capitals*` itself hasn't changed---just like `cons` in Exercise 1.4.10.

`pairlis` pairs up keys and values from two lists.  SBCL happened to put them in reverse order, but the Standard allows the new pairs to appear in either forward or backward order, so don't depend on either.

Finally, the value in an alist doesn't have to be an atom.  In the last form, the cdr of the entry for Canada is a whole list of cities, so the entry prints as a proper list instead of a dotted pair.

<ul class="pager">
  <li class="previous"><a href="/book/1-05-04-even-more-plists/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-05-06-more-alists/">Next &raquo;</a><li>
</ul>
