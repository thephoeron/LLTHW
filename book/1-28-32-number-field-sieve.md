<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">The General Number Field Sieve</li>
</ol>

## Extra Credit Exercise 1.28.32

# The General Number Field Sieve

The quadratic sieve finds pairs of numbers with the same square by looking at `x` squared minus `n`, which grows with the square root of `n`.  In 1988, John Pollard suggested looking somewhere else.  Choose a whole number `m`, and write `n` in base `m`, so that `n` is the value at `m` of a polynomial `f`, whose coefficients are the digits.  Now take a root of `f`, called θ, which is usually not a real number you can write down, and work with expressions of the form `a` + `b`θ, where θ cubed is replaced by whatever `f` says it equals.  Since `f`(`m`) is `n`, which is 0 modulo `n`, replacing θ with `m` turns any such expression into a number modulo `n`, and it respects addition and multiplication.

So if you can find a set of pairs `a`, `b` where the product of the `a` + `bm` is a square of integers, and the product of the `a` + `b`θ is a square of expressions in θ, then replacing θ with `m` on the second side gives you two numbers with the same square modulo `n`, as in the quadratic sieve.  The numbers that have to be smooth are `a` + `bm` on one side, and the *norm* of `a` + `b`θ on the other, a number that is smooth exactly when `a` + `b`θ is, and both are far smaller than `x` squared minus `n` for very large `n`.  Joe Buhler, Hendrik Lenstra and Carl Pomerance extended the idea to every number in 1993, and it has been the method behind every factoring record since the mid-1990s.

The algebraic side brings three complications, which this exercise handles in the simplest ways that work for a small example.  A prime can divide the norm in more than one way, so the factor base on that side is a list of primes with a root of `f` each.  The exponents being even isn't quite enough for a square, so a few *quadratic characters*, values of `jacobi`, are added to each vector as extra bits.  And the square root on the algebraic side is an expression in θ, not a number, which you find in a prime modulus where `f` can't be factorized, using `poly-power-mod` and `linear-factors` from Exercise 1.28.27.

### In the File

Create `nfs.lisp` in the `number-theory` folder:

```lisp
(in-package :number-theory)

(defun base-m-polynomial (n m)
  "Return the polynomial whose coefficients are the digits of N in base M."
  (make-polynomial (loop until (zerop n)
                         collect (mod n m)
                         do (setf n (floor n m)))))

(defun poly-derivative (f)
  "Return the derivative of the polynomial F."
  (make-polynomial (loop for i from 1 below (length f)
                         collect (* i (aref f i)))))

(defun norm (a b f)
  "Return the norm of A + B*theta, where theta is a root of the monic F."
  (* (expt (- b) (degree f)) (poly-eval f (/ (- a) b))))

(defun algebraic-base (f bound)
  "Return a list of (P R), where R is a root of F modulo a prime P below BOUND."
  (loop for p in (primes-below bound)
        append (mapcar (lambda (r) (list p r)) (poly-roots f p))))

(defun character-base (f low count)
  "Return COUNT pairs (Q S), with Q a prime above LOW, S a root of F modulo Q,
and S not a root of the derivative of F."
  (let ((df (poly-derivative f))
        (characters '()))
    (loop for q = (next-prime low) then (next-prime q)
          until (>= (length characters) count)
          do (dolist (s (poly-roots f q))
               (unless (zerop (poly-eval df s q))
                 (push (list q s) characters))))
    (subseq (nreverse characters) 0 count)))

(defun nfs-vector (a b m f rational algebraic characters)
  "Return the vector of the pair A, B, or NIL if either side isn't smooth."
  (let ((value (+ a (* b m)))
        (norm (abs (norm a b f)))
        (bits 0)
        (bit 0))
    (when (or (zerop value) (zerop norm))
      (return-from nfs-vector nil))
    (flet ((flip ()
             (setf bits (logxor bits (ash 1 bit)))))
      (when (minusp value)
        (flip)
        (setf value (- value)))
      (incf bit)
      (dolist (p rational)
        (loop while (zerop (mod value p))
              do (setf value (/ value p))
                 (flip))
        (incf bit))
      (loop for (p r) in algebraic
            do (when (zerop (mod (+ a (* b r)) p))
                 (loop while (zerop (mod norm p))
                       do (setf norm (/ norm p))
                          (flip)))
               (incf bit))
      (loop for (q s) in characters
            do (when (= -1 (jacobi (+ a (* b s)) q))
                 (flip))
               (incf bit)))
    (and (= value 1) (= norm 1) bits)))

(defun reduce-by (p f &optional modulus)
  "Return the polynomial P with every power of theta from F's degree up replaced."
  (nth-value 1 (poly-divide p f modulus)))

(defun algebraic-square-root (square f)
  "Return a square root of SQUARE, a polynomial in theta, or NIL if there is
none.  F has to have an odd degree."
  (loop with d = (degree f)
        for p = (next-prime (* 2 (reduce #'max (map 'list #'abs square))))
          then (next-prime p)
        when (and (= 3 (mod p 4))
                  (zerop (degree (linear-factors f p))))
          do (let ((root (map 'vector
                              (lambda (c) (if (> c (floor p 2)) (- c p) c))
                              (poly-power-mod (make-polynomial square p)
                                              (/ (1+ (expt p d)) 4) f p))))
               (return (and (equalp square (reduce-by (poly* root root) f))
                            (make-polynomial root))))))

(defun nfs (n m &key (bound 60) (range 500) (heights 40) (characters 4))
  "Look for a factor of N with the number field sieve, writing N in base M."
  (let* ((f (base-m-polynomial n m))
         (df (poly-derivative f))
         (rational (primes-below bound))
         (algebraic (algebraic-base f bound))
         (characters (character-base f bound characters))
         (relations '()))
    (loop for b from 1 to heights
          do (loop for a from (- range) to range
                   when (= 1 (gcd a b))
                     do (let ((vector (nfs-vector a b m f rational
                                                  algebraic characters)))
                          (when vector
                            (push (list a b vector) relations)))))
    (format t "~D relations for ~D bits~%" (length relations)
            (+ 1 (length rational) (length algebraic) (length characters)))
    (let ((relations (coerce relations 'vector)))
      (dolist (set (dependencies (map 'list #'third relations)))
        (let ((rational-square 1)
              (algebraic-square (polynomial 1)))
          (dotimes (i (length relations))
            (when (logbitp i set)
              (destructuring-bind (a b vector) (aref relations i)
                (declare (ignore vector))
                (setf rational-square (* rational-square (+ a (* b m)))
                      algebraic-square (reduce-by (poly* algebraic-square
                                                         (polynomial a b))
                                                  f)))))
          (let ((root (algebraic-square-root
                       (reduce-by (poly* algebraic-square (poly* df df)) f)
                       f)))
            (when root
              (let ((g (gcd (- (poly-eval root m n)
                               (* (isqrt rational-square) (poly-eval df m)))
                            n)))
                (when (< 1 g n)
                  (return g))))))))))
```

### In the REPL

```lisp
(ql:quickload "number-theory" :silent t)

(in-package :number-theory)

(load (asdf:system-relative-pathname "number-theory" "nfs.lisp"))

(defparameter *f* (base-m-polynomial 45113 31))

(poly-string *f*)

(poly-eval *f* 31)

(algebraic-base *f* 60)

(character-base *f* 60 4)

(list (+ 2 (* 1 31)) (norm 2 1 *f*))

(time (nfs 45113 31))
```

### What You Should See

```lisp
* (ql:quickload "number-theory" :silent t)
("number-theory")

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (load (asdf:system-relative-pathname "number-theory" "nfs.lisp"))
T

* (defparameter *f* (base-m-polynomial 45113 31))
*F*

* (poly-string *f*)
"x^3 + 15x^2 + 29x + 8"

* (poly-eval *f* 31)
45113

* (algebraic-base *f* 60)
((2 0) (7 6) (17 13) (23 11) (29 26) (31 18) (41 19) (43 13) (53 1))

* (character-base *f* 60 4)
((61 46) (67 2) (67 6) (67 44))

* (list (+ 2 (* 1 31)) (norm 2 1 *f*))
(33 -2)

* (time (nfs 45113 31))
30 relations for 31 bits
Evaluation took:
  0.028 seconds of real time
  0.027810 seconds of total run time (0.027810 user, 0.000000 system)
  100.00% CPU
  58,449,846 processor cycles
  7,273,488 bytes consed

229
```

45113 in base 31 has the digits 1, 15, 29 and 8, so `f` is `x`^3 + 15`x`^2 + 29`x` + 8, and its value at 31 is 45113.  On the algebraic side, the factor base has one entry for each root of `f` modulo each prime, which can be none, one, or more, and the four characters come from primes just above the bound.

For the pair `a` = 2, `b` = 1, the rational side is 33, which is 3 times 11, and the norm of 2 + θ is the value that `nfs-vector` checks for smoothness on the other side.  The sieve here is the most naive one possible, which tries every pair in its range with trial division, since the point is to see the steps clearly rather than to be quick.

`nfs` finds its relations, which here are fewer than the bits in each vector, so a combination isn't guaranteed, but some of the bits are never set, which leaves room for one.  It combines them with `dependencies` from Exercise 1.28.21, and for each set, multiplies the products on both sides.  The algebraic product is multiplied by the square of the derivative of `f`, which is a known correction that makes sure it's a square of expressions in θ, and not only of something more general.  `algebraic-square-root` chooses a prime larger than twice any coefficient, where `f` can't be factorized, and leaves a remainder of 3 when divided by 4, since raising to the power of (`p`^3 + 1)/4 then gives a square root, as `p`^3 also leaves 3.  Coefficients above half of the prime are read as negative, and squaring the result checks that it's right.  The first set that passes gives the factor 229, and 45113 is 197 times 229.

For a number this small, every other method in this chapter is far quicker.  The number field sieve only wins for numbers of more than about a hundred digits, where its two sides keep the smooth numbers much smaller than the quadratic sieve's.  A real implementation chooses the polynomial far more carefully, sieves both sides with logarithms, uses many characters, and computes the algebraic square root without ever writing out the whole product, but every one of those is a refinement of a step that you have just seen work.

<ul class="pager">
  <li class="previous"><a href="/book/1-28-31-certificates/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-29-00-dsl/">Next &raquo;</a><li>
</ul>
