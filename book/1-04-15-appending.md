<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-04-00-lists/">Lists and List Operations</a></li>
  <li class="active">Appending</li>
</ol>

## Exercise 1.4.15

# Appending

To join lists together end to end, use `append`.  It takes any number of lists and returns a new list containing all of their elements, in order.

### In the REPL

```lisp
(append '(1 2) '(3 4))

(append '(1) '(2) '(3 4) '())

(append)

(append nil '(1 2))

(append '(1 2) '((3 4)))

(append '(1 2) 3)

(append 1 '(2))
```

### What You Should See

```lisp
* (append '(1 2) '(3 4))
(1 2 3 4)

* (append '(1) '(2) '(3 4) '())
(1 2 3 4)

* (append)
NIL

* (append nil '(1 2))
(1 2)

* (append '(1 2) '((3 4)))
(1 2 (3 4))

* (append '(1 2) 3)
(1 2 . 3)

* (append 1 '(2))
;; Error (TYPE-ERROR): The value 1 is not of type LIST
```

`append` joins `(1 2)` and `(3 4)` into `(1 2 3 4)`, and it is happy to take more than two lists, or empty ones; with no arguments at all, it returns `NIL`.  Compare `(append '(1 2) '((3 4)))` with `(cons '(1 2) '(3 4))` from Exercise 1.4.2: `append` splices in the *elements* of each list, so here the single element `(3 4)` becomes the last element of the result.

The last two forms show what `append` expects of its arguments.  Every argument except the last must be a proper list; the Standard leaves the consequences undefined when one isn't, but SBCL signals a `TYPE-ERROR` for `(append 1 '(2))`.  The last argument, however, isn't copied at all---`append` just stores it in the cdr of the final new cell.  That is why `(append '(1 2) 3)` gives you the dotted list `(1 2 . 3)` instead of an error.

That detail matters: the result of `append` shares its tail with the last list you gave it.  You'll see why that can be important in the next exercise.

<ul class="pager">
  <li class="previous"><a href="/book/1-04-14-list-position/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-04-16-more-appending/">Next &raquo;</a><li>
</ul>
