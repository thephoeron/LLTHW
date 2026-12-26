<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Alternate Approaches to Factorization</li>
</ol>

## Exercise 1.28.17

# Alternate Approaches to Factorization

Trial division takes time in proportion to the smallest factor, so it's quick when a number has a small factor, and hopeless when it doesn't.  There are other methods that are quick in different circumstances, and the next few exercises collect them.  None of them is good for every number, but each of them is unbeatable for some.

Fermat found the first one.  If you can write `n` as the difference of two squares, `x` squared minus `y` squared, then it's `x` - `y` times `x` + `y`, and you have two factors.  When the factors are close together, `x` is just above the square root of `n`, so you start there, and count upwards until `x` squared minus `n` is a perfect square.

John Pollard found the second one in 1974, using Fermat's little theorem.  If `p` is a prime factor of `n`, then raising 3 to any multiple of `p` - 1 gives 1 modulo `p`, and `gcd` with `n` then reveals `p`.  You don't know `p`, but if `p` - 1 has only small prime factors, then the product of all the small prime powers is a multiple of it, so you raise 3 to each of them in turn, and check `gcd` after each step.  This is called the *p - 1 method*, and it works whenever one of the factors is just above a number with only small factors, no matter how large that factor is.

### In the File

Add to the end of `factors.lisp`:

```lisp
(defun fermat-factor (n &key (steps 100000))
  "Look for a factor of the odd number N as a difference of two squares,
for at most STEPS steps.  Return the factor, or NIL."
  (loop repeat steps
        for x from (1+ (isqrt (1- n)))
        for y = (isqrt (- (* x x) n))
        when (= (* y y) (- (* x x) n))
          return (- x y)))

(defun pollard-p-1 (n &key (bound 100000))
  "Look for a prime factor P of N, where P - 1 has no prime factor above
BOUND.  Return the factor, or NIL."
  (let ((a 3))
    (dolist (prime (primes-below bound) nil)
      (loop repeat (floor (log bound prime))
            do (setf a (power-mod a prime n))
               (let ((g (gcd (1- a) n)))
                 (cond ((= g n) (return-from pollard-p-1 nil))
                       ((> g 1) (return-from pollard-p-1 g))))))))
```

Add to the exports in `package.lisp`:

```lisp
#:fermat-factor #:pollard-p-1
```

Add to the end of `tests.lisp`:

```lisp
(5am:test fermat-factor-divides
  "FERMAT-FACTOR finds factors that are close"
  (5am:for-all ((n (5am:gen-integer :min 1000 :max (expt 10 15)))
                (gap (5am:gen-integer :min 1 :max 1000)))
    (let ((p (next-prime n))
          (q (next-prime (+ n gap))))
      (5am:is (member (fermat-factor (* p q)) (list p q))))))
```

### In the REPL

```lisp
(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(in-package :number-theory)

(time (fermat-factor (* 1000003 1000033)))

(fermat-factor (* 3 1000003))

(time (pollard-p-1 (1+ (expt 2 64))))

(factorize 274176)

(factorize 67280421310720)

(pollard-p-1 (* 1000000000039 (next-prime (expt 10 20))))

(factorize 1000000000038)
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
 Did 18 checks.
    Pass: 18 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (time (fermat-factor (* 1000003 1000033)))
Evaluation took:
  0.000 seconds of real time
  0.000002 seconds of total run time (0.000001 user, 0.000001 system)
  100.00% CPU
  2,306 processor cycles
  0 bytes consed

1000003

* (fermat-factor (* 3 1000003))
NIL

* (time (pollard-p-1 (1+ (expt 2 64))))
Evaluation took:
  0.000 seconds of real time
  0.000745 seconds of total run time (0.000745 user, 0.000000 system)
  100.00% CPU
  1,562,700 processor cycles
  229,280 bytes consed

274177

* (factorize 274176)
(2 2 2 2 2 2 2 2 3 3 7 17)

* (factorize 67280421310720)
(2 2 2 2 2 2 2 2 5 47 373 2998279)

* (pollard-p-1 (* 1000000000039 (next-prime (expt 10 20))))
NIL

* (factorize 1000000000038)
(2 3 13 17 29 26005097)
```

For two primes only thirty apart, Fermat's method finds them in its very first step, since `x` is the number halfway between them, and `y` is half of the gap.  For 3 times 1000003, the factors are far apart, and the method gives up after 100,000 steps, when trial division would have found 3 straight away.

2^64 + 1 is one of the numbers that Fermat believed were all prime.  In 1880, Fortuné Landry worked out its factors by hand, at the age of 82, and the p - 1 method finds them in a moment, because 274177 - 1 is 2^8 times 3^2 times 7 times 17.  The other factor, minus 1, has a prime factor of seven digits, so the method finds the small factor long before the large one.  The base is 3 rather than 2, because squaring 2 seven times gives 2^128, which is 1 modulo 2^64 + 1, and so modulo both of its factors at once, and `gcd` would give you nothing but the number itself.

1000000000039 - 1 has a prime factor of eight digits, larger than the bound, so the method finds nothing.  Pollard's method is a gamble on how a factor was made, rather than on how large it is.  Cryptographers have chosen their primes to avoid it for decades, although an RSA key made with random primes of hundreds of digits is safe from it anyway, because almost no primes that large are so close to a number with only small factors.
<ul class="pager">
  <li class="previous"><a href="/book/1-28-16-square-roots/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-18-rho/">Next &raquo;</a><li>
</ul>
