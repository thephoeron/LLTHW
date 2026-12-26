<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Number Theory</li>
</ol>

## Chapter 1.28

# Number Theory

> "Some people insist that 'mediocre' is better than 'best.' They delight in clipping wings because they themselves can't fly. They despise brains because they have none. Pfah!"
> <footer>Robert A. Heinlein, <em>Have Space Suit&mdash;Will Travel</em></footer>

Number theory is a fun, but challenging domain for computer scientists---it's the study of nothing more than whole numbers, and yet, many of its problems are intractable for classical computation.  You can multiply two large primes in an instant, but to get them back from their product, there is no efficient algorithm known for any classical computer, and the security of a large part of the internet depends on it.  In 1994, Peter Shor found an efficient one for quantum computers, and an entire industry has been working on building a machine large enough to run it ever since.

We can still push classical computation a lot further than the trial division from Exercise 1.27.6.  By the end of this chapter, you will be able to factorize a number of 39 digits, the size of the largest 128-bit integers, in well under a minute, with an algorithm that you will write yourself, in a few pages of Common Lisp.  Since integers can be as large as you like, and `isqrt`, `gcd` and `logxor` are all built in, there is very little standing between the mathematics and the code.

Throughout the exercises, we will be putting together a number theory library that you can include in your other projects, following the iterative, incremental style of development that Lisp encourages.  We will approach each problem from its theoretical ideal first, with a simple version that you can be certain of, and then work towards a computational ideal, which is as efficient as possible while remaining elegant.  Along the way, the simple versions become the tests for the faster ones.

<!-- To be verified by the author (2026-12-24): the epigraph's wording, and the names taken from the book (Kip, Peewee, Wormface, the Mother Thing, Oscar, Professor Reisfeld, and Tombaugh Station), have not been checked against it. -->

This chapter contains:

* [Starting a Library](/book/1-28-01-library/)
* [Prime Numbers, Revisited](/book/1-28-02-primes-revisited/)
* [Factorizing with Look-up Tables](/book/1-28-03-lookup-tables/)
* [Modular Exponentiation](/book/1-28-04-power-mod/)
* [More Modular Exponentiation](/book/1-28-05-fermat/)
* [Testing for Primes](/book/1-28-06-miller-rabin/)
* [Inverse Modulus](/book/1-28-07-inverses/)
* [The Chinese Remainder Theorem](/book/1-28-08-chinese-remainders/)
* [Continued Fractions](/book/1-28-09-continued-fractions/)
* [The Euler Totient Function](/book/1-28-10-totient/)
* [The Carmichael Functions](/book/1-28-11-carmichael/)
* [More Carmichael Functions](/book/1-28-12-order/)
* [Even More Carmichael Functions](/book/1-28-13-carmichael-numbers/)
* [Sending a Secret](/book/1-28-14-secret/)
* [The Jacobi Function](/book/1-28-15-jacobi/)
* [Square Roots in a Modulus](/book/1-28-16-square-roots/)
* [Alternate Approaches to Factorization](/book/1-28-17-fermat-pollard/)
* [Pollard's Rho Algorithm](/book/1-28-18-rho/)
* [Elliptic Curves](/book/1-28-19-elliptic-curves/)
* [Lenstra's Elliptic Curve Method](/book/1-28-20-lenstra/)
* [Smooth Numbers](/book/1-28-21-smooth/)
* [The Quadratic Sieve](/book/1-28-22-quadratic-sieve/)
* [Automatic Factorization Algorithm Selection](/book/1-28-23-choosing/)
* [Counting to a Period](/book/1-28-24-period/)
* [Polynomials](/book/1-28-25-polynomials/)
* [More Polynomials](/book/1-28-26-more-polynomials/)
* [Even More Polynomials](/book/1-28-27-even-more-polynomials/)
* [Optimizing for Performance](/book/1-28-28-performance/)
* [Optimizing for Memory Use](/book/1-28-29-memory/)
* [Putting It All Together](/book/1-28-30-together/)
* Extra Credit: [Proving That a Number Is Prime](/book/1-28-31-certificates/)
* Extra Credit: [The General Number Field Sieve](/book/1-28-32-number-field-sieve/)

<ul class="pager">
  <li class="previous"><a href="/book/1-27-29-real-numbers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-01-library/">Next &raquo;</a><li>
</ul>
