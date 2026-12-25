<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-constraint/">Constraint Programming</a></li>
  <li class="active">Colouring a Map</li>
</ol>

## Exercise 2.17.8

# Colouring a Map


*Map colouring* is the textbook constraint problem: colour each region of a map so that no two regions that share a border have the same colour.  Each region is a variable, its domain is the colours, and each border is a constraint that the two regions differ.  Any map on a plane can be coloured with four colours, which was conjectured in 1852 and proved, with a computer checking the cases, in 1976, but whether a particular map can be coloured with three is a hard question in general, and a constraint solver is a good way to answer it.

The same problem turns up wherever neighbours must differ: radio stations near each other need different frequencies, exams taken by the same students need different time slots, and fields next to each other on a farm do better with different crops, so that pests and blights don't spread from one to the next.  That's the version here, on the farm Lazarus Long works on New Beginnings, whose fields are this exercise's invention.

### In the REPL

```lisp
(load "solver.lisp")

(defun map-problem (regions colours borders)
  "Return the problem of colouring REGIONS from COLOURS so that the two regions of each of BORDERS differ."
  (let ((problem (make-instance 'problem)))
    (dolist (region regions)
      (add-variable problem region colours))
    (loop for (a b) in borders
          do (add-constraint problem (list a b) (lambda (x y) (not (eq x y)))))
    problem))

(defparameter *fields* '(creek-field long-field hill-field orchard pasture home-paddock))

(defparameter *borders*
  '((creek-field long-field) (creek-field orchard) (long-field hill-field)
    (long-field orchard) (long-field pasture) (hill-field pasture)
    (orchard pasture) (orchard home-paddock) (pasture home-paddock)))

(let ((problem (map-problem *fields* '(wheat maize beans) *borders*)))
  (backtrack problem :propagate t :choose (fewest-values problem)))

*tries*

(length (backtrack (map-problem *fields* '(wheat maize beans) *borders*) :all t))

(let ((problem (map-problem *fields* '(wheat maize beans)
                            (append *borders* '((creek-field hill-field) (hill-field orchard))))))
  (list (backtrack problem :propagate t :choose (fewest-values problem)) *tries*))

(let ((problem (map-problem *fields* '(wheat maize beans potatoes)
                            (append *borders* '((creek-field hill-field) (hill-field orchard))))))
  (backtrack problem :propagate t :choose (fewest-values problem)))
```

### What You Should See

```lisp
* (load "solver.lisp")
T

* (defun map-problem (regions colours borders)
    "Return the problem of colouring REGIONS from COLOURS so that the two regions of each of BORDERS differ."
    (let ((problem (make-instance 'problem)))
      (dolist (region regions)
        (add-variable problem region colours))
      (loop for (a b) in borders
            do (add-constraint problem (list a b) (lambda (x y) (not (eq x y)))))
      problem))
MAP-PROBLEM

* (defparameter *fields* '(creek-field long-field hill-field orchard pasture home-paddock))
*FIELDS*

* (defparameter *borders*
    '((creek-field long-field) (creek-field orchard) (long-field hill-field)
      (long-field orchard) (long-field pasture) (hill-field pasture)
      (orchard pasture) (orchard home-paddock) (pasture home-paddock)))
*BORDERS*

* (let ((problem (map-problem *fields* '(wheat maize beans) *borders*)))
    (backtrack problem :propagate t :choose (fewest-values problem)))
((CREEK-FIELD . WHEAT) (LONG-FIELD . MAIZE) (HILL-FIELD . BEANS)
 (ORCHARD . BEANS) (PASTURE . WHEAT) (HOME-PADDOCK . MAIZE))

* *tries*
6

* (length (backtrack (map-problem *fields* '(wheat maize beans) *borders*) :all t))
6

* (let ((problem (map-problem *fields* '(wheat maize beans)
                              (append *borders* '((creek-field hill-field) (hill-field orchard))))))
    (list (backtrack problem :propagate t :choose (fewest-values problem)) *tries*))
(NIL 9)

* (let ((problem (map-problem *fields* '(wheat maize beans potatoes)
                              (append *borders* '((creek-field hill-field) (hill-field orchard))))))
    (backtrack problem :propagate t :choose (fewest-values problem)))
((CREEK-FIELD . WHEAT) (LONG-FIELD . MAIZE) (HILL-FIELD . BEANS)
 (ORCHARD . POTATOES) (PASTURE . WHEAT) (HOME-PADDOCK . MAIZE))
```

Three crops are enough for the six fields, found in six tries, one for each field, and there are six ways of doing it, which are really one plan: every solution can have its three crops swapped round in six ways, so the borders decide which fields share a crop, and only the choice of crops is free.  Adding two more borders makes creek field, long field, hill field and the orchard all border each other, which needs four crops, so the search with three returns `nil`, having proved there's no solution, and with four it finds one.

The proof took a few tries, because arc consistency on its own can't see that four regions bordering each other need four colours: each border, taken alone, can always be satisfied by some pair of different crops.  Pairs of variables are all AC-3 reasons about, which is both why it's cheap and where it stops.  Exercise 2.17.19 gives the solver a constraint on many variables at once, which can see further.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-07-choosing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-09-scheduling/">Next &raquo;</a><li>
</ul>
