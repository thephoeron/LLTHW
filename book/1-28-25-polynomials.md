<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Polynomials</li>
</ol>

## Exercise 1.28.25

# Polynomials

A polynomial, such as 3`x`^2 + 2`x` + 1, is a list of coefficients, one for each power of `x`.  Storing it as a vector with the coefficient of `x`^`i` at index `i` makes the arithmetic straightforward: to add two polynomials, you add the coefficients at each index, and to multiply them, you multiply every coefficient of one by every coefficient of the other, and add each product to the index that is the sum of the two indexes, because `x`^`i` times `x`^`j` is `x`^(`i` + `j`).

The vector has to be kept in a standard form, with no zeros at the end, so that two polynomials that are equal are also `equalp`, and so that the length of the vector tells you the degree.  `make-polynomial` takes care of that, along with reducing the coefficients modulo a prime, which you will need in Exercise 1.28.27.  Every function in this file takes the modulus as an optional argument, just as `curve-add` did, so that the same code works with ordinary numbers and in a modulus.

To evaluate a polynomial, the quickest way is *Horner's rule*: 3`x`^2 + 2`x` + 1 is the same as (3`x` + 2)`x` + 1, so you start with the highest coefficient, and repeatedly multiply by `x` and add the next one, which takes one multiplication for each coefficient, and no powers at all.

### In the File

Add to the end of `polynomials.lisp`:

```lisp
(defun make-polynomial (coefficients &optional modulus)
  "Return a polynomial from the sequence COEFFICIENTS, constant term first,
reduced modulo MODULUS if there is one, and without zeros at the end."
  (let* ((vector (map 'vector (lambda (c) (if modulus (mod c modulus) c))
                      coefficients))
         (end (position-if-not #'zerop vector :from-end t)))
    (subseq vector 0 (if end (1+ end) 0))))

(defun polynomial (&rest coefficients)
  "Return the polynomial with COEFFICIENTS, constant term first."
  (make-polynomial coefficients))

(defun degree (p)
  "Return the degree of the polynomial P, or -1 for zero."
  (1- (length p)))

(defun poly+ (a b &optional modulus)
  "Return the sum of the polynomials A and B."
  (make-polynomial (loop for i below (max (length a) (length b))
                         collect (+ (if (< i (length a)) (aref a i) 0)
                                    (if (< i (length b)) (aref b i) 0)))
                   modulus))

(defun poly-scale (k p &optional modulus)
  "Return the polynomial P with every coefficient multiplied by K."
  (make-polynomial (map 'vector (lambda (c) (* k c)) p) modulus))

(defun poly- (a b &optional modulus)
  "Return the polynomial A minus the polynomial B."
  (poly+ a (poly-scale -1 b) modulus))

(defun poly* (a b &optional modulus)
  "Return the product of the polynomials A and B."
  (if (or (zerop (length a)) (zerop (length b)))
      (vector)
      (let ((product (make-array (+ (length a) (length b) -1)
                                 :initial-element 0)))
        (dotimes (i (length a))
          (dotimes (j (length b))
            (incf (aref product (+ i j)) (* (aref a i) (aref b j)))))
        (make-polynomial product modulus))))

(defun poly-eval (p x &optional modulus)
  "Return the value of the polynomial P at X, by Horner's rule."
  (let ((value (reduce (lambda (c rest) (+ c (* x rest)))
                       p :from-end t :initial-value 0)))
    (if modulus (mod value modulus) value)))

(defun poly-string (p &optional (variable "x"))
  "Return the polynomial P written out as text, highest power first."
  (flet ((term (c i)
           (format nil "~:[~A~;~*~]~:[~A~:[^~D~;~*~]~;~3*~]"
                   (and (= c 1) (plusp i)) c (zerop i) variable (= i 1) i)))
    (let ((terms (loop for i from (degree p) downto 0
                       for c = (aref p i)
                       unless (zerop c)
                         collect (list (minusp c) (term (abs c) i)))))
      (if (null terms)
          "0"
          (format nil "~:[~;-~]~A~{~:[ + ~; - ~]~A~}"
                  (first (first terms)) (second (first terms))
                  (reduce #'append (rest terms)))))))
```

Add to the exports in `package.lisp`:

```lisp
#:make-polynomial #:polynomial #:degree #:poly+ #:poly- #:poly-scale
#:poly* #:poly-eval #:poly-string
```

Add to the end of `tests.lisp`:

```lisp
(5am:test poly-eval-agrees
  "Products and sums of polynomials evaluate correctly"
  (5am:for-all ((a (5am:gen-list :length (5am:gen-integer :min 0 :max 6)
                                 :elements (5am:gen-integer :min -100 :max 100)))
                (b (5am:gen-list :length (5am:gen-integer :min 0 :max 6)
                                 :elements (5am:gen-integer :min -100 :max 100)))
                (x (5am:gen-integer :min -1000 :max 1000)))
    (let ((pa (make-polynomial a))
          (pb (make-polynomial b)))
      (5am:is (= (* (poly-eval pa x) (poly-eval pb x))
                 (poly-eval (poly* pa pb) x)))
      (5am:is (= (+ (poly-eval pa x) (poly-eval pb x))
                 (poly-eval (poly+ pa pb) x))))))
```

### In the REPL

```lisp
(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(in-package :number-theory)

(polynomial 1 2 3)

(poly-string (polynomial 1 2 3))

(poly-string (poly* (polynomial -1 1) (polynomial 1 1)))

(poly-string (poly+ (polynomial 1 2 3) (polynomial 0 -2 -3)))

(poly-eval (polynomial 1 2 3) 10)

(poly-string (poly* (polynomial 1 1) (poly* (polynomial 1 1) (polynomial 1 1))))

(poly-string (poly* (polynomial 1/2 1) (polynomial 3 0 -2/3)))

(poly-string (poly* (polynomial 1 1) (polynomial 1 1) 2))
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
 Did 21 checks.
    Pass: 21 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (polynomial 1 2 3)
#(1 2 3)

* (poly-string (polynomial 1 2 3))
"3x^2 + 2x + 1"

* (poly-string (poly* (polynomial -1 1) (polynomial 1 1)))
"x^2 - 1"

* (poly-string (poly+ (polynomial 1 2 3) (polynomial 0 -2 -3)))
"1"

* (poly-eval (polynomial 1 2 3) 10)
321

* (poly-string (poly* (polynomial 1 1) (poly* (polynomial 1 1) (polynomial 1 1))))
"x^3 + 3x^2 + 3x + 1"

* (poly-string (poly* (polynomial 1/2 1) (polynomial 3 0 -2/3)))
"-2/3x^3 - 1/3x^2 + 3x + 3/2"

* (poly-string (poly* (polynomial 1 1) (polynomial 1 1) 2))
"x^2 + 1"
```

`(polynomial 1 2 3)` is 3`x`^2 + 2`x` + 1, with the constant term first in the vector, which is the reverse of how it's written.  `poly-string` writes it the usual way, with `format` doing the work of leaving out a coefficient of 1 and an exponent of 1, and its last directive iterates over a flattened list of signs and terms, two at a time.

(`x` - 1)(`x` + 1) is `x`^2 - 1, as expected, and adding two polynomials whose terms cancel leaves only a constant, because `make-polynomial` trims the zeros.  Evaluating 3`x`^2 + 2`x` + 1 at 10 gives 321, which is no coincidence, since a number written in base 10 is a polynomial evaluated at 10.

(`x` + 1) cubed shows the binomial coefficients, 1, 3, 3 and 1, and ratios work as coefficients without any extra effort.  The last example multiplies `x` + 1 by itself modulo 2, and the middle term, 2`x`, disappears, which is a first hint of how differently polynomials behave in a modulus.
<ul class="pager">
  <li class="previous"><a href="/book/1-28-24-period/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-26-more-polynomials/">Next &raquo;</a><li>
</ul>
