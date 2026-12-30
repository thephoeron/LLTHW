<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-05):</strong> Chapter 1.7 has been written as one file per exercise, starting at <code>1-07-00-arrays-vectors.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Extra Credit: Arrays and Vectors</li>
</ol>

## Chapter 1.7 --- Extra Credit

# Arrays and Vectors

> "As with any tool, merit <em>or</em> demerit lies in how it is used."
> <footer>Robert A. Heinlein, <em>Friday</em></footer>

When you need to squeeze extra efficiency out of your Lisp program, usually the first place to turn after minimizing consing-operations is to migrate your list data structures to arrays and vectors.  You will lose the flexibility of lists, but in practice you gain fast access to any element by its index---every major implementation makes it constant-time, though the Standard doesn't promise it---and arrays specialized for a single element-type can store their contents far more compactly than a list can.  Exactly how much faster and smaller your code becomes depends on your implementation, so measure before you migrate.

An array can have any number of dimensions.  A vector is an array with exactly one dimension---and vectors, like lists, are sequences, so all the sequence functions you learned in Chapter 1.3 work on them too.  You've already been using vectors without knowing it: strings are vectors of characters.  Arrays of two or more dimensions, however, are not sequences, so for them you need the array functions instead.  List operations work on neither.  Luckily, Common Lisp includes a number of utilities for working with arrays and vectors---and you should get to know them immediately so that you can start improving your codebase right away.

This chapter will contain exercises on:

* Arrays, Vectors, and Sequences
* Making Arrays and Accessing Their Elements
* Element-Types
* Dimensions and Rank
* Fill-Pointers
* Adjustable Arrays
* Simple Vectors
* Displaced Arrays
* Splitting Sequences
* Concatenating Sequences
* Matrices
* Matrix Multiplication
* Extra Credit: Octet Vectors

## Exercise 1.7.1

**Arrays, Vectors, and Sequences**

```lisp

```

## Exercise 1.7.2

**MAKE-ARRAY and AREF**

```lisp

```

## Exercise 1.7.3

**More Arrays: Element-Types**

```lisp

```

## Exercise 1.7.4

**More Arrays: Dimensions and Rank**

```lisp

```

## Exercise 1.7.5

**More Arrays: Fill-Pointers**

```lisp

```

## Exercise 1.7.6

**More Arrays: Adjustable Arrays**

```lisp

```

## Exercise 1.7.7

**Simple Vectors**

```lisp

```

## Exercise 1.7.8

**Displaced Arrays**

```lisp

```

## Exercise 1.7.9

**Splitting Sequences, Revisited**

```lisp

```

## Exercise 1.7.10

**Concatenating Sequences, Revisited**

```lisp

```

## Exercise 1.7.11

**Matrices**

```lisp

```

## Exercise 1.7.12

**Matrix Multiplication**

```lisp

```

## Extra Credit Exercise 1.7.13

**Octet Vectors**

```lisp

```

<ul class="pager">
  <li class="previous"><a href="/book/1-06-16-random/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-08-variables/">Next &raquo;</a><li>
</ul>
