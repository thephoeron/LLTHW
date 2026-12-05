<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-04-00-lists/">Lists and List Operations</a></li>
  <li class="active">Consing</li>
</ol>

## Exercise 1.4.2

# Consing

Now that you know what a cons-cell is, it's time to make some.  The function `cons` takes two arguments, allocates a brand new cons-cell, and puts the first argument in its car and the second in its cdr.  This is where the word *consing* comes from: any operation that allocates new cons-cells is said to *cons*, and keeping an eye on how much your code conses is one of the first things Lispers look at when they tune for performance.

If the second argument to `cons` is a list, the new cell becomes the head of a longer list, with the first argument as its first element.  Consing onto `nil`, the empty list, gives you a list of one element.

### In the REPL

```lisp
(cons 1 nil)

(cons 1 '(2 3))

(cons 1 (cons 2 (cons 3 nil)))

(cons '(1 2) '(3 4))
```

### What You Should See

```lisp
* (cons 1 nil)
(1)

* (cons 1 '(2 3))
(1 2 3)

* (cons 1 (cons 2 (cons 3 nil)))
(1 2 3)

* (cons '(1 2) '(3 4))
((1 2) 3 4)
```

The first three forms show `cons` doing exactly what you would expect: consing `1` onto the empty list gives you `(1)`, and consing `1` onto `(2 3)` gives you `(1 2 3)`.  The third form builds the same three-element list from scratch, one cell at a time, starting from the innermost `(cons 3 nil)`; that is all a list really is.

Did you notice what happened in the last form?  You might have expected `(1 2 3 4)`, but `cons` doesn't join lists together---it puts its first argument, whatever it is, in the car of one new cell.  Here, that argument is the whole list `(1 2)`, so it becomes a single element of the result.  Joining lists is a job for `append`, which you will meet in Exercise 1.4.15.

<ul class="pager">
  <li class="previous"><a href="/book/1-04-01-cons-cells/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-04-03-dot-notation/">Next &raquo;</a><li>
</ul>
