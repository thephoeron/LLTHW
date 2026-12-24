<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Square Roots in a Modulus</li>
</ol>

## Exercise 1.28.16

# Square Roots in a Modulus

Knowing that a number has a square root isn't the same as having it.  When `p` leaves a remainder of 3 after dividing by 4, there is a shortcut, since `a` to the power of (`p` + 1)/4 is a square root, but otherwise, you need the algorithm that Alberto Tonelli published in 1891, and Daniel Shanks rediscovered in 1973.

The *Tonelli-Shanks algorithm* writes `p` - 1 as an odd number `q` times a power of 2, like the Miller-Rabin test, and starts from a guess, `a` to the power of (`q` + 1)/2.  The square of the guess is `a` times a correction, and the correction has an order that's a power of 2.  Each step multiplies the guess by a power of a number that has no square root, which is enough to halve the order of the correction, and when the correction reaches 1, the guess is the root.  The number of steps is at most the number of 2s in `p` - 1.

Modulo a product of two primes, a square has four roots, one for each combination of the two roots modulo each prime, which you can put together with the Chinese remainder theorem.  If you know two of them that aren't simply each other's negative, the factors fall out of `gcd`.  This idea, two numbers with the same square, is what the most powerful factorizing methods in this chapter are built on.

### In the File

Add to the end of `modular.lisp`:

```lisp
(defun sqrt-mod (a p)
  "Return a square root of A modulo the odd prime P, or NIL if there is none."
  (setf a (mod a p))
  (cond ((zerop a) 0)
        ((/= 1 (jacobi a p)) nil)
        (t (let ((q (1- p))
                 (s 0)
                 (z 2))
             (loop while (evenp q)
                   do (setf q (ash q -1))
                      (incf s))
             (loop until (= -1 (jacobi z p))
                   do (incf z))
             (let ((m s)
                   (c (power-mod z q p))
                   (root (power-mod a (ash (1+ q) -1) p))
                   (correction (power-mod a q p)))
               (loop until (= correction 1)
                     do (let* ((i (loop for i from 1
                                        for x = (mod (* correction correction) p)
                                          then (mod (* x x) p)
                                        when (= x 1)
                                          return i))
                               (b (power-mod c (expt 2 (- m i 1)) p)))
                          (setf m i
                                c (mod (* b b) p)
                                correction (mod (* correction c) p)
                                root (mod (* root b) p))))
               root)))))
```

Add to the exports in `package.lisp`:

```lisp
#:sqrt-mod
```

Add to the end of `tests.lisp`:

```lisp
(5am:test sqrt-mod-squares
  "SQRT-MOD finds a root whenever there is one"
  (5am:for-all ((a (5am:gen-integer :min 0 :max (expt 10 30)))
                (n (5am:gen-integer :min 3 :max (expt 10 30))))
    (let* ((p (next-prime n))
           (root (sqrt-mod a p)))
      (if (= -1 (jacobi a p))
          (5am:is (null root))
          (5am:is (= (mod a p) (mod (* root root) p)))))))
```

### In the REPL

```lisp
(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(in-package :number-theory)

(sqrt-mod 10 13)

(mod (* 7 7) 13)

(sqrt-mod 5 13)

(defparameter *p* (next-prime (expt 10 30)))

(sqrt-mod 2 *p*)

(mod (expt (sqrt-mod 2 *p*) 2) *p*)

(defparameter *n* (* 1000003 1000033))

(defparameter *roots*
  (loop for rp in (list (sqrt-mod 4 1000003) (- 1000003 (sqrt-mod 4 1000003)))
        append (loop for rq in (list (sqrt-mod 4 1000033)
                                     (- 1000033 (sqrt-mod 4 1000033)))
                     collect (chinese-remainder (list rp rq)
                                                '(1000003 1000033)))))

*roots*

(mapcar (lambda (root) (mod (* root root) *n*)) *roots*)

(gcd (- (second *roots*) (first *roots*)) *n*)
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
 Did 17 checks.
    Pass: 17 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (sqrt-mod 10 13)
7

* (mod (* 7 7) 13)
10

* (sqrt-mod 5 13)
NIL

* (defparameter *p* (next-prime (expt 10 30)))
*P*

* (sqrt-mod 2 *p*)
604253209437939384321605989504

* (mod (expt (sqrt-mod 2 *p*) 2) *p*)
2

* (defparameter *n* (* 1000003 1000033))
*N*

* (defparameter *roots*
    (loop for rp in (list (sqrt-mod 4 1000003) (- 1000003 (sqrt-mod 4 1000003)))
          append (loop for rq in (list (sqrt-mod 4 1000033)
                                       (- 1000033 (sqrt-mod 4 1000033)))
                       collect (chinese-remainder (list rp rq)
                                                  '(1000003 1000033)))))
*ROOTS*

* *roots*
(933366800090 1000036000097 2 66669200009)

* (mapcar (lambda (root) (mod (* root root) *n*)) *roots*)
(4 4 4 4)

* (gcd (- (second *roots*) (first *roots*)) *n*)
1000003
```

7 is a square root of 10 modulo 13, and 5 has none, so `sqrt-mod` returns `NIL`.  For a prime of thirty digits, the root of 2 takes no time at all, and squaring it gives back 2.

The four square roots of 4 modulo 1000003 times 1000033 come out of `chinese-remainder`, and every one of them squares to 4.  Two of them are the ones that you would expect, 2 and its negative.  The other two are 2 modulo one prime and -2 modulo the other, and the difference between the first two roots in the list is a multiple of one prime, but not the other, so `gcd` with `n` gives you that prime.

You built these roots from the factors, which is cheating, but the argument works in the other direction too.  If you had a way of finding square roots modulo `n` without the factors, you could square a random number, ask for a root of the result, and half of the time, you would get one of the two unexpected roots, and a factor.  So finding square roots modulo `n` is exactly as hard as factorizing it.  Michael Rabin based a cryptosystem on this in 1979, and the last part of this chapter looks for pairs of numbers with the same square by other means.
<ul class="pager">
  <li class="previous"><a href="/book/1-28-15-jacobi/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-17-fermat-pollard/">Next &raquo;</a><li>
</ul>
