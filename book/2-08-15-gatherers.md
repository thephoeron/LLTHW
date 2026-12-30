<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">Gatherers</li>
</ol>

## Exercise 2.8.15

# Gatherers


A *gatherer* is the output side of a generator.  `gatherer` takes a collector function, like `collect` or `collect-sum`, and returns an object you give values to with `next-out`, one at a time, whenever you like; `result-of` then returns what the collector made of them.  It's an error to call `result-of` twice, or `next-out` after `result-of`, because the collector has finished.  `gathering` binds several gatherers at once, for the extent of a body, and returns all their results.

Every collector of one series from Exercise 2.8.5 can make a gatherer, so anything you can collect, you can build up a piece at a time.

### In the REPL

```lisp
(ql:quickload "series" :silent t)

(load "sisu.lisp")

(in-package :sisu)

(defparameter *ledger* (gatherer #'collect-sum)
  "The Sisu's takings, added up as they come in.")

(next-out *ledger* 120)

(next-out *ledger* 35)

(result-of *ledger*)

(result-of *ledger*)

(gathering ((names collect) (total collect-sum))
  (dolist (sale '(("rugs" . 40) ("spices" . 12) ("glass" . 25)))
    (next-out names (car sale))
    (next-out total (cdr sale))))

(gathering ((longest collect-max))
  (dolist (word '("Thorby" "Baslim" "Sargon" "Jubbulpore"))
    (next-out longest (length word))))
```

### What You Should See

```lisp
* (ql:quickload "series" :silent t)
("series")

* (load "sisu.lisp")
T

* (in-package :sisu)
#<PACKAGE "SISU">

* (defparameter *ledger* (gatherer #'collect-sum)
    "The Sisu's takings, added up as they come in.")
*LEDGER*

* (next-out *ledger* 120)
NIL

* (next-out *ledger* 35)
NIL

* (result-of *ledger*)
155

* (result-of *ledger*)
155

* (gathering ((names collect) (total collect-sum))
    (dolist (sale '(("rugs" . 40) ("spices" . 12) ("glass" . 25)))
      (next-out names (car sale))
      (next-out total (cdr sale))))
("rugs" "spices" "glass")
77

* (gathering ((longest collect-max))
    (dolist (word '("Thorby" "Baslim" "Sargon" "Jubbulpore"))
      (next-out longest (length word))))
10
```

`*ledger*` adds up whatever it's given, and `result-of` returns 155.  Asking a second time returned 155 again with this version of Series, but Appendix B says that it's an error, which means the result is undefined, and another version or implementation is free to do something else.  Treat a gatherer as something you use once.

`gathering` is the usual way to use gatherers: it binds `names` and `total` to two gatherers for the extent of its body, and returns both results as two values, the list of cargo names and the sum of their tonnes.  The body is an ordinary `dolist`, which isn't a series expression at all.  The last form finds the length of the longest word, 10, with `collect-max`.

Gatherers make Series' collectors available to code that doesn't fit the series frame: code that finds its values one at a time, in a loop that does other things, or in callbacks from a library.  Like generators, they're stateful objects, and the next exercise shows what kind: closures, which is what Common Lisp uses for stateful objects whenever it doesn't need CLOS.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-14-generators/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-16-closures/">Next &raquo;</a><li>
</ul>
