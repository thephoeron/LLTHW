<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> This was Exercise 3.11.11 of Vector Databases, before the chapter was recast as a Case Study and Project (<code>3-11-00-vector-databases.md</code>), where its material goes to Stage 5. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">Random Projections</li>
</ol>

## Exercise 3.11.11

# Random Projections


*Locality-sensitive hashing* turns "near" into "in the same bucket".  Choose a random *hyperplane* through the origin, a flat surface that cuts the space in two, given by a random vector perpendicular to it: a vector's dot product with that random vector is positive on one side and negative on the other.  Two vectors that are close to each other are usually on the same side; two that point in very different directions usually aren't.  With several hyperplanes, each vector gets a string of bits, one side or the other for each, and vectors with the same string share a bucket.  A query hashes to its own bucket, and only the vectors in that bucket are measured.

One set of hyperplanes misses neighbours that fall just across a boundary, so an index keeps several *tables*, each with its own random hyperplanes, and searches the union of the query's buckets in all of them.  More bits per table make buckets smaller and searches faster, but miss more; more tables find more, and cost more.  The data here is *clustered*, points scattered around a few centres, as real data tends to be, since uniformly random vectors, as the last exercise showed, have no meaningful neighbours to find.

Add to the end of `ann.lisp`:

```lisp
(defun clustered-vectors (n dimensions clusters spread)
  "Return a list of N random vectors of DIMENSIONS dimensions, scattered within SPREAD of CLUSTERS random centres."
  (let ((centres (random-vectors clusters dimensions)))
    (loop for i below n
          collect (map 'simple-vector (lambda (x) (+ x (* spread (random-unit))))
                       (nth (mod i clusters) centres)))))

(defclass lsh-index ()
  ((tables :initarg :tables :reader lsh-tables
           :documentation "A list of tables, each a cons of its hyperplanes and a hash table from bucket keys to lists of indices.")
   (vectors :initarg :vectors :reader lsh-vectors
            :documentation "The indexed vectors, as a simple vector."))
  (:documentation "A locality-sensitive hashing index of random hyperplanes."))

(defun bucket-key (hyperplanes vector)
  "Return the integer whose bits say which side of each of HYPERPLANES VECTOR is on."
  (loop for plane in hyperplanes
        for bit = 1 then (* 2 bit)
        when (plusp (dot plane vector)) sum bit))

(defun make-lsh-index (vectors &key (tables 4) (bits 6))
  "Return an LSH index of VECTORS, a list, with TABLES tables of BITS random hyperplanes each."
  (let ((vectors (coerce vectors 'simple-vector))
        (dimensions (length (first vectors))))
    (make-instance 'lsh-index
      :vectors vectors
      :tables (loop repeat tables
                    collect (let ((hyperplanes (random-vectors bits dimensions))
                                  (buckets (make-hash-table)))
                              (dotimes (i (length vectors))
                                (push i (gethash (bucket-key hyperplanes (svref vectors i)) buckets)))
                              (cons hyperplanes buckets))))))

(defun lsh-candidates (index query)
  "Return the indices of the vectors in QUERY's bucket in every table of INDEX."
  (let ((candidates '()))
    (loop for (hyperplanes . buckets) in (lsh-tables index)
          do (setf candidates (union candidates (gethash (bucket-key hyperplanes query) buckets))))
    candidates))

(defun lsh-search (index query k)
  "Return the indices of the K vectors of INDEX nearest QUERY among its candidates, and how many candidates were measured."
  (let ((candidates (lsh-candidates index query)))
    (values (mapcar #'car (nearest query candidates k :key (lambda (i) (svref (lsh-vectors index) i))))
            (length candidates))))
```

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "vectors.lisp")

(load "ann.lisp")

(defparameter *data* (clustered-vectors 2000 16 20 0.3))

(defparameter *index* (make-lsh-index *data*))

(defparameter *query* (map 'simple-vector (lambda (x) (+ x 0.05)) (nth 7 *data*)))

(defun exact (query k)
  "Return the indices of the K vectors of *DATA* nearest QUERY, by brute force."
  (mapcar #'car (nearest query (loop for i below (length *data*) collect i) k
                         :key (lambda (i) (nth i *data*)))))

(exact *query* 5)

(multiple-value-list (lsh-search *index* *query* 5))

(mapcar (lambda (table) (hash-table-count (cdr table))) (lsh-tables *index*))
```

### What You Should See

```lisp
* (ql:quickload "cl-isaac" :silent t)
("cl-isaac")

* (load "vectors.lisp")
T

* (load "ann.lisp")
T

* (defparameter *data* (clustered-vectors 2000 16 20 0.3))
*DATA*

* (defparameter *index* (make-lsh-index *data*))
*INDEX*

* (defparameter *query* (map 'simple-vector (lambda (x) (+ x 0.05)) (nth 7 *data*)))
*QUERY*

* (defun exact (query k)
    "Return the indices of the K vectors of *DATA* nearest QUERY, by brute force."
    (mapcar #'car (nearest query (loop for i below (length *data*) collect i) k
                           :key (lambda (i) (nth i *data*)))))
EXACT

* (exact *query* 5)
(7 387 767 1027 627)

* (multiple-value-list (lsh-search *index* *query* 5))
((7 387 767 1027 627) 312)

* (mapcar (lambda (table) (hash-table-count (cdr table))) (lsh-tables *index*))
(54 51 57 42)
```

The exact five nearest vectors to the query, a slightly moved copy of vector 7, include vector 7 itself, and the others in its cluster nearest it.  The LSH search found the same five, or nearly, after measuring only the candidates in the query's buckets, a small fraction of the 2,000 vectors.  Each table divided the vectors among a few dozen buckets, out of a possible 64 for six bits.

How well LSH does depends on its two settings and on the data, and Exercise 3.11.14 measures it.  Its great advantage is simplicity, and that its tables are easy to update: a new vector goes into one bucket per table.  Its weakness is that buckets are crude: a query near a boundary has its neighbours split between buckets, and only more tables find them.

<ul class="pager">
  <li class="previous"><a href="/book/3-XX-10-approximate/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-XX-12-small-world/">Next &raquo;</a><li>
</ul>
