<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-06-00-math/">Numbers and Math</a></li>
  <li class="active">Complex Numbers</li>
</ol>

## Exercise 1.6.9

# Complex Numbers

A *complex number* has a real part and an imaginary part, where the imaginary unit *i* is the square root of -1.  Common Lisp has complex numbers built in: you type one with the reader macro `#C`, followed by a list of the real and imaginary parts, so `#C(3 4)` is 3 + 4*i*.  `realpart` and `imagpart` take a complex number apart again.

Complex numbers are just numbers to Lisp, so the arithmetic functions you will meet in the next few exercises work on them too.

### In the REPL

```lisp
#C(3 4)

(realpart #C(3 4))

(imagpart #C(3 4))

(* #C(0 1) #C(0 1))

(sqrt -1)

(* #C(0.0 1.0) #C(0.0 1.0))

#C(5 0)

(complexp #C(5 0))

#C(5.0 0.0)
```

### What You Should See

```lisp
* #C(3 4)
#C(3 4)

* (realpart #C(3 4))
3

* (imagpart #C(3 4))
4

* (* #C(0 1) #C(0 1))
-1

* (sqrt -1)
#C(0.0 1.0)

* (* #C(0.0 1.0) #C(0.0 1.0))
#C(-1.0 0.0)

* #C(5 0)
5

* (complexp #C(5 0))
NIL

* #C(5.0 0.0)
#C(5.0 0.0)
```

`#C(3 4)` evaluates to itself, and `realpart` and `imagpart` return its two parts.  Multiplying *i* by itself with `(* #C(0 1) #C(0 1))` gives exactly `-1`, as it should.  `sqrt` doesn't refuse a negative number, either: the square root of -1 is *i*, which SBCL returns as `#C(0.0 1.0)`, a complex number with float parts.  Multiply that by itself and you get `#C(-1.0 0.0)`, which is still a complex number.

Did you notice the difference?  When both parts are rationals and the imaginary part is zero, the Standard says the result is converted to the rational which is the real part.  So `#C(5 0)` reads as plain `5`, and `complexp` confirms that it isn't a complex number at all.  This rule only applies to rational parts: `#C(5.0 0.0)` and `#C(-1.0 0.0)` keep their float zeros, and stay complex.

<ul class="pager">
  <li class="previous"><a href="/book/1-06-08-constants/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-06-10-arithmetic/">Next &raquo;</a><li>
</ul>
