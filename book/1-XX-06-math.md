<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-05):</strong> Chapter 1.6 has been split into one file per exercise, starting at <code>1-06-00-math.md</code>.  This single-file version is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Numbers and Math</li>
</ol>

## Chapter 1.6

# Numbers and Math

> "The 3-legged stool of understanding is held up by history, languages, and mathematics. Equipped with these three you can learn anything you want to learn."
> <footer>Robert A. Heinlein, <em>The Happy Days Ahead, Expanded Universe</em></footer>

Common Lisp comes complete with a rigorous collection of mathematical tools, and excellent handling of Big Integers and several floating-point formats---enabling Lisp software to leverage powerful number crunching facilities, perform statistical analysis, scientific computing, efficient cryptography, and more. All the functions, macros, and types presented in this chapter are a part of the language itself, and do not have to be specially imported from a separate standard library to be used.

In this chapter, we will review the numeric types available in Common Lisp, their built in notations, and cover the core mathematical functionality in the Common Lisp standard.

## Exercise 1.6.1

**Integers**

The simplest numbers in Lisp are *integers*: whole numbers, positive or negative, with no fractional part.  You type them just as you would write them, and like every number, an integer evaluates to itself.

### In the REPL

```lisp
5

-5

1

+5

123456789012345678901234567890

(* 99999999999 99999999999)

1,000
```

### What You Should See

```lisp
* 5
5

* -5
-5

* 1
1

* +5
5

* 123456789012345678901234567890
123456789012345678901234567890

* (* 99999999999 99999999999)
9999999999800000000001

* 1,000
1
;; Error (READER-ERROR): Comma not inside a backquote.
```

`5`, `-5`, and `1` evaluate to themselves.  A leading plus sign is allowed but not needed, so `+5` is just `5`.

The next two forms show something that sets Common Lisp apart from many languages: integers have no size limit.  The ANSI Standard says so explicitly---there is no limit on the magnitude of an integer---so a thirty-digit number is no trouble at all, and multiplying two eleven-digit numbers gives you the exact answer, not an approximation or an overflow error.  You only run out of integers when you run out of memory.

The last form is a counterexample.  You can't group digits with commas the way you might write numbers by hand.  Did you notice that Lisp printed `1` before the error?  The comma isn't part of a number, so the reader stopped at it and returned `1`; then it tried to read the comma itself, which is part of the backquote syntax you met in Exercise 1.4.20, and signalled a `READER-ERROR` because there was no backquote.  Type `1000`, with no separators at all.

## Exercise 1.6.2

**More Integers**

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

## Exercise 1.6.3

**Hexadecimal Integer Notation**

You don't have to type integers in decimal.  The reader macro `#x` reads the digits that follow it as a *hexadecimal*, or base-16, number, using the letters `A` to `F` for the digits ten to fifteen.  Going the other way, the `~x` directive tells `format` to print an integer in hexadecimal.

### In the REPL

```lisp
#xFF

#x00

#x0123456789ABCDEF

(format nil "~x" 255)

(type-of #xFF)

(+ #xDEADBEEF #xFF)

#xff

#xFG
```

### What You Should See

```lisp
* #xFF
255

* #x00
0

* #x0123456789ABCDEF
81985529216486895

* (format nil "~x" 255)
"FF"

* (type-of #xFF)
(INTEGER 0 4611686018427387903)

* (+ #xDEADBEEF #xFF)
3735928814

* #xff
255

* #xFG
;; Error (READER-ERROR): #x (base 16.) value is not a rational: FG.
```

`#xFF` reads as `255`, and `#x0123456789ABCDEF` as a much larger number, using every hexadecimal digit in turn.  But notice what the REPL prints: decimal numbers, every time.  `#x` is only a way of *typing* an integer---once it has been read, `#xFF` is the same object as `255`, which is why `type-of` describes it as an ordinary integer and why adding two hexadecimal numbers gives you an ordinary decimal result.  When you want to *see* a number in hexadecimal, ask `format` for it with `~x`.

The hexadecimal digits can be upper or lower case, so `#xff` is also `255`.  The last form is a counterexample: `G` isn't a hexadecimal digit, so the reader can't make a number out of `#xFG`, and it signals a `READER-ERROR`.

## Exercise 1.6.4

**Octal Integer Notation**

`#o` works just like `#x`, but reads an *octal*, or base-8, number, using only the digits `0` to `7`.  The `~o` directive prints an integer in octal.

### In the REPL

```lisp
#o77

#o00

#o01234567

(format nil "~o" 63)

(format nil "~o" 342391)

(type-of #o77)

(+ #o123 #o456)

#o8
```

### What You Should See

```lisp
* #o77
63

* #o00
0

* #o01234567
342391

* (format nil "~o" 63)
"77"

* (format nil "~o" 342391)
"1234567"

* (type-of #o77)
(INTEGER 0 4611686018427387903)

* (+ #o123 #o456)
385

* #o8
;; Error (READER-ERROR): #o (base 8.) value is not a rational: |8|.
```

`#o77` is seven eights plus seven, or `63`, and `~o` prints `63` back as `"77"`.  As with hexadecimal, `#o` only affects how the number is read: `type-of` describes `#o77` as an ordinary integer, and adding two octal numbers prints a decimal result.

The counterexample is `#o8`.  There's no digit 8 in base 8, so the reader signals a `READER-ERROR`.

## Exercise 1.6.5

**Binary Integer Notation**

`#b` reads a *binary*, or base-2, number, made of `0`s and `1`s, and the `~b` directive prints an integer in binary.  Binary notation is handy whenever you care about individual bits, as you will in later chapters.

### In the REPL

```lisp
#b1

#b1011

#b101010101

(format nil "~b" 11)

(format nil "~b" 341)

(type-of #b1)

(type-of #b101)

(+ #b10101 #b101)

#b102
```

### What You Should See

```lisp
* #b1
1

* #b1011
11

* #b101010101
341

* (format nil "~b" 11)
"1011"

* (format nil "~b" 341)
"101010101"

* (type-of #b1)
BIT

* (type-of #b101)
(INTEGER 0 4611686018427387903)

* (+ #b10101 #b101)
26

* #b102
;; Error (READER-ERROR): #b (base 2.) value is not a rational: |102|.
```

`#b1011` is eight plus two plus one, or `11`, and `~b` turns `11` back into `"1011"`.  Did you notice that `(type-of #b1)` returned `BIT`, just like `(type-of 1)` in Exercise 1.6.2?  That's because `#b1` *is* `1`; it was only typed differently.

The counterexample is `#b102`: binary numbers can only contain the digits `0` and `1`, so the reader signals a `READER-ERROR`.

There is also a general form of this syntax, `#nR`, which reads a number in any base *n* from 2 to 36; `#x`, `#o`, and `#b` are shorthand for `#16R`, `#8R`, and `#2R`.

## Exercise 1.6.6

**Ratios**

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

## Exercise 1.6.7

**Floating-Point Numbers**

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

## Exercise 1.6.8

**Numeric Constants**

Common Lisp defines a few numeric constants for you, the most familiar of which is `pi`.  It is a constant, so never try to change its value, and the Standard says it is the best `long-float` approximation of &pi; that the implementation can provide.

This exercise also compares `pi` with itself using all five of Lisp's equality predicates---and then shows why one of them is not to be trusted with numbers.

### In the REPL

```lisp
pi

(= pi pi)

(eq pi pi)

(eql pi pi)

(equal pi pi)

(equalp pi pi)

(typep pi 'long-float)

(type-of pi)

(eq (expt 2 100) (expt 2 100))

(eql (expt 2 100) (expt 2 100))
```

### What You Should See

```lisp
* pi
3.141592653589793d0

* (= pi pi)
T

* (eq pi pi)
T

* (eql pi pi)
T

* (equal pi pi)
T

* (equalp pi pi)
T

* (typep pi 'long-float)
T

* (type-of pi)
DOUBLE-FLOAT

* (eq (expt 2 100) (expt 2 100))
NIL

* (eql (expt 2 100) (expt 2 100))
T
```

`pi` prints as `3.141592653589793d0`; the `d0` tells you it's a double-float.  Yet `(typep pi 'long-float)` is true.  The Standard allows an implementation to have fewer than four internal float formats, so in SBCL, a long-float and a double-float are the same thing, and `type-of` calls `pi` a `DOUBLE-FLOAT`.  In another Lisp, `pi` might be more precise.

All five equality predicates say that `pi` equals itself, but `eq` deserves a closer look.  `eq` asks whether two things are the very same object, and the Standard says numbers with the same value *need not* be `eq`.  `(eq pi pi)` happened to return `T` in SBCL, but you can't rely on it, and the second-to-last form shows why: two bignums with the same value are *not* `eq` in SBCL, because each call to `expt` built a new one.  `eql` treats numbers of the same type and value as equal, so it returns `T`.  To compare numbers, use `=` when you care about mathematical value and `eql` when you also care about type---never `eq`.

## Exercise 1.6.9

**Complex Numbers**

Common Lisp has built-in support for Complex Numbers.  You can perform arithmetic on them just like any other number type.

### In the REPL

```lisp
(sqrt -1)

(+ #C(0.0 1.0) #C(0.0 1.0))

(* #C(0.0 1.0) #C(0.0 1.0))
```

### What You Should See

```lisp
* (sqrt -1)
#C(0.0 1.0)

* (+ #C(0.0 1.0) #C(0.0 1.0))
#C(0.0 2.0)

* (* #C(0.0 1.0) #C(0.0 1.0))
#C(-1.0 0.0)
```

## Exercise 1.6.10

**Arithmetic**

Now that you've had a chance to explore some more number types built in to Common Lisp, let's take another look at what you can do with them.

### In the REPL

```lisp
(+ 1 1)

(1+ 1)

(- 1 1)

(1- 1)

(- 1)

(* 2 2)

(/ 2 2)

(/ 10 2)

(/ 9 2)
```

### What You Should See

```lisp
* (+ 1 1)
2

* (1+ 1)
2

* (- 1 1)
0

* (1- 1)
0

* (- 1)
-1

* (* 2 2)
4

* (/ 2 2)
1

* (/ 10 2)
5

* (/ 9 2)
9/2
```

You can non-destructively increment or decrement a value with the built-in functions `1+` and `1-`, respectively.

You can negate a number by passing it as the only argument to the subtraction function.  This may seem verbose compared to the much simpler `-n` syntax for negative integers, however, this allows *any* number that can be negated to be, and also allows for user-supplied values to be negated.

Division normally returns a *rational* number, the canonical representation of which could be either an integer *or* a ratio.

## Exercise 1.6.11

**More Arithmetic**

### In the REPL

```lisp
(+ 1 1.0)

(+ 1 #C(0.0 1.0))

(/ 9 2.0)

(floor 9/2)

(floor 9 2)

(ceiling 9/2)

(ceiling 9 2)
```

### What You Should See

```lisp
* (+ 1 1.0)
2.0

* (+ 1 #C(0.0 1.0))
#C(1.0 1.0)

* (/ 9 2.0)
4.5

* (floor 9/2)
4
1/2

* (floor 9 2)
4
1

* (ceiling 9/2)
5
-1/2

* (ceiling 9 2)
5
-1
```

You can perform arithmetic across multiple number types, as Common Lisp takes into consideration the rule of float and rational contagion; while normally division returns a rational number, as stated in the previous exercise, if you supply a Real number represented as a Float, you will get a float back instead of a rational.

Common Lisp also supports Floor and Ceiling division, which return the quotient and remainder as multiple values---although sometimes that remainder can be deceptive.  These functions also can take a single rational number, rounding down or up to the nearest integer and returning the remainder as a ratio.

## Exercise 1.6.12

**Even More Arithmetic**

`mod` returns the *modulus*: the remainder left over when one integer is divided by another.  Arithmetic with remainders is often called *clock arithmetic*, because a clock face works the same way---after 59 minutes, the count goes back to 0.

### In the REPL

```lisp
(mod (+ 10 2) 2)

(mod (+ 55 20) 60)
```

### What You Should See

```lisp
* (mod (+ 10 2) 2)
0

* (mod (+ 55 20) 60)
15
```

`(mod (+ 10 2) 2)` is `0`, because 12 divides evenly by 2; checking whether `(mod n 2)` is `0` is the usual way to test whether a number is even.  `(mod (+ 55 20) 60)` is clock arithmetic: 55 minutes past the hour plus another 20 minutes is 15 minutes past the next hour.

Common Lisp also has `rem`, which returns the remainder, and for positive numbers the two always agree.  For negative numbers they don't: `(mod -1 5)` is `4`, but `(rem -1 5)` is `-1`.  The Standard defines `mod` as the remainder from `floor`, which rounds towards negative infinity, and `rem` as the remainder from `truncate`, which rounds towards zero---the same `floor` you met in Exercise 1.6.11.  For a clock, you want `mod`.

## Exercise 1.6.13

**Exponents**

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

## Exercise 1.6.14

**Logarithms**

`log` returns the logarithm of a number.  With one argument, it's the *natural* logarithm, in base *e*; an optional second argument gives the base.

### In the REPL

```lisp
(log 2)

(log 2 10)

(log 2 2)
```

### What You Should See

```lisp
* (log 2)
0.6931472

* (log 2 10)
0.30103

* (log 2 2)
1.0
```

`(log 2)` is the natural logarithm of 2.  Be careful with the order of the arguments in the next form: `(log 2 10)` is the logarithm of 2 *in base 10*, about `0.30103`, not the logarithm of 10.  The number comes first and the base second.

Did you notice that `(log 2 2)` returned `1.0`, not `1`?  The logarithm of a number in its own base is exactly 1, but the Standard allows an implementation to use floating-point arithmetic even when an exact answer exists, and SBCL does; another Lisp could return `1`.  Similarly, `(log 8 2)` may be `3` or `3.0`, depending on your Lisp.

Logarithms of negative numbers don't fail, either: `(log -1.0)` returns a complex number, because Common Lisp's mathematical functions work across the whole complex plane.

## Exercise 1.6.15

**Trigonometry**

`sin`, `cos`, and `tan` return the sine, cosine, and tangent of an angle measured in *radians*, where a full circle is 2&pi; radians.

### In the REPL

```lisp
pi

(sin pi)

(cos pi)

(tan pi)
```

### What You Should See

```lisp
* pi
3.141592653589793d0

* (sin pi)
1.2246467991473532d-16

* (cos pi)
-1.0d0

* (tan pi)
-1.2246467991473532d-16
```

The sine of &pi; is exactly zero, so why did `(sin pi)` return `1.2246467991473532d-16`?  Because `pi` is not exactly &pi;: it's the closest double-float the implementation can manage, as you saw in Exercise 1.6.8.  The result is the sine of that approximation: a tiny number, about 0.00000000000000012, which is almost exactly the amount by which `pi` falls short of the true &pi;.  `(tan pi)` is tiny for the same reason, and `(cos pi)` is so close to -1 that it rounds to exactly `-1.0d0`.  The results are double-floats because `pi` is one.

To work in degrees, multiply by `(/ pi 180)` first.  The sine of 30 degrees is exactly one half, but `(sin (* 30 (/ pi 180)))` returns `0.49999999999999994d0` in SBCL: another reminder from Exercise 1.6.7 that floating-point results are approximations, and should never be compared for exact equality.

## Exercise 1.6.16

**Pseudo-Random Numbers**

Pseudo-Random number generation is available with the `random` function; you pass it a limit, which can either be a positive integer or float, and it returns to you a number of the same type as the limit.

### In the REPL

```lisp
(random 10)

(random 10)

(random 10)

(random 10)

(random 10)

(random 10)
```

### What You Should See

```lisp
* (random 10)
3

* (random 10)
1

* (random 10)
5

* (random 10)
9

* (random 10)
6

* (random 10)
2
```

Your numbers will almost certainly be different from the ones shown here---that is the point of random numbers.  Each call to `random` returns a new pseudo-random number, so running the same form twice usually gives you two different answers.

<ul class="pager">
  <li class="previous"><a href="/book/1-05-17-tries/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-07-arrays/">Next &raquo;</a><li>
</ul>
