<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">Collectors</li>
</ol>

## Exercise 2.8.5

# Collectors


Collectors are where a series expression ends: they turn a series into something that isn't a series, and they're what makes the whole expression run.  `collect` makes a list, or, given a type, a vector or a string.  The arithmetic collectors, `collect-sum`, `collect-length`, `collect-max` and `collect-min`, return a number; `collect-first`, `collect-last` and `collect-nth` pick out one element.  `collect-alist`, `collect-plist` and `collect-hash` build look-up tables from a series of keys and a series of values.

The general collector is `collect-fn`, which folds a function over a series from an initial value, as `reduce` does in Chapter 1.16.

### In the REPL

```lisp
(ql:quickload "series" :silent t)

(load "sisu.lisp")

(in-package :sisu)

(defparameter *cargo* '(("rugs" . 40) ("spices" . 12) ("slaves" . 0) ("glass" . 25))
  "The Sisu's cargo, as names and tonnes.")

(let ((tonnes (#Mcdr (scan *cargo*))))
  (list (collect-sum tonnes) (collect-length tonnes) (collect-max tonnes)))

(collect 'vector (#Mcar (scan *cargo*)))

(collect 'string (#Mchar-upcase (scan "sisu")))

(list (collect-first (scan '(a b c))) (collect-last (scan '(a b c))) (collect-nth 1 (scan '(a b c))))

(collect-alist (scan '(thorby baslim)) (scan '("boy" "beggar")))

(gethash 'baslim (collect-hash (scan '(thorby baslim)) (scan '("boy" "beggar"))))

(collect-fn 'integer (lambda () 0) #'+ (scan '(1 2 3 4)))

(reduce #'+ '(1 2 3 4) :initial-value 0)
```

### What You Should See

```lisp
* (ql:quickload "series" :silent t)
("series")

* (load "sisu.lisp")
T

* (in-package :sisu)
#<PACKAGE "SISU">

* (defparameter *cargo* '(("rugs" . 40) ("spices" . 12) ("slaves" . 0) ("glass" . 25))
    "The Sisu's cargo, as names and tonnes.")
*CARGO*

* (let ((tonnes (#Mcdr (scan *cargo*))))
    (list (collect-sum tonnes) (collect-length tonnes) (collect-max tonnes)))
(77 4 40)

* (collect 'vector (#Mcar (scan *cargo*)))
#("rugs" "spices" "slaves" "glass")

* (collect 'string (#Mchar-upcase (scan "sisu")))
"SISU"

* (list (collect-first (scan '(a b c))) (collect-last (scan '(a b c))) (collect-nth 1 (scan '(a b c))))
(A C B)

* (collect-alist (scan '(thorby baslim)) (scan '("boy" "beggar")))
((BASLIM . "beggar") (THORBY . "boy"))

* (gethash 'baslim (collect-hash (scan '(thorby baslim)) (scan '("boy" "beggar"))))
"beggar"
T

* (collect-fn 'integer (lambda () 0) #'+ (scan '(1 2 3 4)))
10

* (reduce #'+ '(1 2 3 4) :initial-value 0)
10
```

The first form uses one series, the tonnages, three times, and gets its sum, its length and its largest element.  Series can still compile that into one loop, which reads each element once and updates all three results, as long as every use of the series is inside the same expression; Exercise 2.8.11 shows the uses it can't follow.

`collect` with a type makes a vector of cargo names, or a string of upper-cased characters.  The look-up collectors pair up two series, keys and values, into an alist or a hash table, so the two `scan`s step together.  `collect-alist` puts each new pair on the front, so its result comes out in reverse.

`collect-fn` takes the type of its result, a function that returns the initial value, and a function that combines the value so far with each element, which makes it a `reduce` that Series can compile into a loop.  The initial value is a function, not a value, so that a collector that builds something mutable can make a fresh one each time the expression runs.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-04-mapping/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-06-truncation/">Next &raquo;</a><li>
</ul>
