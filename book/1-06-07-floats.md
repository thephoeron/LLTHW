<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-06-00-math/">Numbers and Math</a></li>
  <li class="active">Floating-Point Numbers</li>
</ol>

## Exercise 1.6.7

# Floating-Point Numbers

*Floating-point numbers*, or *floats*, represent real numbers approximately, using a fixed number of binary digits.  They are fast, and they can represent very large and very small numbers, but they are not exact.  Common Lisp defines four float types: `short-float`, `single-float`, `double-float`, and `long-float`.

### In the REPL

```lisp
.1

1.5

1.1234

(typep 1.1234 'number)

(typep 1.1234 'integer)

(type-of 1.1234)

(/ 6.44444444444 2)

(+ .5000001 .4000009)

*read-default-float-format*

1.1234d0

(= .1 1/10)
```

### What You Should See

```lisp
* .1
0.1

* 1.5
1.5

* 1.1234
1.1234

* (typep 1.1234 'number)
T

* (typep 1.1234 'integer)
NIL

* (type-of 1.1234)
SINGLE-FLOAT

* (/ 6.44444444444 2)
3.2222223

* (+ .5000001 .4000009)
0.90000105

* *read-default-float-format*
SINGLE-FLOAT

* 1.1234d0
1.1234d0

* (= .1 1/10)
NIL
```

`.1`, `1.5`, and `1.1234` all read as floats, and SBCL prints them back with a leading zero where you left one out.  A float is a number, but never an integer.

Did you notice the last digits of `(/ 6.44444444444 2)` and `(+ .5000001 .4000009)`?  When you type a float without saying which format you want, the reader uses the format in `*read-default-float-format*`, which is `SINGLE-FLOAT` by default.  In SBCL, as in most implementations, a single-float holds only about seven significant decimal digits, so `6.44444444444` was rounded as soon as it was read, and the result of the addition can't be represented exactly either.  (The Standard leaves the exact precision of each float format to the implementation.)  To ask for a double-float, which holds about twice as many digits in SBCL, use the exponent marker `d`, as in `1.1234d0`.

The last form is the most important counterexample in this chapter.  Exercise 1.6.6 showed that `(= 1/2 .5)` is true, but `(= .1 1/10)` is false.  When you compare a float with a rational, the Standard says the float is converted to an exact rational first.  One half can be represented exactly in binary, but one tenth can't, so the float `.1` is really a binary fraction very close to, but not equal to, `1/10`.  Never compare floats for exact equality when the values came from arithmetic or decimal input; use ratios when you need exact answers.

<ul class="pager">
  <li class="previous"><a href="/book/1-06-06-ratios/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-06-08-constants/">Next &raquo;</a><li>
</ul>
