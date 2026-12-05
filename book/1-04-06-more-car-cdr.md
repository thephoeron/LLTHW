<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-04-00-lists/">Lists and List Operations</a></li>
  <li class="active">More CAR and CDR</li>
</ol>

## Exercise 1.4.6

# More CAR and CDR

`car` and `cdr` never change the list you give them; they only look inside it.  This means you can take the `cdr` of a list over and over again to walk along it, one cell at a time, without disturbing the original.

This time, you'll store a list in a variable with `defparameter` so that you can look at it again afterwards.  We use the `list` function to make it, which you will learn more about in the next exercise.

### In the REPL

```lisp
(defparameter *numbers* (list 1 2 3 4))

(cdr *numbers*)

*numbers*

(cdr (cdr *numbers*))

(car (cdr (cdr *numbers*)))

(cdr (cdr (cdr (cdr *numbers*))))

(cdr (cdr (cdr (cdr (cdr *numbers*)))))
```

### What You Should See

```lisp
* (defparameter *numbers* (list 1 2 3 4))
*NUMBERS*

* (cdr *numbers*)
(2 3 4)

* *numbers*
(1 2 3 4)

* (cdr (cdr *numbers*))
(3 4)

* (car (cdr (cdr *numbers*)))
3

* (cdr (cdr (cdr (cdr *numbers*))))
NIL

* (cdr (cdr (cdr (cdr (cdr *numbers*)))))
NIL
```

Taking the `cdr` of `*numbers*` gives you `(2 3 4)`, but when you check `*numbers*` again, it is still `(1 2 3 4)`.  `cdr` didn't remove anything; it returned a reference to the second cell in the chain, which was already there.

Each further `cdr` moves you one cell along, and the `car` of wherever you end up is the element at that position: `(car (cdr (cdr *numbers*)))` is the third element, `3`.  After four `cdr`s, you have walked off the end of the list and reached `nil`.  The fifth `cdr` doesn't signal an error, because the `cdr` of `nil` is `nil`.  That is convenient, but it can also hide mistakes---so when it matters, check whether you have reached the end of a list instead of relying on it.

<ul class="pager">
  <li class="previous"><a href="/book/1-04-05-car-cdr/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-04-07-lists/">Next &raquo;</a><li>
</ul>
