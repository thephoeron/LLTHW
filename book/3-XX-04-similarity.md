<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> This was Exercise 3.11.4 of Vector Databases, before the chapter was recast as a Case Study and Project (<code>3-11-00-vector-databases.md</code>), where its material goes to Stage 2. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">Similarity</li>
</ol>

## Exercise 3.11.4

# Similarity


Distance says how far apart two vectors are.  Often what matters is whether they point the same way.  An entry that's a little about money and a little about war, and one that's very much about both, are about the same things, in the same proportions, though the second is further from the first than from the origin.  The *dot product*, from Chapter 1.27, multiplies vectors dimension by dimension and adds the products; divided by the vectors' lengths, it gives the cosine of the angle between them, the *cosine similarity*: 1 for vectors pointing the same way, 0 for vectors at right angles, which share nothing, and -1 for opposite ones.

*Cosine distance* is one minus the similarity, so that smaller means nearer, like the other distances.  And a vector divided by its own length, *normalized*, has length 1, so that the dot product of two normalized vectors is their cosine similarity directly, which is why vector databases often store vectors normalized, and use the cheaper dot product.

Add to the end of `vectors.lisp`:

```lisp
(defun dot (a b)
  "Return the dot product of the vectors A and B."
  (loop for x across a for y across b sum (* x y)))

(defun norm (a)
  "Return the length of the vector A."
  (sqrt (dot a a)))

(defun normalize (a)
  "Return a vector pointing the same way as A, with length 1."
  (let ((length (norm a)))
    (map 'simple-vector (lambda (x) (/ x length)) a)))

(defun cosine-similarity (a b)
  "Return the cosine of the angle between the vectors A and B."
  (/ (dot a b) (* (norm a) (norm b))))

(defun cosine-distance (a b)
  "Return one minus the cosine similarity of the vectors A and B."
  (- 1 (cosine-similarity a b)))
```

### In the REPL

```lisp
(load "vectors.lisp")

(defun vector-of (name)
  "Return the topic vector of the entry named NAME."
  (entry-vector (assoc name *entries*)))

(defparameter *a-little* (make-topic-vector 0 0.2 0.2 0 0))

(defparameter *a-lot* (make-topic-vector 0 0.9 0.9 0 0))

(list (euclidean-distance *a-little* *a-lot*) (cosine-similarity *a-little* *a-lot*))

(cosine-similarity (vector-of :debts) (vector-of :bargains))

(cosine-similarity (vector-of :debts) (vector-of :lovers))

(normalize (vector-of :taxes))

(norm (normalize (vector-of :taxes)))

(let ((a (normalize (vector-of :wars))) (b (normalize (vector-of :history))))
  (list (dot a b) (cosine-similarity (vector-of :wars) (vector-of :history))))
```

### What You Should See

```lisp
* (load "vectors.lisp")
T

* (defun vector-of (name)
    "Return the topic vector of the entry named NAME."
    (entry-vector (assoc name *entries*)))
VECTOR-OF

* (defparameter *a-little* (make-topic-vector 0 0.2 0.2 0 0))
*A-LITTLE*

* (defparameter *a-lot* (make-topic-vector 0 0.9 0.9 0 0))
*A-LOT*

* (list (euclidean-distance *a-little* *a-lot*) (cosine-similarity *a-little* *a-lot*))
(0.98994946 0.99999994)

* (cosine-similarity (vector-of :debts) (vector-of :bargains))
0.96462667

* (cosine-similarity (vector-of :debts) (vector-of :lovers))
0.11976263

* (normalize (vector-of :taxes))
#(0.0 0.81373346 0.34874293 0.46499056 0.0)

* (norm (normalize (vector-of :taxes)))
0.99999994

* (let ((a (normalize (vector-of :wars))) (b (normalize (vector-of :history))))
    (list (dot a b) (cosine-similarity (vector-of :wars) (vector-of :history))))
(0.7844646 0.78446454)
```

The two money-and-war vectors are far apart by Euclidean distance, nearly a unit, but their cosine similarity is 1, as near as single-floats can say: they point exactly the same way.  Debts and bargains are very similar by cosine, and debts and lovers hardly at all.  A normalized vector has length 1, to within rounding, and the dot product of two normalized vectors is their cosine similarity.

The small errors, a `0.99999994` where 1 is exact, are single-float rounding, from Chapter 1.27's floating-point numbers; vector databases accept them, since the ranking of neighbours rarely depends on the seventh decimal place, and store their vectors in single precision, or less, as Exercise 3.11.19 shows, because the space saved matters more.

<ul class="pager">
  <li class="previous"><a href="/book/3-XX-03-distance/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-XX-05-brute-force/">Next &raquo;</a><li>
</ul>
