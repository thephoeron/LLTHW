<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-04-00-lists/">Lists and List Operations</a></li>
  <li class="active">More Consing</li>
</ol>

## Exercise 1.4.4

# More Consing

A cons-cell doesn't care what you put in it.  Either slot can hold any Lisp object: numbers, strings, symbols, `nil`, or other cons-cells, in any combination.

### In the REPL

```lisp
(cons "one" 1)

(cons 'a "b")

(cons nil nil)

(cons '(1 2) nil)

(cons (cons 1 2) (cons 3 4))
```

### What You Should See

```lisp
* (cons "one" 1)
("one" . 1)

* (cons 'a "b")
(A . "b")

* (cons nil nil)
(NIL)

* (cons '(1 2) nil)
((1 2))

* (cons (cons 1 2) (cons 3 4))
((1 . 2) 3 . 4)
```

The first two forms put a string and a number, and then a symbol and a string, into the two slots of a single cell; Lisp is perfectly happy with either.  `(cons nil nil)` is a list of one element, and that element happens to be `nil`---which is not the same thing as the empty list itself.  Likewise, `(cons '(1 2) nil)` is a list whose only element is the list `(1 2)`.

The last form is the most interesting one.  The car of the outer cell holds another cons-cell, `(1 . 2)`, and its cdr holds `(3 . 4)`.  If you were to draw it, it would branch:

```mermaid
flowchart LR
    c1["• | •"] -- cdr --> c2["3 | 4"]
    c1 -- car --> c0["1 | 2"]
```

As soon as cons-cells start holding other cons-cells in their car as well as their cdr, you are no longer building a simple chain---you are building a *tree*.  Trees get a whole chapter of their own later on, but they are made out of exactly the same parts you are using here.

<ul class="pager">
  <li class="previous"><a href="/book/1-04-03-dot-notation/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-04-05-car-cdr/">Next &raquo;</a><li>
</ul>
