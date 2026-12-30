<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Testing for Primes</li>
</ol>

## Exercise 1.28.6

# Testing for Primes

When `p` is prime, the only numbers whose square leaves a remainder of 1 are 1 and `p` - 1, the modular version of 1 and -1.  For a composite number, there are always others, and the *Miller-Rabin test* looks for them.  It writes `n` - 1 as an odd number `d` times a power of 2, raises the base to the power of `d`, and then squares the result over and over, until it reaches `n` - 1.  For a prime, the sequence either starts at 1, or reaches `n` - 1 at some point along the way, and if it doesn't, `n` is composite.

The test is due to Gary Miller in 1976 and Michael Rabin in 1980, and unlike Fermat's test, it has no Carmichael numbers.  For every composite number, at most a quarter of the bases let it through, so with twenty random bases, the chance of being wrong is at most one in a trillion.  For smaller numbers, you don't need luck at all.  In 2017, Jonathan Sorenson and Jonathan Webster showed that the first twelve primes, used as bases, give the right answer for every number below 318,665,857,834,031,151,167,461, which includes every 64-bit integer.

### In the File

Add to the end of `primes.lisp`:

```lisp
(defun strong-test-p (n base)
  "Return true if the odd number N passes the Miller-Rabin test in BASE."
  (let ((d (1- n))
        (s 0))
    (loop while (evenp d)
          do (setf d (ash d -1))
             (incf s))
    (let ((x (power-mod base d n)))
      (or (= x 1)
          (= x (1- n))
          (loop repeat (1- s)
                do (setf x (mod (* x x) n))
                thereis (= x (1- n)))))))

(defparameter *deterministic-limit* 318665857834031151167461
  "Below this, the first twelve primes as bases always give the right answer.")

(defun next-prime (n)
  "Return the smallest prime greater than N."
  (loop for candidate from (1+ n)
        when (primep candidate)
          return candidate))
```

Replace `primep` in `primes.lisp` with:

```lisp
(defun primep (n &key (rounds 20))
  "Return true if the integer N is prime.  Above *DETERMINISTIC-LIMIT*,
the answer is wrong with a probability below 1/4 to the power of ROUNDS."
  (cond ((< n 2) nil)
        ((< n (length *factor-table*)) (= n (aref *factor-table* n)))
        ((evenp n) nil)
        ((< n *deterministic-limit*)
         (every (lambda (base) (strong-test-p n base))
                '(2 3 5 7 11 13 17 19 23 29 31 37)))
        (t (loop repeat rounds
                 always (strong-test-p n (+ 2 (random (- n 3))))))))
```

Replace `primep-agrees` in `tests.lisp` with:

```lisp
(5am:test primep-agrees
  "PRIMEP agrees with trial division"
  (5am:for-all ((n (5am:gen-integer :min -10 :max 10000000000)))
    (5am:is (eq (simple-primep n) (primep n)))))
```

Add to the exports in `package.lisp`:

```lisp
#:next-prime
```

### In the REPL

```lisp
(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(in-package :number-theory)

(strong-test-p 561 2)

(loop for n from 3 below 10000 by 2
      when (and (strong-test-p n 2) (not (primep n)))
        collect n)

(primep 3825123056546413051)

(loop for base in '(2 3 5 7 11 13 17 19 23 29 31 37)
      collect (strong-test-p 3825123056546413051 base))

(factorize 3825123056546413051)

(time (next-prime (expt 10 100)))

(- (next-prime (expt 10 100)) (expt 10 100))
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
 Did 7 checks.
    Pass: 7 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (strong-test-p 561 2)
NIL

* (loop for n from 3 below 10000 by 2
        when (and (strong-test-p n 2) (not (primep n)))
          collect n)
(2047 3277 4033 4681 8321)

* (primep 3825123056546413051)
NIL

* (loop for base in '(2 3 5 7 11 13 17 19 23 29 31 37)
        collect (strong-test-p 3825123056546413051 base))
(T T T T T T T T T T T NIL)

* (factorize 3825123056546413051)
(149491 747451 34233211)

* (time (next-prime (expt 10 100)))
Evaluation took:
  0.016 seconds of real time
  0.018589 seconds of total run time (0.018589 user, 0.000000 system)
  118.75% CPU
  39,027,544 processor cycles
  25,464,880 bytes consed

10000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000267

* (- (next-prime (expt 10 100)) (expt 10 100))
267
```

`primep` now uses the table from Exercise 1.28.3 for numbers below a million, the twelve fixed bases up to the limit, and random bases above it.  The tests now try numbers up to ten billion, since below a million, they would only be testing the table.

561 fails the strong test in base 2, and below 10,000, there are only five composite numbers that pass it, compared to seven below 2000 with Fermat's test.  These are the *strong pseudoprimes* to base 2, and each of them fails the test in some other base.

3825123056546413051 is the reason that you need all twelve bases.  It passes the strong test in each of the first eleven primes, from 2 to 31, and it was found by Zhenxiang Zhang, as part of a search for exactly these numbers.  Only the twelfth base, 37, catches it.

`next-prime` finds the first prime after a googol by testing each number in turn.  That's 267 candidates, but `primep` rules out the even ones straight away, and almost all of the others fail the very first base, so only the last one needs all twenty rounds.  With the random bases, the result is technically only a *probable prime*, but the chance that it's wrong is far smaller than the chance of your computer making a mistake while it calculates the answer.
<ul class="pager">
  <li class="previous"><a href="/book/1-28-05-fermat/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-07-inverses/">Next &raquo;</a><li>
</ul>
