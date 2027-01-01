<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Vector Databases: More Like This One</li>
</ol>

## Chapter 3.11

# Vector Databases: More Like This One

> TODO(epigraph): <em>The Door into Summer</em>, Ch. 1, "If you would know a man".
> <footer>Robert A. Heinlein, <em>The Door into Summer</em></footer>

<!-- Names, where the chapter needs any, come from The Door into Summer (STYLE.md, Section 4), for example Dan Davis, Ricky, Belle, Miles and Petronius the cat; these are from memory, and are confirmed against the book when the chapter is drafted (2026-12-30). -->

<!-- Outline written on 2026-12-25 (STYLE.md, Section 9), recasting the finished exercises that came from Part Two with this chapter (Decision 42). Approved by the Phoeron, "for now", the same day. Requires Chapters 1.27 (13), 2.13 and, since the revision of 2027-01-01, 3.10. The finished exercises that it recasts are marked for the author's review, in 3-XX-01-vector-databases.md to 3-XX-20-hybrid.md. Their twelve sayings with vectors made by hand give way to real data; they may survive as the worked example of Stage 2.

pgvector: version 1.0.0 came out on 2026-12-08. The chapter needs 0.8.2 or later, which fixes CVE-2026-3172, a buffer overflow in parallel HNSW index builds, and every transcript is run on the current release.

Tested on 2026-12-25 with a prototype in SBCL 2.6.11, on systems.txt from the Quicklisp dist of 2026-11-29: 2,091 projects that depend on 1,107 libraries. Each library's vector is a sum of random signatures, one for each project that uses it. Hiding one dependency from about half of the projects that have four or more, and asking for it back, it's among the first ten answers 46% of the time (45.2, 46.6 and 46.5 over three random splits, with 2,048 numbers in a vector and a small allowance for popularity), against 32% for always giving the ten most popular libraries (30.1, 31.8 and 34.5). Without the allowance it's 42%; with 128 numbers, and no allowance, 16%, far worse than popularity.

An exact search of all 1,107 vectors of 512 numbers takes 0.44 milliseconds in Lisp. On pgvector 1.0.0 and PostgreSQL 16, exact search gives the same six neighbours for Drakma as the Lisp code, and an HNSW index with its default settings finds 94.7% of the true ten nearest neighbours, or all of them with hnsw.ef_search at 200. Vectors of 2,048 numbers are refused by the index, which stops at 2,000, and accepted as halfvec.

Not tested: the vector-query language of Stage 7 on pgvector 1.0.0; LispWorks and Common SQL; Extra Credit Projects 3.11.4 and 3.11.5 on this data. -->

<!-- Revised on 2027-01-01 (Step A), now that Chapter 3.10 is drafted: the chapter now builds on 3.10 as well, and Stage 4 judges the recommender as 3.10's Project judged the fix, with dependencies held out that tuning never sees, intervals on every hit rate, and a paired comparison with popularity on the same held-out dependencies; the prototype's figures above were measured the old way, on three splits without intervals, and are measured again in Step B.  Checked in the Quicklisp dist of 2026-12-26: Postmodern is there (release 2026-12-26), and the outline's claim that Quicklisp has no approximate search was wrong, since CLML's clml.nearest-search (LLGPL) has exact search by kd-tree and M-tree, and locality-sensitive hashing; it has no graph index and no database, so the Project still writes its own, and compares its random hyperplanes with CLML's hashing in Stage 5.  pgvector 0.8.2 fixed CVE-2026-3172 (announced 2026-02-26); the release of 1.0.0 is to be checked again in Step B, with the transcripts run on whatever is current then.  The names from The Door into Summer are still to be chosen in Step B, and verified by the author. -->

You're using a library, and it doesn't quite do what you want.  What else is there?  You can't search for it by name, because you don't know its name.  You can't search for it by keyword either, because whoever wrote it described it in different words, or in none at all.  What you want to ask is "what's like this one?", and none of the databases in Chapter 2.13 can answer that, because none of them knows what *like* means.

A *vector database* does, in one very particular sense.  Every record gets a *vector*, a list of numbers that places it in a space, where things that are alike are close together.  Then "what's like this one?" turns into "what's near here?", which is geometry, and you already know how to measure an angle.  All of the difficulty has moved into two other questions: where the numbers come from, and how to find what's near without looking at everything.

In this chapter, you'll answer both, with data that's already on your computer.  Quicklisp keeps a list of every system that it knows about, and what each one depends on: thousands of decisions, by the people who write Lisp libraries, about which libraries belong together.  You'll turn it into a program that suggests libraries, and find out whether it's any good.

This chapter contains:

* Case Study 3.11.1: Customers Who Bought This
* Project 3.11.2: Libraries Like This One
* Example Implementation 3.11.3
* Extra Credit Project 3.11.4: Smaller Numbers
* Extra Credit Project 3.11.5: What It Says About Itself

## Case Study 3.11.1

**Customers Who Bought This**

<!-- To check against the primary sources when drafting: Linden, Smith and York, "Amazon.com Recommendations: Item-to-Item Collaborative Filtering" (IEEE Internet Computing 7(1), 2003), and Smith and Linden, "Two Decades of Recommender Systems at Amazon.com" (IEEE Internet Computing, 2017); Johnson and Lindenstrauss (1984); Indyk and Motwani (STOC, 1998); Malkov and Yashunin on HNSW (IEEE TPAMI; also on arXiv, whose versions are to be compared with it). -->

* The problem: millions of things, and somebody who's only going to look at ten of them
* Amazon's answer, launched in 1998: don't look for customers who are like this one, look for things that are bought together, and work it out ahead of time
* Where the numbers come from: measured, counted, or learned.  *Embeddings* from machine-learning models, which Chapter 3.22 uses, are only the last kind, and the machinery is the same for all three.
* Finding what's near: looking at everything, which is exact and slower the more you have; and looking at almost nothing, which is fast and sometimes wrong.  Random projections, and graphs that you can walk.
* What it's used for: recommendations, search by meaning, finding duplicates, spotting what doesn't belong, and handing a language model something to read
* Open source: **pgvector**, an extension for PostgreSQL (PostgreSQL Licence), and **Qdrant**, **Milvus** and **Weaviate**, databases built for nothing else (licences checked when drafting).  In Lisp: **Postmodern**, to talk to the first one, and **CLML**'s nearest-search system (LLGPL), with kd-trees, M-trees and locality-sensitive hashing.  There's no vector database or graph index in Quicklisp, which is one reason to write the small one in this Project.
* Commercial: **Pinecone**, and the vector search that's now part of most hosted databases; from Lisp, PostgreSQL through **LispWorks Common SQL** (part of LispWorks Enterprise; licensed per user)
* In the first person, for the second half: where expertise matters, which isn't in the database.  It's in deciding what *alike* should mean, and in having a way to find out that you're wrong.  I'd start with the most boring answer possible, the ten most popular things, and not believe in anything cleverer until it beats that.  And I'd ask how many records there are before installing anything, because for a few thousand, the right vector database is a list.

## Project 3.11.2

**Libraries Like This One**

A program that you can give the name of a library, or a list of the ones that you're already using, and that tells you what else to look at.

### Requirements

* Reads the index of systems and dependencies that Quicklisp keeps on your computer
* Gives every library a vector, worked out from who uses it, with nothing downloaded and no machine-learning model
* Answers "what's like this one?", and "I'm using these; what am I missing?"
* Says how good its answers are, by hiding dependencies that it should be able to guess, with an interval, on dependencies that none of its tuning ever saw, and beats the ten most popular libraries at it, compared pair by pair on the same hidden dependencies
* Filters: only libraries that at least so many projects use, and never one that you already have
* Works in two ways, with the same answers: in memory, in plain Common Lisp, and in PostgreSQL with pgvector
* Finds nearly the nearest without looking at everything, and says how often it misses
* Keeps up: a new dist only adds what's new

### Tools

* SBCL with Quicklisp, whose own files are the data.  With ocicl or Ultralisp, the list is somewhere else, and Stage 1 shows where.
* **CL-ISAAC**, for random numbers that come out the same on every implementation
* **cl-falsify**, for Wilson's interval and the bootstrap, as in Chapter 3.10
* **CLML**'s nearest-search system (LLGPL), to compare with in Stage 5
* **Postmodern**, with PostgreSQL and **pgvector** 0.8.2 or later
* Commercial variant, for Stages 6 and 7: **LispWorks Enterprise 8.1** with **Common SQL**, on the same database

### Building It

#### Stage 1: Reading the Index

* `systems.txt`: one line for each system, and what it depends on
* From systems to projects, so that a library isn't its own best friend
* A first look at the data: a few libraries that hundreds of projects use, and hundreds that are used by one

#### Stage 2: A Place for Everything

* Distance, angle and cosine similarity (pointing back to Chapter 1.27), by hand, on something small enough to draw
* A library as a list of who uses it: one number for each project, nearly all of them zero
* Squeezing thousands of numbers into a few hundred, by giving every project a random signature and adding them up, and why that very nearly keeps the angles
* Looking at what comes out.  Some of it's uncanny, and some of it's nonsense.

#### Stage 3: The Nearest Ten

* Measuring everything, sorting, and keeping the best: a few lines, always right, and faster than you'd expect
* Filtering before, and filtering after, and how filtering after can leave you with nothing
* An average of the libraries that you're using, as a question

#### Stage 4: Is It Any Good?

* Taking one dependency away from each of a few hundred projects, and asking for it back: the *hit rate at ten*, a fraction, with Wilson's interval, as in Chapter 3.10's Stage 6
* Splitting the projects three ways before looking at anything, as Chapter 3.10's Stage 9 promised: one set to build the vectors from, one to tune on, and one to test on once, at the end, so that tuning doesn't peek at the test and twenty settings aren't twenty comparisons
* Beating the ten most popular libraries, which is harder than it sounds.  The obvious version doesn't.  Comparing the two on the same hidden dependencies, pair by pair, with a bootstrap interval for the difference, since a paired design needs far fewer of them (Chapter 3.10's Stage 5)
* What to change, on the tuning set only: longer vectors, projects that depend on everything counting for less, and a little respect for popularity
* How much of a difference is chance: the same recommender on several random splits, and the spread of its hit rates
* What a program like this does to the world that it measures: the popular get more popular, and a new library has no users to be known by

#### Stage 5: Nearly the Nearest

* Why this gets hard with more things and more numbers, on data that you generate, since Quicklisp isn't big enough to need it
* Random hyperplanes: things that fall on the same side of enough of them are probably close
* A graph of neighbours, and walking it: a small version of what most vector databases do
* *Recall*, the share of the true answers that you found, against how little you looked at, with an interval over many questions
* The same on CLML's locality-sensitive hashing, and what a graph gives that hashing doesn't

#### Stage 6: In the Database

* Installing the extension, a table with a `vector` column, and loading it
* Asking for the nearest, and getting the same answers as Stage 3
* An index, what it costs to build, and measuring its recall instead of trusting it
* Its limits: an index that only works for the distance that it was made for, and one that won't take more than two thousand numbers
* Filtering with an index: how a `WHERE` clause can leave too few answers, and pgvector's iterative index scans, which keep looking
* Whether it was worth it: for a thousand libraries, your list is quicker than the trip to the database.  When that stops being true, and the other reasons to use one anyway.

#### Stage 7: A Language for Asking

* `vector-query`: the table, the measure, the filters and the limit, turned into SQL when the program is compiled (pointing back to Chapter 2.13)
* Refusing a question that can't be right before it gets anywhere near the database

#### Stage 8: Keeping Up

* A new dist every month or so: adding what's new without working everything out again, and when to give in and start over
* A library with no users yet, and being honest about having nothing to say
* A command that you can use: `(like "drakma")`, and `(missing-from "my-system")`

## Example Implementation 3.11.3

* A walkthrough of the finished project
* A table of the recommender's settings and their hit rates on the test set, with intervals, beside popularity's
* Exact search in Lisp, the graph, and pgvector, measured side by side: time, memory and recall
* Suggestions for improving it

## Extra Credit Project 3.11.4

**Smaller Numbers**

* Storing each number in one octet instead of four, and then in a single bit, and what that does to the answers
* Looking roughly with the small ones, and then carefully at the best few hundred with the originals
* Working out what a hundred million vectors would cost to keep in memory, each way

## Extra Credit Project 3.11.5

**What It Says About Itself**

* The library that nobody uses yet still has a description
* Vectors from the words in it, made in the same way as the ones from its users
* Two lists of answers, from two kinds of likeness, and joining them by rank instead of by score
* Trying it on Stage 4's test set, compared pair by pair with Stage 4's recommender, and on the libraries that Stage 8 had nothing to say about

<ul class="pager">
  <li class="previous"><a href="/book/3-10-04-resampling/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-12-00-information-retrieval/">Next &raquo;</a><li>
</ul>
