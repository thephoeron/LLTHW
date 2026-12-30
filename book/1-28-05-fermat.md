<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">More Modular Exponentiation</li>
</ol>

## Exercise 1.28.5

# More Modular Exponentiation

In 1640, Pierre de Fermat noticed that when `p` is prime, any number `a` that `p` doesn't divide, raised to the power of `p` - 1, leaves a remainder of 1 when divided by `p`.  This is known as *Fermat's little theorem*, to tell it apart from his more famous last one.  Seen from the other direction, if you raise some number to the power of `n` - 1 and the remainder isn't 1, then `n` can't be prime, and you have proven it without finding a single factor.

With the `power-mod` from the last exercise, that takes only a few hundred multiplications for a number of a hundred digits, where trial division couldn't finish in a lifetime.  The catch is that the test only works in one direction.  A remainder of 1 is what every prime gives, but some composite numbers give it as well.

### In the File

Add to the end of `primes.lisp`:

```lisp
(defun fermat-test-p (n base)
  "Return true if N passes Fermat's test in BASE."
  (= 1 (power-mod base (1- n) n)))
```

### In the REPL

```lisp
(ql:quickload "number-theory" :silent t)

(in-package :number-theory)

(loop for p in (primes-below 200)
      always (loop for a from 1 below p
                   always (fermat-test-p p a)))

(fermat-test-p 1000000011 2)

(factorize 1000000011)

(loop for n from 3 below 2000
      when (and (fermat-test-p n 2) (not (primep n)))
        collect n)

(fermat-test-p 341 3)

(factorize 561)

(loop for a from 2 below 561
      always (or (/= 1 (gcd a 561))
                 (fermat-test-p 561 a)))

(count-if (lambda (a) (/= 1 (gcd a 561)))
          (loop for a from 1 below 561 collect a))
```

### What You Should See

```lisp
* (ql:quickload "number-theory" :silent t)
("number-theory")

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (loop for p in (primes-below 200)
        always (loop for a from 1 below p
                     always (fermat-test-p p a)))
T

* (fermat-test-p 1000000011 2)
NIL

* (factorize 1000000011)
(3 29 11494253)

* (loop for n from 3 below 2000
        when (and (fermat-test-p n 2) (not (primep n)))
          collect n)
(341 561 645 1105 1387 1729 1905)

* (fermat-test-p 341 3)
NIL

* (factorize 561)
(3 11 17)

* (loop for a from 2 below 561
        always (or (/= 1 (gcd a 561))
                   (fermat-test-p 561 a)))
T

* (count-if (lambda (a) (/= 1 (gcd a 561)))
            (loop for a from 1 below 561 collect a))
240
```

The first loop checks the theorem for every prime below 200 and every base below it, and finds no exceptions.  For 1000000011, base 2 is enough to prove that it's composite, and `factorize` confirms it.

Below 2000, seven composite numbers pass the test in base 2.  They are called *pseudoprimes* to base 2, and the first of them, 341, is 11 times 31.  A different base catches it straight away, so you might hope that trying a few bases would be enough to catch every composite number.  561 shows that it isn't.  It's 3 times 11 times 17, and it passes the test in every base that it has no factor in common with.  The only bases that reveal it are the multiples of 3, 11, and 17, and finding one of those is the same as finding a factor, which is exactly what you were trying to avoid.

For 561, those bases are still 240 of the 560, so a random base finds one fairly often.  For a number like 561 with three prime factors of fifty digits each, almost no base does, and Fermat's test would tell you that it's prime with every base that you could ever try.  Numbers like this are called *Carmichael numbers*, after Robert Carmichael, who described 561 in 1910, although Václav Šimerka had already listed the first seven of them in 1885, and you will be finding more of them in Exercise 1.28.13.  The next exercise strengthens the test, so that there are no numbers like this at all.

<ul class="pager">
  <li class="previous"><a href="/book/1-28-04-power-mod/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-06-miller-rabin/">Next &raquo;</a><li>
</ul>
