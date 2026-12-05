<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-06-00-math/">Numbers and Math</a></li>
  <li class="active">More Arithmetic</li>
</ol>

## Exercise 1.6.11

# More Arithmetic

When an arithmetic function is given numbers of different types, Lisp has rules for what type the result should be, called *contagion*.  Combine a rational with a float, and the rational is converted to a float first, so the answer is a float.  Combine a real number with a complex number, and the answer is complex.

To divide and get a whole number back, use `floor`, which rounds the quotient down, or `ceiling`, which rounds it up.  Both return two values: the integer quotient, and the remainder.

### In the REPL

```lisp
(+ 1 1.0)

(+ 1/2 0.5)

(/ 9 2.0)

(+ 1 #C(0.0 1.0))

(floor 9 2)

(ceiling 9 2)

(floor 9/2)

(ceiling 9/2)

(floor -9 2)
```

### What You Should See

```lisp
* (+ 1 1.0)
2.0

* (+ 1/2 0.5)
1.0

* (/ 9 2.0)
4.5

* (+ 1 #C(0.0 1.0))
#C(1.0 1.0)

* (floor 9 2)
4
1

* (ceiling 9 2)
5
-1

* (floor 9/2)
4
1/2

* (ceiling 9/2)
5
-1/2

* (floor -9 2)
-5
1
```

Adding the integer `1` to the float `1.0` gives the float `2.0`, and adding `1/2` to `0.5` gives `1.0`, not `1`: once a float is involved, the result is a float.  Dividing by `2.0` instead of `2` gives you `4.5` instead of the ratio `9/2`.  And adding `1` to a complex number gives a complex number, with float parts because the imaginary part was a float.

`floor` and `ceiling` return the quotient *and* the remainder, which is chosen so that the quotient times the divisor, plus the remainder, gives back the number you started with.  `(floor 9 2)` is 4 remainder 1, since 4 × 2 + 1 = 9.  `(ceiling 9 2)` rounds up to 5, so its remainder has to be `-1`, since 5 × 2 - 1 = 9.  A negative remainder can look like a mistake, but it's how the arithmetic works out.  Given a single rational, `floor` and `ceiling` round it to an integer, so `9/2` gives 4 remainder `1/2`, or 5 remainder `-1/2`.

The last form is worth a second look.  `floor` always rounds *down*, towards negative infinity, so `(floor -9 2)` is `-5`, not `-4`, with a remainder of `1`.  If you want to round towards zero instead, use `truncate`: `(truncate -9 2)` returns `-4` and `-1`.

<ul class="pager">
  <li class="previous"><a href="/book/1-06-10-arithmetic/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-06-12-even-more-arithmetic/">Next &raquo;</a><li>
</ul>
