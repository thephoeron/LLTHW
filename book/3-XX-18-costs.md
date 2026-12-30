<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> This was Exercise 3.11.18 of Vector Databases, before the chapter was recast as a Case Study and Project (<code>3-11-00-vector-databases.md</code>), where its material goes to Stage 8 and the Case Study. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">What Vector Search Costs</li>
</ol>

## Exercise 3.11.18

# What Vector Search Costs


Brute-force search costs n distance computations per query, each a pass over d dimensions, and nothing to build.  A graph index costs a great deal to build, and memory for its links, and then each query computes a small number of distances, which grows only slowly with n.  Memory matters as much as time: a million vectors of 1,536 single-float dimensions, a common size for text embeddings, take about six gigabytes before any index, which is why vector databases care so much about compression.

This exercise measures the costs on growing collections, counting distances, which don't depend on the machine, and computing memory from the sizes.

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "vectors.lisp")

(load "ann.lisp")

(defun costs (n)
  "Return N, the distances a brute-force query computes, the distances building an NSW graph of N clustered vectors computed, and a graph query's average distances and recall over ten queries."
  (let* ((data (clustered-vectors n 16 20 0.3))
         (vector (coerce data 'simple-vector))
         (graph (make-nsw-index data))
         (queries (loop for i below 10 collect (map 'simple-vector (lambda (x) (+ x 0.05)) (svref vector (* i (floor n 10))))))
         (total-distances 0)
         (total-recall 0))
    (dolist (query queries)
      (let ((found (nsw-search graph query 10 :ef 20)))
        (incf total-distances *distances*)
        (incf total-recall (recall found (mapcar #'car (nearest query (loop for i below n collect i) 10
                                                                  :key (lambda (i) (svref vector i))))))))
    (list n n (/ (* n (1- n)) 2) (round total-distances 10) (float (/ total-recall 10)))))

(mapcar #'costs '(500 1000 2000 4000))

(defun gigabytes (vectors dimensions &optional (bytes-per-number 4))
  "Return how many gigabytes VECTORS vectors of DIMENSIONS numbers of BYTES-PER-NUMBER bytes take."
  (float (/ (* vectors dimensions bytes-per-number) (expt 10 9))))

(list (gigabytes 1000000 1536) (gigabytes 1000000 1536 1) (gigabytes 1000000000 1536))
```

### What You Should See

```lisp
* (ql:quickload "cl-isaac" :silent t)
("cl-isaac")

* (load "vectors.lisp")
T

* (load "ann.lisp")
T

* (defun costs (n)
    "Return N, the distances a brute-force query computes, the distances building an NSW graph of N clustered vectors computed, and a graph query's average distances and recall over ten queries."
    (let* ((data (clustered-vectors n 16 20 0.3))
           (vector (coerce data 'simple-vector))
           (graph (make-nsw-index data))
           (queries (loop for i below 10 collect (map 'simple-vector (lambda (x) (+ x 0.05)) (svref vector (* i (floor n 10))))))
           (total-distances 0)
           (total-recall 0))
      (dolist (query queries)
        (let ((found (nsw-search graph query 10 :ef 20)))
          (incf total-distances *distances*)
          (incf total-recall (recall found (mapcar #'car (nearest query (loop for i below n collect i) 10
                                                                    :key (lambda (i) (svref vector i))))))))
      (list n n (/ (* n (1- n)) 2) (round total-distances 10) (float (/ total-recall 10)))))
COSTS

* (mapcar #'costs '(500 1000 2000 4000))
((500 500 124750 78 1.0) (1000 1000 499500 61 1.0) (2000 2000 1999000 100 1.0)
 (4000 4000 7998000 156 0.98))

* (defun gigabytes (vectors dimensions &optional (bytes-per-number 4))
    "Return how many gigabytes VECTORS vectors of DIMENSIONS numbers of BYTES-PER-NUMBER bytes take."
    (float (/ (* vectors dimensions bytes-per-number) (expt 10 9))))
GIGABYTES

* (list (gigabytes 1000000 1536) (gigabytes 1000000 1536 1) (gigabytes 1000000000 1536))
(6.144 1.536 6144.0)
```

Each line shows the collection's size, the distances a brute-force query computes, which is the same number, the distances building the graph took, roughly n²/2 for this simple builder, and the average distances and recall of a graph query.  Doubling the collection doubles brute force's cost, but the graph query's cost grows much more slowly, while its recall stays high; that gap is why indexes pay, and it widens as collections grow.

A million embeddings of 1,536 dimensions are about six gigabytes as single-floats, and one and a half as single bytes, which the next exercise's quantization makes possible; a billion, the size of the largest collections, take six terabytes, more than any one computer's memory.  Those numbers, more than the algorithms, are what shape vector databases in practice: compressed vectors, indexes kept on disk, and collections split across many machines.

<ul class="pager">
  <li class="previous"><a href="/book/3-XX-17-searching/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-XX-19-quantization/">Next &raquo;</a><li>
</ul>
