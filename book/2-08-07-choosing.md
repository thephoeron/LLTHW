<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">Complex Transducers: Choosing and Splitting</li>
</ol>

## Exercise 2.8.7

# Complex Transducers: Choosing and Splitting


The other transducers don't keep their output in step with their input.  `choose` and `choose-if` keep only some elements, so the output is shorter; `expand` and `spread` put new elements in, so it's longer; `split` and `split-if` sort the elements into several series, returned as multiple values; `catenate` joins series end to end; `subseries` takes a stretch of one; `positions` returns the positions of the true elements; `mask` turns positions back into a series of booleans; `mingle` merges two sorted series; and `chunk` slides a window over a series.

These are the transducers that make Series' compiler work hardest, because a loop over the input no longer produces one output per pass.

### In the REPL

```lisp
(ql:quickload "series" :silent t)

(load "sisu.lisp")

(in-package :sisu)

(defparameter *crew* '(thorby krausa mata fritz jeri)
  "Some of the Sisu's family.")

(collect (choose-if (lambda (name) (> (length (symbol-name name)) 4)) (scan *crew*)))

(collect (choose (#Moddp (scan '(1 2 3 4 5))) (scan *crew*)))

(multiple-value-bind (long short)
    (split-if (scan *crew*) (lambda (name) (> (length (symbol-name name)) 4)))
  (list (collect long) (collect short)))

(collect (catenate (scan '(a b)) (scan '(c d))))

(collect (positions (#Moddp (scan '(1 2 3 4 5)))))

(collect (subseries (mask (scan '(0 2))) 0 4))

(collect (mingle (scan '(1 4 9)) (scan '(2 3 10)) #'<))

(multiple-value-bind (first second) (chunk 2 1 (scan '(a b c d)))
  (collect (map-fn t #'list first second)))

(collect (spread (scan '(1 2)) (scan '(a b)) :none))
```

### What You Should See

```lisp
* (ql:quickload "series" :silent t)
("series")

* (load "sisu.lisp")
T

* (in-package :sisu)
#<PACKAGE "SISU">

* (defparameter *crew* '(thorby krausa mata fritz jeri)
    "Some of the Sisu's family.")
*CREW*

* (collect (choose-if (lambda (name) (> (length (symbol-name name)) 4)) (scan *crew*)))
(THORBY KRAUSA FRITZ)

* (collect (choose (#Moddp (scan '(1 2 3 4 5))) (scan *crew*)))
(THORBY MATA JERI)

* (multiple-value-bind (long short)
      (split-if (scan *crew*) (lambda (name) (> (length (symbol-name name)) 4)))
    (list (collect long) (collect short)))
((THORBY KRAUSA FRITZ) (MATA JERI))

* (collect (catenate (scan '(a b)) (scan '(c d))))
(A B C D)

* (collect (positions (#Moddp (scan '(1 2 3 4 5)))))
(0 2 4)

* (collect (subseries (mask (scan '(0 2))) 0 4))
(T NIL T NIL)

* (collect (mingle (scan '(1 4 9)) (scan '(2 3 10)) #'<))
(1 2 3 4 9 10)

* (multiple-value-bind (first second) (chunk 2 1 (scan '(a b c d)))
    (collect (map-fn t #'list first second)))
((A B) (B C) (C D))

* (collect (spread (scan '(1 2)) (scan '(a b)) :none))
(:NONE A :NONE :NONE B)
```

`choose-if` keeps the names longer than four letters; `choose` keeps the elements of its second series where its first series is true, here the first, third and fifth.  `split-if` returns two series, the names that pass the test and the rest, as two values.

`catenate` joins two series into one, and `positions` returns 0, 2 and 4, the positions of the odd numbers.  `mask` goes the other way: given positions 0 and 2, it makes an unbounded series of booleans that is true at those positions and false everywhere else, forever, which is why it's cut with `subseries` before it's collected.  Collected directly, it would never finish, which is the subject of Exercise 2.8.8.

`mingle` merges two sorted series into one sorted series, and `chunk` with a width of 2 and a step of 1 returns two series, the first and second element of each window, which mapping `list` turns into the pairs.  `spread` puts `:none` into the gaps between elements, as many as its first series says.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-06-truncation/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-08-unbounded/">Next &raquo;</a><li>
</ul>
