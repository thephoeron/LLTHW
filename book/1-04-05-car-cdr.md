<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-04-00-lists/">Lists and List Operations</a></li>
  <li class="active">CAR and CDR</li>
</ol>

## Exercise 1.4.5

# CAR and CDR

To get things back out of a cons-cell, you use the functions `car` and `cdr`, which return the contents of the slots with the same names.  Called on a list, `car` returns the first element, and `cdr` returns the rest of the list---everything after the first element.

Some of the forms below are meant to fail.  When they do, read what the debugger tells you, and then choose the `ABORT` restart to get back to the REPL, just as you learned in Exercise 1.3.3.  As in Chapter 1.3, each error is shown as a single comment line with its standard type and SBCL's message.

### In the REPL

```lisp
(car '(1 2 3))

(cdr '(1 2 3))

(car '(1 . 2))

(cdr '(1 . 2))

(cdr '(3))

(car nil)

(cdr nil)

(car 5)

(cdr "Hello")
```

### What You Should See

```lisp
* (car '(1 2 3))
1

* (cdr '(1 2 3))
(2 3)

* (car '(1 . 2))
1

* (cdr '(1 . 2))
2

* (cdr '(3))
NIL

* (car nil)
NIL

* (cdr nil)
NIL

* (car 5)
;; Error (TYPE-ERROR): The value 5 is not of type LIST

* (cdr "Hello")
;; Error (TYPE-ERROR): The value "Hello" is not of type LIST
```

On the list `(1 2 3)`, `car` gives you the first element, `1`, and `cdr` gives you the rest of the list, `(2 3)`.  On the dotted pair `(1 . 2)`, you can see what `car` and `cdr` really do: they just return what is in each slot, `1` and `2`.

The cdr of a one-element list is `nil`, because that is what the last cell in a proper list holds.  And notice that `car` and `cdr` both return `NIL` when called on `nil`---the Standard defines them that way, which means you can keep taking the `cdr` of a list without checking first whether you have run off the end.  You will make use of that in the next exercise.

The last two forms are counterexamples.  `car` and `cdr` only work on lists, so calling them on a number or a string signals a `TYPE-ERROR`.  A string is a sequence, as you saw in Chapter 1.3, but it is a vector of characters, not a chain of cons-cells.

<ul class="pager">
  <li class="previous"><a href="/book/1-04-04-more-consing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-04-06-more-car-cdr/">Next &raquo;</a><li>
</ul>
