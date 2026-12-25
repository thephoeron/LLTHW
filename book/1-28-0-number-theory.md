<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-24):</strong> Chapter 1.28 has been written as one file per exercise, starting at <code>1-28-00-number-theory.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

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

We can still push classical computation a lot further than the trial division from Exercise 1.27.6.  By the end of this chapter, you will be able to factorize a number of 39 digits, the size of the largest 128-bit integers, in well under a minute, with an algorithm that takes less than a hundred lines of Common Lisp.  Since integers can be as large as you like, and `isqrt`, `gcd` and `logxor` are all built in, there is very little standing between the mathematics and the code.

Throughout the exercises, we will be putting together a number theory library that you can include in your other projects, following the iterative, incremental style of development that Lisp encourages.  We will approach each problem from its theoretical ideal first, with a simple version that you can be certain of, and then work towards a computational ideal, which is as efficient as possible while remaining elegant.  Along the way, the simple versions become the tests for the faster ones.

<!-- To be verified by the author (2026-12-24): the epigraph's wording, and any names taken from the book, have not been checked against it. -->

This chapter will contain exercises on:

* Starting a Library
* Prime Numbers, Revisited
* Factorizing with Look-up Tables
* Modular Exponentiation
* More Modular Exponentiation
* Testing for Primes
* Inverse Modulus
* The Chinese Remainder Theorem
* Continued Fractions
* The Euler Totient Function
* The Carmichael Functions
* More Carmichael Functions
* Even More Carmichael Functions
* Sending a Secret
* The Jacobi Function
* Square Roots in a Modulus
* Alternate Approaches to Factorization
* Pollard's Rho Algorithm
* Elliptic Curves
* Lenstra's Elliptic Curve Method
* Smooth Numbers
* The Quadratic Sieve
* Automatic Factorization Algorithm Selection
* Counting to a Period
* Polynomials
* More Polynomials
* Even More Polynomials
* Optimizing for Performance
* Optimizing for Memory Use
* Putting It All Together

Extra Credit exercises on:

* Proving That a Number Is Prime
* The General Number Field Sieve

## Exercise 1.28.1

**Starting a Library**

An ASDF system for the chapter, with a package, a test system, and the functions from Exercises 1.27.5--1.27.8 as the first version of everything: `primep`, `primes-below`, `factorize`, `euclid` and `power-mod`.  They are slow, but simple enough to trust, so each faster version that follows is tested against them, with random numbers from FiveAM.

## Exercise 1.28.2

**Prime Numbers, Revisited**

Trial division without the wasted work: skipping the even numbers, then the multiples of 3, and dividing only by primes.  Counting the divisions with each version, and measuring them with `time`, to find out how far trial division can go.

## Exercise 1.28.3

**Factorizing with Look-up Tables**

A sieve that stores the smallest prime factor of every number, in place of a single bit, so that any number up to the limit can be factorized by following the table.  What the table costs in memory, and dividing out the small factors of a much larger number with a table of primes.

## Exercise 1.28.4

**Modular Exponentiation**

Raising to a power by squaring, which takes as many steps as the exponent has bits, in place of as many as the exponent itself.  `power-mod` with an exponent of a hundred digits, compared with the version from Exercise 1.27.8.

## Exercise 1.28.5

**More Modular Exponentiation**

Fermat's little theorem, tested for every prime and base up to a limit, and what happens when you turn it around to test whether a number is prime.  It's fast, and nearly always right, but 341 passes the test in base 2, and 561 passes it in every base that it shares no factor with.

## Exercise 1.28.6

**Testing for Primes**

The Miller-Rabin test, which has no numbers like 561, and is wrong for at most a quarter of the bases for any composite number.  A fixed list of bases that is always right for numbers of up to 64 bits, random bases for anything larger, and finding the next prime after a number of a hundred digits.

## Exercise 1.28.7

**Inverse Modulus**

The extended form of Euclid's algorithm, which returns the greatest common divisor along with the two coefficients that produce it, as multiple values.  With it, you can find an inverse in a handful of steps, where Exercise 1.27.8 searched for it, and signal a condition when there isn't one.

## Exercise 1.28.8

**The Chinese Remainder Theorem**

Finding a number from nothing but its remainders in several moduli, with the inverses from the last exercise, and splitting one calculation on large numbers into several on small ones.

## Exercise 1.28.9

**Continued Fractions**

Writing a ratio as a list of integers with the steps of Euclid's algorithm, and rebuilding it from the list.  The best approximation of a number with a small denominator, and how `rationalize` compares.  You will need this again in Exercise 1.28.24.

## Exercise 1.28.10

**The Euler Totient Function**

Counting the numbers below `n` that share no factor with it, first one at a time, and then from its prime factors.  Euler's theorem, which extends Fermat's to every modulus.

## Exercise 1.28.11

**The Carmichael Functions**

The smallest exponent that brings every number back to 1, which is often much smaller than Euler's.  Calculating it with `lcm` from the prime factors, with the exception for powers of 2, and testing it against a search.

## Exercise 1.28.12

**More Carmichael Functions**

The order of a single number, which always divides Carmichael's function, and finding it quickly from the prime factors.  Primitive roots, and which moduli have them.

## Exercise 1.28.13

**Even More Carmichael Functions**

Carmichael numbers, such as 561, which pass Fermat's test in every base that they share no factor with.  Finding them with Korselt's criterion, and comparing the list with the numbers that fool Exercise 1.28.5.

## Exercise 1.28.14

**Sending a Secret**

RSA with small numbers, built from the exercises so far: two primes, Carmichael's function, an inverse, and `power-mod`.  Anyone who can factorize the public number can read the message, which is the reason to care about the rest of this chapter.  This version is only for learning, and Chapter 3.16 covers cryptography that you can trust.

## Exercise 1.28.15

**The Jacobi Function**

Which numbers have a square root in a modulus, with Euler's criterion for primes.  Jacobi's function gives you the same answer for a prime without any exponents, using quadratic reciprocity, and what its answer does and doesn't tell you when the modulus isn't prime.

## Exercise 1.28.16

**Square Roots in a Modulus**

Finding the square root itself, with the Tonelli-Shanks algorithm, which the quadratic sieve depends on.  The two roots for a prime, the four for a product of two primes, and why having all four is enough to factorize it.

## Exercise 1.28.17

**Alternate Approaches to Factorization**

Fermat's method, which looks for a difference of two squares, and is quick when the two factors are close together.  Pollard's *p* - 1 method, which is quick when one of the factors is just above a number with only small factors.  Each of them is useless for most numbers, but unbeatable for some.

## Exercise 1.28.18

**Pollard's Rho Algorithm**

Following a sequence of numbers until it runs into itself, with one pointer moving twice as fast as the other, as in the circular lists from Exercise 1.4.17.  It finds a factor of ten digits in a fraction of a second, and uses almost no memory.

## Exercise 1.28.19

**Elliptic Curves**

Points on a curve in a modulus, a way to add two of them, and multiplying a point by a number with the same doubling as in Exercise 1.28.4.  A graph of the addition on an ordinary curve, to show what the formulas mean.

## Exercise 1.28.20

**Lenstra's Elliptic Curve Method**

Adding points in a modulus that isn't prime until an inverse fails to exist, because the failure gives you a factor.  The condition from Exercise 1.28.7 is handled as good news, and with a new random curve, you can always try again.

## Exercise 1.28.21

**Smooth Numbers**

Numbers with only small prime factors, and recording which of them appear an odd number of times as the bits of an integer.  Combining the integers with `logxor` until they cancel out, which gives you a perfect square, and factorizing a number with it, as John Dixon did in 1981.

## Exercise 1.28.22

**The Quadratic Sieve**

Finding smooth numbers with a sieve in place of trial division, with the square roots from Exercise 1.28.16 to show where to begin.  The most capable algorithm in the library, which can factorize a number of 39 digits.

## Exercise 1.28.23

**Automatic Factorization Algorithm Selection**

A single `factorize` that begins with the look-up table, tests for primes, and then moves from the rho algorithm to elliptic curves and the quadratic sieve as the numbers get larger.  Measuring each algorithm to decide when to switch, and restarts to choose another one by hand.

## Exercise 1.28.24

**Counting to a Period**

Peter Shor's reduction of factorization to the order of a number from Exercise 1.28.12, which is the only step that needs a quantum computer.  Finding the order by counting, on small numbers, and then by running the circuit for 15 on OPEN-BLACKFIRE, a quantum computer simulator, recovering the order from its measurements with the continued fractions of Exercise 1.28.9.  The hard limits of simulation, and Rigetti's QVM as another option.  Chapter 3.15 goes through the quantum half qubit by qubit.

## Exercise 1.28.25

**Polynomials**

Representing a polynomial as a vector of coefficients, with addition, multiplication and printing, and evaluating one with Horner's rule.

## Exercise 1.28.26

**More Polynomials**

Division with a remainder, and the greatest common divisor of two polynomials, with the same algorithm that you used for integers.  Exact results with ratios.

## Exercise 1.28.27

**Even More Polynomials**

Polynomials with coefficients in a prime modulus, finding their roots, and testing whether one can be factorized.  Rebuilding a polynomial from a few of its points, and using it to share a secret between several people, so that any three of them can recover it, but no two can.

## Exercise 1.28.28

**Optimizing for Performance**

Finding the slow parts of the library with SBCL's statistical profiler, and then declaring types where it matters, so that small numbers stay as fixnums.  Measuring every change, and keeping only the ones that make a difference.

## Exercise 1.28.29

**Optimizing for Memory Use**

A sieve that works through the numbers in segments, with only the odd ones stored, so that its memory depends on the size of a segment rather than the limit.  Counting the primes below a hundred million, without a list of them.

## Exercise 1.28.30

**Putting It All Together**

The finished library, with its exports, documentation and a complete test suite, and a report on any number you give it: whether it's prime, its factors and how they were found, its divisors, and both of its functions.

## Extra Credit Exercise 1.28.31

**Proving That a Number Is Prime**

A certificate that anyone can check, using a primitive root and the factors of `n` - 1, which are proven to be prime in the same way.  The difference between a number that has passed every test, and one that has been proven.

## Extra Credit Exercise 1.28.32

**The General Number Field Sieve**

The fastest classical algorithm known for the largest numbers, worked through with a small one.  Choosing a polynomial, sieving on two sides at once, and combining the results with the same steps as the quadratic sieve.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-29-real-numbers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-29-00-dsl/">Next &raquo;</a><li>
</ul>
