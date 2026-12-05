<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-06-00-math/">Numbers and Math</a></li>
  <li class="active">Trigonometry</li>
</ol>

## Exercise 1.6.15

# Trigonometry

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

<ul class="pager">
  <li class="previous"><a href="/book/1-06-14-logarithms/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-06-16-random/">Next &raquo;</a><li>
</ul>
