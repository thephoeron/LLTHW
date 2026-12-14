<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-04-00-lists/">Lists and List Operations</a></li>
  <li class="active">Quoting</li>
</ol>

## Exercise 1.4.19

# Quoting

As this chapter's introduction explained, Lisp code is made of lists, and the only difference between code and data is whether the list is evaluated.  `quote` is how you tell Lisp not to evaluate something: `(quote x)` returns `x` exactly as it was read.  The apostrophe you have been using all along is just a shorter way to write it, so `'x` means `(quote x)`.

### In the REPL

```lisp
(quote (1 2 3))

'(1 2 3)

'(a (b c) (d (e f)))

(+ 1 2)

'(+ 1 2)

(list '+ 1 2)

(eval (list '+ 1 2))

''a

(car ''a)
```

### What You Should See

```lisp
* (quote (1 2 3))
(1 2 3)

* '(1 2 3)
(1 2 3)

* '(a (b c) (d (e f)))
(A (B C) (D (E F)))

* (+ 1 2)
3

* '(+ 1 2)
(+ 1 2)

* (list '+ 1 2)
(+ 1 2)

* (eval (list '+ 1 2))
3

* ''a
'A

* (car ''a)
QUOTE
```

`(quote (1 2 3))` and `'(1 2 3)` are the same thing.  Quoting works at any depth, so a single quote at the front of `(a (b c) (d (e f)))` returns the whole nested structure unevaluated.

The next four forms show code and data side by side.  `(+ 1 2)` is evaluated as code and returns `3`.  Quoted, `'(+ 1 2)` is just a list of three elements: the symbol `+` and two numbers.  You can build the very same list with `list`, and when you hand it to `eval`, which you met in Exercise 1.3.2, it is evaluated as code after all.  This is homoiconicity in action.

The last two forms reveal what the apostrophe really is.  `''a` is `(quote (quote a))`: the outer quote stops evaluation, so you get back the list `(quote a)`, and its `car` is the symbol `QUOTE`.  SBCL prints that list as `'A`, but the Standard doesn't require this, and another Lisp could just as well print `(QUOTE A)`---the list is the same either way.

<ul class="pager">
  <li class="previous"><a href="/book/1-04-18-shared-structure/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-04-20-more-quoting/">Next &raquo;</a><li>
</ul>
