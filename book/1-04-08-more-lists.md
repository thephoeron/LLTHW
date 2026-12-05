<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-04-00-lists/">Lists and List Operations</a></li>
  <li class="active">More Lists</li>
</ol>

## Exercise 1.4.8

# More Lists

Once you have a list, you will often need to know how long it is, or whether it is empty.  `length` counts the elements of a list.  `null` returns true if its argument is `nil`, and `endp` returns true if a list has no more elements---the difference is that `endp` insists on being given a list.

### In the REPL

```lisp
(length '(a b c))

(length nil)

(length '((a b) (c d e)))

(length '(1 . 2))

(null nil)

(null '(1))

(null 0)

(endp nil)

(endp '(1))

(endp 5)
```

### What You Should See

```lisp
* (length '(a b c))
3

* (length nil)
0

* (length '((a b) (c d e)))
2

* (length '(1 . 2))
;; Error (TYPE-ERROR): The value 2 is not of type LIST

* (null nil)
T

* (null '(1))
NIL

* (null 0)
NIL

* (endp nil)
T

* (endp '(1))
NIL

* (endp 5)
;; Error (TYPE-ERROR): The value 5 is not of type LIST
```

`length` counts only the top-level elements, so `((a b) (c d e))` has a length of 2, no matter what is inside each element.  The length of `nil` is 0, of course.

Here is the trouble with dotted lists that Exercise 1.4.3 warned you about: `length` expects a proper list, so when it reaches the `2` at the end of `(1 . 2)`, where it expected another cons-cell or `nil`, it signals a `TYPE-ERROR`.

`null` returns `T` only for `nil`.  Did you notice that `(null 0)` returns `NIL`?  If you're coming from a language like C, you might expect zero to count as false, but in Lisp, `nil` is the only false value; `0` is a perfectly ordinary, true number.

`endp` gives the same answers as `null` on lists, but it is meant to be given a list, and the Standard says it should signal a `TYPE-ERROR` when its argument isn't one.  Use `endp` when you are walking down a list and want to know whether you have reached the end, and use `null` when you want to know whether something is `nil`; the choice tells the reader of your code which question you are asking.

<ul class="pager">
  <li class="previous"><a href="/book/1-04-07-lists/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-04-09-cadr/">Next &raquo;</a><li>
</ul>
