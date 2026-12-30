<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-25-00-binary-octets-bits/">Binary Streams, Octet-Vectors, and Bit-Vectors</a></li>
  <li class="active">Bit-Vectors</li>
</ol>

## Exercise 1.25.6

# Bit-Vectors

When you have more than a handful of bits, and you want to get at them by number, a *bit-vector* is often easier to use than an integer.  You saw one in Exercise 1.7.3.  It's a vector that can hold only 0s and 1s, and Lisp packs them tightly, so a thousand of them take up hardly any room.

Miles keeps the calendar at the robot factory.  He has a bit for each day of a two-week holiday, and it's a 1 if somebody's in.

### In the REPL

```lisp
(defparameter *dan* #*11111001111100)

(defparameter *belle* #*01010000000001)

(bit *dan* 0)

(length *dan*)

(count 1 *dan*)

(position 0 *dan*)

(bit-and *dan* *belle*)

(bit-ior *dan* *belle*)

(bit-andc2 *belle* *dan*)

(bit-not *dan*)

(let ((plans (copy-seq *belle*)))
  (setf (bit plans 0) 1)
  plans)

(defun bits-to-integer (bits)
  "Return the integer that BITS spells out in binary."
  (reduce (lambda (total bit) (+ (* 2 total) bit)) bits))

(defun integer-to-bits (integer size)
  "Return the low SIZE bits of INTEGER, as a bit-vector."
  (let ((bits (make-array size :element-type 'bit)))
    (dotimes (index size bits)
      (setf (bit bits index) (ldb (byte 1 (- size index 1)) integer)))))

(bits-to-integer #*1010)

(integer-to-bits 10 8)

(bit-and #*1010 #*110)
```

### What You Should See

```lisp
* (defparameter *dan* #*11111001111100)
*DAN*

* (defparameter *belle* #*01010000000001)
*BELLE*

* (bit *dan* 0)
1

* (length *dan*)
14

* (count 1 *dan*)
10

* (position 0 *dan*)
5

* (bit-and *dan* *belle*)
#*01010000000000

* (bit-ior *dan* *belle*)
#*11111001111101

* (bit-andc2 *belle* *dan*)
#*00000000000001

* (bit-not *dan*)
#*00000110000011

* (let ((plans (copy-seq *belle*)))
    (setf (bit plans 0) 1)
    plans)
#*11010000000001

* (defun bits-to-integer (bits)
    "Return the integer that BITS spells out in binary."
    (reduce (lambda (total bit) (+ (* 2 total) bit)) bits))
BITS-TO-INTEGER

* (defun integer-to-bits (integer size)
    "Return the low SIZE bits of INTEGER, as a bit-vector."
    (let ((bits (make-array size :element-type 'bit)))
      (dotimes (index size bits)
        (setf (bit bits index) (ldb (byte 1 (- size index 1)) integer)))))
INTEGER-TO-BITS

* (bits-to-integer #*1010)
10

* (integer-to-bits 10 8)
#*00001010

* (bit-and #*1010 #*110)
;; Error (SIMPLE-ERROR): #*1010 and #*110 don't have the same dimensions.
```

A bit-vector is a sequence, so everything that you learned about sequences works: `length`, `count`, `position`, `reduce`, and all the rest.  `bit` is `aref` for bits.

It has its own family of logical functions, too, with the same names as the ones for integers, but with `bit-` in front.  `bit-and` tells you when Dan and Belle are both in.  `bit-andc2` tells you when Belle is there without Dan, which turns out to be worth knowing.

Be careful about which end is which.  In a bit-vector, element 0 is on the *left*, because that's how sequences are written.  In an integer, bit 0 is on the *right*.  `bits-to-integer` and `integer-to-bits` go from one to the other in the way that looks the same on paper, so `#*1010` becomes `#b1010`.  Somebody else's program may do it the other way around.

The last form is the counterexample.  The logical functions need two vectors of the same length.  An integer has no length to disagree about, so `logand` would never have complained.

<ul class="pager">
  <li class="previous"><a href="/book/1-25-05-signed/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-25-07-octet-vectors/">Next &raquo;</a><li>
</ul>
