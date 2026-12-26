<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-28-00-ffi/">Extra Credit: Write a Foreign Function Interface</a></li>
  <li class="active">Testing the Binding</li>
</ol>

## Exercise 2.28.15

# Testing the Binding


A binding's tests check two things at once: that the Lisp layer behaves as designed, and that the foreign layer agrees with the library, so that a new release of GSL, or a different platform, that breaks a declaration breaks a test too.  The best values to test against are ones known independently of GSL: J0(0) is exactly 1, 9! is 362880, K(0) is π/2, the integral of sine over half a period is 2, and the first zero of J0 is tabulated to more digits than a double-float holds.  Floating-point results are compared within a tolerance, relative to the size of the expected value, since that's how GSL states its own accuracy.

The tests are a second system, `little-gsl/tests`, in the same `.asd` file, with FiveAM, so that loading the binding doesn't load a test framework too; the binding's own system says, with `:in-order-to`, that testing it means testing the tests system, so `asdf:test-system` runs them.  The tests also check the binding's promises about failure: errors signal `gsl-error`, wrong arguments signal Lisp's own errors, `gsl-call`'s mistakes are found at expansion, and nothing is left allocated afterwards.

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
               (:file "arrays")
               (:file "resources")
               (:file "integration")
               (:file "language"))
  :in-order-to ((test-op (test-op "little-gsl/tests"))))
```

Add to the end of `little-gsl.asd`:

```lisp
(defsystem "little-gsl/tests"
  :description "Tests for little-gsl, against values known independently of GSL."
  :author "You"
  :license "MIT"
  :depends-on ("little-gsl" "fiveam")
  :components ((:file "tests"))
  :perform (test-op (operation component)
             (uiop:symbol-call :fiveam :run! (uiop:find-symbol* :little-gsl :little-gsl/tests))))
```

Create `tests.lisp`:

```lisp
(defpackage :little-gsl/tests
  (:use :cl :little-gsl :fiveam)
  (:documentation "Tests for little-gsl."))

(in-package :little-gsl/tests)

(def-suite little-gsl
  :description "Tests for little-gsl, against values known independently of GSL.")

(in-suite little-gsl)

(defun close-to (expected actual &optional (tolerance 1d-12))
  "Return true if ACTUAL is within TOLERANCE of EXPECTED, relative to EXPECTED's size when that's over 1."
  (<= (abs (- expected actual)) (* tolerance (max 1 (abs expected)))))

(test special-functions
  (is (= 1d0 (bessel-j0 0)))
  (is (close-to -0.17759677131433830d0 (bessel-j0 5)))
  (is (close-to (log 362880d0) (log-gamma 10)))
  (is (close-to (/ pi 2) (elliptic-k 0))))

(test errors
  (signals gsl-error (log-gamma -1))
  (is (eq :edom (handler-case (log-gamma -1)
                  (gsl-error (condition) (gsl-error-status condition)))))
  (signals gsl-error (elliptic-k 1))
  (signals type-error (bessel-j0 "five")))

(test arrays
  (let ((data (doubles '(3 1 2))))
    (is (= 2d0 (mean data)))
    (is (= 1d0 (standard-deviation data)))
    (is (equalp #(1d0 2d0 3d0) (nsort-doubles data))))
  (signals type-error (mean #(1d0 2d0)))
  (is (= 32d0 (dot (doubles '(1 2 3)) (doubles '(4 5 6)))))
  (is (equalp #2A((58d0 64d0) (139d0 154d0))
              (matrix-product (make-matrix 2 3 '((1 2 3) (4 5 6)))
                              (make-matrix 3 2 '((7 8) (9 10) (11 12)))))))

(test callbacks
  (is (close-to 2d0 (integrate #'sin 0 pi) 1d-10))
  (is (close-to -4d0 (integrate (lambda (x) (/ (log x) (sqrt x))) 0 1) 1d-8))
  (is (close-to 2.404825557695773d0 (find-root #'bessel-j0 2 3)))
  (signals gsl-error (find-root #'bessel-j0 0 1))
  (is (zerop little-gsl::*live-resources*)))

(test language
  (is (equal '(2 1d0 2d0)
             (multiple-value-list
              (gsl-call "gsl_poly_solve_quadratic" :int
                        (:double 1) (:double -3) (:double 2) (:out :double) (:out :double)))))
  (signals gsl-error (gsl-call "gsl_sf_lngamma_e" :status (:double -2) (:out :sf-result)))
  (signals gsl-call-error
    (macroexpand-1 '(gsl-call "gsl_sf_besel_J0_e" :status (:double 5) (:out :sf-result)))))
```

### In the REPL

```lisp
(asdf:load-asd (merge-pathnames "gsl/little-gsl.asd" (user-homedir-pathname)))

(ql:quickload '("little-gsl" "fiveam") :silent t)

(asdf:test-system "little-gsl")
```

### What You Should See

```lisp
* (asdf:load-asd (merge-pathnames "gsl/little-gsl.asd" (user-homedir-pathname)))
#<ASDF/FIND-SYSTEM:DEFINE-OP >
#<ASDF/PLAN:SEQUENTIAL-PLAN {120B09DDF3}>

* (ql:quickload '("little-gsl" "fiveam") :silent t)
("little-gsl" "fiveam")

* (asdf:test-system "little-gsl")
Running test suite LITTLE-GSL
 Running test SPECIAL-FUNCTIONS ....
 Running test ERRORS ....
 Running test ARRAYS ......
 Running test CALLBACKS .....
 Running test LANGUAGE ...
 Did 22 checks.
    Pass: 22 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

FiveAM ran each test and printed a dot for each check that passed: twenty-two checks, all passing, and the suite's summary.  `asdf:test-system` returns true when it has run the tests, whatever they found, so it's FiveAM's summary that says whether they passed, and a build that should stop when a test fails has to check FiveAM's results itself.

The expected value of J0(5) is written with more digits than Exercise 2.28.1 printed, -0.17759677131433830, from a table rather than from GSL, so the test would notice a binding that passed the wrong argument, or read the wrong slot, even if both answers looked plausible.

<ul class="pager">
  <li class="previous"><a href="/book/2-28-14-checking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-28-16-pendulum/">Next &raquo;</a><li>
</ul>
