<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">The Quadratic Sieve</li>
</ol>

## Exercise 1.28.22

# The Quadratic Sieve

When `x` is just above the square root of `n`, `x` squared minus `n` is a small number, and it has the same square as `x` modulo `n`, since the two differ by exactly `n`.  Small numbers are far more likely to be smooth, so this is a much better place to look than Dixon's random squares.  Carl Pomerance turned this into the *quadratic sieve* in 1981, and for over a decade, it was the fastest method known for numbers like RSA keys.

The other half of the idea is how to find the smooth ones.  A prime `p` divides `x` squared minus `n` exactly when `x` squared leaves the same remainder as `n` modulo `p`, so `x` has to be one of the two square roots of `n` modulo `p`, which `sqrt-mod` finds.  From there, every `p`-th value of `x` is divisible by `p`, which is a pattern that you can mark with a sieve, just as you did for primes in the sieve of Eratosthenes.  This only works for primes where `n` has a square root, so the list of primes, called the *factor base*, keeps only those, which is where `jacobi` comes in.

Rather than dividing, the sieve adds up the logarithm of each prime at every position it divides.  A value of `x` squared minus `n` whose sum comes close to its own logarithm is probably smooth, and only those few are checked with `smooth-vector`.  The rest of the method is the same as Dixon's, and `combine` from the last exercise does all of it.

### In the File

Add to the end of `factors.lisp`:

```lisp
(defun factor-base (n bound)
  "Return the primes below BOUND that can divide X squared minus N."
  (remove-if-not (lambda (p) (or (= p 2) (= 1 (jacobi n p))))
                 (primes-below bound)))

(defun sieve-bound (n)
  "Return a good bound for the factor base of N, from its size."
  (max 100 (round (* 2 (exp (* 1/2 (sqrt (* (log n) (log (log n))))))))))

(defun quadratic-sieve (n &key (bound (sieve-bound n)) (span 100000))
  "Look for a factor of N with the quadratic sieve, using the primes below
BOUND, and sieving SPAN numbers at a time."
  (let* ((base (factor-base n bound))
         (roots (mapcar (lambda (p) (if (= p 2) (mod n 2) (sqrt-mod n p)))
                        base))
         (logs (mapcar (lambda (p) (log (float p))) base))
         (sums (make-array span :element-type 'single-float))
         (relations '()))
    (loop for start from (1+ (isqrt n)) by span
          until (> (length relations) (+ 5 (length base)))
          do (fill sums 0.0)
             (loop for p in base
                   for root in roots
                   for log in logs
                   do (dolist (r (remove-duplicates (list root (mod (- root) p))))
                        (loop for i from (mod (- r start) p) below span by p
                              do (incf (aref sums i) log))))
             (let ((goal (- (log (float (- (expt (+ start span) 2) n) 1d0))
                            (* 2 (log (float bound))))))
               (dotimes (i span)
                 (when (> (aref sums i) goal)
                   (let* ((x (+ start i))
                          (value (- (* x x) n))
                          (vector (smooth-vector value base)))
                     (when vector
                       (push (list x value vector) relations)))))))
    (combine relations n)))
```

Add to the exports in `package.lisp`:

```lisp
#:quadratic-sieve
```

### In the REPL

```lisp
(ql:quickload "number-theory" :silent t)

(in-package :number-theory)

(factor-base (* 1000003 1000033) 50)

(time (quadratic-sieve (* (next-prime (expt 10 14))
                          (next-prime (* 3 (expt 10 14))))))

(sieve-bound (* (next-prime (expt 10 19)) (next-prime (* 3 (expt 10 19)))))

(time (quadratic-sieve (* (next-prime (expt 10 19))
                          (next-prime (* 3 (expt 10 19))))))

(time (quadratic-sieve (* (next-prime (expt 10 20))
                          (next-prime (* 3 (expt 10 20))))))
```

### What You Should See

```lisp
* (ql:quickload "number-theory" :silent t)
("number-theory")

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (factor-base (* 1000003 1000033) 50)
(2 3 5 11 23 31 37 43)

* (time (quadratic-sieve (* (next-prime (expt 10 14))
                            (next-prime (* 3 (expt 10 14))))))
Evaluation took:
  0.088 seconds of real time
  0.089855 seconds of total run time (0.089803 user, 0.000052 system)
  102.27% CPU
  189,346,022 processor cycles
  24,862,336 bytes consed

300000000000089

* (sieve-bound (* (next-prime (expt 10 19)) (next-prime (* 3 (expt 10 19)))))
42576

* (time (quadratic-sieve (* (next-prime (expt 10 19))
                            (next-prime (* 3 (expt 10 19))))))
Evaluation took:
  3.976 seconds of real time
  3.968526 seconds of total run time (3.948594 user, 0.019932 system)
  [ Real times consist of 0.012 seconds GC time, and 3.964 seconds non-GC time. ]
  [ Run times consist of 0.026 seconds GC time, and 3.943 seconds non-GC time. ]
  99.82% CPU
  8,349,162,726 processor cycles
  2,509,330,192 bytes consed

30000000000000000041

* (time (quadratic-sieve (* (next-prime (expt 10 20))
                            (next-prime (* 3 (expt 10 20))))))
Evaluation took:
  7.940 seconds of real time
  7.927591 seconds of total run time (7.927574 user, 0.000017 system)
  [ Real times consist of 0.036 seconds GC time, and 7.904 seconds non-GC time. ]
  [ Run times consist of 0.043 seconds GC time, and 7.885 seconds non-GC time. ]
  99.85% CPU
  16,672,979,878 processor cycles
  5,474,062,688 bytes consed

300000000000000000053
```

Only about half of the primes below 50 make it into the factor base, since the others can never divide `x` squared minus `n` for this `n`, and sieving with them would only waste time.

`sieve-bound` chooses the size of the factor base, with a formula from the theory of smooth numbers.  A larger factor base makes smooth numbers more common, but you need more of them, and each one takes longer to check, and this formula balances the two.  The theory only tells you how the bound grows with `n`, though, and the factor of 2 in front is what measuring showed to be fastest for numbers of this size.  The `goal` in the sieve leaves room for the largest prime in the base to be missing twice over, since the logarithms are only approximate, and powers of primes are only counted once.

The product of two primes of fifteen digits falls apart in a fraction of a second, and the product of two primes of twenty digits, which is as large as a 128-bit integer can be, takes several seconds.  The last number is Baslim's public key from Exercise 1.28.14, and the Sargon's police now have its factors.  For numbers of this size, the quadratic sieve is far faster than anything else in this chapter, because its time depends only on the size of `n`, and grows much more slowly than the rho algorithm's.  Its time still grows faster than any power of the number of digits, though, and for a 2048-bit RSA key, it would take longer than the age of the universe on every computer in the world.  The number field sieve, which you will meet in Extra Credit Exercise 1.28.32, is faster still for very large numbers, and it holds every record for factorizing RSA's challenge numbers, at over 800 bits, which is still far short of 2048.

<ul class="pager">
  <li class="previous"><a href="/book/1-28-21-smooth/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-23-choosing/">Next &raquo;</a><li>
</ul>
