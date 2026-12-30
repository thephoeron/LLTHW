<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> This was Exercise 3.11.14 of Vector Databases, before the chapter was recast as a Case Study and Project (<code>3-11-00-vector-databases.md</code>), where its material goes to Stage 5. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">Recall</li>
</ol>

## Exercise 3.11.14

# Recall


An approximate index is judged by its *recall*: of the true k nearest neighbours, what fraction it found.  Recall of 1 means it found them all; 0.9 means one in ten was missed, replaced by a vector a little farther away.  Recall is measured against brute force, over many queries, and always beside the cost, since any index can reach perfect recall by searching everything.  Here the cost is the number of distances computed, which doesn't depend on the machine, unlike time.

The measurements use fifty queries, each a randomly moved copy of one of the vectors, so that every query has real near neighbours, and k of 10.

Add to the end of `ann.lisp`:

```lisp
(defun recall (found exact)
  "Return the fraction of the indices in EXACT that FOUND contains."
  (/ (count-if (lambda (i) (member i found)) exact) (length exact)))

(defun evaluate (search queries exact-results)
  "Return the average recall of SEARCH, a function of a query returning indices and the distances it
computed, over QUERIES, against EXACT-RESULTS, and the average number of distances computed."
  (let ((recalls 0) (costs 0))
    (loop for query in queries
          for exact in exact-results
          do (multiple-value-bind (found cost) (funcall search query)
               (incf recalls (recall found exact))
               (incf costs cost)))
    (list (float (/ recalls (length queries))) (round costs (length queries)))))
```

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "vectors.lisp")

(load "ann.lisp")

(defparameter *data* (clustered-vectors 2000 16 20 0.3))

(defparameter *queries*
  (loop repeat 50
        collect (map 'simple-vector (lambda (x) (+ x (* 0.1 (random-unit))))
                     (nth (floor (* 1000 (+ 1 (random-unit)))) *data*))))

(defparameter *exact*
  (mapcar (lambda (query)
            (mapcar #'car (nearest query (loop for i below 2000 collect i) 10 :key (lambda (i) (nth i *data*)))))
          *queries*))

(defparameter *lsh* (make-lsh-index *data* :tables 4 :bits 6))

(evaluate (lambda (query) (lsh-search *lsh* query 10)) *queries* *exact*)

(let ((index (make-lsh-index *data* :tables 8 :bits 6)))
  (evaluate (lambda (query) (lsh-search index query 10)) *queries* *exact*))

(defparameter *graph* (make-nsw-index *data*))

(loop for ef in '(10 20 40)
      collect (cons ef (evaluate (lambda (query) (values (nsw-search *graph* query 10 :ef ef) *distances*))
                                 *queries* *exact*)))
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

* (defparameter *queries*
    (loop repeat 50
          collect (map 'simple-vector (lambda (x) (+ x (* 0.1 (random-unit))))
                       (nth (floor (* 1000 (+ 1 (random-unit)))) *data*))))
*QUERIES*

* (defparameter *exact*
    (mapcar (lambda (query)
              (mapcar #'car (nearest query (loop for i below 2000 collect i) 10 :key (lambda (i) (nth i *data*)))))
            *queries*))
*EXACT*

* (defparameter *lsh* (make-lsh-index *data* :tables 4 :bits 6))
*LSH*

* (evaluate (lambda (query) (lsh-search *lsh* query 10)) *queries* *exact*)
(0.976 311)

* (let ((index (make-lsh-index *data* :tables 8 :bits 6)))
    (evaluate (lambda (query) (lsh-search index query 10)) *queries* *exact*))
(0.992 387)

* (defparameter *graph* (make-nsw-index *data*))
*GRAPH*

* (loop for ef in '(10 20 40)
        collect (cons ef (evaluate (lambda (query) (values (nsw-search *graph* query 10 :ef ef) *distances*))
                                   *queries* *exact*)))
((10 0.984 122) (20 1.0 139) (40 1.0 151))
```

LSH with four tables found most of the true neighbours, measuring a few hundred vectors per query; eight tables found more, measuring more.  The graph search did better for its cost: with a beam of 10 it found most of the true ten, and widening the beam raised recall towards 1, each step costing more distances, still a fraction of the 2,000 brute force needs.

These are the curves vector-database benchmarks draw: recall against cost, for each index and its settings, and an index is better than another if its curve is higher at the same cost.  On real data of hundreds of dimensions and millions of vectors, the graph indexes reach recall above 0.95 while computing a tiny fraction of the distances, which is why HNSW has become the default.  The costs counted here are the queries' alone; building the indexes, which every query shares, isn't included.

<ul class="pager">
  <li class="previous"><a href="/book/3-XX-13-pg-indexes/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-XX-15-language/">Next &raquo;</a><li>
</ul>
