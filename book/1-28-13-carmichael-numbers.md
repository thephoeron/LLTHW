<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Even More Carmichael Functions</li>
</ol>

## Exercise 1.28.13

# Even More Carmichael Functions

A Carmichael number is a composite number that passes Fermat's test in every base that it has no factor in common with.  In 1899, Alwin Korselt showed what makes them work, before anyone had found one.  A composite number `n` is a Carmichael number when no prime divides it twice, and when `p` - 1 divides `n` - 1 for every prime `p` that divides it.

In terms of the last two exercises, that's the same as saying that the Carmichael function of `n` divides `n` - 1, since for a product of distinct primes, the Carmichael function is the least common multiple of the `p` - 1s.  Every base then returns to 1 after `n` - 1 steps, whether `n` is prime or not.  *Korselt's criterion*, as it's called, needs the prime factors, so it's of no help to Fermat's test, but it does let you find Carmichael numbers far faster than trying every base.

### In the File

Add to the end of `modular.lisp`:

```lisp
(defun carmichael-number-p (n)
  "Return true if N is a Carmichael number, by Korselt's criterion."
  (let ((powers (prime-powers n)))
    (and (> (length powers) 1)
         (every (lambda (power)
                  (and (= 1 (cdr power))
                       (zerop (mod (1- n) (1- (car power))))))
                powers))))
```

Add to the exports in `package.lisp`:

```lisp
#:carmichael-number-p
```

Add to the end of `tests.lisp`:

```lisp
(5am:test korselt-agrees
  "Korselt's criterion agrees with Fermat's test"
  (5am:for-all ((n (5am:gen-integer :min 2 :max 3000)))
    (5am:is (eq (carmichael-number-p n)
                (and (not (primep n))
                     (loop for a from 2 below n
                           always (or (/= 1 (gcd a n))
                                      (= 1 (power-mod a (1- n) n)))))))))
```

### In the REPL

```lisp
(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(in-package :number-theory)

(time (remove-if-not #'carmichael-number-p
                     (loop for n from 2 below 100000 collect n)))

(mapcar #'factorize '(561 1105 1729))

(defparameter *fooled*
  (loop for n from 3 below 3000
        when (and (not (primep n))
                  (= 1 (power-mod 2 (1- n) n)))
          collect n))

*fooled*

(remove-if #'carmichael-number-p *fooled*)

(loop for k from 1 to 20
      for factors = (list (1+ (* 6 k)) (1+ (* 12 k)) (1+ (* 18 k)))
      when (every #'primep factors)
        collect (reduce #'* factors))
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
 Did 15 checks.
    Pass: 15 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (time (remove-if-not #'carmichael-number-p
                       (loop for n from 2 below 100000 collect n)))
Evaluation took:
  0.032 seconds of real time
  0.032060 seconds of total run time (0.032060 user, 0.000000 system)
  100.00% CPU
  67,315,752 processor cycles
  15,620,672 bytes consed

(561 1105 1729 2465 2821 6601 8911 10585 15841 29341 41041 46657 52633 62745
 63973 75361)

* (mapcar #'factorize '(561 1105 1729))
((3 11 17) (5 13 17) (7 13 19))

* (defparameter *fooled*
    (loop for n from 3 below 3000
          when (and (not (primep n))
                    (= 1 (power-mod 2 (1- n) n)))
            collect n))
*FOOLED*

* *fooled*
(341 561 645 1105 1387 1729 1905 2047 2465 2701 2821)

* (remove-if #'carmichael-number-p *fooled*)
(341 645 1387 1905 2047 2701)

* (loop for k from 1 to 20
        for factors = (list (1+ (* 6 k)) (1+ (* 12 k)) (1+ (* 18 k)))
        when (every #'primep factors)
          collect (reduce #'* factors))
(1729 294409)
```

Below 100,000, there are sixteen Carmichael numbers, and Korselt's criterion finds them all in a fraction of a second.  Each of them is a product of at least three distinct primes, and for 561, which is 3 times 11 times 17, you can see that 2, 10 and 16 all divide 560.  1729, which is 7 times 13 times 19, is also known as the taxi-cab number, after G. H. Hardy remarked that it was a dull number, and Srinivasa Ramanujan pointed out that it's the smallest number that can be written as the sum of two cubes in two different ways.

The numbers below 3000 that pass Fermat's test in base 2 include five Carmichael numbers, and `remove-if` leaves the six others, which are only pseudoprimes to base 2.  Each of those fails the test in some other base, so the Carmichael numbers are the only ones that make a fixed set of bases useless.

The last loop builds Carmichael numbers to order.  In 1939, Jack Chernick noticed that when 6`k` + 1, 12`k` + 1 and 18`k` + 1 are all prime, their product is a Carmichael number, because `n` - 1 is then a multiple of 36`k`, which each `p` - 1 divides.  Whether this gives you infinitely many is still unknown, but in 1994, William Alford, Andrew Granville and Carl Pomerance proved that there are infinitely many Carmichael numbers, by a different route.  That's the final reason that Fermat's test isn't enough, and the strong test from Exercise 1.28.6 is.
<ul class="pager">
  <li class="previous"><a href="/book/1-28-12-order/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-14-secret/">Next &raquo;</a><li>
</ul>
