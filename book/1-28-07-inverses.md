<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Inverse Modulus</li>
</ol>

## Exercise 1.28.7

# Inverse Modulus

In Exercise 1.27.8, you found the inverse of a number in a modulus by trying every possible answer, which is fine for a modulus of 7, but hopeless for one of a hundred digits.  The quick way comes from Euclid's algorithm.  Each step of it replaces a pair of numbers with a smaller pair, and each new number is a combination of the two before it, so if you keep track of how much of each original number went into it, the last step gives you two whole numbers `x` and `y`, where `a` times `x` plus `b` times `y` is the greatest common divisor.  This is known as the *extended Euclidean algorithm*.

When the greatest common divisor of `a` and the modulus is 1, the equation says that `a` times `x` is 1 more than a multiple of the modulus, which makes `x` the inverse of `a`.  When it isn't 1, there is no inverse at all, and that is worth reporting as a condition of its own, since you will find a surprising use for it in Exercise 1.28.20.

### In the File

Add to the end of `modular.lisp`:

```lisp
(defun extended-gcd (a b)
  "Return the greatest common divisor G of A and B, along with
the integers X and Y, where A times X plus B times Y is G."
  (if (zerop b)
      (values (abs a) (signum a) 0)
      (multiple-value-bind (g x y) (extended-gcd b (mod a b))
        (values g y (- x (* (floor a b) y))))))

(define-condition no-inverse (arithmetic-error)
  ((number :initarg :number :reader no-inverse-number
           :documentation "The number that has no inverse.")
   (modulus :initarg :modulus :reader no-inverse-modulus
            :documentation "The modulus it has no inverse in."))
  (:documentation "Signalled when a number has no inverse in a modulus.")
  (:report (lambda (condition stream)
             (format stream "~D has no inverse modulo ~D."
                     (no-inverse-number condition)
                     (no-inverse-modulus condition)))))

(defun inverse-mod (a modulus)
  "Return the inverse of A modulo MODULUS, or signal NO-INVERSE."
  (multiple-value-bind (g x) (extended-gcd a modulus)
    (if (= g 1)
        (mod x modulus)
        (error 'no-inverse :number a :modulus modulus))))
```

Add to the exports in `package.lisp`:

```lisp
#:extended-gcd #:inverse-mod #:no-inverse
#:no-inverse-number #:no-inverse-modulus
```

Add to the end of `tests.lisp`:

```lisp
(5am:test extended-gcd-combines
  "EXTENDED-GCD finds G as a combination"
  (5am:for-all ((a (5am:gen-integer :min (- (expt 10 30)) :max (expt 10 30)))
                (b (5am:gen-integer :min 0 :max (expt 10 30))))
    (multiple-value-bind (g x y) (extended-gcd a b)
      (5am:is (= g (gcd a b)))
      (5am:is (= g (+ (* a x) (* b y)))))))

(5am:test inverse-mod-inverts
  "INVERSE-MOD inverts, or signals NO-INVERSE"
  (5am:for-all ((a (5am:gen-integer :min 1 :max 10000))
                (modulus (5am:gen-integer :min 2 :max 10000)))
    (if (= 1 (gcd a modulus))
        (5am:is (= 1 (mod (* a (inverse-mod a modulus)) modulus)))
        (5am:signals no-inverse (inverse-mod a modulus)))))
```

### In the REPL

```lisp
(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(in-package :number-theory)

(extended-gcd 240 46)

(+ (* 240 -9) (* 46 47))

(inverse-mod 3 7)

(time (inverse-mod 123456789 (next-prime (expt 10 100))))

(inverse-mod 6 9)

(handler-case (inverse-mod 6 9)
  (no-inverse (condition)
    (gcd (no-inverse-number condition)
         (no-inverse-modulus condition))))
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
 Did 9 checks.
    Pass: 9 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (extended-gcd 240 46)
2
-9
47

* (+ (* 240 -9) (* 46 47))
2

* (inverse-mod 3 7)
5

* (time (inverse-mod 123456789 (next-prime (expt 10 100))))
Evaluation took:
  0.020 seconds of real time
  0.023399 seconds of total run time (0.023077 user, 0.000322 system)
  [ Real times consist of 0.004 seconds GC time, and 0.016 seconds non-GC time. ]
  [ Run times consist of 0.004 seconds GC time, and 0.020 seconds non-GC time. ]
  115.00% CPU
  49,090,008 processor cycles
  25,453,696 bytes consed

8836746758414395501570999064296091485094432514359335880669956514096604278279098932339800284292182823

* (inverse-mod 6 9)
;; Error (ARITHMETIC-ERROR): 6 has no inverse modulo 9.

* (handler-case (inverse-mod 6 9)
    (no-inverse (condition)
      (gcd (no-inverse-number condition)
           (no-inverse-modulus condition))))
3
```

`extended-gcd` returns three values, and the last two show that 240 times -9, plus 46 times 47, is exactly 2, the greatest common divisor.  The recursion works backwards from the last step, where `b` is zero and the answer is obvious, and at each step on the way back, it rewrites the combination in terms of the numbers from one step earlier.

The inverse of 3 modulo 7 is 5, as it was in Exercise 1.27.8, and the inverse of a number modulo a prime of a hundred digits takes no time at all, because Euclid's algorithm needs only a few steps for each digit.

6 and 9 have a common factor of 3, so 6 has no inverse modulo 9, and `inverse-mod` signals a `no-inverse` condition.  It's an `arithmetic-error`, like `division-by-zero`, which makes sense, since an inverse is how you divide in a modulus.  The condition carries both numbers, and as the last example shows, a handler can use them to find out what went wrong.  Here, that turns out to be a factor of the modulus, which you will put to work when you factorize numbers with elliptic curves.

The test for `inverse-mod` checks both cases, with `5am:signals` for the numbers that share a factor with the modulus.
<ul class="pager">
  <li class="previous"><a href="/book/1-28-06-miller-rabin/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-08-chinese-remainders/">Next &raquo;</a><li>
</ul>
