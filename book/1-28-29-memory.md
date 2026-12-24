<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Optimizing for Memory Use</li>
</ol>

## Exercise 1.28.29

# Optimizing for Memory Use

`primes-below` returns a list of every prime below its limit, which is fine for a million, but for a hundred million, it builds a list of nearly six million primes, on top of a bit-vector of a hundred million bits.  If all you need is how many primes there are, or to do something with each prime in turn, you don't need to keep them all at once.

A *segmented sieve* works through the numbers in pieces, which are called segments, and uses the same small bit-vector for each one.  To cross out the composite numbers in a segment, you only need the primes up to the square root of the limit, which for a hundred million is only ten thousand, so `primes-below` can find those quickly, and in very little space.  For each of them, you work out the first multiple inside the segment, and cross out every multiple from there to the end of the segment.  Since 2 is the only even prime, the bit-vector only needs a bit for each odd number, which halves the memory again.

### In the File

Add to the end of `primes.lisp`:

```lisp
(defun count-primes-below (limit &key (segment 65536))
  "Return the number of primes below LIMIT, with a segmented sieve of the
odd numbers, SEGMENT of them at a time."
  (let ((primes (rest (primes-below (1+ (isqrt limit)))))
        (marks (make-array segment :element-type 'bit))
        (count (if (> limit 2) 1 0)))
    (loop for low from 3 below limit by (* 2 segment)
          for high = (min limit (+ low (* 2 segment)))
          do (fill marks 0)
             (dolist (p primes)
               (let ((start (max (* p p) (* p (ceiling low p)))))
                 (when (evenp start)
                   (incf start p))
                 (loop for multiple from start below high by (* 2 p)
                       do (setf (bit marks (ash (- multiple low) -1)) 1))))
             (loop for i below (ash (- high low -1) -1)
                   when (zerop (bit marks i))
                     do (incf count)))
    count))
```

Add to the exports in `package.lisp`:

```lisp
#:count-primes-below
```

Add to the end of `tests.lisp`:

```lisp
(5am:test count-primes-agrees
  "COUNT-PRIMES-BELOW agrees with PRIMES-BELOW"
  (5am:for-all ((limit (5am:gen-integer :min 0 :max 300000)))
    (5am:is (= (length (primes-below limit))
               (count-primes-below limit :segment 1000)))))
```

### In the REPL

```lisp
(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(in-package :number-theory)

(count-primes-below 100)

(time (length (primes-below 10000000)))

(time (count-primes-below 10000000))

(time (count-primes-below 100000000))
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
 Did 24 checks.
    Pass: 24 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (count-primes-below 100)
25

* (time (length (primes-below 10000000)))
Evaluation took:
  0.064 seconds of real time
  0.064015 seconds of total run time (0.064015 user, 0.000000 system)
  100.00% CPU
  134,417,850 processor cycles
  11,894,416 bytes consed

664579

* (time (count-primes-below 10000000))
Evaluation took:
  0.056 seconds of real time
  0.053531 seconds of total run time (0.053531 user, 0.000000 system)
  96.43% CPU
  112,405,876 processor cycles
  57,824 bytes consed

664579

* (time (count-primes-below 100000000))
Evaluation took:
  0.568 seconds of real time
  0.568451 seconds of total run time (0.568451 user, 0.000000 system)
  100.00% CPU
  1,193,784,956 processor cycles
  32,752 bytes consed

5761455
```

The test uses a segment of only 1000 odd numbers, so that most of its trials cross many boundaries between segments, which is where a segmented sieve is most likely to go wrong.

For ten million, `primes-below` and `count-primes-below` agree that there are 664,579 primes, but look at the bytes consed in the two results from `time`.  The list version allocates over ten megabytes, for its bit-vector and for its list, while the segmented version allocates only enough for its one segment and the primes up to three thousand, a tiny fraction of that.  For a hundred million, the memory that `count-primes-below` needs stays about the same, while the time grows with the limit, and it finds the 5,761,455 primes in under a second.

`start` is the first odd multiple of `p` in the segment, but never below `p` squared, since every smaller multiple of `p` has a smaller prime factor, which has already crossed it out.  `(ash (- multiple low) -1)` turns an odd number into its position in the bit-vector, by halving its distance from the start of the segment.  Choosing the size of the segment is a trade of its own, and around 65,536 bits, or 8 kilobytes, fits comfortably in a processor's fastest cache, which matters more for speed than you might expect.
<ul class="pager">
  <li class="previous"><a href="/book/1-28-28-performance/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-30-together/">Next &raquo;</a><li>
</ul>
