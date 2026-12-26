<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Putting It All Together</li>
</ol>

## Exercise 1.28.30

# Putting It All Together

The library is nearly finished, and all that's left is to make it pleasant to use.  Its package has grown one export at a time, in the order that you wrote the functions, so the first job is to arrange the exports by topic, which also makes the package a short table of contents for anybody reading it.  The second is a function that brings everything together, `describe-number`, which tells you everything that the library can find out about a number.

`describe-number` needs the factors several times, for the totient, the Carmichael function and the divisors, and for a hard number, factorizing it once can take seconds.  So `prime-powers`, `totient` and `carmichael-lambda` now take what they need as optional arguments, with the old behaviour as the default, which keeps every existing call working, while letting `describe-number` factorize the number only once.

Finally, the version goes up to 1.0.0, which under Semantic Versioning promises that the exports won't change in a way that breaks code that uses them, until version 2.

### In the File

Replace `:number-theory` in `package.lisp` with:

```lisp
(defpackage :number-theory
  (:use :cl)
  (:export
   ;; Primes
   #:primep #:primes-below #:next-prime #:count-primes-below
   ;; Modular arithmetic
   #:euclid #:extended-gcd #:power-mod #:inverse-mod #:no-inverse
   #:no-inverse-number #:no-inverse-modulus #:chinese-remainder
   #:continued-fraction #:from-continued-fraction #:convergents
   #:euler-criterion #:jacobi #:sqrt-mod
   ;; Euler and Carmichael
   #:prime-powers #:totient #:carmichael-lambda #:multiplicative-order
   #:primitive-root #:carmichael-number-p
   ;; Factorization
   #:factorize #:table-factorize #:small-factors #:find-factor
   #:factor-not-found #:factor-not-found-number #:factor-not-found-methods
   #:use-method #:fermat-factor #:pollard-p-1 #:pollard-rho #:lenstra
   #:dixon #:quadratic-sieve #:curve-add #:curve-multiply
   #:divisors #:describe-number
   ;; Polynomials
   #:make-polynomial #:polynomial #:degree #:poly+ #:poly- #:poly-scale
   #:poly* #:poly-eval #:poly-string #:poly-divide #:poly-monic #:poly-gcd
   #:poly-roots #:poly-power-mod #:linear-factors #:interpolate)
  (:documentation "Prime numbers, factorization, and modular arithmetic."))
```

Replace `prime-powers` in `modular.lisp` with:

```lisp
(defun prime-powers (n &optional (factors (factorize n)))
  "Return an alist of each prime factor of N, and the power it's raised to.
FACTORS are the prime factors of N, from smallest to largest."
  (let ((powers '()))
    (dolist (prime factors (nreverse powers))
      (if (eql prime (car (first powers)))
          (incf (cdr (first powers)))
          (push (cons prime 1) powers)))))
```

Replace `totient` in `modular.lisp` with:

```lisp
(defun totient (n &optional (powers (prime-powers n)))
  "Return the number of integers from 1 to N with no factor in common with N.
POWERS are the prime powers of N, from PRIME-POWERS."
  (reduce #'* powers
          :key (lambda (power)
                 (destructuring-bind (prime . exponent) power
                   (* (expt prime (1- exponent)) (1- prime))))))
```

Replace `carmichael-lambda` in `modular.lisp` with:

```lisp
(defun carmichael-lambda (n &optional (powers (prime-powers n)))
  "Return the smallest exponent E that gives A to the power of E = 1 modulo N,
for every A with no factor in common with N.  POWERS are the prime powers
of N, from PRIME-POWERS."
  (reduce #'lcm powers
          :key (lambda (power)
                 (destructuring-bind (prime . exponent) power
                   (if (and (= prime 2) (>= exponent 3))
                       (expt 2 (- exponent 2))
                       (* (expt prime (1- exponent)) (1- prime)))))
          :initial-value 1))
```

Add to the end of `factors.lisp`:

```lisp
(defun divisors (n &optional (powers (prime-powers n)))
  "Return every positive divisor of N, from smallest to largest."
  (sort (reduce (lambda (divisors power)
                  (destructuring-bind (prime . exponent) power
                    (loop for divisor in divisors
                          append (loop for e from 0 to exponent
                                       collect (* divisor (expt prime e))))))
                powers
                :initial-value (list 1))
        #'<))

(defun describe-number (n &optional (stream *standard-output*))
  "Write everything that the library can find out about the integer N."
  (check-type n (integer 2))
  (if (primep n)
      (format stream "~&~D is prime.~%" n)
      (multiple-value-bind (factors methods) (factorize n)
        (let* ((powers (prime-powers n factors))
               (count (reduce #'* powers :key (lambda (power) (1+ (cdr power))))))
          (format stream "~&~D is composite.~%Factors: ~{~D~^ * ~}~%" n factors)
          (loop for (method factor) in methods
                do (format stream "  ~D was found by ~(~A~).~%" factor method))
          (format stream "Divisors: ~D~@[, which are ~{~D~^ ~}~]~%"
                  count (and (<= count 24) (divisors n powers)))
          (format stream "Euler's totient: ~D~%" (totient n powers))
          (format stream "Carmichael's function: ~D~%" (carmichael-lambda n powers))
          (when (carmichael-number-p n)
            (format stream "It's a Carmichael number.~%")))))
  (values))
```

Replace `"number-theory"` in `number-theory.asd` with:

```lisp
(defsystem "number-theory"
  :description "Prime numbers, factorization, and modular arithmetic."
  :version "1.0.0"
  :license "MIT"
  :author "Your Name <you@example.org>"
  :serial t
  :components ((:file "package")
               (:file "modular")
               (:file "primes")
               (:file "factors")
               (:file "polynomials"))
  :in-order-to ((test-op (test-op "number-theory/tests"))))
```

Replace `"number-theory/tests"` in `number-theory.asd` with:

```lisp
(defsystem "number-theory/tests"
  :description "Tests for the number theory library."
  :version "1.0.0"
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

Add to the end of `tests.lisp`:

```lisp
(5am:test divisors-divide
  "DIVISORS lists every divisor of N"
  (5am:for-all ((n (5am:gen-integer :min 1 :max 100000)))
    (5am:is (equal (loop for d from 1 to n
                         when (zerop (mod n d)) collect d)
                   (divisors n)))))
```

### In the REPL

```lisp
(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(in-package :cl-user)

(number-theory:describe-number 600851475143)

(number-theory:describe-number 561)

(number-theory:describe-number (1+ (expt 2 128)))

(number-theory:describe-number (next-prime (expt 10 50)))

(number-theory:describe-number (number-theory:next-prime (expt 10 50)))

(documentation 'number-theory:quadratic-sieve 'function)

(loop for symbol being the external-symbols of :number-theory
      count t)
```

### What You Should See

```lisp
* (ql:quickload "number-theory/tests" :silent t)
("number-theory/tests")

* (asdf:test-system "number-theory")

Running test suite ALL
 Running test PRIMEP-AGREES .....................................................................................................
 Running test PRIMES-BELOW-AGREES .....................................................................................................
 Running test FACTORS-MULTIPLY-BACK .............................................................................................................................................................................................................................................................................................................
 Running test EUCLID-AGREES .....................................................................................................
 Running test POWER-MOD-AGREES .....................................................................................................
 Running test TABLE-AGREES .....................................................................................................
 Running test SMALL-FACTORS-MULTIPLY-BACK .........................................................................................................................................................................................................
 Running test EXTENDED-GCD-COMBINES .........................................................................................................................................................................................................
 Running test INVERSE-MOD-INVERTS .....................................................................................................
 Running test CHINESE-REMAINDER-REBUILDS .....................................................................................................
 Running test CONTINUED-FRACTION-REBUILDS .....................................................................................................
 Running test TOTIENT-COUNTS .....................................................................................................
 Running test CARMICHAEL-LAMBDA-IS-SMALLEST .....................................................................................................
 Running test ORDER-IS-SMALLEST .....................................................................................................
 Running test KORSELT-AGREES .....................................................................................................
 Running test JACOBI-AGREES .....................................................................................................
 Running test SQRT-MOD-SQUARES .....................................................................................................
 Running test FERMAT-FACTOR-DIVIDES .....................................................................................................
 Running test POLLARD-RHO-DIVIDES .....................................................................................................
 Running test LENSTRA-DIVIDES .....................
 Running test POLY-EVAL-AGREES .........................................................................................................................................................................................................
 Running test POLY-DIVIDE-REBUILDS .........................................................................................................................................................................................................
 Running test QUADRATIC-SIEVE-DIVIDES ...........
 Running test COUNT-PRIMES-AGREES .....................................................................................................
 Running test DIVISORS-DIVIDE .....................................................................................................
 Did 25 checks.
    Pass: 25 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">

* (number-theory:describe-number 600851475143)
600851475143 is composite.
Factors: 71 * 839 * 1471 * 6857
Divisors: 16, which are 1 71 839 1471 6857 59569 104441 486847 1234169 5753023 10086647 87625999 408464633 716151937 8462696833 600851475143
Euler's totient: 591194251200
Carmichael's function: 2111408040

* (number-theory:describe-number 561)
561 is composite.
Factors: 3 * 11 * 17
Divisors: 8, which are 1 3 11 17 33 51 187 561
Euler's totient: 320
Carmichael's function: 80
It's a Carmichael number.

* (number-theory:describe-number (1+ (expt 2 128)))
340282366920938463463374607431768211457 is composite.
Factors: 59649589127497217 * 5704689200685129054721
  59649589127497217 was found by quadratic-sieve.
Divisors: 4, which are 1 59649589127497217 5704689200685129054721 340282366920938463463374607431768211457
Euler's totient: 340282366920938457758625757157511659520
Carmichael's function: 664613997892457925309815931948264960

* (number-theory:describe-number (next-prime (expt 10 50)))
;; Error (UNDEFINED-FUNCTION): The function COMMON-LISP-USER::NEXT-PRIME is undefined.

* (number-theory:describe-number (number-theory:next-prime (expt 10 50)))
100000000000000000000000000000000000000000000000151 is prime.

* (documentation 'number-theory:quadratic-sieve 'function)
"Look for a factor of N with the quadratic sieve, using the primes below
BOUND, and sieving SPAN numbers at a time."

* (loop for symbol being the external-symbols of :number-theory
        count t)
58
```

Every test passes, and between them, they have tried the library on thousands of random numbers.  `cl-user` doesn't use the `number-theory` package, so each exported symbol needs the package prefix, which is how another project would see the library, unless it lists the package in its own `:use`, or gives it a local nickname, as you learned to do in Exercise 1.12.7.  `next-prime` without a prefix is a symbol in `cl-user`, with no function, which is a reminder that exporting a symbol doesn't make it available everywhere.

`describe-number` shows you which method found each of the large factors, and for 2^128 + 1, it takes a few seconds, but only once.  For 561, the divisors are short enough to list in full, and the Carmichael function confirms why it fools Fermat's test.

There are 58 exported symbols, and each of the functions has a docstring, so the manual that you learned to generate in Exercise 1.24.16 has everything it needs, and the library is ready to share, the same way that you shared Kerrow Drop.
<ul class="pager">
  <li class="previous"><a href="/book/1-28-29-memory/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-31-certificates/">Next &raquo;</a><li>
</ul>
