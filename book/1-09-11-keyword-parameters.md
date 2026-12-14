<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-09-00-lambda-lists/">Lambda Lists</a></li>
  <li class="active">Keyword Parameters: &KEY</li>
</ol>

## Exercise 1.9.11

# Keyword Parameters: &KEY

Parameters after `&key` are *keyword parameters*: the caller supplies each one as a pair, a keyword naming the parameter followed by its value, in any order.  A keyword parameter that isn't supplied gets its default, which is `nil` unless you give one, and like optional parameters, keyword parameters can have default forms and supplied-p variables.  You've been passing keyword arguments to standard functions for a while now, like `:test` to `member` in Exercise 1.4.14, and `:initial-element` to `make-array` in Chapter 1.7.

### In the REPL

```lisp
(defun hand (&key (player "Hugh") (cards 13) (trump nil trump-p))
  (list player cards trump trump-p))

(hand)

(hand :trump :spades :player "Karen")

(hand :trump nil)

(hand :suit :clubs)

(hand :player)
```

### What You Should See

```lisp
* (defun hand (&key (player "Hugh") (cards 13) (trump nil trump-p))
    (list player cards trump trump-p))
HAND

* (hand)
("Hugh" 13 NIL NIL)

* (hand :trump :spades :player "Karen")
("Karen" 13 :SPADES T)

* (hand :trump nil)
("Hugh" 13 NIL T)

* (hand :suit :clubs)
;; Error (PROGRAM-ERROR): Unknown &KEY argument: :SUIT

* (hand :player)
;; Error (PROGRAM-ERROR): odd number of &KEY arguments
```

Called with no arguments, `hand` uses every default.  The second call supplies `:trump` and `:player` in the opposite order from the lambda list, and it doesn't matter: keyword arguments are matched by name, not by position.  The supplied-p variable `trump-p` tells `(hand :trump nil)`, which says on purpose that there are no trumps, from `(hand)`, which says nothing about trumps at all.

Keyword parameters are strict about their keywords.  `:suit` doesn't name any of `hand`'s parameters, so that call fails; and a keyword without a value fails too, because the arguments for keyword parameters have to come in pairs.  The Standard says both mistakes should signal a `program-error`.  The next exercise shows how to relax the first rule when you need to.

<ul class="pager">
  <li class="previous"><a href="/book/1-09-10-rest-parameters/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-09-12-more-keywords/">Next &raquo;</a><li>
</ul>
