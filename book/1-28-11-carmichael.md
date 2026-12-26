<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">The Carmichael Functions</li>
</ol>

## Exercise 1.28.11

# The Carmichael Functions

Euler's exponent always works, but it's often larger than it has to be.  Modulo 8, for example, the totient is 4, and yet each of the odd numbers 1, 3, 5 and 7 gives a remainder of 1 when you square it.  In 1910, Robert Carmichael described the smallest exponent that works for every base at once, which is now called the *Carmichael function*, and usually written with the Greek letter lambda.

It's calculated from the prime powers, like the totient, but the pieces are combined with the least common multiple in place of the product, since each piece only has to divide the exponent.  For most prime powers, the piece is the same as the totient.  The exception is a power of 2 from 8 upwards, where it's half of the totient, which is why 8 gives you 2 and not 4.

### In the File

Add to the end of `modular.lisp`:

```lisp
(defun carmichael-lambda (n)
  "Return the smallest exponent E that gives A to the power of E = 1 modulo N,
for every A with no factor in common with N."
  (reduce #'lcm (prime-powers n)
          :key (lambda (power)
                 (destructuring-bind (prime . exponent) power
                   (if (and (= prime 2) (>= exponent 3))
                       (expt 2 (- exponent 2))
                       (* (expt prime (1- exponent)) (1- prime)))))
          :initial-value 1))
```

Add to the exports in `package.lisp`:

```lisp
#:carmichael-lambda
```

Add to the end of `tests.lisp`:

```lisp
(defun simple-lambda (n)
  "Return Carmichael's function of N, by trying every exponent in turn."
  (loop for e from 1
        when (loop for a from 1 to n
                   always (or (/= 1 (gcd a n))
                              (= (mod 1 n) (power-mod a e n))))
          return e))

(5am:test carmichael-lambda-is-smallest
  "CARMICHAEL-LAMBDA is the smallest exponent"
  (5am:for-all ((n (5am:gen-integer :min 1 :max 2000)))
    (5am:is (= (simple-lambda n) (carmichael-lambda n)))))
```

### In the REPL

```lisp
(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(in-package :number-theory)

(mapcar (lambda (a) (power-mod a 2 8)) '(1 3 5 7))

(list (totient 8) (carmichael-lambda 8))

(list (totient 561) (carmichael-lambda 561))

(loop for a from 2 below 561
      always (or (/= 1 (gcd a 561))
                 (= 1 (power-mod a 80 561))))

(list (totient (* 61 53)) (carmichael-lambda (* 61 53)))

(loop for n from 1 to 30
      collect (carmichael-lambda n))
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
 Did 13 checks.
    Pass: 13 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (mapcar (lambda (a) (power-mod a 2 8)) '(1 3 5 7))
(1 1 1 1)

* (list (totient 8) (carmichael-lambda 8))
(4 2)

* (list (totient 561) (carmichael-lambda 561))
(320 80)

* (loop for a from 2 below 561
        always (or (/= 1 (gcd a 561))
                   (= 1 (power-mod a 80 561))))
T

* (list (totient (* 61 53)) (carmichael-lambda (* 61 53)))
(3120 780)

* (loop for n from 1 to 30
        collect (carmichael-lambda n))
(1 1 2 2 4 2 6 2 6 4 10 2 12 6 4 4 16 6 18 4 6 10 22 2 20 12 18 6 28 4)
```

`simple-lambda` is in the tests, rather than the library, because it's far too slow to be useful.  It tries each exponent in turn, and checks every base with it, but for numbers up to 2000, that's still quick enough to test the real function against.  `(mod 1 n)` is there for `n` = 1, where every number is 0, including 1.

561 is the Carmichael number from Exercise 1.28.5, and now you can see why it fools Fermat's test.  Its Carmichael function is 80, and since 80 divides 560, every base with no factor in common with 561, raised to the power of 560, gives a remainder of 1.  The totient alone wouldn't show you this, because 320 doesn't divide 560.

For 61 times 53, the Carmichael function is 780, exactly a quarter of the totient.  You will be using exactly these numbers in Exercise 1.28.14, and a smaller exponent means less work for RSA.

The values from 1 to 30 follow a much less regular pattern than the numbers themselves, and the Carmichael function is never larger than the totient, and always divides it.
<ul class="pager">
  <li class="previous"><a href="/book/1-28-10-totient/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-12-order/">Next &raquo;</a><li>
</ul>
