<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Modular Arithmetic</li>
</ol>

## Exercise 1.27.8

# Modular Arithmetic

On a clock with 24 hours, five hours after 22:00 is 3:00, and not 27:00.  Arithmetic that wraps around in this way is called *modular arithmetic*, and the number where it wraps around is the *modulus*.  In Common Lisp, you can do modular arithmetic on integers of any size with `mod`.

### In the File

Add to the end of `numbers.lisp`:

```lisp
(defun power-mod (base exponent modulus)
  "Return BASE raised to the power of EXPONENT, modulo MODULUS."
  (loop with result = (mod 1 modulus)
        repeat exponent
        do (setf result (mod (* result base) modulus))
        finally (return result)))

(defun inverses (modulus)
  "Return a list of the pairs of numbers whose product is 1 modulo MODULUS."
  (loop for a from 1 below modulus
        append (loop for b from 1 below modulus
                     when (= 1 (mod (* a b) modulus))
                       collect (list a b))))
```

### In the REPL

```lisp
(load "numbers.lisp")

(mod (+ 22 5) 24)

(mod (- 3 5) 24)

(rem (- 3 5) 24)

(mod (* 1234 5678) 24)

(mod (* (mod 1234 24) (mod 5678 24)) 24)

(power-mod 7 222 10)

(mod (expt 7 222) 10)

(inverses 7)

(inverses 12)

(loop for n from 1 below 12
      when (= 1 (gcd n 12))
        collect n)
```

### What You Should See

```lisp
* (load "numbers.lisp")
T

* (mod (+ 22 5) 24)
3

* (mod (- 3 5) 24)
22

* (rem (- 3 5) 24)
-2

* (mod (* 1234 5678) 24)
20

* (mod (* (mod 1234 24) (mod 5678 24)) 24)
20

* (power-mod 7 222 10)
9

* (mod (expt 7 222) 10)
9

* (inverses 7)
((1 1) (2 4) (3 5) (4 2) (5 3) (6 6))

* (inverses 12)
((1 1) (5 5) (7 7) (11 11))

* (loop for n from 1 below 12
        when (= 1 (gcd n 12))
          collect n)
(1 5 7 11)
```

`mod` and `rem` only agree when both numbers have the same sign.  With `rem`, five hours before 3:00 is -2, and it's `mod` that gives you 22, the time on the clock.  This makes `mod` the right choice for modular arithmetic, and also for finding a position in anything that wraps around, such as a circular track.

When you are only interested in the result of a multiplication modulo some number, you can apply `mod` to each of the arguments first, and get the same answer.  `power-mod` uses this to keep its numbers small, no matter how large the exponent is, where `(expt 7 222)` has to calculate a number of 188 digits in order to find the last one.

You can add, subtract, and multiply in any modulus, but division is more complicated.  Dividing by a number is the same as multiplying by its *inverse*, the number that gives you 1 when you multiply the two together.  Modulo 7, every number except zero has an inverse, so you can always divide.  Modulo 12, only four of them do, and they are exactly the numbers that have no divisor in common with 12.  When the modulus is prime, this includes every number below it, and that is one of the reasons that primes are so useful in cryptography.  We will be coming back to this in Chapter 1.28, along with a much faster way to calculate a power.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-07-gcd/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-09-complex-plane/">Next &raquo;</a><li>
</ul>
