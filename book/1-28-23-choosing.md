<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Automatic Factorization Algorithm Selection</li>
</ol>

## Exercise 1.28.23

# Automatic Factorization Algorithm Selection

You now have seven ways to find a factor, and each of them is the best choice for some numbers and a poor one for others.  The library's `factorize` still uses trial division, so in this exercise, you will replace it with one that chooses for itself.  It looks up small numbers in the table from Exercise 1.28.3, divides out the primes below ten thousand, and stops at anything that `primep` says is prime.  Whatever is left over goes to the rho algorithm if it's small, and if it's large, to a quick try with Lenstra's method, for a medium-sized factor, before the quadratic sieve.

Where to switch from one to the next is a question that you can answer by measuring, and the REPL session below starts there.  The other question is what to do when a method gives up, which `lenstra` and `pollard-rho` both can.  You could simply move on to the next method, but a better answer is to signal a condition, and offer a restart, so that a program calling `factorize` can decide for itself, or you can choose another method by hand in the debugger, as you did with your own restarts in Exercise 1.19.12.

### In the File

Add to the end of `factors.lisp`:

```lisp
(define-condition factor-not-found (error)
  ((number :initarg :number :reader factor-not-found-number
           :documentation "The number that couldn't be factorized.")
   (methods :initarg :methods :reader factor-not-found-methods
            :documentation "The methods that were tried."))
  (:documentation "Signalled when every method has failed to find a factor.")
  (:report (lambda (condition stream)
             (format stream "~{~(~A~)~^, ~} found no factor of ~D."
                     (mapcar #'first (factor-not-found-methods condition))
                     (factor-not-found-number condition)))))

(defun choose-methods (n)
  "Return a list of the methods to try on the composite N, in order.
Each method is a list of a function's name and its keyword arguments."
  (if (< n (expt 10 18))
      '((pollard-rho))
      '((lenstra :curves 20) (quadratic-sieve))))

(defun find-factor (n &optional (methods (choose-methods n)))
  "Return a factor of the composite N, and the method that found it.
Signal FACTOR-NOT-FOUND if none of METHODS finds one."
  (restart-case
      (loop for method in methods
            for factor = (apply (first method) n (rest method))
            when factor
              return (values factor (first method))
            finally (error 'factor-not-found :number n :methods methods))
    (use-method (method)
      :report "Try another method."
      :interactive (lambda ()
                     (format *query-io* "Method: ")
                     (list (list (read *query-io*))))
      (find-factor n (list method)))))
```

Replace `factorize` in `factors.lisp` with:

```lisp
(defun factorize (n)
  "Return a list of the prime factors of N, from smallest to largest, and
a list of the methods that found each factor above ten thousand."
  (check-type n (integer 1))
  (if (< n (length *factor-table*))
      (values (table-factorize n) '())
      (multiple-value-bind (factors rest) (small-factors n)
        (let ((methods '()))
          (labels ((split (n)
                     (cond ((= n 1) '())
                           ((primep n) (list n))
                           ((= n (expt (isqrt n) 2))
                            (append (split (isqrt n)) (split (isqrt n))))
                           (t (multiple-value-bind (factor method)
                                  (find-factor n)
                                (push (list method factor) methods)
                                (append (split factor)
                                        (split (/ n factor))))))))
            (values (sort (append factors (split rest)) #'<)
                    (nreverse methods)))))))
```

Add to the exports in `package.lisp`:

```lisp
#:find-factor #:factor-not-found #:use-method
#:factor-not-found-number #:factor-not-found-methods
```

Replace `factors-multiply-back` in `tests.lisp` with:

```lisp
(5am:test factors-multiply-back
  "FACTORIZE returns primes that give back N"
  (5am:for-all ((n (5am:gen-integer :min 1 :max (expt 10 24))))
    (let ((factors (factorize n)))
      (5am:is (= n (reduce #'* factors)))
      (5am:is (every #'primep factors))
      (5am:is (equal factors (sort (copy-list factors) #'<))))))
```

### In the REPL

```lisp
(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(in-package :number-theory)

(defparameter *small* (* (next-prime (expt 10 9)) (next-prime (* 3 (expt 10 9)))))

(time (pollard-rho *small*))

(time (quadratic-sieve *small*))

(defparameter *large* (* (next-prime (expt 10 11)) (next-prime (* 3 (expt 10 11)))))

(time (pollard-rho *large*))

(time (quadratic-sieve *large*))

(factorize (1- (expt 10 30)))

(time (factorize (1+ (expt 2 128))))

(find-factor (* 3000017 (next-prime (expt 10 20))) '((fermat-factor)))

(handler-bind ((factor-not-found
                 (lambda (condition)
                   (declare (ignore condition))
                   (invoke-restart 'use-method '(pollard-rho)))))
  (find-factor (* 3000017 (next-prime (expt 10 20))) '((fermat-factor))))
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
 Did 20 checks.
    Pass: 20 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (defparameter *small* (* (next-prime (expt 10 9)) (next-prime (* 3 (expt 10 9)))))
*SMALL*

* (time (pollard-rho *small*))
Evaluation took:
  0.008 seconds of real time
  0.009706 seconds of total run time (0.009706 user, 0.000000 system)
  125.00% CPU
  20,375,804 processor cycles
  7,962,608 bytes consed

1000000007

* (time (quadratic-sieve *small*))
Evaluation took:
  0.012 seconds of real time
  0.012492 seconds of total run time (0.012487 user, 0.000005 system)
  100.00% CPU
  26,229,592 processor cycles
  793,072 bytes consed

3000000019

* (defparameter *large* (* (next-prime (expt 10 11)) (next-prime (* 3 (expt 10 11)))))
*LARGE*

* (time (pollard-rho *large*))
Evaluation took:
  1.688 seconds of real time
  1.681099 seconds of total run time (1.681099 user, 0.000000 system)
  [ Real times consist of 0.008 seconds GC time, and 1.680 seconds non-GC time. ]
  [ Run times consist of 0.006 seconds GC time, and 1.676 seconds non-GC time. ]
  99.59% CPU
  3,538,121,898 processor cycles
  728,963,344 bytes consed

300000000077

* (time (quadratic-sieve *large*))
Evaluation took:
  0.020 seconds of real time
  0.019218 seconds of total run time (0.019218 user, 0.000000 system)
  95.00% CPU
  40,730,664 processor cycles
  2,365,552 bytes consed

300000000077

* (factorize (1- (expt 10 30)))
(3 3 3 7 11 13 31 37 41 211 241 271 2161 9091 2906161)
NIL

* (time (factorize (1+ (expt 2 128))))
Evaluation took:
  3.363 seconds of real time
  3.358445 seconds of total run time (3.358445 user, 0.000000 system)
  [ Real times consist of 0.032 seconds GC time, and 3.331 seconds non-GC time. ]
  [ Run times consist of 0.022 seconds GC time, and 3.337 seconds non-GC time. ]
  99.85% CPU
  7,067,864,596 processor cycles
  2,645,211,136 bytes consed

(59649589127497217 5704689200685129054721)
((QUADRATIC-SIEVE 59649589127497217))

* (find-factor (* 3000017 (next-prime (expt 10 20))) '((fermat-factor)))
;; Error (ERROR): fermat-factor found no factor of 300001700000000000117000663.

* (handler-bind ((factor-not-found
                   (lambda (condition)
                     (declare (ignore condition))
                     (invoke-restart 'use-method '(pollard-rho)))))
    (find-factor (* 3000017 (next-prime (expt 10 20))) '((fermat-factor))))
3000017
POLLARD-RHO
```

For a product of two primes of ten digits each, the two methods take about the same time, and for two primes of twelve digits, the quadratic sieve is already many times quicker, which is why `choose-methods` switches at around the size of the first number.  The exact point depends on your computer, and you can measure it for yourself with a few more numbers in between.

`factorize` returns the factors of 10^30 - 1 without any help, since every one of them comes out of `small-factors`, `primep`, or the rho algorithm.  2^128 + 1 is a Fermat number again, and it held out until 1970, when Michael Morrison and John Brillhart factorized it with the continued fraction method, a forerunner of the quadratic sieve that uses the continued fractions from Exercise 1.28.9 to find its smooth numbers, on one of the largest computers of the time.  Here, it takes a few seconds, and the second value shows that it was the quadratic sieve that found the factor of seventeen digits, which means that Lenstra's twenty curves had come up empty.  `primep` then says that both factors are prime, so the work is done.

`fermat-factor` gives up on a number whose factors are far apart, so `find-factor` signals `factor-not-found`.  In the REPL, you would land in the debugger, with a restart to try another method, which asks you for its name.  The handler in the last example does the same thing in code, and switches to the rho algorithm, which finds the factor of seven digits straight away.  The library itself never has to decide what you would rather do when it fails, which is the kind of design that the condition system makes easy.
<ul class="pager">
  <li class="previous"><a href="/book/1-28-22-quadratic-sieve/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-24-period/">Next &raquo;</a><li>
</ul>
