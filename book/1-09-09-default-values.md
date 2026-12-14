<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-09-00-lambda-lists/">Lambda Lists</a></li>
  <li class="active">Default Values and Supplied-P Parameters</li>
</ol>

## Exercise 1.9.9

# Default Values and Supplied-P Parameters

Instead of a bare variable, an optional parameter can be a list: `(variable default supplied-p)`.  The *default* is a form that is evaluated when the argument is missing, and the *supplied-p* variable, if you name one, is bound to true when the argument was supplied and to false when it wasn't.  The default form is evaluated afresh on every call that needs it, and it can refer to the parameters before it in the lambda list.

### In the REPL

```lisp
(defun deal (players &optional (cards (floor 52 players) cards-p))
  (list players cards cards-p))

(deal 4)

(deal 3)

(deal 4 10)

(deal 4 nil)

(defparameter *hands-dealt* 0)

(defun next-hand (&optional (number (incf *hands-dealt*)))
  number)

(next-hand)

(next-hand)

(next-hand 100)

*hands-dealt*
```

### What You Should See

```lisp
* (defun deal (players &optional (cards (floor 52 players) cards-p))
    (list players cards cards-p))
DEAL

* (deal 4)
(4 13 NIL)

* (deal 3)
(3 17 NIL)

* (deal 4 10)
(4 10 T)

* (deal 4 nil)
(4 NIL T)

* (defparameter *hands-dealt* 0)
*HANDS-DEALT*

* (defun next-hand (&optional (number (incf *hands-dealt*)))
    number)
NEXT-HAND

* (next-hand)
1

* (next-hand)
2

* (next-hand 100)
100

* *hands-dealt*
2
```

Now `deal` works out a sensible default: deal all 52 cards evenly, so that four players get 13 each and three players get 17.  The default form refers to `players`, the parameter before it.  `floor` returns the remainder as a second value, but only its first value is used here.  When you supply `cards`, `cards-p` is `T`, and when you don't, it's `NIL`---which is how `deal` can tell `(deal 4 nil)`, where the caller deliberately passed `nil`, from `(deal 4)`.

`next-hand` shows that the default form is evaluated on every call that needs it, not once when the function is defined: each call without an argument increments `*hands-dealt*` again.  When you supply the argument, the default form isn't evaluated at all, so `*hands-dealt*` stays at 2.

<ul class="pager">
  <li class="previous"><a href="/book/1-09-08-optional-parameters/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-09-10-rest-parameters/">Next &raquo;</a><li>
</ul>
