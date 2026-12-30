<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> This was Exercise 3.11.10 of Vector Databases, before the chapter was recast as a Case Study and Project (<code>3-11-00-vector-databases.md</code>), where its material goes to Stage 5. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">Why Approximate?</li>
</ol>

## Exercise 3.11.10

# Why Approximate?


Brute force measures the distance to every vector, so its cost grows with the size of the collection.  For exact-match queries, Chapter 2.13's indexes, B-trees, avoid that by keeping the data sorted, and a nearest-neighbour index could try the same, by dividing space into regions, as a *k-d tree* does, splitting the vectors in half by one dimension after another, and searching only the regions near the query.

In two or three dimensions that works well.  In many dimensions it stops working, because of the *curse of dimensionality*: as the number of dimensions grows, the distances from a query to all the points in a collection become nearly the same, the nearest barely nearer than the farthest, so a region-based search can rarely rule a region out, and ends up visiting nearly all of them.  This exercise measures the effect directly, with random vectors in growing numbers of dimensions, drawn from CL-ISAAC's generator, from Chapter 2.18, so the numbers are the same every time.

Create `ann.lisp`:

```lisp
;;;; ann.lisp --- random vectors, and approximate nearest-neighbour search

(defvar *source* (isaac:init-null-seed)
  "The ISAAC context random vectors are drawn from.")

(defun random-unit ()
  "Return a single-float drawn uniformly from -1 to 1."
  (- (* 2 (/ (isaac:rand32 *source*) 4294967296.0)) 1))

(defun random-vector (dimensions)
  "Return a vector of DIMENSIONS random single-floats from -1 to 1."
  (let ((vector (make-array dimensions)))
    (dotimes (i dimensions vector)
      (setf (svref vector i) (random-unit)))))

(defun random-vectors (n dimensions)
  "Return a list of N random vectors of DIMENSIONS dimensions."
  (loop repeat n collect (random-vector dimensions)))

(defun contrast (n dimensions)
  "Return the ratio of the farthest to the nearest distance from a random query to N random vectors of DIMENSIONS dimensions."
  (let* ((query (random-vector dimensions))
         (distances (mapcar (lambda (v) (euclidean-distance query v)) (random-vectors n dimensions))))
    (/ (reduce #'max distances) (reduce #'min distances))))
```

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "vectors.lisp")

(load "ann.lisp")

(loop for dimensions in '(2 3 10 100 1000)
      collect (list dimensions (contrast 1000 dimensions)))
```

### What You Should See

```lisp
* (ql:quickload "cl-isaac" :silent t)
("cl-isaac")

* (load "vectors.lisp")
T

* (load "ann.lisp")
T

* (loop for dimensions in '(2 3 10 100 1000)
        collect (list dimensions (contrast 1000 dimensions)))
((2 77.148445) (3 18.388378) (10 4.1873055) (100 1.4291314) (1000 1.1194388))
```

In two dimensions, the farthest of a thousand random points is hundreds of times farther from the query than the nearest: the nearest is unmistakably near.  In ten dimensions the ratio is a few times; in a hundred, the farthest point is less than twice as far as the nearest, and in a thousand, barely farther at all.  Every point is at almost the same distance, so a search that hoped to skip the far ones has almost none to skip.

Real data isn't uniformly random, and its vectors usually lie near some lower-dimensional surface in their space, which is why searching it is possible at all.  But the effect is why every practical vector index gives up on exactness: it finds vectors that are *probably* among the nearest, very quickly, and the measure of its quality is how often it's right, its *recall*, which Exercise 3.11.14 measures.  The next two exercises build two of the main kinds of approximate index.

<ul class="pager">
  <li class="previous"><a href="/book/3-XX-09-querying/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-XX-11-random-projections/">Next &raquo;</a><li>
</ul>
