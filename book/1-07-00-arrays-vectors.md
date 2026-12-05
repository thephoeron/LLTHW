<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Extra Credit: Arrays and Vectors</li>
</ol>

## Chapter 1.7 --- Extra Credit

# Arrays and Vectors

<!-- To be verified by the author (2026-12-05): this epigraph's wording and its attribution to Friday have not been checked against the book. -->

> "As with any tool, merit <em>or</em> demerit lies in how it is used."
> <footer>Robert A. Heinlein, <em>Friday</em></footer>

When you need to squeeze extra efficiency out of your Lisp program, usually the first place to turn after minimizing consing-operations is to migrate your list data structures to arrays and vectors.  You will lose the flexibility of lists, but in practice you gain fast access to any element by its index---every major implementation makes it constant-time, though the Standard doesn't promise it---and arrays specialized for a single element-type can store their contents far more compactly than a list can.  Exactly how much faster and smaller your code becomes depends on your implementation, so measure before you migrate.

An array can have any number of dimensions.  A vector is an array with exactly one dimension---and vectors, like lists, are sequences, so all the sequence functions you learned in Chapter 1.3 work on them too.  You've already been using vectors without knowing it: strings are vectors of characters.  Arrays of two or more dimensions, however, are not sequences, so for them you need the array functions instead.  List operations work on neither.  Luckily, Common Lisp includes a number of utilities for working with arrays and vectors---and you should get to know them immediately so that you can start improving your codebase right away.

This chapter contains:

* [Arrays, Vectors, and Sequences](/book/1-07-01-arrays-sequences/)
* [MAKE-ARRAY and AREF](/book/1-07-02-make-array/)
* [More Arrays: Element-Types](/book/1-07-03-element-types/)
* [More Arrays: Dimensions and Rank](/book/1-07-04-dimensions/)
* [More Arrays: Fill-Pointers](/book/1-07-05-fill-pointers/)
* [More Arrays: Adjustable Arrays](/book/1-07-06-adjustable/)
* [Simple Vectors](/book/1-07-07-simple-vectors/)
* [Displaced Arrays](/book/1-07-08-displaced/)
* [Splitting Sequences, Revisited](/book/1-07-09-splitting/)
* [Concatenating Sequences, Revisited](/book/1-07-10-concatenating/)
* [Matrices](/book/1-07-11-matrices/)
* [Matrix Multiplication](/book/1-07-12-matrix-multiplication/)
* Extra Credit: [Octet Vectors](/book/1-07-13-octet-vectors/)

<ul class="pager">
  <li class="previous"><a href="/book/1-06-16-random/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-07-01-arrays-sequences/">Next &raquo;</a><li>
</ul>
