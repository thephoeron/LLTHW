<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> This was Exercise 3.11.1 of Vector Databases, before the chapter was recast as a Case Study and Project (<code>3-11-00-vector-databases.md</code>), where its material goes to Stage 2. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">Vector Databases</li>
</ol>

## Exercise 3.11.1

# Vector Databases


A database answers questions about its records, and the questions of Chapter 2.13 were exact: the account named Galahad, the debts over a hundred crowns.  Some questions aren't exact at all.  Which of Lazarus Long's sayings is most like this one?  Which picture looks like this picture?  Which customers behave like this customer?  The answer to each is a ranking, by likeness, and it needs a way to measure likeness that a computer can calculate.

Vectors give one.  Describe each record by a list of numbers, each measuring some feature, and each record becomes a point in a space with as many dimensions as there are features; records that are alike, feature by feature, are points close together, and likeness becomes distance, which is arithmetic.  A *vector database* stores records with their vectors, and answers *nearest-neighbour* queries: the k records whose vectors are closest to a query vector.

### In the REPL

```lisp
(defparameter *sayings*
  '((specialists 0.1 0.2 0.6)
    (debts       0.0 0.9 0.1)
    (bargains    0.1 0.8 0.0)
    (courage     0.7 0.0 0.5))
  "Four notebook entries, each with how much it's about love, money and war.")

(defun distance (a b)
  "Return the straight-line distance between the points A and B, lists of numbers."
  (sqrt (reduce #'+ (mapcar (lambda (x y) (expt (- x y) 2)) a b))))

(defparameter *query* '(0.0 0.85 0.05))

(mapcar (lambda (saying) (list (first saying) (distance (rest saying) *query*))) *sayings*)

(first (sort (copy-list *sayings*) #'< :key (lambda (saying) (distance (rest saying) *query*))))
```

### What You Should See

```lisp
* (defparameter *sayings*
    '((specialists 0.1 0.2 0.6)
      (debts       0.0 0.9 0.1)
      (bargains    0.1 0.8 0.0)
      (courage     0.7 0.0 0.5))
    "Four notebook entries, each with how much it's about love, money and war.")
*SAYINGS*

* (defun distance (a b)
    "Return the straight-line distance between the points A and B, lists of numbers."
    (sqrt (reduce #'+ (mapcar (lambda (x y) (expt (- x y) 2)) a b))))
DISTANCE

* (defparameter *query* '(0.0 0.85 0.05))
*QUERY*

* (mapcar (lambda (saying) (list (first saying) (distance (rest saying) *query*))) *sayings*)
((SPECIALISTS 0.85732144) (DEBTS 0.070710644) (BARGAINS 0.1224745)
 (COURAGE 1.1895378))

* (first (sort (copy-list *sayings*) #'< :key (lambda (saying) (distance (rest saying) *query*))))
(DEBTS 0.0 0.9 0.1)
```

The query is a saying mostly about money, and the two money sayings are nearest to it, the entry about debts closest of all; the entries about specialists and courage, mostly about war, and love and war, are far away.  Sorting by distance and taking the first is a nearest-neighbour query, done by brute force.

Everything else in this chapter is about doing that well: choosing the right measure of distance, storing the vectors in a database that can search them, and searching millions of vectors without measuring the distance to every one.  The vectors here are made by hand, three numbers each, from a reader's judgement of what each entry is about.  Real vector databases hold vectors of hundreds or thousands of dimensions, computed by models, which Chapter 3.22 makes; the methods are the same.

<ul class="pager">
  <li class="previous"><a href="/book/3-11-00-vector-databases/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-XX-02-vectors-as-data/">Next &raquo;</a><li>
</ul>
