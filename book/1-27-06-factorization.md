<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Prime Factorization</li>
</ol>

## Exercise 1.27.6

# Prime Factorization

Every integer greater than 1 can be written as a product of prime numbers, and apart from their order, there is only one way to do it.  This is the *fundamental theorem of arithmetic*, and it's the reason that primes are considered to be the building blocks of the integers.

To find the prime factors of a number, you can start by dividing it by 2 as many times as possible, and then by 3, and so on.  There is no need to check that each divisor is prime, because by the time you reach a number such as 6, all of its factors have already been divided out.

### In the File

Add to the end of `numbers.lisp`:

```lisp
(defun factorize (n)
  "Return a list of the prime factors of N, from smallest to largest."
  (check-type n (integer 1))
  (loop with factors = '()
        with divisor = 2
        while (<= (* divisor divisor) n)
        do (if (zerop (mod n divisor))
               (setf factors (cons divisor factors)
                     n (/ n divisor))
               (incf divisor))
        finally (return (reverse (if (> n 1)
                                     (cons n factors)
                                     factors)))))
```

### In the REPL

```lisp
(load "numbers.lisp")

(factorize 360)

(factorize 97)

(factorize 1)

(factorize 0)

(defun factors-correct-p (n)
  (let ((factors (factorize n)))
    (and (every #'primep factors)
         (= n (apply #'* factors)))))

(every #'factors-correct-p (loop for n from 1 to 1000 collect n))

(defparameter *product* (* 1000003 1000033))

(factorize *product*)

(isqrt *product*)

(length (format nil "~D" (isqrt (expt 10 300))))
```

### What You Should See

```lisp
* (load "numbers.lisp")
T

* (factorize 360)
(2 2 2 3 3 5)

* (factorize 97)
(97)

* (factorize 1)
NIL

* (factorize 0)
;; Error (TYPE-ERROR): The value of N is 0, which is not of type (INTEGER 1).

* (defun factors-correct-p (n)
    (let ((factors (factorize n)))
      (and (every #'primep factors)
           (= n (apply #'* factors)))))
FACTORS-CORRECT-P

* (every #'factors-correct-p (loop for n from 1 to 1000 collect n))
T

* (defparameter *product* (* 1000003 1000033))
*PRODUCT*

* (factorize *product*)
(1000003 1000033)

* (isqrt *product*)
1000017

* (length (format nil "~D" (isqrt (expt 10 300))))
151
```

The loop ends once the divisor is larger than the square root of what is left of the number, for the same reason as in `primep`.  Whatever remains at that point, if it's greater than 1, is the last prime factor.

The number 1 has no prime factors, so you get an empty list, and since `(apply #'* '())` returns 1, it passes the same test as every other number.  Zero can be divided by everything, and the loop would never end, so `check-type` rules it out before it starts.

`*product*` is made from two primes of seven digits each.  Multiplying them takes almost no time at all, but to find them again, `factorize` has to try about a million divisors.  For a number with three hundred digits, the square root alone has over a hundred and fifty digits, and trial division would take far longer than the age of the universe.  Many of the systems that protect your data on the Internet rely on this difference, and Chapter 1.28 begins from here, with faster ways to find the factors of a number.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-05-primes/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-07-gcd/">Next &raquo;</a><li>
</ul>
