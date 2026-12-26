<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Even More Polynomials</li>
</ol>

## Exercise 1.28.27

# Even More Polynomials

Modulo a prime `p`, every coefficient is one of `p` numbers, so a polynomial has only `p` possible values of `x` to try.  Finding its roots is a matter of trying them all, as long as `p` is small.  For a large `p`, there is a better way, which uses Fermat's little theorem again: every number from 0 to `p` - 1 is a root of `x`^`p` - `x`, so the greatest common divisor of a polynomial with `x`^`p` - `x` is the product of all of its factors of degree 1, one for each root.

`x`^`p` is far too large to write out when `p` is large, but you only need its remainder after dividing by the polynomial, which you can calculate by squaring, exactly as `power-mod` does with numbers.  For a polynomial of degree 2 or 3, finding that it has no roots is enough to show that it can't be factorized at all, because any factorization would have to include a factor of degree 1.

The other direction is just as useful.  Through any two points, there is exactly one straight line, and through any `k` points, there is exactly one polynomial of degree below `k`, which you can build with *Lagrange interpolation*.  For each point, you make a polynomial that is 1 at that point and 0 at all of the others, multiply it by the value that you want there, and add them all together.

### In the File

Add to the end of `polynomials.lisp`:

```lisp
(defun poly-roots (p modulus)
  "Return every root of the polynomial P modulo the prime MODULUS, by trying them."
  (loop for x below modulus
        when (zerop (poly-eval p x modulus))
          collect x))

(defun poly-power-mod (base exponent f modulus)
  "Return the remainder of BASE to the power of EXPONENT, divided by F."
  (flet ((reduce-by-f (p)
           (nth-value 1 (poly-divide p f modulus))))
    (loop with result = (polynomial 1)
          with square = (reduce-by-f base)
          while (plusp exponent)
          do (when (oddp exponent)
               (setf result (reduce-by-f (poly* result square modulus))))
             (setf square (reduce-by-f (poly* square square modulus))
                   exponent (ash exponent -1))
          finally (return result))))

(defun linear-factors (f modulus)
  "Return the product of the factors of degree 1 of F modulo the prime MODULUS."
  (let ((x (polynomial 0 1)))
    (poly-gcd f (poly- (poly-power-mod x modulus f modulus) x modulus)
              modulus)))

(defun interpolate (points &optional modulus)
  "Return the polynomial of lowest degree through POINTS, a list of (X Y)."
  (let ((result (vector)))
    (loop for (xi yi) in points
          do (let ((term (polynomial yi)))
               (loop for (xj) in points
                     unless (= xi xj)
                       do (let ((scale (if modulus
                                           (inverse-mod (- xi xj) modulus)
                                           (/ (- xi xj)))))
                            (setf term (poly* term
                                              (poly-scale scale (polynomial (- xj) 1)
                                                          modulus)
                                              modulus))))
               (setf result (poly+ result term modulus))))
    result))
```

Add to the exports in `package.lisp`:

```lisp
#:poly-roots #:poly-power-mod #:linear-factors #:interpolate
```

### In the REPL

```lisp
(ql:quickload "number-theory" :silent t)

(in-package :number-theory)

(poly-roots (polynomial 1 0 1) 13)

(poly-roots (polynomial 1 0 1) 11)

(poly-string (poly* (polynomial -5 1) (polynomial -8 1) 13))

(poly-string (linear-factors (polynomial 1 0 1) 1000000009))

(poly-string (linear-factors (polynomial 1 0 1) 1000000007))

(poly-string (interpolate '((1 3) (2 5) (3 9))))

(defparameter *prime* (1- (expt 2 127)))

(defun make-shares (secret threshold count prime)
  "Return COUNT points, any THRESHOLD of which recover SECRET modulo PRIME."
  (let ((p (make-polynomial (cons secret (loop repeat (1- threshold)
                                               collect (random prime)))
                            prime)))
    (loop for x from 1 to count
          collect (list x (poly-eval p x prime)))))

(defun recover-secret (shares prime)
  "Return the secret from SHARES, as the value at 0 of their polynomial."
  (poly-eval (interpolate shares prime) 0 prime))

(defparameter *shares* (make-shares 4242 3 5 *prime*))

(recover-secret (list (first *shares*) (third *shares*) (fifth *shares*))
                *prime*)

(recover-secret (subseq *shares* 1 4) *prime*)

(recover-secret (subseq *shares* 0 2) *prime*)
```

### What You Should See

```lisp
* (ql:quickload "number-theory" :silent t)
("number-theory")

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (poly-roots (polynomial 1 0 1) 13)
(5 8)

* (poly-roots (polynomial 1 0 1) 11)
NIL

* (poly-string (poly* (polynomial -5 1) (polynomial -8 1) 13))
"x^2 + 1"

* (poly-string (linear-factors (polynomial 1 0 1) 1000000009))
"x^2 + 1"

* (poly-string (linear-factors (polynomial 1 0 1) 1000000007))
"1"

* (poly-string (interpolate '((1 3) (2 5) (3 9))))
"x^2 - x + 3"

* (defparameter *prime* (1- (expt 2 127)))
*PRIME*

* (defun make-shares (secret threshold count prime)
    "Return COUNT points, any THRESHOLD of which recover SECRET modulo PRIME."
    (let ((p (make-polynomial (cons secret (loop repeat (1- threshold)
                                                 collect (random prime)))
                              prime)))
      (loop for x from 1 to count
            collect (list x (poly-eval p x prime)))))
MAKE-SHARES

* (defun recover-secret (shares prime)
    "Return the secret from SHARES, as the value at 0 of their polynomial."
    (poly-eval (interpolate shares prime) 0 prime))
RECOVER-SECRET

* (defparameter *shares* (make-shares 4242 3 5 *prime*))
*SHARES*

* (recover-secret (list (first *shares*) (third *shares*) (fifth *shares*))
                  *prime*)
4242

* (recover-secret (subseq *shares* 1 4) *prime*)
4242

* (recover-secret (subseq *shares* 0 2) *prime*)
160308751107360015939887331424544052192
```

Modulo 13, `x`^2 + 1 has the roots 5 and 8, and it's the product of `x` - 5 and `x` - 8.  Modulo 11, it has no roots, and since it only has degree 2, that means that it can't be factorized at all.  For primes of ten digits, trying every root is no longer possible, but `linear-factors` gives you the answer in a few dozen steps.  Modulo 1000000009, which leaves a remainder of 1 when divided by 4, `x`^2 + 1 is all linear factors, while modulo 1000000007, which leaves a remainder of 3, it has none.  This is the same rule that tells you when -1 has a square root modulo a prime.

The polynomial through (1, 3), (2, 5) and (3, 9) is `x`^2 - `x` + 3, which is the only polynomial of degree 2 or lower that passes through all three.

In 1979, Adi Shamir, the S in RSA, used this to share a secret among several people, so that any three of them can recover it, but two can learn nothing at all.  The secret is the constant term of a polynomial of degree 2 with random coefficients, and each person gets one point on it.  Kip, Peewee, the Mother Thing, Oscar, and Professor Reisfeld each get a share, any three of them find the polynomial with `interpolate`, and its value at 0 is the secret.  Any two of them get the straight line through their own points, which has nothing to do with the secret, since every possible secret has a polynomial that passes through their two points as well.  For a real secret, the random coefficients would have to come from a generator meant for cryptography, as with RSA.

<ul class="pager">
  <li class="previous"><a href="/book/1-28-26-more-polynomials/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-28-performance/">Next &raquo;</a><li>
</ul>
