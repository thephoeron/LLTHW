<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Logic and Advanced Math</li>
</ol>

## Chapter 1.27

# Logic and Advanced Math

> TODO(epigraph): <em>The Rolling Stones</em>, Ch. 4, "Mr. Stone was satisfied".
> <footer>Robert A. Heinlein, <em>The Rolling Stones</em></footer>

So far, the arithmetic from Chapter 1.6 has been enough for almost everything in this book, and for a lot of everyday programming, you will never need anything more.  There are entire fields that are built on more advanced mathematics, however, such as game development, computational physics, cryptography, and machine learning, and you can only go so far in any of them by leaving the math to a library.

Common Lisp is an excellent language to learn it in.  With exact integers and ratios, you can work through a calculation without any rounding errors to confuse you, and since functions are ordinary objects, you can write a function that takes another function as its argument, and returns its derivative.  Mathematics has also been a part of Lisp from the very beginning---one of the problems that John McCarthy used to work out its design in 1958 was a program for differentiating algebraic expressions, and in this chapter, you will be writing one of your own.

We will start with logic, and how to prove a statement by having Lisp check every possible case.  From there, we will move on to whole numbers, complex numbers, geometry, linear algebra, and calculus, building each of the tools ourselves in portable Common Lisp.  By the end of the chapter, you will be able to describe a solid object as a list of points, turn it around in space, and draw it in perspective, using nothing but code.  We will be building on the same techniques in Part Three, to create a complete 3D game.

<!-- To be verified by the author (2026-12-30): the names taken from The Rolling Stones, written from memory: the Rolling Stone, an asteroid it heads for, its stops at Luna, Mars and Titan, and its cargo of bicycles and flat cats (Exercises 1.27.12 and 1.27.13).  McCarthy describes the differentiation program in his History of Lisp, https://www-formal.stanford.edu/jmc/history/lisp/node2.html -->

This chapter contains:

* [Logical Operators](/book/1-27-01-operators/)
* [Truth Tables](/book/1-27-02-truth-tables/)
* [Proof by Exhaustion](/book/1-27-03-exhaustion/)
* [For All, and There Exists](/book/1-27-04-for-all/)
* [Prime Numbers](/book/1-27-05-primes/)
* [Prime Factorization](/book/1-27-06-factorization/)
* [Greatest Common Divisors](/book/1-27-07-gcd/)
* [Modular Arithmetic](/book/1-27-08-modular/)
* [The Complex Plane](/book/1-27-09-complex-plane/)
* [Close Enough](/book/1-27-10-close-enough/)
* [Angles and Triangles](/book/1-27-11-triangles/)
* [Vectors](/book/1-27-12-vectors/)
* [Angles between Vectors](/book/1-27-13-between-vectors/)
* [Transformations](/book/1-27-14-transformations/)
* [Points in Space](/book/1-27-15-space/)
* [Perspective](/book/1-27-16-perspective/)
* [Systems of Linear Equations](/book/1-27-17-equations/)
* [Determinants and Inverses](/book/1-27-18-inverses/)
* [Quantities of Change](/book/1-27-19-change/)
* [Derivatives](/book/1-27-20-derivatives/)
* [Adding Up Change](/book/1-27-21-adding-change/)
* [Areas under Curves](/book/1-27-22-areas/)
* [Newton's Method](/book/1-27-23-newton/)
* [Symbolic Differentiation](/book/1-27-24-symbolic/)
* [Simplifying Expressions](/book/1-27-25-simplifying/)
* [Putting Them Together](/book/1-27-26-together/)
* Extra Credit: [Automatic Differentiation](/book/1-27-27-dual-numbers/)
* Extra Credit: [Linear Algebra with `magicl`](/book/1-27-28-magicl/)
* Extra Credit: [Exact Real Numbers](/book/1-27-29-real-numbers/)

<ul class="pager">
  <li class="previous"><a href="/book/1-26-21-random/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-01-operators/">Next &raquo;</a><li>
</ul>
