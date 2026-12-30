<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Persistence and Databases</li>
</ol>

## Chapter 2.13

# Persistence and Databases

> TODO(epigraph): <em>Logic of Empire</em>, "You have attributed conditions to villainy".
> <footer>Robert A. Heinlein, <em>Logic of Empire</em></footer>

<!-- To be verified by the author (2026-12-24): the names taken from the epigraph's book (Humphrey Wingate, Sam Houston Jones, and Venus) have not been checked against it, and the chapter's ledger of labour contracts follows the story's premise. -->

<!-- Revised by Claude (2026-12-24), keeping the old introduction's points: why data has to persist; memoization, which moved here from Chapter 2.9 (Decision 35); validating untrusted data; storing everything needed and converting both ways; storing code as data, and secure programming; and dumping images.  Corrected: memoization's benefit grows with how expensive a call is and how often it repeats, not "exponentially"; and saving an image is covered in Chapter 1.23, which is Extra Credit, so this chapter teaches the little it needs.  Libraries checked on 2026-12-24, all in the 2026-11-29 Quicklisp dist and loading on SBCL 2.6.11: cl-store, cl-prevalence and Postmodern, with PostgreSQL 16.  Exercises 2.13.1 to 2.13.19 are regular; 2.13.20 and 2.13.21 are Extra Credit, and build only on this chapter. -->

Every program that lets someone create or change data has to keep it somewhere when the program isn't running: in a file on their own computer, on a server, or in a database, from which it's loaded back into memory when it's needed.  Once a Lisp image exits, everything in it is gone.  *Persistent programming* is the paradigm that takes this seriously from the start, by deciding which of a program's values have to outlive it, and making storing and restoring them part of the design, not an afterthought.

That starts with thinking through every piece of data the program needs.  Imagine the program starting from nothing, with only what it saved last time: if everything it needs was stored, the user picks up where they left off; if something was missed, the result might be a lost preference, or a crash and corrupted data.  Data that's converted on its way out, such as a date written as text, has to be converted back on its way in, every time.  And data that comes back in from outside the program has to be validated before the program trusts it, because once it has left the program's memory, anyone may have changed it.  Validating all input is the start of *secure programming*: building software with safe practices from the beginning, rather than adding security features at the end.

Lisp offers more ways to persist than most languages.  Its printer and reader can write most data as text and read it back, and because code is data too, a program can store code as well, which is as dangerous as it is powerful, so stored code has to be validated before it's evaluated.  Libraries can store almost any object, including instances of your own classes, and a whole image can be saved and started again later, with everything that was in its memory, though that has its own caveats.  *Memoization*, keeping the results of expensive calls so that a repeated call can look its answer up, is a small, private kind of persistence, and pays off most when calls are expensive and repeated often.  *Object prevalence* keeps all of a program's data in memory and logs every change to disk.  And a relational database, PostgreSQL here, stores data where many programs can share it, queried with SQL, which Postmodern lets you write as Lisp.

The chapter's example is the ledger of the company that ships labourers to Venus in *Logic of Empire*, where Humphrey Wingate finds out what his contract means.  The chapter's language is called Audit, since questioning the company's books is what Wingate needed somebody to do.  It's a query form for stored objects, `find-records`, which compiles a query into ordinary Lisp over the records, and checks at macroexpansion time that every slot it names exists in the records' class.

This chapter contains:

* [Persistence](/book/2-13-01-persistence/)
* [Validating Input](/book/2-13-02-validating/)
* [Reading Data Safely](/book/2-13-03-reading-safely/)
* [Writing Data Readably](/book/2-13-04-writing-readably/)
* [Memoization](/book/2-13-05-memoization/)
* [Memoizing Any Function](/book/2-13-06-memoize/)
* [Memoization's Limits](/book/2-13-07-memo-limits/)
* [Storing Objects](/book/2-13-08-cl-store/)
* [What Can't Be Stored](/book/2-13-09-cannot-store/)
* [Storing Code](/book/2-13-10-storing-code/)
* [Saving the Image](/book/2-13-11-saving-image/)
* [Object Prevalence](/book/2-13-12-prevalence/)
* [Snapshots and Recovery](/book/2-13-13-snapshots/)
* [Relational Databases](/book/2-13-14-relational/)
* [S-SQL](/book/2-13-15-s-sql/)
* [Database Access Objects](/book/2-13-16-dao/)
* [Audit: A Language of Queries](/book/2-13-17-query-language/)
* [Checking Queries](/book/2-13-18-checking-queries/)
* [What Persistence Costs](/book/2-13-19-costs/)
* Extra Credit: [Documents in PostgreSQL](/book/2-13-20-documents/)
* Extra Credit: [Graphs in SQL](/book/2-13-21-graphs/)

<ul class="pager">
  <li class="previous"><a href="/book/2-12-21-debounce/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-13-01-persistence/">Next &raquo;</a><li>
</ul>
