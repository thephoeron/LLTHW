<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">The Chinese Remainder Theorem</li>
</ol>

## Exercise 1.28.8

# The Chinese Remainder Theorem

A problem in the *Sunzi Suanjing*, a Chinese book of mathematics written some time between the 3rd and 5th centuries, asks for a number that leaves a remainder of 2 when you divide it by 3, a remainder of 3 when you divide it by 5, and a remainder of 2 when you divide it by 7.  The answer is 23, and the method for finding it works for any set of moduli that have no factors in common.  Knowing the remainders is the same as knowing the number itself, up to the product of the moduli, and this is called the *Chinese remainder theorem*.

To find the number, you build it out of pieces.  For each modulus, you take the product of all the other moduli, which leaves a remainder of 0 in every one of them, and multiply it by just the right amount to give it the remainder that you want in its own modulus, which is where the inverse from the last exercise comes in.  Adding the pieces together gives you a number with every remainder at once.

### In the File

Add to the end of `modular.lisp`:

```lisp
(defun chinese-remainder (remainders moduli)
  "Return the number that leaves each of REMAINDERS in each of MODULI,
and the product of MODULI, which it's unique up to."
  (let ((product (reduce #'* moduli)))
    (values (mod (loop for remainder in remainders
                       for modulus in moduli
                       for others = (/ product modulus)
                       sum (* remainder others
                              (inverse-mod others modulus)))
                 product)
            product)))
```

Add to the exports in `package.lisp`:

```lisp
#:chinese-remainder
```

Add to the end of `tests.lisp`:

```lisp
(5am:test chinese-remainder-rebuilds
  "CHINESE-REMAINDER rebuilds a number"
  (5am:for-all ((n (5am:gen-integer :min 0 :max (1- (* 9973 9967 9949)))))
    (let ((moduli '(9973 9967 9949)))
      (5am:is (= n (chinese-remainder (mapcar (lambda (m) (mod n m)) moduli)
                                      moduli))))))
```

### In the REPL

```lisp
(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(in-package :number-theory)

(chinese-remainder '(2 3 2) '(3 5 7))

(mapcar (lambda (m) (mod 23 m)) '(3 5 7))

(defparameter *moduli* '(1000003 1000033 1000037))

(defparameter *remainders*
  (mapcar (lambda (m) (power-mod 3 (expt 10 20) m)) *moduli*))

(chinese-remainder *remainders* *moduli*)

(power-mod 3 (expt 10 20) (reduce #'* *moduli*))

(chinese-remainder '(1 2) '(4 6))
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
 Did 10 checks.
    Pass: 10 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (chinese-remainder '(2 3 2) '(3 5 7))
23
105

* (mapcar (lambda (m) (mod 23 m)) '(3 5 7))
(2 3 2)

* (defparameter *moduli* '(1000003 1000033 1000037))
*MODULI*

* (defparameter *remainders*
    (mapcar (lambda (m) (power-mod 3 (expt 10 20) m)) *moduli*))
*REMAINDERS*

* (chinese-remainder *remainders* *moduli*)
648773799155741354
1000073001431003663

* (power-mod 3 (expt 10 20) (reduce #'* *moduli*))
648773799155741354

* (chinese-remainder '(1 2) '(4 6))
;; Error (ARITHMETIC-ERROR): 6 has no inverse modulo 4.
```

The second value is the product of the moduli, 105, so 128 and 233 are answers too, and every answer is 23 plus a multiple of 105.

The second example splits one calculation into three smaller ones.  You can raise 3 to a large power modulo three primes of seven digits, and combine the results, or you can work modulo their product, a number of nineteen digits, and the answer is the same either way.  Arithmetic on small numbers is much faster than on large ones, and the three small calculations are completely independent of each other, so on a computer with several processors, you could run them all at once, which you will learn to do in Chapter 2.9.  Cryptography libraries use exactly this trick to speed up RSA, which you will meet in Exercise 1.28.14.

The last example breaks the rule that the moduli have no factor in common, since 4 and 6 are both even.  `inverse-mod` notices, and signals `no-inverse`, which is better than returning a wrong answer, because no number can be 1 more than a multiple of 4 and 2 more than a multiple of 6.
<ul class="pager">
  <li class="previous"><a href="/book/1-28-07-inverses/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-09-continued-fractions/">Next &raquo;</a><li>
</ul>
