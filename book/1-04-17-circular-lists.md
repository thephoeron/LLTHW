<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-04-00-lists/">Lists and List Operations</a></li>
  <li class="active">Circular Lists</li>
</ol>

## Exercise 1.4.17

# Circular Lists

Because you can change the cdr of a cons-cell, nothing stops you from pointing the last cell of a list back at its first cell.  The result is a *circular list*, which goes round and round forever.

Before you try it, there is one thing you have to do first.  By default, the Lisp printer has no idea a list might loop back on itself, so it would keep printing the same elements forever.  Setting the variable `*print-circle*` to true tells the printer to look out for shared and circular structure and to print it with labels instead.

### In the REPL

```lisp
(setf *print-circle* t)

(defparameter *cycle* (list 1 2 3))

(setf (cdr (last *cycle*)) *cycle*)

*cycle*

(nth 5 *cycle*)

(list-length *cycle*)

(list-length '(1 2 3))
```

### What You Should See

```lisp
* (setf *print-circle* t)
T

* (defparameter *cycle* (list 1 2 3))
*CYCLE*

* (setf (cdr (last *cycle*)) *cycle*)
#1=(1 2 3 . #1#)

* *cycle*
#1=(1 2 3 . #1#)

* (nth 5 *cycle*)
3

* (list-length *cycle*)
NIL

* (list-length '(1 2 3))
3
```

`(setf (cdr (last *cycle*)) *cycle*)` takes the last cell of `*cycle*` and stores the list itself in its cdr.  The printer shows the result as `#1=(1 2 3 . #1#)`: `#1=` labels the list, and `#1#` refers back to it, meaning "and then the whole thing again".  If you drew it, the arrow from the last cell would loop back to the first:

```mermaid
flowchart LR
    a["1 | •"] --> b["2 | •"] --> c["3 | •"] --> a
```

Since the list never ends, `(nth 5 *cycle*)` happily goes round again and returns `3`.  Functions that need to reach the end of the list are another matter.  `length` expects a proper list, and in SBCL it never returns when given a circular one, so don't try it; `list-length` is the safe alternative, and it returns `NIL` for a circular list instead of looping forever.

Circular lists are rare in everyday code, but they do turn up, sometimes by accident.  Knowing about `*print-circle*` will save you from a hung REPL when they do.

<ul class="pager">
  <li class="previous"><a href="/book/1-04-16-more-appending/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-04-18-shared-structure/">Next &raquo;</a><li>
</ul>
