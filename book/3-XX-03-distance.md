<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> This was Exercise 3.11.3 of Vector Databases, before the chapter was recast as a Case Study and Project (<code>3-11-00-vector-databases.md</code>), where its material goes to Stage 2. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">Distance</li>
</ol>

## Exercise 3.11.3

# Distance


How far apart two vectors are depends on how distance is measured.  The *Euclidean* distance, from Chapter 1.27, is the straight-line distance: the square root of the sum of the squared differences, dimension by dimension.  The *Manhattan* distance adds the absolute differences instead, as a taxi in a city of square blocks would measure the trip, one street at a time.  Euclidean distance punishes one large difference more than several small ones, because it squares them; Manhattan distance treats every unit of difference alike.

Both are *metrics*: never negative, zero only between equal vectors, the same either way round, and never shorter by a detour, which is the *triangle inequality*.  Nearest-neighbour indexes rely on these properties, so a distance that breaks them can give strange results.

Add to the end of `vectors.lisp`:

```lisp
(defun euclidean-distance (a b)
  "Return the Euclidean distance between the vectors A and B."
  (sqrt (loop for x across a for y across b sum (expt (- x y) 2))))

(defun manhattan-distance (a b)
  "Return the Manhattan distance between the vectors A and B: the sum of the absolute differences."
  (loop for x across a for y across b sum (abs (- x y))))
```

### In the REPL

```lisp
(load "vectors.lisp")

(defun vector-of (name)
  "Return the topic vector of the entry named NAME."
  (entry-vector (assoc name *entries*)))

(euclidean-distance (vector-of :debts) (vector-of :bargains))

(euclidean-distance (vector-of :debts) (vector-of :cooking))

(manhattan-distance (vector-of :debts) (vector-of :bargains))

(euclidean-distance (vector-of :wars) (vector-of :wars))

(let ((a (vector-of :lovers)) (b (vector-of :feasts)) (c (vector-of :cooking)))
  (list (euclidean-distance a c)
        (+ (euclidean-distance a b) (euclidean-distance b c))))

(let ((a (make-topic-vector 0 0 0 0 0))
      (b (make-topic-vector 1 0 0 0 0))
      (c (make-topic-vector 0.25 0.25 0.25 0.25 0)))
  (list (list (euclidean-distance a b) (manhattan-distance a b))
        (list (euclidean-distance a c) (manhattan-distance a c))))
```

### What You Should See

```lisp
* (load "vectors.lisp")
T

* (defun vector-of (name)
    "Return the topic vector of the entry named NAME."
    (entry-vector (assoc name *entries*)))
VECTOR-OF

* (euclidean-distance (vector-of :debts) (vector-of :bargains))
0.24494897

* (euclidean-distance (vector-of :debts) (vector-of :cooking))
1.2489995

* (manhattan-distance (vector-of :debts) (vector-of :bargains))
0.39999995

* (euclidean-distance (vector-of :wars) (vector-of :wars))
0.0

* (let ((a (vector-of :lovers)) (b (vector-of :feasts)) (c (vector-of :cooking)))
    (list (euclidean-distance a c)
          (+ (euclidean-distance a b) (euclidean-distance b c))))
(1.0049875 1.0511748)

* (let ((a (make-topic-vector 0 0 0 0 0))
        (b (make-topic-vector 1 0 0 0 0))
        (c (make-topic-vector 0.25 0.25 0.25 0.25 0)))
    (list (list (euclidean-distance a b) (manhattan-distance a b))
          (list (euclidean-distance a c) (manhattan-distance a c))))
((1.0 1.0) (0.5 1.0))
```

Debts and bargains are close, both about money, and debts and cooking far apart.  A vector's distance from itself is zero, and the direct distance from lovers to cooking is shorter than going by way of feasts, as the triangle inequality promises.

The last pair shows the measures disagreeing.  A difference of 1 in one dimension and differences of a quarter in four dimensions are the same distance to Manhattan, 1 each, but Euclidean distance makes the single large difference twice as far as the four small ones.  Which is right depends on the data: for features that matter separately, Manhattan's fairness is right; for points in a space where direction matters, as for most vectors in a vector database, Euclidean, or the cosine measure of the next exercise, usually is.

<ul class="pager">
  <li class="previous"><a href="/book/3-XX-02-vectors-as-data/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-XX-04-similarity/">Next &raquo;</a><li>
</ul>
