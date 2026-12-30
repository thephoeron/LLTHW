<div class="alert alert-warning">Marked for the author's review (2026-12-24): Chapter 2.13 has been written as one file per exercise, starting at <code>2-13-00-data-persistence.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Persistence and Databases</li>
</ol>

## Chapter 2.13

# Persistence and Databases

> "You have attributed conditions to villainy that simply result from stupidity."
> <footer>Robert A. Heinlein, <em>Logic of Empire</em></footer>

<!-- To be verified by the author (2026-12-24): the names taken from the epigraph's book (Humphrey Wingate, Sam Houston Jones, and Venus) have not been checked against it, and the chapter's ledger of labour contracts follows the story's premise. -->

<!-- Revised by Claude (2026-12-24), keeping the old introduction's points: why data has to persist; memoization, which moved here from Chapter 2.9 (Decision 35); validating untrusted data; storing everything needed and converting both ways; storing code as data, and secure programming; and dumping images.  Corrected: memoization's benefit grows with how expensive a call is and how often it repeats, not "exponentially"; and saving an image is covered in Chapter 1.23, which is Extra Credit, so this chapter teaches the little it needs.  Libraries checked on 2026-12-24, all in the 2026-11-29 Quicklisp dist and loading on SBCL 2.6.11: cl-store, cl-prevalence and Postmodern, with PostgreSQL 16.  Exercises 2.13.1 to 2.13.19 are regular; 2.13.20 and 2.13.21 are Extra Credit, and build only on this chapter. -->

Every program that lets someone create or change data has to keep it somewhere when the program isn't running: in a file on their own computer, on a server, or in a database, from which it's loaded back into memory when it's needed.  Once a Lisp image exits, everything in it is gone.  *Persistent programming* is the paradigm that takes this seriously from the start, by deciding which of a program's values have to outlive it, and making storing and restoring them part of the design, not an afterthought.

That starts with thinking through every piece of data the program needs.  Imagine the program starting from nothing, with only what it saved last time: if everything it needs was stored, the user picks up where they left off; if something was missed, the result might be a lost preference, or a crash and corrupted data.  Data that's converted on its way out, such as a date written as text, has to be converted back on its way in, every time.  And data that comes back in from outside the program has to be validated before the program trusts it, because once it has left the program's memory, anyone may have changed it.  Validating all input is the start of *secure programming*: building software with safe practices from the beginning, rather than adding security features at the end.

Lisp offers more ways to persist than most languages.  Its printer and reader can write most data as text and read it back, and because code is data too, a program can store code as well, which is as dangerous as it is powerful, so stored code has to be validated before it's evaluated.  Libraries can store almost any object, including instances of your own classes, and a whole image can be saved and started again later, with everything that was in its memory, though that has its own caveats.  *Memoization*, keeping the results of expensive calls so that a repeated call can look its answer up, is a small, private kind of persistence, and pays off most when calls are expensive and repeated often.  *Object prevalence* keeps all of a program's data in memory and logs every change to disk.  And a relational database, PostgreSQL here, stores data where many programs can share it, queried with SQL, which Postmodern lets you write as Lisp.

The chapter's example is the ledger of the company that ships labourers to Venus in *Logic of Empire*, where Humphrey Wingate finds out what his contract means.  Its language is a query form for stored objects, `find-records`, which compiles a query into ordinary Lisp over the records, and checks at macroexpansion time that every slot it names exists in the records' class.

This chapter will cover:

* Persistence as a paradigm: deciding what outlives the program
* Validating data that comes from outside, and reading it safely
* Writing data readably, and converting it both ways
* Memoization
* Storing objects with cl-store, and what can't be stored
* Storing code as data, and validating it before evaluating it
* Saving a whole Lisp image
* Object prevalence with cl-prevalence
* Relational databases with PostgreSQL and Postmodern: S-SQL and DAO classes
* A small query language, with checks at macroexpansion time

## Exercise 2.13.1

**Persistence**

The paradigm: values that outlive the program, and the line between the image and storage.

## Exercise 2.13.2

**Validating Input**

Checking records that arrive as text before the program trusts them, with conditions for what's wrong.

## Exercise 2.13.3

**Reading Data Safely**

`read` on untrusted text, `*read-eval*`, and `with-standard-io-syntax`.

## Exercise 2.13.4

**Writing Data Readably**

Printing data so that it reads back the same, and converting values that don't print readably, both ways.

## Exercise 2.13.5

**Memoization**

Keeping the results of an expensive calculation in a hash table.

## Exercise 2.13.6

**Memoizing Any Function**

Replacing a function's definition with a memoized version, and why recursive calls must go through the name.

## Exercise 2.13.7

**Memoization's Limits**

Side effects, mutable arguments, keys and growing caches.

## Exercise 2.13.8

**Storing Objects**

Storing and restoring instances, hash tables and shared structure with cl-store.

## Exercise 2.13.9

**What Can't Be Stored**

Functions, closures and streams, and storing their names or descriptions instead.

## Exercise 2.13.10

**Storing Code**

Saving forms as data, and checking them against a list of allowed operators before evaluating them.

## Exercise 2.13.11

**Saving the Image**

Saving a whole Lisp image with its data, and starting it again.

## Exercise 2.13.12

**Object Prevalence**

Keeping the data in memory and logging every change, with cl-prevalence.

## Exercise 2.13.13

**Snapshots and Recovery**

Taking a snapshot, and rebuilding the data from the snapshot and the log after a restart.

## Exercise 2.13.14

**Relational Databases**

Setting up PostgreSQL, connecting with Postmodern, and making a table.

## Exercise 2.13.15

**S-SQL**

Writing SQL as Lisp, compiled at macroexpansion time, with parameters instead of text.

## Exercise 2.13.16

**Database Access Objects**

Classes whose instances are rows, with Postmodern's `dao-class`.

## Exercise 2.13.17

**A Language of Queries**

The `find-records` form: selecting, filtering and ordering stored objects.

## Exercise 2.13.18

**Checking Queries**

Refusing at macroexpansion time to query slots that the records' class doesn't have.

## Exercise 2.13.19

**What Persistence Costs**

Classes that change after their instances were stored, and the other costs of data that outlives its program.

## Extra Credit Exercise 2.13.20

**Documents in PostgreSQL**

Storing and querying JSON documents in a `jsonb` column.

## Extra Credit Exercise 2.13.21

**Graphs in SQL**

Following links between rows with a recursive query.

<ul class="pager">
  <li class="previous"><a href="/book/2-12-21-debounce/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-14-logic-programming/">Next &raquo;</a><li>
</ul>
