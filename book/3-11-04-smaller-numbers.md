<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">Smaller Numbers</li>
</ol>

## Extra Credit Project 3.11.4

# Smaller Numbers

<!-- Replayed on 2027-01-01 with SBCL 2.7.0, CL-ISAAC 2.1.0, cl-falsify 0.1.2 and the 2026-12-26 Quicklisp dist, on Ubuntu 24.04, as an ordinary user, against a snapshot of the project at the end of Stage 8 with this Extra Credit Project added.  Every number comes from a seed and the dist, and matches Stage 4's split and hidden dependencies, since they're made from the same seeds. -->

A vector of 2,048 single floats takes 8 kilobytes.  For Quicklisp's thousand libraries, that's nothing; for a hundred million products or passages, it's 800 gigabytes, before any index, and a vector database that wants to search them quickly wants them in memory.  So every large vector database offers to store them smaller, and the question is what that costs in answers.

Two ways, each simple:

* **Octets.**  Scale each vector so that its largest number, ignoring its sign, is 127, round every number to a whole one, and keep them as signed octets, with the scale, to turn them back.  A dot product of octets is a sum of products of small integers, which a computer does very quickly, and multiplying it by both vectors' scales gives back nearly the dot product of the originals.  This is four times smaller.
* **Bits.**  Keep only each number's sign, as one bit.  Two vectors' bits differ where a random hyperplane, one for each position, separates them, if the vectors' own numbers are like random projections, which random indexing's are; so, by Charikar's result from Stage 5, if a share *h* of their bits differ, their angle is about *h*π, and their cosine about cos(*h*π).  Counting differing bits is an exclusive or and a count of the ones, which Common Lisp does on integers of any size with `logxor` and `logcount`.  This is thirty-two times smaller.

Bits lose more than octets, and there's a classic way of getting some of it back: look roughly at everything, by bits, keep the best few hundred, and look at those carefully, by the full vectors, which only have to be fetched for a few hundred.  It's called *reranking*, and it's also how a search by a vector database's index is often followed by an exact one.

You'll measure each, by Stage 4's method, on Stage 4's test set, pair by pair with the recommender that Stage 4 chose.

### In the File

Add `(:file "smaller")` after `(:file "update")`, in both systems in `pete.asd`, and the new exports:

```lisp
   #:missing-from
   ;; Smaller numbers
   #:make-small-atlas
   #:quantize
   #:sign-bits
   #:small-nearest
   #:rerank
   #:small-guesser
   #:memory-needed))
```

Create `src/smaller.lisp`.  A small atlas keeps each library's octets, as a vector of `(signed-byte 8)`, with its scale, and its bits, as an integer, beside the atlas that it was made from, whose names and popularity it uses.  `rerank` finds its candidates by bits and judges them by the full vectors.

```lisp
;;;; src/smaller.lisp

(in-package #:pete)

;;; Smaller numbers: an octet a number, and then a bit

(defstruct (small-atlas (:constructor %make-small-atlas))
  "An atlas's vectors, each as octets, one a number, with the scale that turns them back into numbers, and as bits, one a number, set where the number is positive."
  atlas octets scales bits)

(defun quantize (vector)
  "Return VECTOR as a vector of signed octets, each a number scaled so that the largest is 127, and the scale."
  (let* ((largest (reduce #'max vector :key #'abs))
         (scale (if (zerop largest) 1.0 (/ largest 127)))
         (octets (make-array (length vector) :element-type '(signed-byte 8))))
    (dotimes (i (length vector) (values octets scale))
      (setf (aref octets i) (round (aref vector i) scale)))))

(defun sign-bits (vector)
  "Return VECTOR as an integer with a bit for each number, set when the number is positive."
  (let ((bits 0))
    (dotimes (i (length vector) bits)
      (when (plusp (aref vector i))
        (setf bits (logior bits (ash 1 i)))))))

(defun octet-dot (a b)
  "Return the dot product of two vectors of signed octets, in whole numbers."
  (declare (type (simple-array (signed-byte 8) (*)) a b) (optimize speed))
  (let ((sum 0))
    (declare (type fixnum sum))
    (dotimes (i (length a) sum)
      (incf sum (* (aref a i) (aref b i))))))

(defun make-small-atlas (atlas)
  "Return ATLAS's vectors as octets and as bits."
  (let* ((n (length (atlas-names atlas)))
         (small (%make-small-atlas :atlas atlas :octets (make-array n) :scales (make-array n)
                                   :bits (make-array n))))
    (dotimes (row n small)
      (multiple-value-bind (octets scale) (quantize (aref (atlas-rows atlas) row))
        (setf (aref (small-atlas-octets small) row) octets
              (aref (small-atlas-scales small) row) scale
              (aref (small-atlas-bits small) row) (sign-bits (aref (atlas-rows atlas) row)))))))

(defun small-nearest (small query k &key (exclude '()) (kind :octets) (boost 0))
  "Return the names of the K libraries nearest QUERY by KIND of vector, with BOOST for popularity: :OCTETS, by the dot product of the octets, scaled back, or :BITS, by the cosine that the share of bits that differ stands for.  A share h of differing bits means an angle of about h times pi, as Moses Charikar showed for the signs of random projections, which is what these vectors' numbers are.  Libraries named in EXCLUDE are passed over."
  (multiple-value-bind (query-octets query-scale) (quantize query)
    (let ((atlas (small-atlas-atlas small))
          (query-bits (sign-bits query))
          (dimensions (length query))
          (best '()))
      (loop for name across (atlas-names atlas)
            for row from 0
            unless (member name exclude :test #'string=)
              do (let ((score (ecase kind
                                (:octets (* (octet-dot query-octets (aref (small-atlas-octets small) row))
                                            query-scale
                                            (aref (small-atlas-scales small) row)))
                                (:bits (cos (* pi (/ (logcount (logxor query-bits
                                                                       (aref (small-atlas-bits small) row)))
                                                     dimensions)))))))
                   (setf best (keep-best best (+ score (* boost (log (aref (atlas-popularity atlas) row))))
                                         name k))))
      (mapcar #'cdr best))))

(defun rerank (small query k candidates &key (exclude '()) (boost 0))
  "Return the names of the K best libraries for QUERY, looking roughly at all of them by their bits, and then carefully, by their full vectors, at the best CANDIDATES."
  (let ((atlas (small-atlas-atlas small))
        (best '()))
    (dolist (name (small-nearest small query candidates :exclude exclude :kind :bits :boost boost))
      (let ((row (gethash name (atlas-row-of atlas))))
        (setf best (keep-best best (+ (dot query (aref (atlas-rows atlas) row))
                                      (* boost (log (aref (atlas-popularity atlas) row))))
                              name k))))
    (mapcar #'cdr best)))

(defun small-guesser (small &key (kind :octets) (boost 0.02) candidates)
  "Return a function that guesses ten libraries from the ones it's given, as Stage 4's guessers do, by KIND of small vector, or by bits and then full vectors for the best CANDIDATES when that's given."
  (lambda (known)
    (let ((query (query-for (small-atlas-atlas small) known)))
      (if candidates
          (rerank small query 10 candidates :exclude known :boost boost)
          (small-nearest small query 10 :exclude known :kind kind :boost boost)))))

(defun memory-needed (count dimensions)
  "Return how many gigabytes COUNT vectors of DIMENSIONS numbers take, as single floats, as octets and as bits, not counting the index."
  (flet ((gigabytes (octets-each) (/ (* count octets-each) 1e9)))
    (list :floats (gigabytes (* 4 dimensions))
          :octets (gigabytes dimensions)
          :bits (gigabytes (/ dimensions 8)))))
```

Create `tests/smaller.lisp`:

```lisp
;;;; tests/smaller.lisp

(in-package #:pete/tests)

(def-suite smaller :in pete :description "Octets and bits.")

(in-suite smaller)

(test octets-keep-the-shape
  "Octets, scaled back, are within half a step of the numbers they stand for."
  (multiple-value-bind (octets scale) (quantize (pete::vec 0.5 -0.25 0.125))
    (is (= 127 (aref octets 0)))
    (is (< (abs (- -0.25 (* scale (aref octets 1)))) (/ scale 2)))))

(test bits-are-signs
  "A bit is set for each positive number."
  (is (= #b101 (sign-bits (pete::vec 1 -1 2)))))

(test memory-is-arithmetic
  "A million vectors of 1,024 numbers take 4.096 gigabytes as floats, and an eighth of a gigabyte as bits."
  (is (equal '(:floats 4.096 :octets 1.024 :bits 0.128) (memory-needed 1000000 1024))))
```

### In the REPL

Quantize a short vector, and take its bits; make Stage 4's split, atlas and test cases again, from the same seeds; make them small; find the hit rate of the full vectors, of the octets, of the bits, and of the bits reranked, and compare each with the full vectors, pair by pair; work out what a hundred million vectors of 2,048 numbers would need; and run the tests:

```lisp
(ql:quickload "pete")

(in-package :pete)

(quantize (vec 0.5 -0.25 0.125 0.01))

(sign-bits (vec 0.5 -0.25 0.125 0.01))

(defparameter *index* (read-index))

(defparameter *build* nil)

(defparameter *tune* nil)

(defparameter *test* nil)

(progn
  (multiple-value-setq (*build* *tune* *test*) (split-projects *index*))
  (length *test*))

(defparameter *atlas*
  (make-atlas *index* :projects (concatenate 'vector *build* *tune*)
                      :dimensions 2048 :weighting #'uniform-weight))

(defparameter *final* (hidden-cases *index* *test* *atlas*))

(defparameter *small* (make-small-atlas *atlas*))

(defparameter *ours* (hits (vector-guesser *atlas* :boost 0.02) *final*))

(defparameter *octets* (hits (small-guesser *small*) *final*))

(defparameter *bits* (hits (small-guesser *small* :kind :bits) *final*))

(defparameter *both* (hits (small-guesser *small* :candidates 100) *final*))

(mapcar (lambda (hits) (float (hit-rate hits))) (list *ours* *octets* *bits* *both*))

(paired-difference *octets* *ours*)

(paired-difference *bits* *ours*)

(paired-difference *both* *ours*)

(memory-needed 100000000 2048)

(in-package :cl-user)

(asdf:test-system "pete")
```

### What You Should See

```
* (ql:quickload "pete")
To load "pete":
  Load 1 ASDF system:
    pete
; Loading "pete"
[package pete]........
("pete")

* (in-package :pete)
#<PACKAGE "PETE">

* (quantize (vec 0.5 -0.25 0.125 0.01))
#(127 -64 32 3)
0.003937008

* (sign-bits (vec 0.5 -0.25 0.125 0.01))
13

* (defparameter *index* (read-index))
*INDEX*

* (defparameter *build* nil)
*BUILD*

* (defparameter *tune* nil)
*TUNE*

* (defparameter *test* nil)
*TEST*

* (progn
    (multiple-value-setq (*build* *tune* *test*) (split-projects *index*))
    (length *test*))
489

* (defparameter *atlas*
    (make-atlas *index* :projects (concatenate 'vector *build* *tune*)
                        :dimensions 2048 :weighting #'uniform-weight))
*ATLAS*

* (defparameter *final* (hidden-cases *index* *test* *atlas*))
*FINAL*

* (defparameter *small* (make-small-atlas *atlas*))
*SMALL*

* (defparameter *ours* (hits (vector-guesser *atlas* :boost 0.02) *final*))
*OURS*

* (defparameter *octets* (hits (small-guesser *small*) *final*))
*OCTETS*

* (defparameter *bits* (hits (small-guesser *small* :kind :bits) *final*))
*BITS*

* (defparameter *both* (hits (small-guesser *small* :candidates 100) *final*))
*BOTH*

* (mapcar (lambda (hits) (float (hit-rate hits))) (list *ours* *octets* *bits* *both*))
(0.52879584 0.52879584 0.4712042 0.5235602)

* (paired-difference *octets* *ours*)
0
0
0

* (paired-difference *bits* *ours*)
-11/191
-18/191
-5/191

* (paired-difference *both* *ours*)
-1/191
-3/191
0

* (memory-needed 100000000 2048)
(:FLOATS 819.2 :OCTETS 204.8 :BITS 25.6)

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">

* (asdf:test-system "pete")

Running test suite PETE
 Running test suite INDEX
  Running test PROJECTS-NOT-SYSTEMS ..
  Running test USERS-ARE-COUNTED ..
  Running test UNKNOWN-SYSTEMS-ARE-IGNORED .
  Running test TESTS-ARE-LEFT-OUT ..
 Running test suite INDEX
 Running test suite VECTORS
  Running test COSINES-OF-KNOWN-ANGLES ...
  Running test SIGNATURES-REPEAT ..
  Running test SIGNATURES-ARE-NEARLY-ORTHOGONAL .
  Running test ATLASES-HOLD-EVERY-LIBRARY ..
 Running test suite VECTORS
 Running test suite NEAREST
  Running test NEAREST-AGREES-WITH-SORTING .
  Running test LIKE-LEAVES-ITSELF-OUT .
  Running test FILTERING-FIRST-KEEPS-K ..
 Running test suite NEAREST
 Running test suite EVALUATE
  Running test SPLITS-COVER-EVERY-PROJECT-ONCE ..
  Running test HIT-RATES-COUNT-HITS ..
  Running test IDENTICAL-GUESSERS-DIFFER-BY-NOTHING ...
 Running test suite EVALUATE
 Running test suite APPROXIMATE
  Running test RECALL-COUNTS-WHAT-WAS-FOUND .
  Running test GRAPH-SEARCH-FINDS-MOST-NEIGHBOURS .
  Running test HYPERPLANES-WITH-FEW-BITS-FIND-NEARLY-EVERYTHING .
 Running test suite APPROXIMATE
 Running test suite DATABASE
  Running test VECTOR-LITERALS .
  Running test WIDE-VECTORS-ARE-HALF-PRECISION ..
 Running test suite DATABASE
 Running test suite QUERY
  Running test QUERIES-BECOME-SQL ..
  Running test IMPOSSIBLE-QUERIES-ARE-REFUSED ...
 Running test suite QUERY
 Running test suite UPDATE
  Running test UPDATING-EQUALS-STARTING-OVER ..
  Running test NOTHING-CHANGES-NOTHING .
 Running test suite UPDATE
 Running test suite SMALLER
  Running test OCTETS-KEEP-THE-SHAPE ..
  Running test BITS-ARE-SIGNS .
  Running test MEMORY-IS-ARITHMETIC .
 Running test suite SMALLER
 Did 44 checks.
    Pass: 44 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The vector's largest number, 0.5, became 127, and the scale, 1/254, turns them back: -64 is -0.252, where the original was -0.25, and 0.01 became 3, which is 0.0118.  Its bits are 1101, read from the right: positive, negative, positive and positive.

On the 191 hidden dependencies, the octets find exactly what the full vectors find, case for case, so the paired difference is zero, with an interval of zero: rounding to one part in 127 never changed whether the hidden library was among the ten.  Bits find the hidden library 47.1% of the time, 5.8 points less, between 2.6 and 9.4 points, which is a real loss, and small.  Reranking the best hundred by bits with the full vectors gets back all but one case, on balance, at 52.4%, half a point behind, between 1.6 points behind and none.

A hundred million vectors of 2,048 numbers need 819 gigabytes as single floats, 205 as octets, and 26 as bits, which fits in the memory of one large server.  That's the arithmetic behind every vector database's quantization: keep the bits in memory for the rough look, the full vectors on disk for the careful one, and lose almost nothing.  pgvector does the same with its `bit` type, and the `binary_quantize` function, which is what its message in Stage 6 meant by binary quantization; TODO(verify): doing this Extra Credit Project's reranking in SQL, with an HNSW index on the bits and an exact comparison of the best hundred, wasn't run.

<ul class="pager">
  <li class="previous"><a href="/book/3-11-03-petronius/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-11-05-what-it-says/">Next &raquo;</a><li>
</ul>
