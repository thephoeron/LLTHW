<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">Scanners</li>
</ol>

## Exercise 2.8.3

# Scanners


Waters divides series functions into three kinds.  *Scanners* make a series out of something else: a list, a vector, a range of numbers.  *Transducers* take series and return series.  *Collectors* take series and return something else.  Every series expression is a scanner or two, some transducers, and a collector, which is the same shape as the pipelines of Chapter 2.4, and that shape is what lets Series compile it into a loop.

There's a scanner for each kind of sequence and table you've met: `scan` for lists, vectors and strings, from Exercise 1.3.6; `scan-sublists` for the successive tails of a list; `scan-alist` and `scan-plist` for the look-up lists of Chapter 1.5, which return two series, the keys and the values; `scan-hash` for hash tables, from Chapter 1.14; and `scan-range` for numbers.

### In the REPL

```lisp
(ql:quickload "series" :silent t)

(load "sisu.lisp")

(in-package :sisu)

(collect (scan "Sisu"))

(collect (scan 'vector #(1 2 3)))

(collect (scan-sublists '(a b c)))

(multiple-value-bind (keys values) (scan-plist '(:captain "Krausa" :ship "Sisu"))
  (list (collect keys) (collect values)))

(multiple-value-bind (names jobs) (scan-alist '((thorby . "fire control") (baslim . "beggar")))
  (collect (map-fn t #'cons jobs names)))

(collect (scan-range :from 0 :below 10 :by 3))

(let ((table (make-hash-table)))
  (setf (gethash 'jubbul table) "slaver world"
        (gethash 'sargon table) "the capital")
  (multiple-value-bind (keys values) (scan-hash table)
    (sort (collect (map-fn t #'list keys values)) #'string< :key #'first)))
```

### What You Should See

```lisp
* (ql:quickload "series" :silent t)
("series")

* (load "sisu.lisp")
T

* (in-package :sisu)
#<PACKAGE "SISU">

* (collect (scan "Sisu"))
(#\S #\i #\s #\u)

* (collect (scan 'vector #(1 2 3)))
(1 2 3)

* (collect (scan-sublists '(a b c)))
((A B C) (B C) (C))

* (multiple-value-bind (keys values) (scan-plist '(:captain "Krausa" :ship "Sisu"))
    (list (collect keys) (collect values)))
((:CAPTAIN :SHIP) ("Krausa" "Sisu"))

* (multiple-value-bind (names jobs) (scan-alist '((thorby . "fire control") (baslim . "beggar")))
    (collect (map-fn t #'cons jobs names)))
(("fire control" . THORBY) ("beggar" . BASLIM))

* (collect (scan-range :from 0 :below 10 :by 3))
(0 3 6 9)

* (let ((table (make-hash-table)))
    (setf (gethash 'jubbul table) "slaver world"
          (gethash 'sargon table) "the capital")
    (multiple-value-bind (keys values) (scan-hash table)
      (sort (collect (map-fn t #'list keys values)) #'string< :key #'first)))
((JUBBUL "slaver world") (SARGON "the capital"))
```

`scan` on a string gives a series of characters, and on a vector, given its type, a series of elements.  `scan-sublists` gives the list, then its tail, and so on.  The look-up scanners return two series as two values, one of keys and one of values, which `multiple-value-bind`, Series' version, binds as series, and `map-fn` can combine element by element.

`scan-range` counts from 0 by 3 below 10, giving 0, 3, 6 and 9.  `scan-hash` scans a hash table's keys and values in whatever order the table keeps them, which is why the result is sorted before it's shown.

All of these return series, and none of them does any work until something collects the result.  When the whole expression is compiled, the scanner becomes the start of a loop: `scan` on a list becomes a pointer that steps down the list, `scan-range` a counter, and so on.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-02-loading/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-04-mapping/">Next &raquo;</a><li>
</ul>
