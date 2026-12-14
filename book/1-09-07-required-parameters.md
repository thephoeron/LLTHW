<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-09-00-lambda-lists/">Lambda Lists</a></li>
  <li class="active">Required Parameters</li>
</ol>

## Exercise 1.9.7

# Required Parameters

The simplest lambda list is a list of variables, the *required parameters*.  A call must supply exactly one argument for each, in order: the first argument is bound to the first parameter, the second to the second, and so on.

### In the REPL

```lisp
(defun bid (level suit)
  (list level suit))

(bid 3 :hearts)

(bid 3)

(bid 3 :hearts :doubled)
```

### What You Should See

```lisp
* (defun bid (level suit)
    (list level suit))
BID

* (bid 3 :hearts)
(3 :HEARTS)

* (bid 3)
;; Error (PROGRAM-ERROR): invalid number of arguments: 1

* (bid 3 :hearts :doubled)
;; Error (PROGRAM-ERROR): invalid number of arguments: 3
```

`bid` has two required parameters, so `(bid 3 :hearts)` binds `level` to 3 and `suit` to `:hearts`.  Supply one argument too few, or one too many, and the call fails.  The Standard says that in safe code, either mistake should signal a `program-error`, and SBCL does.

The number of arguments a function accepts is called its *arity*.  For `bid`, it's exactly two, and every lambda-list keyword in the rest of this chapter is a way to make a function's arity more flexible.

<ul class="pager">
  <li class="previous"><a href="/book/1-09-06-apply/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-09-08-optional-parameters/">Next &raquo;</a><li>
</ul>
