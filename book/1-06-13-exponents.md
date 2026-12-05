<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-06-00-math/">Numbers and Math</a></li>
  <li class="active">Exponents</li>
</ol>

## Exercise 1.6.13

# Exponents

`expt` raises a number to a power: `(expt base power)`.  `exp` raises *e*, the base of the natural logarithms, to the power you give it.

### In the REPL

```lisp
(expt 2 2)

(expt 10 28)

(exp 28)
```

### What You Should See

```lisp
* (expt 2 2)
4

* (expt 10 28)
10000000000000000000000000000

* (exp 28)
1.4462571e12
```

`(expt 2 2)` is `4`, and `(expt 10 28)` is a twenty-nine-digit integer, computed exactly.  The Standard guarantees that when the base is a rational and the power is an integer, `expt` gives an exact rational result, which is why the integers of Exercise 1.6.1 are so useful.

`(exp 28)` is different.  *e* is irrational, so the result can't be exact: the Standard says that when an irrational function like `exp` is given rational arguments and the true result can't be expressed as a rational, it returns a single-float approximation.  That's why SBCL prints `1.4462571e12`, a single-float written with an exponent---about 1.446 times ten to the twelfth.

`expt` isn't always exact, either.  With a float power, as in `(expt 2 0.5)`, you get a float approximation of the square root of two.  And a negative base with a fractional power gives you a complex number: `(expt -8 1/3)` is not `-2` but the *principal* cube root of -8, a complex number with a positive real part, just as the Standard specifies.

<ul class="pager">
  <li class="previous"><a href="/book/1-06-12-even-more-arithmetic/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-06-14-logarithms/">Next &raquo;</a><li>
</ul>
