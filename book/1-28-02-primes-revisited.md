<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Prime Numbers, Revisited</li>
</ol>

## Exercise 1.28.2

# Prime Numbers, Revisited

Trial division spends most of its time on divisors that can't possibly work.  Once you know that a number isn't even, there is no point in dividing it by 4, or 6, or any other even number, which is half of all the divisors that `primep` tries.  Once you know that it isn't a multiple of 3, you can also skip 9, 15, 21, and every other multiple of 3, and what remains are the numbers just either side of a multiple of 6, such as 5 and 7, 11 and 13, and 17 and 19.  That leaves only a third of the divisors to try.

The ideal would be to divide only by primes, since every composite divisor is a multiple of a smaller prime that you have already tried.  To do that, you need a list of the primes up to the square root, which is what the next exercise is about.  For now, skipping the multiples of 2 and 3 gets you most of the way there, for almost no extra code.

### In the File

Replace `primep` in `primes.lisp` with:

```lisp
(defun primep (n)
  "Return true if the integer N is prime, by trial division."
  (cond ((< n 2) nil)
        ((< n 4) t)
        ((or (evenp n) (zerop (mod n 3))) nil)
        (t (loop for divisor from 5 to (isqrt n) by 6
                 never (or (zerop (mod n divisor))
                           (zerop (mod n (+ divisor 2))))))))
```

Replace `factorize` in `factors.lisp` with:

```lisp
(defun factorize (n)
  "Return a list of the prime factors of N, from smallest to largest."
  (check-type n (integer 1))
  (let ((factors '()))
    (flet ((divide-out (divisor)
             (loop while (zerop (mod n divisor))
                   do (push divisor factors)
                      (setf n (/ n divisor)))))
      (divide-out 2)
      (divide-out 3)
      (loop for divisor from 5 by 6
            while (<= (* divisor divisor) n)
            do (divide-out divisor)
               (divide-out (+ divisor 2)))
      (when (> n 1)
        (push n factors))
      (nreverse factors))))
```

### In the REPL

```lisp
(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(in-package :number-theory)

(time (primep 1000000000039))

(factorize 1000036000099)

(isqrt 1000000000039)

(loop for divisor from 5 to (isqrt 1000000000039) by 6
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
 Did 5 checks.
    Pass: 5 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (time (primep 1000000000039))
Evaluation took:
  0.004 seconds of real time
  0.001396 seconds of total run time (0.001396 user, 0.000000 system)
  25.00% CPU
  2,966,910 processor cycles
  0 bytes consed

T

* (factorize 1000036000099)
(1000003 1000033)

* (isqrt 1000000000039)
1000000

* (loop for divisor from 5 to (isqrt 1000000000039) by 6
        count t)
166666
```

Loading the library again with `ql:quickload` compiles only the files that have changed since the last time, along with any files that come after them in the system, so this is all you need to do after each change in this chapter.

The tests still pass, so as far as thousands of random numbers can show, the new versions give exactly the same answers as the old ones.  The new `primep` takes the shortcut through `cond` for 2 and 3, and for every number that 2 or 3 divides, and only then starts trying divisors.  `factorize` divides out each factor as many times as it divides, with a local function from `flet`, and since it starts with the smallest divisors, the factors come out in order.

1000000000039 is the first prime after a trillion, and its square root is just over a million.  The version from the last exercise tried almost every one of those million numbers as a divisor, and this version tries about 167,000 pairs, or a third of a million divisions.  That doesn't sound like much of an improvement, until you consider how little code it took.  You could go on to skip the multiples of 5 and 7 as well, but each prime that you add saves less than the one before it, while the pattern of divisors to try becomes longer and harder to get right.

Trial division takes time in proportion to the square root of the number, which means that adding two digits to a prime makes `primep` take about ten times as long.  With a prime of twenty digits, even this version has more than three billion divisions to make.

<ul class="pager">
  <li class="previous"><a href="/book/1-28-01-library/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-03-lookup-tables/">Next &raquo;</a><li>
</ul>
