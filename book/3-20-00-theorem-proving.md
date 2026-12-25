<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Theorem Proving: Every Case at Once</li>
</ol>

## Chapter 3.20

# Theorem Proving: Every Case at Once

> "Proof comes from experiment... from experience, and from nothing else."
> <footer>Robert A. Heinlein, <em>Rocket Ship Galileo</em></footer>

<!-- Outline written on 2026-12-25 (STYLE.md, Section 9), following Decision 45. Scope: ACL2 for the Project, proving the reader's own number theory library from Chapter 1.28; the first Extra Credit Project takes higher-order logic as far as it goes in ACL2, and the second builds a full prover for it in the style of Isabelle/HOL with λProlog, to show where ACL2 falls off and Isabelle/HOL usually takes over (decided by the Phoeron). Requires Chapters 1.20, 1.27, 1.28, 2.4 and 3.19; Extra Credit Project 3.20.3 also requires Extra Credit Projects 3.19.2 and 3.20.2. -->

<!-- Epigraph to complete and verify against the book: the Phoeron wants the full quotation here, which begins one sentence earlier, with "common sense" and "logic", and runs to "nothing else". This shortened version only stands in for it until he supplies the text from his own copy (Wikiquote gives Chapter 10, "The Method of Science", p. 105). Code examples take their names from Rocket Ship Galileo (STYLE.md, Section 4), for example Cargraves, Ross, Art and Morrie; these are from memory, and are confirmed against the book when the chapter is drafted. -->

<!-- Tested on 2026-12-25 with ACL2 8.7 on SBCL 2.6.11, before writing this outline: EUCLID as printed in Chapter 1.28 is rejected, because ACL2 can't show that it terminates for arguments that aren't integers; versions for natural numbers of EUCLID, EXTENDED-GCD, INVERSE-MOD and the fast POWER-MOD are admitted, and what each stage below says about them is proved; that includes the greatest common divisor, Bézout's identity, the inverse, and the fast power; the RSA round trip is proved from Fermat's little theorem in the ACL2 books, for any exponent the Carmichael function gives. For Extra Credit Project 3.20.2, everything in Stages 1 and 2 is proved; in Stage 3, MAP-FUSION for every pair of functions was not proved, with or without conditions, so the conditions it needs are still to be worked out, and ACL2 refuses the warrant as described; Cantor's theorem and the HOL4 example ex1, both from the ACL2 books, certify. Extra Credit Project 3.20.3 is a design, and none of it is tested, except that a small pattern unifier and a proof checker for implication alone have been written, and proved correct in ACL2. -->

For most of this book, you've been on the side of experiment: every test you've written is one, and the random tests of Chapter 1.20 are a hundred of them at a time.  In principle, you could go on until you'd tried every case, which is exactly what you did with proof by exhaustion in Chapter 1.27.  In practice, that only works for a handful of truth values---there are more pairs of 64-bit numbers than any computer will ever get through, and a bug only needs one of them to hide in.

A *theorem prover* takes the other side.  You write a function, state a property of it that holds for every possible argument, and the prover works out why it holds, or shows you the part of the argument that it couldn't get past.  In this chapter you'll use ACL2, which is short for *A Computational Logic for Applicative Common Lisp*.  It's a programming language, a logic for reasoning about programs in that language, and a theorem prover for that logic, all in one, and it's written mostly in itself.  Since its programming language is a subset of Common Lisp, you can use it to prove things about code that you've already written.

The code will be your number theory library from Chapter 1.28.  You tested it with random numbers, and it passed.  By the end of this chapter, you'll have proved that Peewee can always read the message Kip sent her, whatever the message, and whichever two primes she picked, and you'll know exactly what that proof leaves out.

This chapter contains:

* Case Study 3.20.1: The Bug That Testing Missed
* Project 3.20.1: A Number Theory Library, Proved Correct
* Extra Credit Project 3.20.2: Higher-Order Logic in ACL2
* Extra Credit Project 3.20.3: A Prover for Higher-Order Logic

<!-- Implementation alert box to add when drafting (STYLE.md, Section 9): the Project uses ACL2 8.7 or later, built on SBCL; Extra Credit Project 3.20.3 uses SBCL. -->

## Case Study 3.20.1

**The Bug That Testing Missed**

* The problem: in 1994, the floating-point divider of Intel's Pentium was found to give wrong answers for a few rare pairs of numbers.  It had been tested, and shipped in millions of computers; Intel took a write-off of $475 million.
* How it's solved: while AMD was preparing its own K5 processor, J Strother Moore, Tom Lynch and Matt Kaufmann used ACL2 to prove that its division microcode always gives the correctly rounded result (*A Mechanically Checked Proof of the AMD5K86 Floating-Point Division Program*, IEEE Transactions on Computers, 1998).  ACL2 has been used in industry since, at AMD, Centaur, IBM, Intel and Rockwell Collins among others.
* What a proof costs, against what a test costs: who writes the specification, how long the proofs take, and what happens to them when the design changes.
* Where ACL2 comes from: McCarthy's idea of a mathematical theory of computation, and the Boyer-Moore provers, from the Edinburgh Pure Lisp Theorem Prover and Nqthm to ACL2, which their authors received the ACM Software System Award for in 2005.
* The logics, following on from Chapter 3.19: ACL2's logic is first-order, about total functions, with induction, and gains its automation from that; higher-order logic can quantify over functions and predicates, and usually needs more guidance.  The first Extra Credit Project finds out how far ACL2 can follow it, and the second builds a prover that starts where ACL2 stops.
* Provers for higher-order logic, and for type theory, briefly: HOL4, HOL Light and Isabelle/HOL, in the LCF tradition of a small kernel that every theorem has to pass through; Rocq (formerly Coq) and Lean; and two of the best known results, the seL4 microkernel (Isabelle/HOL) and the CompCert compiler (Rocq).  Details checked against primary sources when drafting.
* Who checks the checker: Milawa, a prover for a logic like ACL2's that Jared Davis built up from a small proof checker, in layers that each prove the next one can be trusted.
* Open source, in Lisp: **ACL2** (3-clause BSD), and the ACL2 Community Books, a large library of proved theorems that comes with it (each book states its own licence).
* Commercial: ACL2 also runs on commercial Lisps.  Whether there's a commercial theorem prover in Lisp to compare it with still has to be looked into when drafting.
* In the first person, for the second half: where expertise matters, which is in choosing what to prove; a proof that a program does the wrong thing perfectly is still a proof.

## Project 3.20.1

**A Number Theory Library, Proved Correct**

### Requirements

* Restates `euclid`, `extended-gcd`, `inverse-mod` and `power-mod`, from Chapter 1.28, as pure functions that ACL2 accepts, each with a guard that says which arguments it's meant for
* Proves that every function terminates
* Proves that `euclid` returns a common divisor, and the greatest one
* Proves that `extended-gcd` returns numbers that satisfy Bézout's identity, and that `inverse-mod` returns an inverse whenever the greatest common divisor is 1
* Proves that the fast `power-mod`, by repeated squaring, returns the same as `expt` followed by `mod`
* Proves the RSA round trip: for two different primes, any message smaller than their product, and exponents chosen as in Chapter 1.28, decrypting an encrypted message returns the message
* Runs in ordinary Common Lisp, next to the original library, and agrees with it
* Contains no `skip-proofs` and no axioms of its own, and states in its documentation what it assumes and what it doesn't prove

### Tools

* **ACL2** 8.7 or later (3-clause BSD), built from source on SBCL, with the Community Books
* From the books: `arithmetic-5`, for reasoning about `mod` and `floor`, and David Russinoff's `projects/numbers`, for primes and Fermat's little theorem
* Your number theory library from Chapter 1.28, and FiveAM

### Building It

#### Stage 1: A First Proof

* Building ACL2 on SBCL, certifying the books the Project needs, and the ACL2 REPL
* `defun`, `defthm` and `thm`; proving that `append` is associative, and reading the proof
* Induction as recursion, seen from the other side: the function you wrote suggests the induction that proves things about it

#### Stage 2: Your Library, in the Subset

* What ACL2 leaves out of Common Lisp, and why: assignment, `loop` over changing variables, conditions and floating-point numbers; the pure functional style of Chapter 2.4 is what remains
* Rewriting `power-mod`, which was a `loop`, as a function that calls itself
* Every function has to terminate: ACL2 rejects `euclid` as you first wrote it, and it's right to, because nothing in the definition says that its arguments are integers
* Guards, which say what a function's arguments are meant to be, and measures, which say what gets smaller

#### Stage 3: Common Divisors

* `euclid` returns a number that divides both of its arguments, which ACL2 proves without any help
* That it's the *greatest* such number, as a second theorem, and why the first one alone would let a function that always returns 1 through

#### Stage 4: Inverses

* Functions with more than one value: `mv` and `mv-let`
* Bézout's identity, and `inverse-mod` as its consequence

#### Stage 5: Fast Powers

* The theorem you want, that `power-mod` equals `(mod (expt base exponent) modulus)`, and why it can't be proved by itself: the running result has to be part of the statement
* Reading a failed proof: *key checkpoints*, and turning each one into a lemma
* Theorems as rewrite rules, and how one rule can undo the work of another

#### Stage 6: Standing on Other People's Proofs

* Including a certified book, and what a certificate means
* Fermat's little theorem, from Russinoff's books, and what it has to say about each of Peewee's two primes

#### Stage 7: Peewee Can Always Read It

* The round trip for one prime, including the messages that the prime divides, which Fermat's theorem leaves out
* Joining the two primes together, with the Chinese remainder theorem's idea from Chapter 1.28
* The final theorem, about your own `power-mod`, for every exponent that the Carmichael function gives

#### Stage 8: What You Haven't Proved

* Leave out the condition that the two primes are different, and the proof fails; two equal primes of 3, with the message 3, show why
* Break `power-mod` on purpose, and see where the proof stops
* The gap between a theorem and a program: `primep` in your library is only probably right for large numbers, random keys, timing and padding aren't in the theorem at all, and the compiler, the operating system and the processor are all assumed to work

#### Stage 9: Back to Common Lisp

* Verified guards, and running the proved functions as compiled Common Lisp
* Testing the original library against the proved one with `for-all`, which puts the experiment and the proof on the same side
* Where to go from here: a compiler is the next program worth proving things about, and Chapter 3.25 writes one

### Example Implementation

*To be written with the chapter.*

## Extra Credit Project 3.20.2

**Higher-Order Logic in ACL2**

* The law to follow through both Extra Credit Projects is `map-fusion`, from Exercise 2.4.3: mapping one function over a list, and then another, is the same as mapping their composition once.  You tested it there for one pair of functions, on random lists.  Here you prove it, for as many functions as you can.
* Stage 1: a theorem about any function, without functions as arguments.  `encapsulate` introduces a function that you know nothing about except its properties, and *functional instantiation* turns whatever you prove about it into a theorem about any real function with the same properties.  Prove a law about folding a list with any associative operation, and get the law for `append` without proving it again.
* Stage 2: functions as arguments.  ACL2 stands in for `apply` with `apply$`, and gives each function that can be passed to it a *warrant*, which a theorem that calls the function through `apply$` has to assume.  Prove `map-fusion` for a pair of functions of your own.
* Stage 3: the first edge.  State `map-fusion` for *every* pair of functions, and see which conditions ACL2 needs before it has any chance of being a theorem.  Then try to warrant a function that passes its argument to itself, `(not (apply$ x (list x)))`, and see ACL2 refuse: it's Russell's paradox, written in Lisp, and the refusal is what keeps the logic consistent.
* Stage 4: functions as sets.  ACL2 8.7 comes with set theory, by Matt Kaufmann, in which a function is a set of pairs that you can quantify over like any other object, once you accept the axioms of set theory as assumptions.  Read its proof of Cantor's theorem, that no function from a set to its power set reaches all of it, and see how much of the proof is about sets, and how little about functions.
* Stage 5: borrowing from HOL4.  The translator by Matt Kaufmann and Konrad Slind, which also comes with ACL2, brings definitions and theorems from HOL4 into that set theory.  Follow one of its examples from end to end, and find out from its own list of work to do what it can't bring over yet.
* The result: a page of notes on where ACL2 falls off, and why.  It isn't that higher-order theorems can't be stated in ACL2 at all, since set theory reaches a great many of them; it's that ACL2 has no types, functions aren't ordinary values in it, and each step towards them costs another condition or another assumption.  That's the point at which people reach for Isabelle/HOL instead.

## Extra Credit Project 3.20.3

**A Prover for Higher-Order Logic**

*Builds on Extra Credit Projects 3.19.2, Higher-Order Logic Programming, and 3.20.2.*

* The goal: a full prover for higher-order logic in the style of Isabelle/HOL, reconstructed in Common Lisp, in which `map-fusion` is one short theorem about all functions `f` and `g` and all lists.  Isabelle itself is written in Standard ML, and has decades of work in it, so this is a reconstruction of its idea and its logic, not of its libraries or its automation.
* Why λProlog: Lawrence Paulson, Isabelle's author, called its logical basis very close to Isabelle's (*Isabelle: The Next 700 Theorem Provers*).  Rules of inference become clauses, a rule's conditions about fresh variables become quantifiers inside of the clause, and unification does the rest.
* The starting point: eLP, the Ergo Lambda Prolog of Conal Elliott, Frank Pfenning and Dale Miller, version 0.15 of 1990, written in Common Lisp and kept in the CMU AI Repository.  Read it next to Elliott and Pfenning's *A Semi-Functional Implementation of a Higher-Order Logic Programming Language*, which rebuilds its design step by step; then extend the interpreter from Project 3.19.2 until it can do the same job.
* Stage 1: types and terms.  Simple types with type variables, so that one theorem covers lists of anything; terms with binders; and type inference.
* Stage 2: a small kernel.  Theorems are objects that only the kernel's rules of inference can make, so nothing outside of the kernel has to be trusted.  Its axioms are extensionality, choice and infinity, and everything else is a definition.
* Stage 3: the λProlog layer.  The full language of hereditary Harrop formulas, higher-order unification with a limit on how long it searches, and the rules of higher-order logic as clauses that call the kernel.
* Stage 4: working backwards from a goal.  Goals, tactics, and tacticals that combine them, following Amy Felty's work on theorem provers in λProlog, with rewriting and a simple automatic tactic.
* Stage 5: a library of its own.  Definitions of new constants and types, then the natural numbers and lists, each with its induction rule, derived and not assumed.
* Stage 6: past the edge.  Prove `map-fusion` for every `f` and `g`, with no warrants and no conditions, and Cantor's theorem as a statement about functions, and set both next to what they took in Project 3.20.2.
* Stage 7: what each one is for.  Give both provers a theorem from the main Project, such as the one about `power-mod`; ACL2's automation, and the fact that what it proves things about is a program you can run, are what your prover doesn't have, and the reason that ACL2 is the one the chapter started with.

<!-- eLP's licence is unknown: its page in the CMU AI Repository gives none. Until the terms are found, or its authors give permission, the book only describes and links to eLP, and prints none of its code. The archive's own files still have to be read for terms; the site's rules don't allow automated access to that directory, so this needs a copy from the author. -->

<ul class="pager">
  <li class="previous"><a href="/book/3-19-00-logic-programming/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-21-00-planning/">Next &raquo;</a><li>
</ul>
