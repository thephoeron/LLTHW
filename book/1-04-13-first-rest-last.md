<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-04-00-lists/">Lists and List Operations</a></li>
  <li class="active">First, Rest, and Last</li>
</ol>

## Exercise 1.4.13

# First, Rest, and Last

`car` and `cdr` are named after the hardware they were first implemented on, which isn't much help when you're reading code.  When you are working with lists, Common Lisp gives you more descriptive names: `first` does exactly what `car` does, and `rest` does exactly what `cdr` does.  There are also `second`, `third`, and so on, up to `tenth`.

At the other end of the list, `last` returns the last *cons-cell* of a list, and `butlast` returns a copy of the list without its last element.  Both take an optional count.

### In the REPL

```lisp
(defparameter *letters* (list 'a 'b 'c 'd 'e))

(first *letters*)

(second *letters*)

(fifth *letters*)

(sixth *letters*)

(rest *letters*)

(last *letters*)

(car (last *letters*))

(last *letters* 2)

(butlast *letters*)

(butlast *letters* 2)

(first nil)
```

### What You Should See

```lisp
* (defparameter *letters* (list 'a 'b 'c 'd 'e))
*LETTERS*

* (first *letters*)
A

* (second *letters*)
B

* (fifth *letters*)
E

* (sixth *letters*)
NIL

* (rest *letters*)
(B C D E)

* (last *letters*)
(E)

* (car (last *letters*))
E

* (last *letters* 2)
(D E)

* (butlast *letters*)
(A B C D)

* (butlast *letters* 2)
(A B C)

* (first nil)
NIL
```

`first`, `second`, and `fifth` return the elements you would expect.  `sixth` returns `NIL`, because the list only has five elements; like `car` and `cdr`, these functions don't signal an error when you run off the end.  `rest` returns everything but the first element.

Did you notice that `last` returned `(E)`, and not `E`?  `last` returns the last cons-cell of the list, not the last element, so to get the element itself you need to take its `car`.  This is easy to forget, and it catches out experienced Lispers too.  Given a count, `last` returns that many cells from the end of the list, and `butlast` leaves that many off.

Unlike `last`, `butlast` returns a fresh copy; the original list in `*letters*` is unchanged.

<ul class="pager">
  <li class="previous"><a href="/book/1-04-12-more-push-pop/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-04-14-list-position/">Next &raquo;</a><li>
</ul>
