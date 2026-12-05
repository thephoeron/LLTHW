<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-06-00-math/">Numbers and Math</a></li>
  <li class="active">Ratios</li>
</ol>

## Exercise 1.6.6

# Ratios

Most languages give you only integers and floating-point numbers, so dividing 1 by 3 gives you either 0 or an approximation.  Common Lisp also has *ratios*: exact fractions, typed with a slash between the numerator and denominator.  Integers and ratios together make up the type `rational`.

### In the REPL

```lisp
3/17

1/2

(typep 1/2 'integer)

(typep 1/2 'number)

(type-of 1/2)

.5

(type-of .5)

1/2

4/8

32/64

(= 1/2 .5)

(eql 1/2 .5)
```

### What You Should See

```lisp
* 3/17
3/17

* 1/2
1/2

* (typep 1/2 'integer)
NIL

* (typep 1/2 'number)
T

* (type-of 1/2)
RATIO

* .5
0.5

* (type-of .5)
SINGLE-FLOAT

* 1/2
1/2

* 4/8
1/2

* 32/64
1/2

* (= 1/2 .5)
T

* (eql 1/2 .5)
NIL
```

`3/17` and `1/2` evaluate to themselves.  `1/2` is a number, but not an integer, and `type-of` says its type is `RATIO`.  Compare it with `.5`, which is a floating-point number---a `SINGLE-FLOAT` in SBCL---even though it has the same value.

Now look at `4/8` and `32/64`: both read as `1/2`.  Lisp always reduces a ratio to its lowest terms, so there is only one way to represent each fraction, and a ratio whose denominator would be 1 becomes an integer instead.

The last two forms show that "the same value" and "the same object" are different questions.  `=` compares numbers by their mathematical value, so `1/2` and `.5` are equal.  `eql`, which most of Lisp's functions use to compare things, also requires the two numbers to be of the same type; a ratio and a float never are, so `eql` returns `NIL`.

<ul class="pager">
  <li class="previous"><a href="/book/1-06-05-binary/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-06-07-floats/">Next &raquo;</a><li>
</ul>
