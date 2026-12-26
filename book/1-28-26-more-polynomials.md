<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">More Polynomials</li>
</ol>

## Exercise 1.28.26

# More Polynomials

Dividing one polynomial by another works like long division with numbers.  Divide the highest term of the first by the highest term of the second, subtract that multiple of the second from the first, which removes its highest term, and repeat with what's left, until it has a lower degree than the polynomial you are dividing by.  The multiples that you subtracted make up the quotient, and what's left is the remainder.

With a quotient and a remainder, you can use Euclid's algorithm, exactly as you did with integers, to find the greatest common divisor of two polynomials, the polynomial of highest degree that divides both.  It's unique up to a constant factor, so the usual convention is to divide it by its highest coefficient, which makes that coefficient 1, and the polynomial *monic*.

Dividing by the highest coefficient means dividing by a number, which gives you ratios with ordinary numbers, and in a prime modulus, a multiplication by the inverse from Exercise 1.28.7.

### In the File

Add to the end of `polynomials.lisp`:

```lisp
(defun poly-divide (a b &optional modulus)
  "Return the quotient and remainder of the polynomial A divided by B."
  (let* ((lead (aref b (degree b)))
         (inverse (if modulus (inverse-mod lead modulus) (/ lead)))
         (quotient (make-array (max 0 (1+ (- (degree a) (degree b))))
                               :initial-element 0))
         (remainder a))
    (loop while (>= (degree remainder) (degree b))
          do (let* ((shift (- (degree remainder) (degree b)))
                    (c (* (aref remainder (degree remainder)) inverse))
                    (term (make-array (1+ shift) :initial-element 0)))
               (when modulus
                 (setf c (mod c modulus)))
               (setf (aref term shift) c
                     (aref quotient shift) c
                     remainder (poly- remainder (poly* term b modulus) modulus))))
    (values (make-polynomial quotient modulus) remainder)))

(defun poly-monic (p &optional modulus)
  "Return the polynomial P divided by its highest coefficient."
  (let ((lead (aref p (degree p))))
    (poly-scale (if modulus (inverse-mod lead modulus) (/ lead)) p modulus)))

(defun poly-gcd (a b &optional modulus)
  "Return the monic greatest common divisor of the polynomials A and B."
  (if (zerop (length b))
      (poly-monic a modulus)
      (poly-gcd b (nth-value 1 (poly-divide a b modulus)) modulus)))
```

Add to the exports in `package.lisp`:

```lisp
#:poly-divide #:poly-monic #:poly-gcd
```

Add to the end of `tests.lisp`:

```lisp
(5am:test poly-divide-rebuilds
  "Quotient times divisor plus remainder gives A"
  (5am:for-all ((a (5am:gen-list :length (5am:gen-integer :min 0 :max 8)
                                 :elements (5am:gen-integer :min -100 :max 100)))
                (b (5am:gen-list :length (5am:gen-integer :min 1 :max 5)
                                 :elements (5am:gen-integer :min -100 :max 100))
                   (notevery #'zerop b)))
    (let ((pa (make-polynomial a))
          (pb (make-polynomial b)))
      (multiple-value-bind (quotient remainder) (poly-divide pa pb)
        (5am:is (equalp pa (poly+ (poly* quotient pb) remainder)))
        (5am:is (< (degree remainder) (degree pb)))))))
```

### In the REPL

```lisp
(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(in-package :number-theory)

(poly-divide (polynomial -1 0 0 1) (polynomial -1 1))

(poly-string (poly-divide (polynomial -1 0 0 1) (polynomial -1 1)))

(multiple-value-bind (quotient remainder)
    (poly-divide (polynomial 5 0 3 2) (polynomial 1 2))
  (list (poly-string quotient) (poly-string remainder)))

(poly-eval (polynomial 5 0 3 2) -1/2)

(poly-string (poly-gcd (polynomial -1 0 1) (polynomial 1 2 1)))

(poly-string (poly-gcd (poly* (polynomial -2 1) (polynomial 3 1))
                       (poly* (polynomial -2 1) (polynomial 0 0 1 1))))

(poly-string (poly-gcd (polynomial 1 0 1) (polynomial -1 1)))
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
 Did 22 checks.
    Pass: 22 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (poly-divide (polynomial -1 0 0 1) (polynomial -1 1))
#(1 1 1)
#()

* (poly-string (poly-divide (polynomial -1 0 0 1) (polynomial -1 1)))
"x^2 + x + 1"

* (multiple-value-bind (quotient remainder)
      (poly-divide (polynomial 5 0 3 2) (polynomial 1 2))
    (list (poly-string quotient) (poly-string remainder)))
("x^2 + x - 1/2" "11/2")

* (poly-eval (polynomial 5 0 3 2) -1/2)
11/2

* (poly-string (poly-gcd (polynomial -1 0 1) (polynomial 1 2 1)))
"x + 1"

* (poly-string (poly-gcd (poly* (polynomial -2 1) (polynomial 3 1))
                         (poly* (polynomial -2 1) (polynomial 0 0 1 1))))
"x - 2"

* (poly-string (poly-gcd (polynomial 1 0 1) (polynomial -1 1)))
"1"
```

`x`^3 - 1 divided by `x` - 1 is `x`^2 + `x` + 1, with no remainder, which is why the first value has three coefficients of 1, and the second is an empty vector, the zero polynomial.

Dividing 2`x`^3 + 3`x`^2 + 5 by 2`x` + 1 leaves a remainder of 11/2, with a ratio in the quotient as well.  The remainder of dividing by `x` - `c` is always the value of the polynomial at `c`, and here, with 2`x` + 1, that's the value at -1/2, which `poly-eval` confirms.

`x`^2 - 1 and `x`^2 + 2`x` + 1 share the factor `x` + 1, and in the next example, the common factor `x` - 2 comes out of products that you built yourself.  `x`^2 + 1 and `x` - 1 have no factor in common, so their greatest common divisor is 1.  In the next exercise, you will use exactly this to find out which polynomials can be factorized in a modulus, and which can't.
<ul class="pager">
  <li class="previous"><a href="/book/1-28-25-polynomials/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-27-even-more-polynomials/">Next &raquo;</a><li>
</ul>
