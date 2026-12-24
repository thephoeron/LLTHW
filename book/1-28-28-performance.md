<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Optimizing for Performance</li>
</ol>

## Exercise 1.28.28

# Optimizing for Performance

Every function in the library so far has been written to be clear, and the quickest way to make it faster is to find out where the time actually goes, because it's rarely where you would guess.  SBCL comes with a *statistical profiler*, `sb-sprof`, which interrupts your program about a hundred times a second, and notes which function it was in.  After a few seconds, the counts show you where the time is spent.  It's specific to SBCL, and other implementations have their own, such as the profiler in LispWorks.

The quadratic sieve is the slowest part of the library, so that is where to start.  Its profile shows two problems.  The sieve itself adds up logarithms with generic arithmetic, since the compiler has no way of knowing that every index is a fixnum and every sum is a single float, and `smooth-vector` divides each candidate by every prime in the factor base, which is a division of a large number thousands of times over.  The first is fixed with type declarations, in a function of its own.  The second is fixed by using what the sieve already knows, since a prime only divides the value at position `i` when `i` is one of that prime's offsets, modulo the prime, which is arithmetic on fixnums alone.

### In the File

Add to the end of `factors.lisp`:

```lisp
(defun sieve-block (sums primes logs offsets)
  "Add each of LOGS to SUMS at every position where its prime divides,
starting from each of its OFFSETS."
  (declare (type (simple-array single-float (*)) sums logs)
           (type (simple-array fixnum (*)) primes)
           (type simple-vector offsets)
           (optimize speed))
  (fill sums 0.0)
  (let ((span (length sums)))
    (dotimes (k (length primes))
      (let ((p (aref primes k))
            (log (aref logs k)))
        (dolist (start (aref offsets k))
          (declare (type fixnum start))
          (loop for i of-type fixnum from start below span by p
                do (incf (aref sums i) log)))))))

(defun block-vector (value i primes offsets)
  "Return the vector of VALUE, at position I of the block, dividing only by
the PRIMES whose OFFSETS show that they divide it, or NIL if it isn't smooth."
  (declare (type fixnum i)
           (type (simple-array fixnum (*)) primes)
           (type simple-vector offsets))
  (let ((bits 0))
    (dotimes (k (length primes))
      (let ((p (aref primes k)))
        (when (member (mod i p) (aref offsets k))
          (loop while (zerop (mod value p))
                do (setf value (/ value p)
                         bits (logxor bits (ash 1 k)))))))
    (if (= value 1) bits nil)))
```

Replace `quadratic-sieve` in `factors.lisp` with:

```lisp
(defun quadratic-sieve (n &key (bound (sieve-bound n)) (span 100000))
  "Look for a factor of N with the quadratic sieve, using the primes below
BOUND, and sieving SPAN numbers at a time."
  (let* ((base (factor-base n bound))
         (primes (coerce base '(simple-array fixnum (*))))
         (roots (mapcar (lambda (p) (if (= p 2) (mod n 2) (sqrt-mod n p)))
                        base))
         (logs (map '(simple-array single-float (*))
                    (lambda (p) (log (float p)))
                    base))
         (sums (make-array span :element-type 'single-float))
         (offsets (make-array (length base)))
         (relations '()))
    (loop for start from (1+ (isqrt n)) by span
          until (> (length relations) (+ 5 (length base)))
          do (loop for p in base
                   for root in roots
                   for k from 0
                   do (setf (aref offsets k)
                            (remove-duplicates (list (mod (- root start) p)
                                                     (mod (- (- root) start) p)))))
             (sieve-block sums primes logs offsets)
             (let ((goal (- (log (float (- (expt (+ start span) 2) n) 1d0))
                            (* 2 (log (float bound))))))
               (dotimes (i span)
                 (when (> (aref sums i) goal)
                   (let* ((x (+ start i))
                          (value (- (* x x) n))
                          (vector (block-vector value i primes offsets)))
                     (when vector
                       (push (list x value vector) relations)))))))
    (combine relations n)))
```

Add to the end of `tests.lisp`:

```lisp
(5am:test quadratic-sieve-divides
  "QUADRATIC-SIEVE's factors divide N"
  (let ((5am:*num-trials* 10))
    (5am:for-all ((p (5am:gen-integer :min 1000000000 :max 100000000000))
                  (q (5am:gen-integer :min 1000000000 :max 100000000000)))
      (let* ((n (* (next-prime p) (next-prime q)))
             (factor (quadratic-sieve n)))
        (5am:is (and factor (< 1 factor n) (zerop (mod n factor))))))))
```

### In the REPL

Run the first five forms before you load the new version, so that you are measuring the old one:

```lisp
(in-package :number-theory)

(require :sb-sprof)

(defparameter *n* (* (next-prime (expt 10 19)) (next-prime (* 3 (expt 10 19)))))

(time (quadratic-sieve *n*))

(sb-sprof:with-profiling (:max-samples 40000 :mode :cpu)
  (quadratic-sieve *n*))

(sb-sprof:report :type :flat :max 8)

(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(time (quadratic-sieve *n*))

(sb-sprof:with-profiling (:max-samples 40000 :mode :cpu :reset t)
  (quadratic-sieve *n*))

(sb-sprof:report :type :flat :max 8)
```

### What You Should See

```lisp
* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (require :sb-sprof)
("SB-SPROF")

* (defparameter *n* (* (next-prime (expt 10 19)) (next-prime (* 3 (expt 10 19)))))
*N*

* (time (quadratic-sieve *n*))
Evaluation took:
  4.247 seconds of real time
  4.237282 seconds of total run time (4.225401 user, 0.011881 system)
  [ Real times consist of 0.044 seconds GC time, and 4.203 seconds non-GC time. ]
  [ Run times consist of 0.030 seconds GC time, and 4.208 seconds non-GC time. ]
  99.76% CPU
  8,915,472,472 processor cycles
  2,508,658,304 bytes consed

30000000000000000041

* (sb-sprof:with-profiling (:max-samples 40000 :mode :cpu)
    (quadratic-sieve *n*))
30000000000000000041

* (sb-sprof:report :type :flat :max 8)

Number of samples:   399
Sample interval:     0.01 seconds
Total sampling time: 3.99 seconds
Graph cycles:        0
Sampled threads:
   #<THREAD tid=12176 "main thread" RUNNING {1200038003}> (264/1048576 bytes, 1 hash buckets)
   #<THREAD tid=12178 RUNNING {120BC2BAA3}> (23304/1048576 bytes, 129 hash buckets)

           Self        Total        Cumul
  Nr  Count     %  Count     %  Count     %    Calls  Function
------------------------------------------------------------------------
   2     84  21.1    159  39.8     84  21.1        -  FLOOR
   4     80  20.1    336  84.2    164  41.1        -  QUADRATIC-SIEVE
   6     55  13.8     77  19.3    219  54.9        -  SB-BIGNUM:BIGNUM-TRUNCATE-SINGLE-DIGIT
   8     35   8.8     35   8.8    254  63.7        -  SB-KERNEL:TWO-ARG-+
------------------------------------------------------------------------
         20   5.0                                     elsewhere
#<SB-SPROF::CALL-GRAPH 399 samples {120F09E903}>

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
 Did 23 checks.
    Pass: 23 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (time (quadratic-sieve *n*))
Evaluation took:
  2.436 seconds of real time
  2.435712 seconds of total run time (2.427721 user, 0.007991 system)
  [ Real times consist of 0.020 seconds GC time, and 2.416 seconds non-GC time. ]
  [ Run times consist of 0.015 seconds GC time, and 2.421 seconds non-GC time. ]
  100.00% CPU
  5,116,137,120 processor cycles
  1,461,872,896 bytes consed

30000000000000000041

* (sb-sprof:with-profiling (:max-samples 40000 :mode :cpu :reset t)
    (quadratic-sieve *n*))
30000000000000000041

* (sb-sprof:report :type :flat :max 8)

Number of samples:   248
Sample interval:     0.01 seconds
Total sampling time: 2.48 seconds
Graph cycles:        0
Sampled threads:
   #<THREAD tid=12176 "main thread" RUNNING {1200038003}> (264/1048576 bytes, 1 hash buckets)
   #<THREAD tid=12178 RUNNING {120BC2BAA3}> (17776/1048576 bytes, 97 hash buckets)

           Self        Total        Cumul
  Nr  Count     %  Count     %  Count     %    Calls  Function
------------------------------------------------------------------------
   2     86  34.7    117  47.2     86  34.7        -  BLOCK-VECTOR
   4     34  13.7     35  14.1    120  48.4        -  SIEVE-BLOCK
   6     27  10.9     27  10.9    147  59.3        -  SB-KERNEL:%MEMBER-EQ
   8     25  10.1    226  91.1    172  69.4        -  QUADRATIC-SIEVE
------------------------------------------------------------------------
          8   3.2                                     elsewhere
#<SB-SPROF::CALL-GRAPH 248 samples {120B12C383}>
```

The first profile shows where the old version spends its time.  The *Self* column counts the samples taken inside each function itself, and *Total* counts the samples taken anywhere below it, so `quadratic-sieve` is near the top of Total, since everything happens inside it.  The divisions inside `smooth-vector`, which show up as `floor` and `bignum-truncate-single-digit`, take a large share of the samples, and generic arithmetic, such as `two-arg-+`, accounts for much of the rest.  The rows are numbered with gaps, and there may be a line for more than one thread, depending on where you run it, which doesn't change what the counts mean.

With the new version, the same number takes noticeably less time, and allocates about a gigabyte less along the way.  In the second profile, `sieve-block` takes only a small share of the time, even though it does the most work, because its loop now compiles to a few machine instructions, and `floor` has dropped out of the top of the list altogether.  `block-vector` is at the top now, mostly because of the candidates that pass the threshold but turn out not to be smooth, which it has to check against every prime.  That is where you would look next, by tuning the threshold, and measuring again.

`(optimize speed)` also makes the compiler tell you about everything it couldn't optimize, as notes, when it compiles `factors.lisp`.  With `:silent t`, you won't see them, but you can read them by loading the library without it.  Declarations like these are a promise to the compiler, and in code compiled with low safety, a broken promise can give you wrong answers without any error, which is why they are worth keeping to the few places where the profile says they matter, and why the new test checks the sieve on random products of two primes, ten of them rather than a hundred, since each one takes the sieve a moment.

<ul class="pager">
  <li class="previous"><a href="/book/1-28-27-even-more-polynomials/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-29-memory/">Next &raquo;</a><li>
</ul>
