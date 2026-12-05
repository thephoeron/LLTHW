<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-06-00-math/">Numbers and Math</a></li>
  <li class="active">Even More Arithmetic</li>
</ol>

## Exercise 1.6.12

# Even More Arithmetic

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

<ul class="pager">
  <li class="previous"><a href="/book/1-06-11-more-arithmetic/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-06-13-exponents/">Next &raquo;</a><li>
</ul>
