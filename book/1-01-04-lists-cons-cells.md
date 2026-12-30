<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-01-00-lisp-bootcamp/">Common Lisp Bootcamp</a></li>
  <li class="active">Lists, Cons-Cells, and Memory</li>
</ol>

## Exercise 1.1.4

# Lists, Cons-Cells, and Memory

It is significant to separate the representation and implementation of S-Expressions in your mind as you learn Lisp---since McCarthy's first paper on LISP, S-Expressions have been defined by their *representation*, but in Common Lisp, S-Expressions are defined by their *implementation* and their representation is only treated as an interface to the underlying objects.

Lists are a proper type, a subtype of sequences in Lisp's type hierarchy.  A list only *conses* as long as there are values to be consed.  For example, consider the following.

### In the REPL

```lisp
(list)

(list 'a)

(list 'a nil)

(cons 'a nil)
```

### What You Should See

```lisp
* (list)
NIL

* (list 'a)
(A)

* (list 'a nil)
(A NIL)

* (cons 'a nil)
(A)
```

To understand what's happening in the example above, you have to understand consing, and how lists are built on top of cons-cells.

A cons-cell is a pair of pointers, the `car` and the `cdr`.  The names come from the IBM 704, the machine the first LISP ran on: McCarthy explained `car` as "Contents of the Address part of Register number", and `cdr` follows the same pattern with the Decrement part.  The `car` is usually a pointer to a value, while the `cdr` can be a pointer to another cons-cell, a pointer to `NIL`, or in the case of a dotted pair, another pointer to a value.

If you were to draw the list `(a b c)` as boxes and arrows, it would look like this:

```mermaid
flowchart LR
    c1["A | •"] --> c2["B | •"] --> c3["C | NIL"]
```

### In the REPL

```lisp
(list 'a 'b 'c)

(cons 'a (cons 'b (cons 'c nil)))

'(a . (b . (c . nil)))

'(a b c . nil)

(cons 'a 'b)

'(a . b)
```

### What You Should See

```lisp
* (list 'a 'b 'c)
(A B C)

* (cons 'a (cons 'b (cons 'c nil)))
(A B C)

* '(a . (b . (c . nil)))
(A B C)

* '(a b c . nil)
(A B C)

* (cons 'a 'b)
(A . B)

* '(a . b)
(A . B)
```

The first four forms all produce the same list: three cons-cells, with the symbols `A`, `B` and `C` each in the `car` of their own cell, chained together through their `cdr`s, and the last `cdr` pointing to `NIL`.  `list` builds the chain for you; nested calls to `cons` build it one cell at a time; and the *dot-notation* in the next two forms writes the chain out cell by cell, which the Lisp printer shortens back to `(A B C)`.  That is also why `(list 'a nil)` returned `(A NIL)` but `(cons 'a nil)` returned `(A)`: the first builds two cons-cells, with `NIL` in the `car` of the second, while the second builds only one, whose `cdr` is the `NIL` that ends the list.

The end of a chain of cons-cells normally terminates in `nil`, but you can have the `cdr` of a cons-cell point to a value too, and eliminate the need for an extra consing, as the last two forms do.  A cons-cell like that is called a *dotted pair*, and a list of dotted pairs is called an *association list*, or `alist` for short.  Alists are one of many structures available in Lisp for storing key/value pairs, and have a good API.

### In the REPL

```lisp
(defvar *postings* '((matt . randolph)
                    (oscar . astarte)))

(assoc 'oscar *postings*)

(cdr (assoc 'matt *postings*))

(assoc 'randolph *postings*)
```

### What You Should See

```lisp
* (defvar *postings* '((matt . randolph)
                      (oscar . astarte)))
*POSTINGS*

* (assoc 'oscar *postings*)
(OSCAR . ASTARTE)

* (cdr (assoc 'matt *postings*))
RANDOLPH

* (assoc 'randolph *postings*)
NIL
```

`assoc` looks up a key in an alist, comparing it against the `car` of each pair, and returns the first pair it finds; the `cdr` of that pair is the value.  `RANDOLPH` appears in the alist, but only as a value, never as a key, so looking it up returns `NIL`.

A common focal-point of Lisp source code optimization centers on minimizing the number of conses performed by your application.  Note how a dotted pair only conses once, while a two item list that contains the same information conses twice.  That saving doesn't carry over to whole tables, though: each entry in an `alist` takes two conses---one for the dotted pair, and one to hold that pair in the list---and each entry in a `plist` takes two as well, one for the key and one for the value.

<ul class="pager">
  <li class="previous"><a href="/book/1-01-03-expressions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-01-05-symbols/">Next &raquo;</a><li>
</ul>
