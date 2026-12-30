<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-24):</strong> Chapter 1.27 has been written as one file per exercise, starting at <code>1-27-00-logic-and-more-math.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Logic and Advanced Math</li>
</ol>

## Chapter 1.27

# Logic and Advanced Math

> "...Mathematics need not have use; it was a game, like chess but more fun."
> <footer>Robert A. Heinlein, <em>Citizen of the Galaxy</em></footer>

So far, the arithmetic from Chapter 1.6 has been enough for almost everything in this book, and for a lot of everyday programming, you will never need anything more.  There are entire fields that are built on more advanced mathematics, however, such as game development, computational physics, cryptography, and machine learning, and you can only go so far in any of them by leaving the math to a library.

Common Lisp is an excellent language to learn it in.  With exact integers and ratios, you can work through a calculation without any rounding errors to confuse you, and since functions are ordinary objects, you can write a function that takes another function as its argument, and returns its derivative.  Mathematics has also been a part of Lisp from the very beginning---one of the problems that John McCarthy used to work out its design in 1958 was a program for differentiating algebraic expressions, and in this chapter, you will be writing one of your own.

We will start with logic, and how to prove a statement by having Lisp check every possible case.  From there, we will move on to whole numbers, complex numbers, geometry, linear algebra, and calculus, building each of the tools ourselves in portable Common Lisp.  By the end of the chapter, you will be able to describe a solid object as a list of points, turn it around in space, and draw it in perspective, using nothing but code.  We will be building on the same techniques in Part Three, to create a complete 3D game.

<!-- To be verified by the author (2026-12-23): the epigraph's wording, and any names taken from the book, have not been checked against it.  McCarthy describes the differentiation program in his History of Lisp, https://www-formal.stanford.edu/jmc/history/lisp/node2.html -->

This chapter will contain exercises on:

* Logical Operators
* Truth Tables
* Proof by Exhaustion
* For All, and There Exists
* Prime Numbers
* Prime Factorization
* Greatest Common Divisors
* Modular Arithmetic
* The Complex Plane
* Close Enough
* Angles and Triangles
* Vectors
* Angles between Vectors
* Transformations
* Points in Space
* Perspective
* Systems of Linear Equations
* Determinants and Inverses
* Quantities of Change
* Derivatives
* Adding Up Change
* Areas under Curves
* Newton's Method
* Symbolic Differentiation
* Simplifying Expressions
* Putting Them Together

Extra Credit exercises on:

* Automatic Differentiation
* Linear Algebra with `magicl`
* Exact Real Numbers

## Exercise 1.27.1

**Logical Operators**

Implication, equivalence and exclusive-or as functions of generalized booleans, building on Exercise 1.13.10, and why a function can't short-circuit the way that `and` and `or` do.  Bit-wise logic is already in Exercise 1.25.2, and formal logic is in Chapter 2.14.

## Exercise 1.27.2

**Truth Tables**

Generating every combination of truth values for any number of arguments, and printing the truth table of any function.  Two functions with the same table are the same operator.

## Exercise 1.27.3

**Proof by Exhaustion**

Testing a statement for every combination of truth values, which proves it, and returning the first counterexample when there is one.  De Morgan's laws, the contrapositive, and a common fallacy that fails.

## Exercise 1.27.4

**For All, and There Exists**

`every`, `some`, `notany` and `notevery` as the quantifiers of logic, and how each one is written in terms of another.  Counterexamples: what `every` returns for an empty list, and why testing a thousand numbers doesn't prove a statement about all of them.

## Exercise 1.27.5

**Prime Numbers**

Testing whether a number is prime by trial division, and why it's enough to stop at `isqrt`.  Listing primes with the sieve of Eratosthenes, using a bit-vector.  This is the simple version, which Chapter 1.28 starts from and improves on.

## Exercise 1.27.6

**Prime Factorization**

Breaking a number down into its prime factors, and multiplying them back together to check the result.  How long it takes for a number with two large factors, which is where Chapter 1.28 begins.

## Exercise 1.27.7

**Greatest Common Divisors**

Euclid's algorithm written as a recursive function, compared with `gcd` and `lcm` from the Standard, and what it has to do with the way that Lisp reduces a ratio.

## Exercise 1.27.8

**Modular Arithmetic**

Clock arithmetic with `mod`, and how it differs from `rem` for negative numbers.  Adding, multiplying and raising to a power in a modulus, and which numbers can be divided by.  Chapter 1.28 picks this up again.

## Exercise 1.27.9

**The Complex Plane**

Complex numbers as points and arrows, building on Exercise 1.6.9: `abs`, `phase`, `cis` and `conjugate`, and multiplication as a way to turn and stretch.  The roots of one, found with `cis`.

## Exercise 1.27.10

**Close Enough**

Comparing floats with a tolerance, since `(sin pi)` isn't zero, and the rest of the chapter depends on it.  Absolute and relative tolerances, with a counterexample for each.

## Exercise 1.27.11

**Angles and Triangles**

Degrees and radians, distance with the Pythagorean theorem, finding the sides and angles of a triangle, and why `atan` takes two arguments.

## Exercise 1.27.12

**Vectors**

Adding, subtracting and scaling vectors of any length with `map`, their length, and the distance between two of them.  Counterexample: vectors of different lengths, which `map` accepts without complaint.

## Exercise 1.27.13

**Angles between Vectors**

The dot product, the angle between two vectors, and perpendicular vectors.  Cosine similarity, as a measure of how alike two lists of numbers are, which Chapter 3.11 uses for vector databases.

## Exercise 1.27.14

**Transformations**

Scaling, reflecting and rotating points with matrices, using `matrix-multiply` from Exercise 1.7.12.  Combining several transformations in one matrix, and a counterexample to show that their order matters.

## Exercise 1.27.15

**Points in Space**

Vectors with three elements, rotation around each axis, and the cross product, which gives you the direction that a surface is facing.

## Exercise 1.27.16

**Perspective**

Projecting points in space onto a flat screen, so that distant objects look smaller.  Counterexample: a point behind the viewer.

## Exercise 1.27.17

**Systems of Linear Equations**

Gaussian elimination, with exact ratios in place of floats.  Counterexamples: a system with no solution, and one with more solutions than you can count, each signalled as a condition of its own.

## Exercise 1.27.18

**Determinants and Inverses**

What the determinant tells you about a transformation, inverting a matrix with the elimination from the last exercise, and a matrix that has no inverse.

## Exercise 1.27.19

**Quantities of Change**

How much a function changes when its argument changes by a small amount, calculated exactly with ratios.  Separating that change into two parts, one in proportion to the change in the argument, which is the *differential*, and a remainder that shrinks faster than the argument does.  Newton and Leibniz, who each arrived at calculus on their own, and how Leibniz defined the differential.

## Exercise 1.27.20

**Derivatives**

Dividing one change by the other, as Newton did to find a *fluxion*, his name for a rate of change, and arriving at the limit as the number that the ratio is closing in on.  A higher-order function that takes a function and returns its derivative, and what happens to floats when the change is too small.

## Exercise 1.27.21

**Adding Up Change**

Adding up the small changes in a function, where every value between the first and the last cancels out, and the total is exact.  Replacing each change with its differential, which leads to the fundamental theorem of calculus, with a pointer to differential forms and Stokes' theorem for going further.

## Exercise 1.27.22

**Areas under Curves**

The integral of a function as the area under its curve, calculated with rectangles, with trapezoids, and with Simpson's rule, and comparing how quickly each one closes in on the answer.

## Exercise 1.27.23

**Newton's Method**

Finding where a function is zero by following its slope, and using it to calculate square roots.  Counterexamples: a flat slope, and a starting point that never settles, with a limit on the number of steps.

## Exercise 1.27.24

**Symbolic Differentiation**

The derivative of an S-Expression, returned as another S-Expression, following the problem that McCarthy used in 1958.  Turning the result into a function with `compile`, and comparing it with the numerical derivative.

## Exercise 1.27.25

**Simplifying Expressions**

Cleaning up the results of the last exercise with a small set of rules, such as `(* 1 x)` and `(+ x 0)`, applied until nothing changes.  What it would take to go further, and where to read more.

## Exercise 1.27.26

**Putting Them Together**

A solid object described by its corners and edges, rotated, projected, and drawn as a wireframe in a BMP file, using the picture encoder from Exercise 1.25.15.  FiveAM tests for the parts that don't draw anything.

## Extra Credit Exercise 1.27.27

**Automatic Differentiation**

Exact derivatives of ordinary functions with *dual numbers*, which carry the differential from Exercise 1.27.19 along with every value, a third way that is neither numerical nor symbolic, and the idea behind the training of neural networks.

## Extra Credit Exercise 1.27.28

**Linear Algebra with `magicl`**

Matrices from the library that Chapter 3.13 uses for scientific computing.  What `magicl/core` can do in Lisp alone, compared with your own functions, and what needs the C and Fortran libraries BLAS and LAPACK.

## Extra Credit Exercise 1.27.29

**Exact Real Numbers**

Calculating with `computable-reals`, where pi and the square root of two have as many digits as you ask for.  Counterexample: two of these numbers can't always be compared.

<ul class="pager">
  <li class="previous"><a href="/book/1-26-21-random/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-28-number-theory/">Next &raquo;</a><li>
</ul>
