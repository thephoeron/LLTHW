<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Continued Fractions</li>
</ol>

## Exercise 1.28.9

# Continued Fractions

Euclid's algorithm divides one number by another, keeps the remainder, and divides again, and the whole parts that it throws away at each step are worth keeping too.  They describe the ratio of the two numbers as a *continued fraction*, a whole number plus 1 over a whole number plus 1 over another, and so on.  For 415/93, the whole parts are 4, 2, 6 and 7, because 415/93 is 4 plus 1 over 2 plus 1 over 6 plus 1 over 7.

What makes them useful is what happens when you stop early.  Each time you cut the list short, you get a fraction with a smaller denominator, called a *convergent*, which is as close to the original number as any fraction can be without a larger denominator.  That makes continued fractions the best way to approximate a number with a simple ratio, and in Exercise 1.28.24, it's how you will recover the result of a quantum computer's measurement.

### In the File

Add to the end of `modular.lisp`:

```lisp
(defun continued-fraction (x)
  "Return the terms of the continued fraction of the rational number X."
  (loop for (whole part) = (multiple-value-list (floor x))
        collect whole
        until (zerop part)
        do (setf x (/ part))))

(defun from-continued-fraction (terms)
  "Return the rational number whose continued fraction is TERMS."
  (reduce (lambda (term rest) (+ term (/ rest)))
          terms :from-end t))

(defun convergents (terms)
  "Return the convergents of the continued fraction TERMS."
  (loop for n from 1 to (length terms)
        collect (from-continued-fraction (subseq terms 0 n))))
```

Add to the exports in `package.lisp`:

```lisp
#:continued-fraction #:from-continued-fraction #:convergents
```

Add to the end of `tests.lisp`:

```lisp
(5am:test continued-fraction-rebuilds
  "A continued fraction gives back its ratio"
  (5am:for-all ((numerator (5am:gen-integer :min -100000 :max 100000))
                (denominator (5am:gen-integer :min 1 :max 100000)))
    (let ((x (/ numerator denominator)))
      (5am:is (= x (from-continued-fraction (continued-fraction x)))))))
```

### In the REPL

```lisp
(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(in-package :number-theory)

(continued-fraction 415/93)

(from-continued-fraction '(4 2 6 7))

(defparameter *pi-terms* (continued-fraction (rational pi)))

(subseq *pi-terms* 0 5)

(convergents (subseq *pi-terms* 0 5))

(mapcar (lambda (ratio) (- (rational pi) ratio))
        (convergents (subseq *pi-terms* 0 5)))

(rationalize pi)

(continued-fraction (rationalize pi))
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
 Did 11 checks.
    Pass: 11 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (continued-fraction 415/93)
(4 2 6 7)

* (from-continued-fraction '(4 2 6 7))
415/93

* (defparameter *pi-terms* (continued-fraction (rational pi)))
*PI-TERMS*

* (subseq *pi-terms* 0 5)
(3 7 15 1 292)

* (convergents (subseq *pi-terms* 0 5))
(3 22/7 333/106 355/113 103993/33102)

* (mapcar (lambda (ratio) (- (rational pi) ratio))
          (convergents (subseq *pi-terms* 0 5)))
(39854788871587/281474976710656 -2491454609547/1970324836974592
 1241484864191/14918173765664768 -8484881165/31806672368304128
 2692214101/4658692339538067456)

* (rationalize pi)
245850922/78256779

* (continued-fraction (rationalize pi))
(3 7 15 1 292 1 1 1 2 1 3 1 14 3)
```

`continued-fraction` uses `floor`, which returns both the whole part and the fraction that's left, and the loop then turns the fraction upside-down to find the next term.  It stops when nothing is left, which always happens for a ratio, because the numerators and denominators follow the same steps as Euclid's algorithm.  `from-continued-fraction` works from the last term back to the first, with `reduce` and `:from-end`.

`rational` turns the float `pi` into the exact ratio that the float represents, and its continued fraction starts with 3, 7, 15, 1 and 292.  The convergents are 3, 22/7, 333/106, 355/113, and 103993/33102.  22/7 was known to Archimedes, and 355/113, which Zu Chongzhi found in the 5th century, is correct to six decimal places.  Each one is closer than the one before it, and the large term 292 is why 355/113 is so good: the next convergent needs a denominator nearly 300 times larger to do any better.

`rationalize` is the built-in function for the same job.  It looks for the simplest ratio that is as close as the float's precision allows, and its result turns out to be one of the convergents, since its continued fraction is the first fourteen terms of the float's.
<ul class="pager">
  <li class="previous"><a href="/book/1-28-08-chinese-remainders/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-10-totient/">Next &raquo;</a><li>
</ul>
