<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Starting a Library</li>
</ol>

## Exercise 1.28.1

# Starting a Library

Everything that you write in this chapter will go into a single library, which you can load into any of your other projects by name, the same way that you made Kerrow Drop into a system in Exercise 1.15.12.  The library starts out with the functions from Exercises 1.27.5--1.27.8, exactly as you wrote them there.  They are slow, but each of them is simple enough that you can read it and be certain of what it does, which makes them a good place to start from, because every faster version that comes after them has to give the same answers.

That is what the tests are for.  Rather than checking a few examples that you thought of yourself, the tests use `5am:for-all` from Exercise 1.20.17 to try each function on hundreds of random numbers, and compare the answers with ones that you can trust, such as the built-in function `gcd`, or a copy of the simplest version of `primep`.

### In the File

In `~/quicklisp/local-projects/`, create a folder named `number-theory`.  In it, create `number-theory.asd`:

```lisp
(defsystem "number-theory"
  :description "Prime numbers, factorization, and modular arithmetic."
  :version "0.1.0"
  :license "MIT"
  :author "Your Name <you@example.org>"
  :serial t
  :components ((:file "package")
               (:file "modular")
               (:file "primes")
               (:file "factors")
               (:file "polynomials"))
  :in-order-to ((test-op (test-op "number-theory/tests"))))

(defsystem "number-theory/tests"
  :description "Tests for the number theory library."
  :version "0.1.0"
  :license "MIT"
  :author "Your Name <you@example.org>"
  :depends-on ("number-theory" "fiveam")
  :components ((:file "tests"))
  :perform (test-op (operation system)
             (unless (uiop:symbol-call :fiveam :run!
                                       (uiop:find-symbol* :all
                                                          :number-theory/tests))
               (error "The tests for the number theory library failed."))))
```

Create `package.lisp`:

```lisp
(defpackage :number-theory
  (:use :cl)
  (:export #:primep #:primes-below #:factorize #:euclid #:power-mod)
  (:documentation "Prime numbers, factorization, and modular arithmetic."))
```

Create `modular.lisp`:

```lisp
(in-package :number-theory)

(defun euclid (a b)
  "Return the greatest common divisor of A and B."
  (if (zerop b)
      (abs a)
      (euclid b (mod a b))))

(defun power-mod (base exponent modulus)
  "Return BASE raised to the power of EXPONENT, modulo MODULUS."
  (loop with result = (mod 1 modulus)
        repeat exponent
        do (setf result (mod (* result base) modulus))
        finally (return result)))
```

Create `primes.lisp`:

```lisp
(in-package :number-theory)

(defun primep (n)
  "Return true if the integer N is prime, by trial division."
  (and (> n 1)
       (loop for divisor from 2 to (isqrt n)
             never (zerop (mod n divisor)))))

(defun primes-below (limit)
  "Return a list of the primes below LIMIT, with the sieve of Eratosthenes."
  (let ((composite (make-array limit :element-type 'bit
                                     :initial-element 0)))
    (loop for n from 2 below limit
          when (zerop (bit composite n))
            collect n
            and do (loop for multiple from (* n n) below limit by n
                         do (setf (bit composite multiple) 1)))))
```

Create `factors.lisp`:

```lisp
(in-package :number-theory)

(defun factorize (n)
  "Return a list of the prime factors of N, from smallest to largest."
  (check-type n (integer 1))
  (loop with factors = '()
        with divisor = 2
        while (<= (* divisor divisor) n)
        do (if (zerop (mod n divisor))
               (setf factors (cons divisor factors)
                     n (/ n divisor))
               (incf divisor))
        finally (return (reverse (if (> n 1)
                                     (cons n factors)
                                     factors)))))
```

Create `polynomials.lisp`, which stays empty until Exercise 1.28.25:

```lisp
(in-package :number-theory)
```

Create `tests.lisp`:

```lisp
(defpackage :number-theory/tests
  (:use :cl :number-theory))

(in-package :number-theory/tests)

(5am:def-suite all
  :description "Tests for the number theory library.")

(5am:in-suite all)

(defun simple-primep (n)
  "Return true if N is prime, by dividing it by every number up to its root."
  (and (> n 1)
       (loop for divisor from 2 to (isqrt n)
             never (zerop (mod n divisor)))))

(5am:test primep-agrees
  "PRIMEP agrees with trial division"
  (5am:for-all ((n (5am:gen-integer :min -10 :max 1000000)))
    (5am:is (eq (simple-primep n) (primep n)))))

(5am:test primes-below-agrees
  "PRIMES-BELOW lists the primes below its limit"
  (5am:for-all ((limit (5am:gen-integer :min 0 :max 5000)))
    (5am:is (equal (loop for n below limit
                         when (simple-primep n) collect n)
                   (primes-below limit)))))

(5am:test factors-multiply-back
  "FACTORIZE returns primes that give back N"
  (5am:for-all ((n (5am:gen-integer :min 1 :max 10000000000)))
    (let ((factors (factorize n)))
      (5am:is (= n (reduce #'* factors)))
      (5am:is (every #'simple-primep factors))
      (5am:is (equal factors (sort (copy-list factors) #'<))))))

(5am:test euclid-agrees
  "EUCLID agrees with GCD"
  (5am:for-all ((a (5am:gen-integer :min 0 :max 1000000))
                (b (5am:gen-integer :min 0 :max 1000000)))
    (5am:is (= (gcd a b) (euclid a b)))))

(5am:test power-mod-agrees
  "POWER-MOD agrees with EXPT and MOD"
  (5am:for-all ((base (5am:gen-integer :min 0 :max 1000))
                (exponent (5am:gen-integer :min 0 :max 200))
                (modulus (5am:gen-integer :min 1 :max 1000)))
    (5am:is (= (mod (expt base exponent) modulus)
               (power-mod base exponent modulus)))))
```

### In the REPL

In a fresh Lisp session:

```lisp
(ql:register-local-projects)

(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(in-package :number-theory)

(factorize 600851475143)

(time (primep 1000000007))
```

### What You Should See

```lisp
* (ql:register-local-projects)
NIL

* (ql:quickload "number-theory/tests" :silent t)
("number-theory/tests")

* (asdf:test-system "number-theory")

Running test suite ALL
 Running test PRIMEP-AGREES .....................................................................................................
 Running test PRIMES-BELOW-AGREES .....................................................................................................
 Running test FACTORS-MULTIPLY-BACK .............................................................................................................................................................................................................................................................................................................
 Running test EUCLID-AGREES .....................................................................................................
 Running test POWER-MOD-AGREES .....................................................................................................
 Did 5 checks.
    Pass: 5 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (factorize 600851475143)
(71 839 1471 6857)

* (time (primep 1000000007))
Evaluation took:
  0.004 seconds of real time
  0.000243 seconds of total run time (0.000243 user, 0.000000 system)
  0.00% CPU
  323,144 processor cycles
  0 bytes consed

T
```

`ql:register-local-projects` tells Quicklisp to look for new systems in `local-projects`, which you only have to do once for each new folder.  Loading `number-theory/tests` loads the library as well, because the tests depend on it, along with FiveAM.

Each test checks one thing about one of the functions, and `5am:for-all` runs it on random numbers from the ranges that you gave `5am:gen-integer`, a hundred times over, which is FiveAM's default, and prints a dot for each run.  Passing every run isn't the same as being proven, but with five tests and hundreds of runs between them, it's very good evidence.  When a run fails, FiveAM shows you the numbers that it failed on, so you can try the function on them yourself in the REPL.

You might expect the tests to be pointless, since `simple-primep` and `primep` are the same function, and `gcd` does exactly what `euclid` does.  For now, they are.  Over the course of this chapter, you will be replacing each of these functions with one that is much faster and much more complicated, and the tests are what will tell you whether the new version still gives the same answers as the old one.

To show that 1000000007 is prime, `primep` divides it by nearly 32,000 numbers, which is quick enough, but the time grows with the square root of the number, and you can measure that for yourself in the next exercise.
<ul class="pager">
  <li class="previous"><a href="/book/1-28-00-number-theory/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-02-primes-revisited/">Next &raquo;</a><li>
</ul>
