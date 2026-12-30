<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-28-00-ffi/">Extra Credit: Write a Foreign Function Interface</a></li>
  <li class="active">Wrapping Special Functions</li>
</ol>

## Exercise 2.28.7

# Wrapping Special Functions


A binding has two layers.  The lower layer is the foreign one: `defcfun`s that say exactly what each C function takes and returns, internal to the package, with `%` names, and no opinions.  The upper layer is the Lisp one: the functions users of the binding call, which take Lisp's arguments, accept any real number where C wants a `double`, return Lisp values, and signal Lisp conditions.  Keeping them apart means the foreign layer can be checked against the header line by line, and the Lisp layer can be designed as a Lisp interface, without either getting in the other's way.

GSL's special functions all follow the same pattern in their `_e` forms, a status and a `gsl_sf_result`, so one helper, `call-with-result`, does the common work for each of them: allocate the result, call, check the status, and return the value and its error estimate as two values.  The Lisp functions are then one line each.  `elliptic-k` is the complete elliptic integral of the first kind, which takes a precision mode as well, the `+prec-double+` grovelled in Exercise 2.28.4; Exercise 2.28.16 uses it to time a pendulum.

Create `functions.lisp`:

```lisp
(in-package :little-gsl)

(cffi:defcfun ("gsl_sf_bessel_J0_e" %bessel-j0-e) status
  "Compute J0(X) into RESULT."
  (x :double)
  (result (:pointer (:struct sf-result))))

(cffi:defcfun ("gsl_sf_lngamma_e" %lngamma-e) status
  "Compute the logarithm of the absolute value of the gamma function at X into RESULT."
  (x :double)
  (result (:pointer (:struct sf-result))))

(cffi:defcfun ("gsl_sf_ellint_Kcomp_e" %ellint-kcomp-e) status
  "Compute the complete elliptic integral of the first kind at K, to precision MODE, into RESULT."
  (k :double)
  (mode :unsigned-int)
  (result (:pointer (:struct sf-result))))

(defun call-with-result (function &rest arguments)
  "Call FUNCTION with ARGUMENTS and a fresh gsl_sf_result, check its status, and return the result's value and error estimate."
  (cffi:with-foreign-object (result '(:struct sf-result))
    (check-status (apply function (append arguments (list result))))
    (cffi:with-foreign-slots ((val err) result (:struct sf-result))
      (values val err))))

(defun bessel-j0 (x)
  "Return J0(X), the regular cylindrical Bessel function of order zero, and an estimate of its absolute error."
  (call-with-result #'%bessel-j0-e (float x 1d0)))

(defun log-gamma (x)
  "Return the logarithm of the absolute value of the gamma function at X, and an estimate of its absolute error."
  (call-with-result #'%lngamma-e (float x 1d0)))

(defun elliptic-k (k)
  "Return K(K), the complete elliptic integral of the first kind, to double precision, and an estimate of its absolute error."
  (call-with-result #'%ellint-kcomp-e (float k 1d0) +prec-double+))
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
               (:file "functions")))
```

Add to the exports in `package.lisp`:

```lisp
#:log-gamma #:elliptic-k
```

### In the REPL

```lisp
(ql:quickload "little-gsl" :silent t)

(little-gsl:bessel-j0 5)

(little-gsl:bessel-j0 1/2)

(little-gsl:log-gamma 10)

(exp (little-gsl:log-gamma 10))

(little-gsl:elliptic-k 0)

(/ pi 2)

(little-gsl:elliptic-k 1)

(little-gsl:bessel-j0 "five")
```

### What You Should See

```lisp
* (ql:quickload "little-gsl" :silent t)
("little-gsl")

* (little-gsl:bessel-j0 5)
-0.17759677131433826d0
1.9302109579684196d-16

* (little-gsl:bessel-j0 1/2)
0.9384698072408129d0
7.330848643477254d-16

* (little-gsl:log-gamma 10)
12.801827480081476d0
1.4744979113300178d-14

* (exp (little-gsl:log-gamma 10))
362880.0000000024d0

* (little-gsl:elliptic-k 0)
1.5707963267948966d0
4.598091522633788d-16

* (/ pi 2)
1.5707963267948966d0

* (little-gsl:elliptic-k 1)
;; Error (ERROR): GSL error :EDOM: domain error (ellint.c:505)

* (little-gsl:bessel-j0 "five")
;; Error (TYPE-ERROR): The value "five" is not of type REAL
```

The Lisp layer takes an integer, a ratio, or a float, and returns two values, the answer and GSL's error estimate, so a caller who only wants the answer gets it as the primary value without asking.  The gamma function at 10 is 9!, or 362880, and the exponential of its logarithm comes back as 362880.0000000024: the logarithm's error estimate, about 1.5 × 10<sup>-14</sup>, is a relative error once `exp` undoes it, and a few billionths of 362880 is what that comes to.  `K(0)` is π/2, exactly as far as double-floats go.

`K(1)` is infinite, which GSL reports as a domain error, and `bessel-j0` was given a string, which `float` refused before C was ever involved: the type error is Lisp's own, with Lisp's own message, which is what a Lisp interface should give.

<ul class="pager">
  <li class="previous"><a href="/book/2-28-06-conditions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-28-08-arrays/">Next &raquo;</a><li>
</ul>
