<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-09-00-lambda-lists/">Lambda Lists</a></li>
  <li class="active">Optional Parameters: &OPTIONAL</li>
</ol>

## Exercise 1.9.8

# Optional Parameters: &OPTIONAL

Parameters listed after `&optional` in a lambda list are *optional*: a call may supply arguments for them or leave them out.  Arguments are still matched by position, required parameters first and then the optional ones in order.  An optional parameter with no argument gets the value `nil`.

### In the REPL

```lisp
(defun deal (players &optional cards)
  (list players cards))

(deal 4)

(deal 4 13)

(deal 4 13 :face-down)
```

### What You Should See

```lisp
* (defun deal (players &optional cards)
    (list players cards))
DEAL

* (deal 4)
(4 NIL)

* (deal 4 13)
(4 13)

* (deal 4 13 :face-down)
;; Error (PROGRAM-ERROR): invalid number of arguments: 3
```

`deal` requires the number of players and accepts the number of cards as an option.  `(deal 4)` leaves `cards` as `NIL`, and `(deal 4 13)` supplies it.  Optional parameters raise the limit on arguments without removing it: `deal` takes one or two arguments, and a third is still one too many.

`nil` isn't always a good default, though.  And when `nil` is a meaningful value in its own right, the function can't tell whether the caller left the argument out or passed `nil` on purpose.  The next exercise solves both problems.

<ul class="pager">
  <li class="previous"><a href="/book/1-09-07-required-parameters/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-09-09-default-values/">Next &raquo;</a><li>
</ul>
