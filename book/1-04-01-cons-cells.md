<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-04-00-lists/">Lists and List Operations</a></li>
  <li class="active">Cons-Cells</li>
</ol>

## Exercise 1.4.1

# Cons-Cells

Before you can understand lists, you need to understand what they are made of.  Every list in Lisp is built out of *cons-cells*---the basic building block of nearly every compound structure you will create in this chapter.  A cons-cell is a pair of two slots, called the *car* and the *cdr*, and each slot can hold a reference to any Lisp object at all: a number, a string, a symbol, or even another cons-cell.

A list is just a chain of cons-cells.  The car of each cell holds one element of the list, and the cdr holds the next cell in the chain; the cdr of the last cell holds `nil`, which marks the end of the list.  If you were to draw the list `(1 2 3)` as boxes and arrows, it would look like this:

```mermaid
flowchart LR
    c1["1 | •"] --> c2["2 | •"] --> c3["3 | NIL"]
```

The names *car* and *cdr* are a holdover from the IBM 704, the machine on which John McCarthy's team first implemented Lisp---they stand for "Contents of the Address part of Register" and "Contents of the Decrement part of Register".  You will meet the functions named after them in Exercise 1.4.5; for now, all you need to know is that every cons-cell has exactly two parts.

Common Lisp gives you a handful of predicates to tell cons-cells apart from everything else.  `consp` returns true for a cons-cell, `atom` returns true for anything that *isn't* a cons-cell, and `listp` returns true for a cons-cell or the empty list.

### In the REPL

```lisp
(consp '(1 2 3))

(consp 1)

(consp "Hello, Pete!")

(atom 1)

(atom '(1 2 3))

(consp nil)

(atom nil)

(listp nil)

(listp '(1 2 3))

(type-of '(1 2 3))
```

### What You Should See

```lisp
* (consp '(1 2 3))
T

* (consp 1)
NIL

* (consp "Hello, Pete!")
NIL

* (atom 1)
T

* (atom '(1 2 3))
NIL

* (consp nil)
NIL

* (atom nil)
T

* (listp nil)
T

* (listp '(1 2 3))
T

* (type-of '(1 2 3))
CONS
```

Did you notice how `nil` behaves?  It is not a cons-cell, so `consp` returns `NIL` and `atom` returns `T`---but `listp` returns `T` as well.  That is because `nil` is the empty list.  The ANSI Standard defines the type `list` as the union of the types `cons` and `null`, and `nil` is the only object of type `null`; so the empty list is an atom *and* a list, the one object in Lisp that is both.

The last form asks Lisp what type the list `(1 2 3)` is, and the answer is `CONS`, not `LIST`.  As far as Lisp is concerned, a non-empty list is nothing more than its first cons-cell; the rest of the list is reached by following the chain of cdrs from there.  Strictly speaking, the Standard gives each implementation some latitude in what `type-of` returns, so another Lisp could in principle answer with a different but equally valid type specifier---in practice, you should see `CONS` everywhere.

<ul class="pager">
  <li class="previous"><a href="/book/1-04-00-lists/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-04-02-consing/">Next &raquo;</a><li>
</ul>
