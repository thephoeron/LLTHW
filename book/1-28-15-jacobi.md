<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">The Jacobi Function</li>
</ol>

## Exercise 1.28.15

# The Jacobi Function

Modulo a prime, only half of the numbers from 1 to `p` - 1 have a square root, because `x` and `p` - `x` always have the same square.  The numbers that do are called *quadratic residues*, and the quadratic sieve in Exercise 1.28.22 depends on telling them apart from the ones that aren't.

Euler gave a test for it, which follows from Fermat's little theorem.  Raising `a` to the power of (`p` - 1)/2 gives a square root of 1, which modulo a prime can only be 1 or -1, and it's 1 exactly when `a` is a quadratic residue.  That takes a `power-mod`, which is quick, but there is an even quicker way, without any exponents at all.  Carl Friedrich Gauss proved the *law of quadratic reciprocity* in 1796, which relates the answer for `a` modulo `p` to the answer for `p` modulo `a`, and swapping them back and forth, while reducing them each time, works much like Euclid's algorithm.  Carl Jacobi extended the function to any odd modulus in 1837, which is what makes it possible to compute it this way, since the numbers that turn up along the way aren't always prime.

### In the File

Add to the end of `modular.lisp`:

```lisp
(defun euler-criterion (a p)
  "Return 1 if A is a square modulo the odd prime P, -1 if not, and 0
if P divides A."
  (let ((result (power-mod a (/ (1- p) 2) p)))
    (if (= result (1- p)) -1 result)))

(defun jacobi (a n)
  "Return the Jacobi symbol of A over the odd number N."
  (loop with result = 1
        do (setf a (mod a n))
           (loop while (and (plusp a) (evenp a))
                 do (setf a (/ a 2))
                    (when (member (mod n 8) '(3 5))
                      (setf result (- result))))
           (when (zerop a)
             (return (if (= n 1) result 0)))
           (when (= 3 (mod a 4) (mod n 4))
             (setf result (- result)))
           (rotatef a n)))
```

Add to the exports in `package.lisp`:

```lisp
#:euler-criterion #:jacobi
```

Add to the end of `tests.lisp`:

```lisp
(5am:test jacobi-agrees
  "JACOBI agrees with Euler's criterion for primes"
  (5am:for-all ((a (5am:gen-integer :min 0 :max (expt 10 20)))
                (n (5am:gen-integer :min 3 :max (expt 10 20))))
    (let ((p (next-prime n)))
      (5am:is (= (euler-criterion a p) (jacobi a p))))))
```

### In the REPL

```lisp
(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(in-package :number-theory)

(sort (remove-duplicates (loop for x from 1 below 11
                               collect (mod (* x x) 11)))
      #'<)

(loop for a from 1 below 11
      collect (euler-criterion a 11))

(loop for a from 1 below 11
      collect (jacobi a 11))

(jacobi 2 15)

(sort (remove-duplicates (loop for x from 0 below 15
                               collect (mod (* x x) 15)))
      #'<)

(jacobi 7 15)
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
 Did 16 checks.
    Pass: 16 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (sort (remove-duplicates (loop for x from 1 below 11
                                 collect (mod (* x x) 11)))
        #'<)
(1 3 4 5 9)

* (loop for a from 1 below 11
        collect (euler-criterion a 11))
(1 -1 1 1 1 -1 -1 -1 1 -1)

* (loop for a from 1 below 11
        collect (jacobi a 11))
(1 -1 1 1 1 -1 -1 -1 1 -1)

* (jacobi 2 15)
1

* (sort (remove-duplicates (loop for x from 0 below 15
                                 collect (mod (* x x) 15)))
        #'<)
(0 1 4 6 9 10)

* (jacobi 7 15)
-1
```

Modulo 11, the squares of 1 to 10 come out as just five different numbers, 1, 3, 4, 5 and 9, and both functions give 1 for exactly those, and -1 for the rest.  In `jacobi`, the inner loop takes out the factors of 2, each of which flips the sign when `n` leaves a remainder of 3 or 5 when divided by 8.  The swap with `rotatef` is quadratic reciprocity, which flips the sign only when both numbers leave a remainder of 3 when divided by 4.

For a modulus that isn't prime, the answer means less.  A result of -1 still proves that `a` has no square root, as with 7 modulo 15, but a result of 1 proves nothing.  The Jacobi function of 2 over 15 is 1, and yet the squares modulo 15 are only 0, 1, 4, 6, 9 and 10.  The function multiplies the answers for 3 and 5, and since 2 is a square modulo neither of them, the two -1s multiply to 1.

You will only be using `jacobi` with prime moduli in the rest of this chapter, where it's exact, and its speed matters, because the quadratic sieve calls it for every prime in its list.
<ul class="pager">
  <li class="previous"><a href="/book/1-28-14-secret/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-16-square-roots/">Next &raquo;</a><li>
</ul>
