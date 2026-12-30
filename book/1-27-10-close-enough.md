<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Close Enough</li>
</ol>

## Exercise 1.27.10

# Close Enough

As you saw in Exercise 1.6.7, a floating-point number can only hold a limited number of digits, so most results are rounded to the nearest number that fits.  This means that two calculations that are equal in mathematics can come out very slightly different in Lisp, and comparing them with `=` will tell you that they aren't the same.  Since we will be working with floats for much of this chapter, we need a way to find out whether two numbers are close enough.

### In the File

Create `geometry.lisp`:

```lisp
(defun close-to-p (a b &key (absolute 1d-9) (relative 1d-9))
  "Return true if the numbers A and B are close enough to be the same.
They can differ by ABSOLUTE, or by RELATIVE times the larger of the two."
  (<= (abs (- a b))
      (max absolute
           (* relative (max (abs a) (abs b))))))
```

### In the REPL

```lisp
(load "geometry.lisp")

(+ 0.1d0 0.2d0)

(= (+ 0.1d0 0.2d0) 0.3d0)

(close-to-p (+ 0.1d0 0.2d0) 0.3d0)

(sin pi)

(close-to-p (sin pi) 0)

(close-to-p (sin pi) 0 :absolute 0)

(defparameter *light-year* 9.4607304725808d15)

(defparameter *measured* (* 3 (/ *light-year* 3.0000000000001d0)))

(- *light-year* *measured*)

(close-to-p *light-year* *measured*)

(close-to-p *light-year* *measured* :relative 0)

(close-to-p 0.1 0.1d0)

(= (+ 1/10 2/10) 3/10)
```

### What You Should See

```lisp
* (load "geometry.lisp")
T

* (+ 0.1d0 0.2d0)
0.30000000000000004d0

* (= (+ 0.1d0 0.2d0) 0.3d0)
NIL

* (close-to-p (+ 0.1d0 0.2d0) 0.3d0)
T

* (sin pi)
1.2246467991473532d-16

* (close-to-p (sin pi) 0)
T

* (close-to-p (sin pi) 0 :absolute 0)
NIL

* (defparameter *light-year* 9.4607304725808d15)
*LIGHT-YEAR*

* (defparameter *measured* (* 3 (/ *light-year* 3.0000000000001d0)))
*MEASURED*

* (- *light-year* *measured*)
316.0d0

* (close-to-p *light-year* *measured*)
T

* (close-to-p *light-year* *measured* :relative 0)
NIL

* (close-to-p 0.1 0.1d0)
NIL

* (= (+ 1/10 2/10) 3/10)
T
```

`close-to-p` allows for two kinds of difference, because neither of them is enough on its own.  The *relative* tolerance is in proportion to the numbers themselves, which is what you want for the length of a light-year in metres, where a difference of a few hundred only affects the last few digits.  With the absolute tolerance alone, those two numbers would be considered different.

Close to zero, it's the other way around.  A billionth of a very small number is even smaller, and nothing except zero itself is within that distance of zero.  With the relative tolerance alone, `(sin pi)` is not close to 0, and it's the *absolute* tolerance that accepts it.

A tolerance has to suit the numbers you use it with.  Single-floats only hold about seven digits, so `0.1` and `0.1d0` differ by more than either of our defaults allows, and you would have to pass larger ones to compare them.

None of this applies to integers and ratios.  Their arithmetic is exact, and `=` is all you need, so we will be using them in place of floats wherever we can.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-09-complex-plane/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-11-triangles/">Next &raquo;</a><li>
</ul>
