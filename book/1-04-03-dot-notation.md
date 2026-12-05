<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-04-00-lists/">Lists and List Operations</a></li>
  <li class="active">Dot-Notation</li>
</ol>

## Exercise 1.4.3

# Dot-Notation

So far you've only consed things onto lists.  What happens when the cdr of a cell holds something that *isn't* a list?  The Lisp printer can't show it as an ordinary list, so it uses *dot-notation*: the car and the cdr, separated by a dot and surrounded by parentheses.  A cons-cell printed this way is often called a *dotted pair*.

You can also type dot-notation yourself, as long as you quote it so that Lisp doesn't try to evaluate it.  Be sure to put spaces on both sides of the dot.

### In the REPL

```lisp
(cons 1 2)

'(1 . 2)

'(1 . nil)

'(1 . (2 . (3 . nil)))

'(1 . (2 . 3))

(consp '(1 . 2))

(listp '(1 . 2))
```

### What You Should See

```lisp
* (cons 1 2)
(1 . 2)

* '(1 . 2)
(1 . 2)

* '(1 . nil)
(1)

* '(1 . (2 . (3 . nil)))
(1 2 3)

* '(1 . (2 . 3))
(1 2 . 3)

* (consp '(1 . 2))
T

* (listp '(1 . 2))
T
```

`(cons 1 2)` gives you a cell with `1` in its car and `2` in its cdr, and since `2` isn't a list, it prints as `(1 . 2)`.  Typing `'(1 . 2)` gets you the same structure directly.

Now look at the next three forms.  Every list you have seen so far is really just dot-notation in disguise: `(1 . nil)` is `(1)`, and `(1 . (2 . (3 . nil)))` is `(1 2 3)`.  Whenever the cdr of a cell is another cons-cell, the printer leaves out the dot and the extra parentheses, and when the chain ends in `nil`, it leaves out the `nil` too.  A list that ends in `nil` like this is called a *proper list*.

When the chain ends in something other than `nil`, as in `(1 . (2 . 3))`, the printer can only tidy up the part before the last cell, so you get `(1 2 . 3)`.  This is called a *dotted list*, or an *improper list*.

Did you notice that `listp` returned `T` for the dotted pair?  `listp` only checks whether its argument is a cons-cell or `nil`; it doesn't walk the chain to see how it ends.  Many list functions expect proper lists, though, as you will discover in Exercise 1.4.8.

<ul class="pager">
  <li class="previous"><a href="/book/1-04-02-consing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-04-04-more-consing/">Next &raquo;</a><li>
</ul>
