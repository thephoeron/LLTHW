<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">Mapping</li>
</ol>

## Exercise 2.8.4

# Mapping


`map-fn` applies a function to each element of one or more series, and returns the series of results.  Its first argument is the type of the results, `t` for anything, which lets Series declare it in the loop it writes.  With several series, it takes one element from each, and stops at the shortest, as `mapcar` from Exercise 1.16.7 does.

Two shorter ways to write the same thing are installed with Series.  `#M`, a reader macro, turns a function into a mapped version of itself: `(#M1+ series)` maps `1+`.  And `mapping` binds variables to the elements of series, like `let`, and evaluates its body for each, which reads well when the body is more than one call.

### In the REPL

```lisp
(ql:quickload "series" :silent t)

(load "sisu.lisp")

(in-package :sisu)

(collect (map-fn 'integer #'1+ (scan '(1 2 3))))

(mapcar #'1+ '(1 2 3))

(collect (#M1+ (scan '(1 2 3))))

(collect (#Mstring-upcase (scan '("thorby" "baslim"))))

(collect (map-fn t #'list (scan '(1 2 3)) (scan '(a b))))

(collect (mapping ((name (scan '("Thorby" "Baslim")))
                   (age (scan '(17 60))))
           (format nil "~A, aged ~D" name age)))

(collect-sum (#M* (scan '(1 2 3)) (scan '(4 5 6))))
```

### What You Should See

```lisp
* (ql:quickload "series" :silent t)
("series")

* (load "sisu.lisp")
T

* (in-package :sisu)
#<PACKAGE "SISU">

* (collect (map-fn 'integer #'1+ (scan '(1 2 3))))
(2 3 4)

* (mapcar #'1+ '(1 2 3))
(2 3 4)

* (collect (#M1+ (scan '(1 2 3))))
(2 3 4)

* (collect (#Mstring-upcase (scan '("thorby" "baslim"))))
("THORBY" "BASLIM")

* (collect (map-fn t #'list (scan '(1 2 3)) (scan '(a b))))
((1 A) (2 B))

* (collect (mapping ((name (scan '("Thorby" "Baslim")))
                     (age (scan '(17 60))))
             (format nil "~A, aged ~D" name age)))
("Thorby, aged 17" "Baslim, aged 60")

* (collect-sum (#M* (scan '(1 2 3)) (scan '(4 5 6))))
32
```

`map-fn` and `#M1+` give the same series as `mapcar` gives list, and `#M` works with any function name, so `#Mstring-upcase` upper-cases each name.  Mapping `list` over a series of three numbers and a series of two symbols stops after two, at the shorter series.

`mapping` reads like `let` with series: `name` and `age` are bound to one element of each series at a time, and the body's value is the element of the result.  The last form is a dot product, multiplying two series element by element with `#M*` and adding the results with `collect-sum`, which is the next exercise's subject.

Mapping is where Series looks most like the functional frame of Chapter 2.4, and it's meant to: you describe what happens to each element, and Series decides how to loop.  What it adds is the promise that `(collect-sum (#M* ...))` will compile into one loop that multiplies and adds as it goes, without a list of products in between, which Exercise 2.8.10 checks.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-03-scanners/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-05-collectors/">Next &raquo;</a><li>
</ul>
