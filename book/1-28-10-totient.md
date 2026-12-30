<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">The Euler Totient Function</li>
</ol>

## Exercise 1.28.10

# The Euler Totient Function

Fermat's little theorem only works when the modulus is prime.  In 1763, Leonhard Euler extended it to every modulus, by replacing `p` - 1 in the exponent with the number of integers from 1 to `n` that have no factor in common with `n`.  That count is now called *Euler's totient function*, and it's usually written with the Greek letter phi.  For a prime, every number below it qualifies, which gives you back `p` - 1, and Fermat's theorem as a special case.

You can count them one at a time, with `gcd`, but it's much faster to work from the prime factors.  For a prime power, the only numbers that share a factor with it are the multiples of the prime, so you subtract those, and since the remainders for different prime powers are independent of each other, as you saw in the last but one exercise, the totient of a product is the product of the totients.

### In the File

Add to the end of `modular.lisp`:

```lisp
(defun prime-powers (n)
  "Return an alist of each prime factor of N, and the power it's raised to."
  (let ((powers '()))
    (dolist (prime (factorize n) (nreverse powers))
      (if (eql prime (car (first powers)))
          (incf (cdr (first powers)))
          (push (cons prime 1) powers)))))

(defun totient (n)
  "Return the number of integers from 1 to N with no factor in common with N."
  (reduce #'* (prime-powers n)
          :key (lambda (power)
                 (destructuring-bind (prime . exponent) power
                   (* (expt prime (1- exponent)) (1- prime))))))
```

Add to the exports in `package.lisp`:

```lisp
#:prime-powers #:totient
```

Add to the end of `tests.lisp`:

```lisp
(5am:test totient-counts
  "TOTIENT counts the numbers with no common factor"
  (5am:for-all ((n (5am:gen-integer :min 1 :max 20000)))
    (5am:is (= (count 1 (loop for a from 1 to n collect (gcd a n)))
               (totient n)))))
```

### In the REPL

```lisp
(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(in-package :number-theory)

(prime-powers 360)

(remove-if-not (lambda (a) (= 1 (gcd a 36)))
               (loop for a from 1 to 36 collect a))

(totient 36)

(totient 1000000007)

(totient (expt 10 30))

(loop for a from 1 below 36
      always (or (/= 1 (gcd a 36))
                 (= 1 (power-mod a (totient 36) 36))))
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
 Did 12 checks.
    Pass: 12 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (prime-powers 360)
((2 . 3) (3 . 2) (5 . 1))

* (remove-if-not (lambda (a) (= 1 (gcd a 36)))
                 (loop for a from 1 to 36 collect a))
(1 5 7 11 13 17 19 23 25 29 31 35)

* (totient 36)
12

* (totient 1000000007)
1000000006

* (totient (expt 10 30))
400000000000000000000000000000

* (loop for a from 1 below 36
        always (or (/= 1 (gcd a 36))
                   (= 1 (power-mod a (totient 36) 36))))
T
```

`prime-powers` collects the factors from `factorize` into pairs, by counting how many times each prime appears in a row, which works because the factors are in order.  360 is 2 cubed times 3 squared times 5.

Of the numbers from 1 to 36, the twelve that are listed have no factor in common with 36, which is 2 squared times 3 squared.  `totient` finds the same count from the factors alone.  For 4, the two odd numbers below it are left, for 9, the six numbers that aren't multiples of 3, and two times six is twelve.  That's what lets `totient` deal with 10^30, which you could never count one number at a time, since its factors are nothing more than thirty 2s and thirty 5s.

The last loop checks Euler's theorem for every base that has no factor in common with 36.  Each of them, raised to the power of 12, leaves a remainder of 1.  This is the theorem that RSA is built on, and in Exercise 1.28.14, you will be using it to send a message that only the right person can read.

Calculating the totient is easy when you know the factors, and very hard when you don't.  For a product of two primes, knowing the totient is as good as knowing the factors, since you can work them out from it with the quadratic formula.
<ul class="pager">
  <li class="previous"><a href="/book/1-28-09-continued-fractions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-11-carmichael/">Next &raquo;</a><li>
</ul>
