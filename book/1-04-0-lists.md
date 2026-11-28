<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Lists and List Operations</li>
</ol>

## Chapter 1.4

# Lists and List Operations

> "While the laws of statistics tell you how unlikely a particular coincidence is, they state just as firmly that coincidences <em>do happen</em>."
> <footer>Robert A. Heinlein, <em>The Door Into Summer</em></footer>

In the spirit of Lambda Calculus and a pure functional heritage, the Lisp-family of programming languages gets its name from its purpose---*LISt Processing*.  Even though Common Lisp is not a purely-functional programming language, its fundamental syntax has not deviated from this heritage; as you should remember from Chapter 1.1, Cons-Cells are one of two essential forms of Expressions in Lisp, and they are represented using List syntax; and since the other---Atoms---are, by definition, self-evaluating, everything interesting that you can do in Lisp is *effectively* a List operation.  And these are divided into *consing* and *non-consing* operations.

This is important to remember---it's the reason there are *so many* parentheses in Lisp source-code.  Every form surrounded by parentheses is a list. The only difference between code and data, syntactically speaking, is that *code is read and evaluated* whereas *data is only read*; you can switch to "data mode" by quoting an expression, but quoting isn't a free pass.  Lisp still expects to be able to *Read* the forms you've quoted as valid forms, so the syntax is just as important to data as it is to code.

This is also the key to Lisp's homoiconicity---the same syntax is used to represent both Code and Data, and as a result you can treat Code as Data, and Data as Code.  As far as Lisp is concerned, there is no difference between the two.

But Lists are also a proper type in Common Lisp, that descends from sequences.  We have already seen some sequence operations on other data types, like Strings, and will explore them further.  However, in this chapter, we will focus on Lists as a proper data type and Consing operations on these Lists.

* The LIST Function
* CAR and CDR
* FIRST, REST, and LAST
* PUSH and POP
* List Position
* APPEND
* Quoting

## Exercise 1.4.1

**Cons-Cells**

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

(consp "Hello, multiverse!")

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

* (consp "Hello, multiverse!")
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

## Exercise 1.4.2

**Consing**

<!-- TODO: rewrite — removed text -->

## Exercise 1.4.3

**Dot-Notation**

<!-- TODO: rewrite — removed text -->

## Exercise 1.4.4

**More Consing**

<!-- TODO: rewrite — removed text -->

## Exercise 1.4.5

**CAR and CDR**

<!-- TODO: rewrite — removed text -->

## Exercise 1.4.6

**More CAR and CDR**

<!-- TODO: rewrite — removed text -->

## Exercise 1.4.7


**Lists**

<!-- TODO: rewrite — removed text -->

## Exercise 1.4.8

**More Lists**

<!-- TODO: rewrite — removed text -->

## Exercise 1.4.9

<!-- TODO: rewrite — removed text -->

## Exercise 1.4.10

<!-- TODO: rewrite — removed text -->

## Exercise 1.4.11

**Pop**

<!-- TODO: rewrite — removed text -->

## Exercise 1.4.12

**More Push and Pop**

<!-- TODO: rewrite — removed text -->

## Exercise 1.4.13

**First, Rest, and Last**

<!-- TODO: rewrite — removed text -->

## Exercise 1.4.14

**List Position**

<!-- TODO: rewrite — removed text -->

## Exercise 1.4.15

**Appending**

<!-- TODO: rewrite — removed text -->
## Exercise 1.4.16

**More Appending**

<!-- TODO: rewrite — removed text -->


## Exercise 1.4.17

<!-- TODO: rewrite — removed text -->

## Exercise 1.4.18

<!-- TODO: rewrite — removed text -->


## Exercise 1.4.19

**Quoting**

<!-- TODO: rewrite — removed text -->

## Exercise 1.4.20

**More Quoting**

<!-- TODO: rewrite — removed text -->

<ul class="pager">
  <li class="previous"><a href="/book/1-03-0-getting-input-from-users/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-05-0-lookups-trees/">Next &raquo;</a><li>
</ul>
