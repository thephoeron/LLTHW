<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-28-00-ffi/">Extra Credit: Write a Foreign Function Interface</a></li>
  <li class="active">Arrays Without Copying</li>
</ol>

## Exercise 2.28.8

# Arrays Without Copying


Many of GSL's functions take arrays of `double`s: a pointer to the first element, a *stride*, the distance in elements from one element to the next, and a count.  Copying a Lisp vector into foreign memory before each call, and back afterwards, would work, but a Lisp vector specialized to `double-float` already holds its elements as C does, one 8-octet `double` after another, so there's nothing to convert.  `cffi:with-pointer-to-vector-data` gives C a pointer to a specialized vector's own data, for the duration of a form, and keeps the garbage collector from moving the vector meanwhile, which is called *pinning* it: a collector that moved it in the middle of the call would leave C reading memory that had been reused.

Only *specialized* vectors can be passed this way.  A simple vector of type `t`, like the one `#(1d0 2d0)` reads as, holds references to boxed Lisp objects, not `double`s, and its contents mean nothing to C.  So the Lisp layer checks its arguments with a type, `double-vector`, and gives you `doubles` to make one from any sequence of reals.

`gsl_sort` sorts its array in place, so its Lisp function, `nsort-doubles`, says so in its name, after Lisp's `nreverse`.

Create `arrays.lisp`:

```lisp
(in-package :little-gsl)

(deftype double-vector ()
  "A simple vector of double-floats, laid out as C's array of doubles."
  '(simple-array double-float (*)))

(defun doubles (sequence)
  "Return a fresh double-vector of the reals in SEQUENCE, converted to double-floats."
  (map 'double-vector (lambda (x) (float x 1d0)) sequence))

(cffi:defcfun ("gsl_stats_mean" %mean) :double
  "Return the mean of N doubles in DATA, STRIDE apart."
  (data :pointer)
  (stride :size)
  (n :size))

(cffi:defcfun ("gsl_stats_sd" %standard-deviation) :double
  "Return the sample standard deviation of N doubles in DATA, STRIDE apart."
  (data :pointer)
  (stride :size)
  (n :size))

(cffi:defcfun ("gsl_sort" %sort) :void
  "Sort N doubles in DATA, STRIDE apart, in place, into ascending order."
  (data :pointer)
  (stride :size)
  (n :size))

(defun mean (data)
  "Return the mean of DATA, a double-vector."
  (check-type data double-vector)
  (cffi:with-pointer-to-vector-data (pointer data)
    (%mean pointer 1 (length data))))

(defun standard-deviation (data)
  "Return the sample standard deviation of DATA, a double-vector."
  (check-type data double-vector)
  (cffi:with-pointer-to-vector-data (pointer data)
    (%standard-deviation pointer 1 (length data))))

(defun nsort-doubles (data)
  "Sort DATA, a double-vector, in place into ascending order, and return it."
  (check-type data double-vector)
  (cffi:with-pointer-to-vector-data (pointer data)
    (%sort pointer 1 (length data)))
  data)
```

Replace `"little-gsl"` in `little-gsl.asd` with:

```lisp
(defsystem "little-gsl"
  :description "A small binding to the GNU Scientific Library, written by hand with CFFI."
  :author "You"
  :license "MIT"
  :version "0.1.0"
  :defsystem-depends-on ("cffi-grovel")
  :depends-on ("cffi")
  :serial t
  :components ((:file "package")
               (:file "library")
               (:cffi-grovel-file "grovel")
               (:file "errors")
               (:file "functions")
               (:file "arrays")))
```

Add to the exports in `package.lisp`:

```lisp
#:double-vector #:doubles #:mean #:standard-deviation #:nsort-doubles
```

### In the REPL

```lisp
(ql:quickload "little-gsl" :silent t)

(defparameter *heights* (little-gsl:doubles '(171 162 180 175 168 159 183 177)))

*heights*

(little-gsl:mean *heights*)

(little-gsl:standard-deviation *heights*)

(little-gsl:nsort-doubles *heights*)

*heights*

(cffi:with-pointer-to-vector-data (pointer *heights*)
  (little-gsl::%mean pointer 2 4))

(little-gsl:mean #(1d0 2d0 3d0))
```

### What You Should See

```lisp
* (ql:quickload "little-gsl" :silent t)
("little-gsl")

* (defparameter *heights* (little-gsl:doubles '(171 162 180 175 168 159 183 177)))
*HEIGHTS*

* *heights*
#(171.0d0 162.0d0 180.0d0 175.0d0 168.0d0 159.0d0 183.0d0 177.0d0)

* (little-gsl:mean *heights*)
171.875d0

* (little-gsl:standard-deviation *heights*)
8.492643875731515d0

* (little-gsl:nsort-doubles *heights*)
#(159.0d0 162.0d0 168.0d0 171.0d0 175.0d0 177.0d0 180.0d0 183.0d0)

* *heights*
#(159.0d0 162.0d0 168.0d0 171.0d0 175.0d0 177.0d0 180.0d0 183.0d0)

* (cffi:with-pointer-to-vector-data (pointer *heights*)
    (little-gsl::%mean pointer 2 4))
170.5d0

* (little-gsl:mean #(1d0 2d0 3d0))
;; Error (TYPE-ERROR): The value of LITTLE-GSL::DATA is #(1.0d0 2.0d0 3.0d0), which is not of type (SIMPLE-ARRAY DOUBLE-FLOAT (*)).
```

GSL read the heights where Lisp keeps them: the mean is 171.875, and the standard deviation about 8.5.  Sorting changed the vector itself, since C wrote into the same memory Lisp reads from, and the vector printed afterwards is sorted.

A stride of 2 with a count of 4 told GSL to take every other element, the first, third, fifth and seventh of the sorted heights, 159, 168, 175 and 180, whose mean is 170.5.  Strides are how GSL works on a column of a matrix, or one channel of interleaved data, without copying it out.

The literal `#(1d0 2d0 3d0)` holds double-floats, but in a simple vector of type `t`, and `check-type` refused it, before C could read three Lisp references as though they were `double`s.  Without that check, the result would have been nonsense, or a crash.

<ul class="pager">
  <li class="previous"><a href="/book/2-28-07-wrapping/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-28-09-blas/">Next &raquo;</a><li>
</ul>
