<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> This was Exercise 3.11.19 of Vector Databases, before the chapter was recast as a Case Study and Project (<code>3-11-00-vector-databases.md</code>), where its material goes to Extra Credit Project 3.11.4. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">Quantization</li>
</ol>

## Extra Credit Exercise 3.11.19

# Quantization


A single-float takes four bytes.  *Scalar quantization* stores each number of a vector in one byte instead, by mapping the range the numbers take, from the smallest to the largest, onto the integers from 0 to 255, and rounding: four times less memory, at the cost of some precision.  Distances between quantized vectors are distances between rounded vectors, so they're a little wrong, and a search on them can rank neighbours that are nearly tied in the wrong order.  How much that matters is, again, a question of recall.

The quantizer learns the range from the data, one minimum and one maximum for all dimensions, and turns vectors into byte vectors of type `(unsigned-byte 8)`, from Chapter 1.7, and back.  Searching compares the decoded vectors, which is simple; real systems compute distances on the bytes directly, which is faster still.

Add to the end of `ann.lisp`:

```lisp
(defclass quantizer ()
  ((low :initarg :low :reader quantizer-low :documentation "The smallest number the quantizer represents.")
   (high :initarg :high :reader quantizer-high :documentation "The largest number the quantizer represents."))
  (:documentation "A scalar quantizer, mapping numbers from LOW to HIGH onto the integers from 0 to 255."))

(defun make-quantizer (vectors)
  "Return a quantizer for the range of the numbers in VECTORS."
  (make-instance 'quantizer
                 :low (reduce #'min (mapcar (lambda (v) (reduce #'min v)) vectors))
                 :high (reduce #'max (mapcar (lambda (v) (reduce #'max v)) vectors))))

(defun quantize (quantizer vector)
  "Return VECTOR as a vector of bytes, by QUANTIZER."
  (let ((low (quantizer-low quantizer)) (high (quantizer-high quantizer)))
    (map '(simple-array (unsigned-byte 8) (*))
         (lambda (x) (max 0 (min 255 (round (* 255 (/ (- x low) (- high low)))))))
         vector)))

(defun dequantize (quantizer bytes)
  "Return the vector of numbers that BYTES stand for, by QUANTIZER."
  (let ((low (quantizer-low quantizer)) (high (quantizer-high quantizer)))
    (map 'simple-vector (lambda (b) (+ low (* (- high low) (/ b 255.0)))) bytes)))
```

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "vectors.lisp")

(load "ann.lisp")

(defparameter *data* (clustered-vectors 2000 16 20 0.3))

(defparameter *quantizer* (make-quantizer *data*))

(list (quantizer-low *quantizer*) (quantizer-high *quantizer*))

(quantize *quantizer* (first *data*))

(let ((v (first *data*)))
  (euclidean-distance v (dequantize *quantizer* (quantize *quantizer* v))))

(defparameter *decoded* (mapcar (lambda (v) (dequantize *quantizer* (quantize *quantizer* v))) *data*))

(let ((total 0))
  (dotimes (q 20 (float (/ total 20)))
    (let* ((query (map 'simple-vector (lambda (x) (+ x (* 0.1 (random-unit)))) (nth (* q 100) *data*)))
           (exact (mapcar #'car (nearest query (loop for i below 2000 collect i) 10 :key (lambda (i) (nth i *data*)))))
           (found (mapcar #'car (nearest query (loop for i below 2000 collect i) 10 :key (lambda (i) (nth i *decoded*))))))
      (incf total (recall found exact)))))

(list (* 2000 16 4) (* 2000 16 1))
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

* (defparameter *quantizer* (make-quantizer *data*))
*QUANTIZER*

* (list (quantizer-low *quantizer*) (quantizer-high *quantizer*))
(-1.2988765 1.2848493)

* (quantize *quantizer* (first *data*))
#(64 96 80 180 74 166 140 39 75 76 122 188 127 98 187 174)

* (let ((v (first *data*)))
    (euclidean-distance v (dequantize *quantizer* (quantize *quantizer* v))))
0.0118481275

* (defparameter *decoded* (mapcar (lambda (v) (dequantize *quantizer* (quantize *quantizer* v))) *data*))
*DECODED*

* (let ((total 0))
    (dotimes (q 20 (float (/ total 20)))
      (let* ((query (map 'simple-vector (lambda (x) (+ x (* 0.1 (random-unit)))) (nth (* q 100) *data*)))
             (exact (mapcar #'car (nearest query (loop for i below 2000 collect i) 10 :key (lambda (i) (nth i *data*)))))
             (found (mapcar #'car (nearest query (loop for i below 2000 collect i) 10 :key (lambda (i) (nth i *decoded*))))))
        (incf total (recall found exact)))))
0.995

* (list (* 2000 16 4) (* 2000 16 1))
(128000 32000)
```

The data's numbers run from a little below -1 to a little above 1, and each quantized vector is sixteen bytes.  Decoding one and measuring how far it moved gives a small distance, the rounding error, about a hundredth of the range in each dimension.  Searching the decoded vectors found nearly all the true neighbours, over twenty queries, with a quarter of the memory: 32,000 bytes instead of 128,000.

Systems push this much further.  *Product quantization* splits each vector into pieces and replaces each piece with the number of the nearest of a few hundred learned centres, storing a vector of hundreds of dimensions in a few dozen bytes; binary quantization keeps one bit per dimension, its sign, and uses the fast count of differing bits as a first, rough distance, rechecking the best candidates with the full vectors.  Every one of them trades precision for memory, and measures the trade with recall.

<ul class="pager">
  <li class="previous"><a href="/book/3-XX-18-costs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-XX-20-hybrid/">Next &raquo;</a><li>
</ul>
