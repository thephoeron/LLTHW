<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Factorizing with Look-up Tables</li>
</ol>

## Exercise 1.28.3

# Factorizing with Look-up Tables

The sieve of Eratosthenes crosses out the multiples of each prime, and throws away everything it learns along the way except a single bit for each number.  If you keep a little more, and record the prime that crossed each number out first, you end up with the smallest prime factor of every number up to the limit.  To factorize any of those numbers, you look up its smallest factor, divide it out, and look up the smallest factor of what's left, which takes one step for each factor, with no division at all except the one that you already know will work.

The price is memory.  A table of a million entries, each large enough for any prime below a million, takes four megabytes, where the bit-vector in `primes-below` took about 125 kilobytes.  For a library, that's a reasonable trade, and the table only has to be made once, when the library is loaded.

The table also helps with numbers far larger than its limit, because the small primes in it are the factors that turn up most often.  Dividing them out first leaves a smaller number to work on, which is often prime, and if it isn't, the methods in the rest of this chapter have less work to do.

### In the File

Add to the end of `primes.lisp`:

```lisp
(defun factor-table (limit)
  "Return a vector of the smallest prime factor of every integer below LIMIT."
  (let ((table (make-array limit :element-type '(unsigned-byte 32)
                                 :initial-element 0)))
    (loop for n from 2 below limit
          when (zerop (aref table n))
            do (loop for multiple from n below limit by n
                     when (zerop (aref table multiple))
                       do (setf (aref table multiple) n)))
    table))

(defparameter *factor-table* (factor-table 1000000)
  "The smallest prime factor of every integer below a million.")
```

Add to the end of `factors.lisp`:

```lisp
(defun table-factorize (n &optional (table *factor-table*))
  "Return the prime factors of N, which has to be below the length of TABLE."
  (loop while (> n 1)
        for factor = (aref table n)
        collect factor
        do (setf n (/ n factor))))

(defun small-factors (n &optional (limit 10000))
  "Divide the primes below LIMIT out of N.  Return them, and what's left."
  (let ((factors '()))
    (dolist (prime (primes-below limit))
      (loop while (zerop (mod n prime))
            do (push prime factors)
               (setf n (/ n prime))))
    (values (nreverse factors) n)))
```

Add to the exports in `package.lisp`:

```lisp
#:table-factorize #:small-factors
```

Add to the end of `tests.lisp`:

```lisp
(5am:test table-agrees
  "TABLE-FACTORIZE agrees with FACTORIZE"
  (5am:for-all ((n (5am:gen-integer :min 1 :max 999999)))
    (5am:is (equal (factorize n) (table-factorize n)))))

(5am:test small-factors-multiply-back
  "SMALL-FACTORS returns all of N"
  (5am:for-all ((n (5am:gen-integer :min 1 :max (expt 10 30))))
    (multiple-value-bind (factors rest) (small-factors n)
      (5am:is (= n (* rest (reduce #'* factors))))
      (5am:is (every #'simple-primep factors)))))
```

### In the REPL

```lisp
(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(in-package :number-theory)

(subseq *factor-table* 0 20)

(table-factorize 720720)

(time (table-factorize 999983))

(array-element-type *factor-table*)

(small-factors (1+ (expt 10 20)))

(small-factors (* 2 3 3 101 1000000007))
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

* (subseq *factor-table* 0 20)
#(0 0 2 3 2 5 2 7 2 3 2 11 2 13 2 3 2 17 2 19)

* (table-factorize 720720)
(2 2 2 2 3 3 5 7 11 13)

* (time (table-factorize 999983))
Evaluation took:
  0.000 seconds of real time
  0.000002 seconds of total run time (0.000002 user, 0.000000 system)
  100.00% CPU
  2,792 processor cycles
  0 bytes consed

(999983)

* (array-element-type *factor-table*)
(UNSIGNED-BYTE 32)

* (small-factors (1+ (expt 10 20)))
(73 137)
9999000099990001

* (small-factors (* 2 3 3 101 1000000007))
(2 3 3 101)
1000000007
```

In the first twenty entries of the table, each prime has itself as its smallest factor, each even number has 2, and 0 and 1 have 0, since neither of them has any prime factors.  The type `(unsigned-byte 32)` tells Lisp that every element is a whole number from 0 to just over four billion, so that it can store them in four bytes each, in place of the eight bytes it would take for a general vector, which can hold anything.

720720 has ten prime factors, and the table finds all of them in ten steps.  For 999983, the largest prime below a million, it takes a single step, where trial division would have tried around 330 divisors before giving up.

`small-factors` uses the same idea for larger numbers, without the table, by dividing out every prime below ten thousand.  It returns two values, so that you can tell the factors that it found from the part of the number that it couldn't break down.  For 10^20 + 1, that part is still a number of sixteen digits, and you will be able to factorize it by Exercise 1.28.18.  For the second example, the part that's left is the prime 1000000007, which `primep` can confirm in a fraction of a second.
<ul class="pager">
  <li class="previous"><a href="/book/1-28-02-primes-revisited/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-04-power-mod/">Next &raquo;</a><li>
</ul>
