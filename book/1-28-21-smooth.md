<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Smooth Numbers</li>
</ol>

## Exercise 1.28.21

# Smooth Numbers

In Exercise 1.28.16, you saw that two numbers with the same square modulo `n`, which aren't simply each other's negative, give you a factor of `n` through `gcd`.  Finding such a pair by chance is hopeless, but you can build one out of pieces.

A number with only small prime factors is called *smooth*.  If you square a lot of random numbers modulo `n`, a few of the results will be smooth, and each of those comes with its list of exponents, one for each small prime.  A product of some of them is a perfect square when every exponent in the product is even, and since only whether each exponent is even or odd matters, you can record it as a single bit, which turns each smooth number into an integer.  Multiplying two smooth numbers adds their exponents, which flips exactly the bits that `logxor` flips, so the problem becomes one of finding a set of integers whose `logxor` is zero.

That is linear algebra, with bits in place of numbers, and the method is Gaussian elimination, as in Exercise 1.27.17.  Once you have more smooth numbers than there are small primes, there is always at least one such set.  Multiply the original numbers together to get `x`, take the square root of the product of their squares modulo `n` to get `y`, and `x` and `y` have the same square.  John Dixon described this method in 1981, and it was the first to come with a proof that it takes less than exponential time.

### In the File

Add to the end of `factors.lisp`:

```lisp
(defun smooth-vector (n primes)
  "Return an integer whose bits show which of PRIMES divide N an odd number
of times, or NIL if N has a prime factor that isn't in PRIMES."
  (let ((bits 0))
    (loop for prime in primes
          for bit from 0
          do (loop while (zerop (mod n prime))
                   do (setf n (/ n prime)
                            bits (logxor bits (ash 1 bit)))))
    (if (= n 1) bits nil)))

(defun dependencies (vectors)
  "Return integers whose bits name sets of VECTORS that LOGXOR to zero."
  (let ((rows (loop for vector in vectors
                    for i from 0
                    collect (cons vector (ash 1 i)))))
    (dotimes (bit (integer-length (reduce #'logior vectors :initial-value 0)))
      (let ((pivot (find-if (lambda (row) (logbitp bit (car row))) rows)))
        (when pivot
          (setf rows (loop for row in (remove pivot rows)
                           collect (if (logbitp bit (car row))
                                       (cons (logxor (car row) (car pivot))
                                             (logxor (cdr row) (cdr pivot)))
                                       row))))))
    (mapcar #'cdr (remove-if-not #'zerop rows :key #'car))))

(defun combine (relations n)
  "Look for a factor of N in the sets of RELATIONS whose values multiply to
a square.  Each relation is a list of X, a value with the same square as X
modulo N, and the value's vector."
  (let ((relations (coerce relations 'vector)))
    (dolist (set (dependencies (map 'list #'third relations)))
      (let ((x 1)
            (square 1))
        (dotimes (i (length relations))
          (when (logbitp i set)
            (destructuring-bind (xi value vector) (aref relations i)
              (declare (ignore vector))
              (setf x (mod (* x xi) n)
                    square (* square value)))))
        (let ((g (gcd (- x (isqrt square)) n)))
          (when (< 1 g n)
            (return g)))))))

(defun dixon (n &key (bound 200))
  "Look for a factor of N with Dixon's method, using the primes below BOUND."
  (let ((primes (primes-below bound))
        (relations '()))
    (loop until (> (length relations) (+ 5 (length primes)))
          do (let* ((x (+ 2 (random (- n 2))))
                    (value (mod (* x x) n))
                    (vector (and (plusp value) (smooth-vector value primes))))
               (when vector
                 (push (list x value vector) relations))))
    (combine relations n)))
```

Add to the exports in `package.lisp`:

```lisp
#:dixon
```

### In the REPL

```lisp
(ql:quickload "number-theory" :silent t)

(in-package :number-theory)

(smooth-vector 720 '(2 3 5 7))

(smooth-vector 22 '(2 3 5 7))

(mapcar (lambda (n) (smooth-vector n '(2 3 5 7))) '(6 15 10))

(dependencies '(3 6 5))

(* 6 15 10)

(dependencies '(3 6 5 12 9))

(time (dixon (* 1000003 1000033)))

(time (pollard-rho (* 1000003 1000033)))
```

### What You Should See

```lisp
* (ql:quickload "number-theory" :silent t)
("number-theory")

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (smooth-vector 720 '(2 3 5 7))
4

* (smooth-vector 22 '(2 3 5 7))
NIL

* (mapcar (lambda (n) (smooth-vector n '(2 3 5 7))) '(6 15 10))
(3 6 5)

* (dependencies '(3 6 5))
(7)

* (* 6 15 10)
900

* (dependencies '(3 6 5 12 9))
(7 27)

* (time (dixon (* 1000003 1000033)))
Evaluation took:
  0.044 seconds of real time
  0.044206 seconds of total run time (0.044206 user, 0.000000 system)
  100.00% CPU
  92,826,984 processor cycles
  5,799,920 bytes consed

1000003

* (time (pollard-rho (* 1000003 1000033)))
Evaluation took:
  0.000 seconds of real time
  0.000140 seconds of total run time (0.000140 user, 0.000000 system)
  100.00% CPU
  290,892 processor cycles
  163,840 bytes consed

1000033
```

720 is 2 to the fourth power, times 3 squared, times 5, so only the bit for 5 is set, which makes the vector 4.  22 has the prime factor 11, which isn't in the list, so it isn't smooth enough.

6, 15 and 10 each have two prime factors, and their vectors are 3, 6 and 5 in binary, 011, 110 and 101, which `logxor` together to zero.  `dependencies` finds that, and returns 7, the integer with the bits for all three, and sure enough, their product is 900, which is 30 squared.  With two more vectors, there are two independent ways to make zero, the first three as before, and 27, the bits for 3, 6, 12 and 9.

`dependencies` keeps each vector together with a record of which original vectors it's made of, in the `cdr` of each row.  For each bit, it picks a row with that bit set as the pivot, and removes the bit from every other row with `logxor`.  Rows that end up as zero are the combinations that you were looking for, and with five vectors and only four bits between them, there has to be at least one.  Lisp's integers make this very easy, since a row can be as long as you like, and `logxor` works on all of its bits at once.

Dixon's method has a weakness, which is that most squares modulo `n` are about as large as `n` itself, and large numbers are rarely smooth.  It takes a lot of random tries to find enough of them, so for a number this small, it's slower than the rho algorithm.  The next exercise fixes that, by finding smooth numbers that are much smaller.

<ul class="pager">
  <li class="previous"><a href="/book/1-28-20-lenstra/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-22-quadratic-sieve/">Next &raquo;</a><li>
</ul>
