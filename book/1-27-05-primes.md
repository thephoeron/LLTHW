<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Prime Numbers</li>
</ol>

## Exercise 1.27.5

# Prime Numbers

A *prime number* is an integer greater than 1 that can't be divided evenly by any positive integer other than 1 and itself.  They have been studied for over two thousand years for their own sake, as the building blocks that all the other integers are made from, and much of modern cryptography now depends on them.

The simplest way to find out whether a number is prime is to try dividing it by every smaller number, which is called *trial division*.  You can save a lot of work by stopping at the square root, because the factors of a number come in pairs, and if one is larger than the square root, then the other has to be smaller.

### In the File

Create `numbers.lisp`:

```lisp
(defun primep (n)
  "Return true if the integer N is prime, by trial division."
  (and (> n 1)
       (loop for divisor from 2 to (isqrt n)
             never (zerop (mod n divisor)))))

(defun primes-below (limit)
  "Return a list of the primes below LIMIT, with the sieve of Eratosthenes."
  (let ((composite (make-array limit :element-type 'bit
                                     :initial-element 0)))
    (loop for n from 2 below limit
          when (zerop (bit composite n))
            collect n
            and do (loop for multiple from (* n n) below limit by n
                         do (setf (bit composite multiple) 1)))))
```

### In the REPL

```lisp
(load "numbers.lisp")

(primep 17)

(primep 91)

(primep 1)

(primes-below 50)

(equal (primes-below 1000)
       (loop for n below 1000 when (primep n) collect n))

(length (primes-below 1000000))

(defun euler (n)
  (+ (* n n) n 41))

(every #'primep (loop for n from 0 to 39 collect (euler n)))

(euler 40)

(primep (euler 40))

(* 41 41)
```

### What You Should See

```lisp
* (load "numbers.lisp")
T

* (primep 17)
T

* (primep 91)
NIL

* (primep 1)
NIL

* (primes-below 50)
(2 3 5 7 11 13 17 19 23 29 31 37 41 43 47)

* (equal (primes-below 1000)
         (loop for n below 1000 when (primep n) collect n))
T

* (length (primes-below 1000000))
78498

* (defun euler (n)
    (+ (* n n) n 41))
EULER

* (every #'primep (loop for n from 0 to 39 collect (euler n)))
T

* (euler 40)
1681

* (primep (euler 40))
NIL

* (* 41 41)
1681
```

`primep` uses `isqrt`, which returns the square root of an integer rounded down to an integer, and is always exact, unlike `sqrt`.  The `never` clause of `loop` is another quantifier, like `notany`, and stops at the first divisor it finds.

When you need all of the primes up to a limit, testing them one at a time repeats a lot of work.  The *sieve of Eratosthenes*, named after a Greek mathematician of the 3rd century BC, starts from the other direction, and crosses out the multiples of each prime in turn, so that whatever is left has to be prime.  In `primes-below`, the numbers are crossed out in a bit-vector, like the ones in Exercise 1.25.6, which only takes a single bit for each number.  By comparing the result with `primep`, you also have a test of two functions that work in completely different ways.

The formula in `euler` is a variation on one that Leonhard Euler published in 1772.  It gives you a prime number for every integer from 0 to 39, and it would be easy to conclude that it always does, but the next one is 41 times 41.  As in the last exercise, a long list of successful tests isn't a proof.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-04-for-all/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-06-factorization/">Next &raquo;</a><li>
</ul>
