<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">Choosing between APPLY and REDUCE</li>
</ol>

## Exercise 1.17.16

# Choosing between APPLY and REDUCE

For adding up a list, `(apply #'+ numbers)` and `(reduce #'+ numbers)` give you the same answer.  But they work differently: `apply` makes one call with all the elements as arguments, and `reduce` makes many calls with two arguments each.  That difference decides which one you should use.

### In the REPL

```lisp
(defparameter *ones* (make-list 10000 :initial-element 1))

(reduce #'+ *ones*)

(apply #'< '(1945 1963 1970))

(reduce #'< '(1945 1963 1970))

(apply #'format nil "~a met ~a." '(jane bartender))

(reduce #'expt '(2 3 2))

(apply #'expt '(2 3 2))
```

### What You Should See

```lisp
* (defparameter *ones* (make-list 10000 :initial-element 1))
*ONES*

* (reduce #'+ *ones*)
10000

* (apply #'< '(1945 1963 1970))
T

* (reduce #'< '(1945 1963 1970))
;; Error (TYPE-ERROR): The value T is not of type REAL

* (apply #'format nil "~a met ~a." '(jane bartender))
"JANE met BARTENDER."

* (reduce #'expt '(2 3 2))
64

* (apply #'expt '(2 3 2))
;; Error (PROGRAM-ERROR): invalid number of arguments: 3
```

`*ones*` has ten thousand elements, far more than the 50 arguments the Standard guarantees a call can take.  `reduce` adds them up without any trouble, because it never passes more than two at a time.  `apply` would work too in SBCL, but not on every implementation, so when a list can be long, or you don't know how long it will be, `reduce` is the portable choice.

Not every function can be reduced, though.  `<` takes any number of arguments and tells you whether they're in increasing order, so `apply` gets the right answer.  `reduce` calls `(< 1945 1963)` first, which returns `T`, and then `(< T 1970)`---which is an error, since `T` isn't a number.  `reduce` only makes sense for a function whose result can be passed back in as an argument, like `+`, `max`, or `append`.  The same goes for `format`: its arguments each play a different part, so only `apply` makes sense.

The last two forms go the other way.  `expt` takes exactly two arguments, so `reduce` can use it, and calculates `(expt (expt 2 3) 2)`, which is 64; `apply` tries to pass three arguments, and fails.

So the rule of thumb is: use `apply` when you're calling a function once with arguments you happen to have in a list, and use `reduce` when you're combining the elements of a sequence, one after another, into a single result.


<ul class="pager">
  <li class="previous"><a href="/book/1-17-15-reduce/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-17-loop-counting/">Next &raquo;</a><li>
</ul>
