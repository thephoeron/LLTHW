<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-06-00-math/">Numbers and Math</a></li>
  <li class="active">Logarithms</li>
</ol>

## Exercise 1.6.14

# Logarithms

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

<ul class="pager">
  <li class="previous"><a href="/book/1-06-13-exponents/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-06-15-trigonometry/">Next &raquo;</a><li>
</ul>
