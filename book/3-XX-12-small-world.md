<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> This was Exercise 3.11.12 of Vector Databases, before the chapter was recast as a Case Study and Project (<code>3-11-00-vector-databases.md</code>), where its material goes to Stage 5. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">A Navigable Small World</li>
</ol>

## Exercise 3.11.12

# A Navigable Small World


The indexes most vector databases use now are graphs.  Each vector is a node, connected to a few of its near neighbours, and a search walks the graph: start anywhere, look at the current node's neighbours, move to whichever is nearest the query, and repeat until no neighbour is nearer.  Built well, such a graph is a *navigable small world*: like the social networks in which anyone is a few acquaintances from anyone else, any node can be reached from any other in a few steps, and a greedy walk heads quickly towards the query.

This version, a *navigable small world*, or NSW, connects each vector, as it's added, to the m nearest vectors already in the graph, in both directions, so that early vectors gain long links across the space and later ones short local links.  The search keeps a list of the best ef nodes found so far, the *beam*, and explores from the best unexplored one until none of the remaining candidates can improve the beam, which makes it much less likely to stop at a local dead end than a single greedy walk.  pgvector's HNSW index, *hierarchical* NSW, adds layers of sparser graphs above this one, for the long jumps, but the search in each layer is this one.  The search counts how many distances it computes, in `*distances*`, which is the measure of its cost.

Add to the end of `ann.lisp`:

```lisp
(defvar *distances* 0
  "How many distances the last graph search computed.")

(defclass nsw-index ()
  ((vectors :initarg :vectors :reader nsw-vectors :documentation "The indexed vectors, as a simple vector.")
   (neighbours :initarg :neighbours :reader nsw-neighbours
               :documentation "A simple vector of each node's list of neighbouring nodes."))
  (:documentation "A navigable small-world graph over a set of vectors."))

(defun make-nsw-index (vectors &key (m 6))
  "Return an NSW index of VECTORS, a list, connecting each, as it's added, to the M nearest already added, both ways."
  (let* ((vectors (coerce vectors 'simple-vector))
         (neighbours (make-array (length vectors) :initial-element '())))
    (loop for i from 1 below (length vectors)
          do (dolist (pair (nearest (svref vectors i) (loop for j below i collect j) m
                                    :key (lambda (j) (svref vectors j))))
               (push (car pair) (svref neighbours i))
               (push i (svref neighbours (car pair)))))
    (make-instance 'nsw-index :vectors vectors :neighbours neighbours)))

(defun nsw-search (index query k &key (ef 16) (start 0))
  "Return the indices of K vectors of INDEX near QUERY, found by a beam search of width EF from node START."
  (setf *distances* 0)
  (let* ((vectors (nsw-vectors index))
         (visited (make-hash-table))
         (distance (lambda (i) (incf *distances*) (euclidean-distance query (svref vectors i))))
         (start-pair (cons start (funcall distance start)))
         (candidates (list start-pair))
         (beam (list start-pair)))
    (setf (gethash start visited) t)
    (loop while candidates
          do (let ((current (pop candidates)))
               (when (and (>= (length beam) ef) (> (cdr current) (cdr (car (last beam)))))
                 (return))
               (dolist (next (svref (nsw-neighbours index) (car current)))
                 (unless (gethash next visited)
                   (setf (gethash next visited) t)
                   (let ((pair (cons next (funcall distance next))))
                     (when (or (< (length beam) ef) (< (cdr pair) (cdr (car (last beam)))))
                       (setf candidates (merge 'list (list pair) candidates #'< :key #'cdr)
                             beam (merge 'list (list pair) beam #'< :key #'cdr))
                       (when (> (length beam) ef)
                         (setf beam (butlast beam)))))))))
    (mapcar #'car (subseq beam 0 (min k (length beam))))))
```

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "vectors.lisp")

(load "ann.lisp")

(defparameter *data* (clustered-vectors 2000 16 20 0.3))

(defparameter *graph* (make-nsw-index *data*))

(let ((degrees (map 'list #'length (nsw-neighbours *graph*))))
  (list (reduce #'min degrees) (reduce #'max degrees) (float (/ (reduce #'+ degrees) (length degrees)))))

(defparameter *query* (map 'simple-vector (lambda (x) (+ x 0.05)) (nth 7 *data*)))

(defun exact (query k)
  "Return the indices of the K vectors of *DATA* nearest QUERY, by brute force."
  (mapcar #'car (nearest query (loop for i below (length *data*) collect i) k
                         :key (lambda (i) (nth i *data*)))))

(exact *query* 5)

(list (nsw-search *graph* *query* 5) *distances*)

(list (nsw-search *graph* *query* 5 :ef 4) *distances*)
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

* (defparameter *graph* (make-nsw-index *data*))
*GRAPH*

* (let ((degrees (map 'list #'length (nsw-neighbours *graph*))))
    (list (reduce #'min degrees) (reduce #'max degrees) (float (/ (reduce #'+ degrees) (length degrees)))))
(6 61 11.979)

* (defparameter *query* (map 'simple-vector (lambda (x) (+ x 0.05)) (nth 7 *data*)))
*QUERY*

* (defun exact (query k)
    "Return the indices of the K vectors of *DATA* nearest QUERY, by brute force."
    (mapcar #'car (nearest query (loop for i below (length *data*) collect i) k
                           :key (lambda (i) (nth i *data*)))))
EXACT

* (exact *query* 5)
(7 387 767 1027 627)

* (list (nsw-search *graph* *query* 5) *distances*)
((7 387 767 1027 627) 131)

* (list (nsw-search *graph* *query* 5 :ef 4) *distances*)
((7 387 767 1027) 97)
```

Every node has at least six neighbours, the ones it chose when it was added, and some have many more, the early ones, chosen by many later nodes; the average is about twelve, since every link counts at both ends.  The beam search found the same five neighbours as brute force, after computing about 130 distances instead of 2,000.  With a narrower beam, of four, it computed fewer, and returned only four neighbours, since a beam of four can't hold five; a narrow beam can also miss true neighbours, which Exercise 3.11.14 measures.

Building the graph is the expensive part: each vector added is compared with every one before it, by brute force, so building this index took about two million distance computations, where real HNSW implementations use the graph itself to find each new vector's neighbours.  That's the general bargain of vector indexes: pay once, when building, to make every query cheap.

<ul class="pager">
  <li class="previous"><a href="/book/3-XX-11-random-projections/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-XX-13-pg-indexes/">Next &raquo;</a><li>
</ul>
