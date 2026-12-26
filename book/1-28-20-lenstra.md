<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Lenstra's Elliptic Curve Method</li>
</ol>

## Exercise 1.28.20

# Lenstra's Elliptic Curve Method

Pollard's p - 1 method works when `p` - 1 has only small factors, and fails when it doesn't, with no way to try again, since `p` - 1 is fixed by the factor itself.  In 1985, Hendrik Lenstra found a way around that.  The number of points on an elliptic curve modulo `p` is close to `p` + 1, but it changes from one curve to the next, so if one curve has a count with a large prime factor, you can pick another curve and try again, until you find one whose count has only small factors.

The trick is to do the arithmetic modulo `n`, as if it were prime, even though it isn't.  Multiplying a point by a product of small prime powers works smoothly, until the multiple reaches the point at infinity modulo the unknown factor `p`.  At that moment, the formula needs to divide by a number that `p` divides, and `inverse-mod` fails, with the `no-inverse` condition from Exercise 1.28.7.  The condition carries the number with no inverse, and `gcd` of that number with `n` is the factor that you were looking for.  An error is the whole point of the method.

### In the File

Add to the end of `factors.lisp`:

```lisp
(defun lenstra (n &key (bound 2000) (curves 200))
  "Look for a factor of N with Lenstra's elliptic curve method, on at most
CURVES random curves.  Return the factor, or NIL."
  (loop repeat curves
        do (let ((point (list (random n) (random n)))
                 (a (random n)))
             (handler-case
                 (dolist (prime (primes-below bound))
                   (setf point (curve-multiply (expt prime (floor (log bound prime)))
                                               point a n)))
               (no-inverse (condition)
                 (let ((g (gcd (no-inverse-number condition) n)))
                   (when (< 1 g n)
                     (return g))))))))
```

Add to the exports in `package.lisp`:

```lisp
#:lenstra
```

Add to the end of `tests.lisp`:

```lisp
(5am:test lenstra-divides
  "LENSTRA's factors divide N"
  (let ((5am:*num-trials* 20))
    (5am:for-all ((p (5am:gen-integer :min 1000000 :max 100000000))
                  (q (5am:gen-integer :min 1000000 :max (expt 10 20))))
      (let* ((n (* (next-prime p) (next-prime q)))
             (factor (lenstra n)))
        (5am:is (and factor (< 1 factor n) (zerop (mod n factor))))))))
```

### In the REPL

```lisp
(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(in-package :number-theory)

(handler-case (curve-multiply 5 '(3 6) 2 (* 97 101))
  (no-inverse (condition)
    (gcd (no-inverse-number condition) (* 97 101))))

(time (lenstra (* (next-prime (expt 10 11)) (next-prime (expt 10 40)))))

(time (pollard-rho (* (next-prime (expt 10 11)) (next-prime (expt 10 40)))))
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

* (handler-case (curve-multiply 5 '(3 6) 2 (* 97 101))
    (no-inverse (condition)
      (gcd (no-inverse-number condition) (* 97 101))))
97

* (time (lenstra (* (next-prime (expt 10 11)) (next-prime (expt 10 40)))))
Evaluation took:
  0.260 seconds of real time
  0.259897 seconds of total run time (0.259897 user, 0.000000 system)
  [ Real times consist of 0.004 seconds GC time, and 0.256 seconds non-GC time. ]
  [ Run times consist of 0.002 seconds GC time, and 0.258 seconds non-GC time. ]
  100.00% CPU
  549,492,130 processor cycles
  380,787,824 bytes consed

100000000003

* (time (pollard-rho (* (next-prime (expt 10 11)) (next-prime (expt 10 40)))))
Evaluation took:
  3.711 seconds of real time
  3.707747 seconds of total run time (3.707747 user, 0.000000 system)
  [ Real times consist of 0.008 seconds GC time, and 3.703 seconds non-GC time. ]
  [ Run times consist of 0.007 seconds GC time, and 3.701 seconds non-GC time. ]
  99.92% CPU
  7,795,411,660 processor cycles
  1,098,064,288 bytes consed

100000000003
```

The first example shows the whole method on a small scale.  Modulo 97, the point (3, 6) from the last exercise returns to the point at infinity after five steps, so working modulo 97 times 101, the fifth multiple needs an inverse that doesn't exist, and the handler turns the failure into the factor 97.

`lenstra` picks a random point and a random `a`, and the curve's `b` is whatever makes the point lie on it, so it never has to be calculated at all.  For a factor of twelve digits, both `lenstra` and `pollard-rho` succeed, and the rho algorithm is already the slower of the two, because it needs around three hundred thousand steps, each on numbers of fifty digits.  For a factor of fifteen digits, the rho algorithm would need about thirty times as many steps, while `lenstra` needs a larger bound and more curves, with `:bound` and `:curves`, but its time grows far more slowly with the size of the factor.  How many curves it takes is a matter of luck, so the time varies from one run to the next.

The test binds `5am:*num-trials*` to 20, rather than FiveAM's default of 100, since each of its runs looks for a factor of up to nine digits.

The time that Lenstra's method takes depends mostly on the size of the smallest factor, not on the size of `n`, which makes it the method of choice for finding factors of up to about forty digits in numbers of any size.  For numbers where both factors are large, which is the case for RSA, there is a different kind of method entirely, and the next two exercises build up to it.

<ul class="pager">
  <li class="previous"><a href="/book/1-28-19-elliptic-curves/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-21-smooth/">Next &raquo;</a><li>
</ul>
