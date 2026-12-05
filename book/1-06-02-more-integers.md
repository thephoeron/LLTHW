<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-06-00-math/">Numbers and Math</a></li>
  <li class="active">More Integers</li>
</ol>

## Exercise 1.6.2

# More Integers

Every object in Lisp has a type, and you can ask about it in two ways.  `type-of` tells you *a* type that an object belongs to, and `typep` asks whether an object belongs to a type you name.  For numbers, `typep` is usually the question you want to ask.

### In the REPL

```lisp
(type-of 1)

(typep 1 'integer)

(typep 1.0 'integer)

(typep (expt 2 100) 'integer)

(typep (expt 2 100) 'fixnum)

(type-of (expt 2 100))
```

### What You Should See

```lisp
* (type-of 1)
BIT

* (typep 1 'integer)
T

* (typep 1.0 'integer)
NIL

* (typep (expt 2 100) 'integer)
T

* (typep (expt 2 100) 'fixnum)
NIL

* (type-of (expt 2 100))
(INTEGER 4611686018427387904)
```

SBCL says that the type of `1` is `BIT`.  That's true---`bit` is the type of the integers `0` and `1`---but it might not be what you expected.  The Standard only requires `type-of` to return a type the object belongs to, chosen within some limits, so another Lisp could just as well answer `FIXNUM` or something else.  `typep` doesn't have that problem: `(typep 1 'integer)` is true everywhere, and `(typep 1.0 'integer)` is false everywhere, because `1.0` is a float, not an integer, even though it has the same value.

The rest of the exercise looks at *how* Lisp stores integers.  Small integers are *fixnums*, which implementations store especially efficiently; larger integers are *bignums*, which grow as large as they need to.  `(expt 2 100)` is an integer, but too large to be a fixnum.  Exactly where fixnums end is implementation-defined---the Standard only promises that every integer from -2^15 to 2^15 - 1 is a fixnum---so SBCL describes the type of `(expt 2 100)` as a range of integers starting just above its own largest fixnum.  You rarely need to care about the difference, because Lisp switches between fixnums and bignums for you.

<ul class="pager">
  <li class="previous"><a href="/book/1-06-01-integers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-06-03-hexadecimal/">Next &raquo;</a><li>
</ul>
