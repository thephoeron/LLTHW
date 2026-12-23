<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-16-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">Alexandria's Mapping Utilities</li>
</ol>

## Extra Credit Exercise 1.16.24

# Alexandria's Mapping Utilities

Alexandria, the utility library you loaded with Quicklisp in Exercise 1.12.17, adds a few mapping functions that the Standard doesn't have.  `mappend` is like `mapcan`, but joins the results with `append`, so it's safe with any lists.  `map-product` calls a function on every combination of elements from its lists.  And `map-iota` calls a function on a series of numbers.  As in Chapter 1.13, the examples give `alexandria` the package-local nickname `alex`.

### In the REPL

```lisp
(ql:quickload "alexandria" :silent t)

(defpackage :temporal-bureau
  (:use :cl)
  (:local-nicknames (:alex :alexandria)))

(in-package :temporal-bureau)

(alex:mappend (lambda (year) (list year :jump)) '(1945 1970))

(alex:mappend (lambda (year)
                (declare (ignore year))
                '(:jump))
              '(1945 1970))

(alex:map-product #'list '(jane bartender) '(1945 1970))

(alex:map-product (lambda (a b) (* a b)) '(1 2 3) '(10 100))

(alex:map-iota #'print 3 :start 1945 :step 25)

(in-package :cl-user)
```

### What You Should See

```lisp
* (ql:quickload "alexandria" :silent t)
("alexandria")

* (defpackage :temporal-bureau
    (:use :cl)
    (:local-nicknames (:alex :alexandria)))
#<PACKAGE "TEMPORAL-BUREAU">

* (in-package :temporal-bureau)
#<PACKAGE "TEMPORAL-BUREAU">

* (alex:mappend (lambda (year) (list year :jump)) '(1945 1970))
(1945 :JUMP 1970 :JUMP)

* (alex:mappend (lambda (year)
                  (declare (ignore year))
                  '(:jump))
                '(1945 1970))
(:JUMP :JUMP)

* (alex:map-product #'list '(jane bartender) '(1945 1970))
((JANE 1945) (JANE 1970) (BARTENDER 1945) (BARTENDER 1970))

* (alex:map-product (lambda (a b) (* a b)) '(1 2 3) '(10 100))
(10 100 20 200 30 300)

* (alex:map-iota #'print 3 :start 1945 :step 25)

1945 
1970 
1995 
3

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">
```

The first `mappend` form gives the same result as `tag` did with `mapcan` in Exercise 1.16.10.  The second is the `bad-tag` example from the same exercise, but `append` never changes its arguments---it copies every list except the last---so joining the same quoted list twice is safe, and you get a proper list back instead of a circular one.  The last list isn't copied, though, so the tail of the result is still the quoted constant: don't change the result destructively.  The price of safety is the copying, so when your function does return fresh lists, `mapcan` is a little faster.

`map-product` gives you what nested `mapcar` forms would, in one call, and collects the results in a single list: every name with every year, and every number in the first list multiplied by every number in the second.  The leftmost list varies slowest, as the order of the results shows.

`map-iota` calls a function on `n` numbers, starting from `:start` and adding `:step` each time; both default to the ones you'd expect from `dotimes`, 0 and 1.  It's meant for side effects, so it returns the count, `3`, rather than a list of results.

As always with libraries, check its documentation for exactly what each function promises.  Alexandria's functions are documented in their source code, and you can read any one's documentation from the REPL with `documentation`, as you learned in Exercise 1.11.1: try `(documentation 'alexandria:map-iota 'function)`.


<ul class="pager">
  <li class="previous"><a href="/book/1-16-23-tagbody-go-prog/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-00-iterate/">Next &raquo;</a><li>
</ul>
