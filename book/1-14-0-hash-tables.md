<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-23):</strong> Chapter 1.14 has been written as one file per exercise, starting at <code>1-14-00-hash-tables.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Hash Tables</li>
</ol>

## Chapter 1.14

# Hash Tables

> "...you expect moral problems to have nice, neat, black-and-white answers."
> <footer>Robert A. Heinlein, <em>Space Cadet</em></footer>

<!-- To be verified by the author (2026-12-23): this epigraph is shortened from a quotation on Goodreads, which credits Space Cadet without a chapter or page. Its wording, its speaker and the names taken from the book (Matt, Tex, Oscar) have not been checked against the book. -->

<!-- Outline written on 2026-12-23 (Decision 36). Rules for this chapter: it comes before Mapping and Looping (1.16), so the examples walk a table only with maphash and with-hash-table-iterator; loop's hash-table clauses go in 1.16 and Iterate's driver in 1.17. Memoization with hash tables stays in 2.12, as Exercise 1.11.12 promises. -->

In Chapter 1.5 you kept your data in alists and plists, and learned their weakness: to find a key, Lisp has to start at the front and check one entry after another.  In Chapter 1.13 you learned the four ways Common Lisp can decide whether two keys are the same.  This chapter puts the two together.  A *hash table* looks a value up by its key, like an alist, but goes almost straight to the entry instead of searching for it, however many entries there are.

*To be expanded when the chapter is drafted: what readers will be able to do afterwards, and that the text adventure in Chapter 1.15 is their first chance to use it.*

This chapter will contain exercises on:

* Your First Hash Table
* Found, or Not Found?
* Changing and Removing Entries
* Choosing a Test
* Case-Insensitive Tables with `EQUALP`
* Lists as Keys
* Never Change a Key
* Counting and Grouping
* `MAPHASH`
* Changing a Table While You Walk It
* `WITH-HASH-TABLE-ITERATOR`
* From ALISTs to Hash Tables, and Back
* Hash Table, ALIST, or PLIST?

Extra Credit exercises on:

* How Hash Tables Work: Writing Your Own
* Alexandria's Hash Table Utilities
* Serapeum: Building and Walking Tables
* One Reference for Every Structure: GENERALIZED-REFERENCE

## Exercise 1.14.1

**Your First Hash Table**

`make-hash-table`, `gethash`, and adding entries with `setf` of `gethash`, pointing back to `setf` and places in Exercise 1.8.12.  The argument order---key first, then table---next to `assoc` and `getf`.  A hash table has no literal syntax you can type in, and how it prints depends on the implementation.

## Exercise 1.14.2

**Found, or Not Found?**

`gethash` returns two values: the value, and whether the key was present.  Why the second one matters: a key whose value is `NIL`, and a key that isn't there, look the same without it.  `multiple-value-bind`, introduced here because no earlier exercise uses it.  The optional default, and that supplying one doesn't add an entry.

## Exercise 1.14.3

**Changing and Removing Entries**

Setting a key again replaces its value, unlike the hidden second `:sky` entry in the alist of Exercise 1.5.8; `remhash` and its generalized boolean; `clrhash`; `hash-table-count`.

## Exercise 1.14.4

**Choosing a Test**

The `:test` argument takes one of the four predicates of Chapter 1.13, and `eql` is the default.  The classic mistake: string keys in an `eql` table, which are never found again.  Fixing it with `equal`; `hash-table-test`.

## Exercise 1.14.5

**Case-Insensitive Tables with EQUALP**

String keys that match whatever their case, and the price: `3` and `3.0` become the same key, too.  `string-equal` isn't one of the tests the Standard allows, though some implementations let you add your own.

## Exercise 1.14.6

**Lists as Keys**

An `equal` table whose keys are lists, such as a pair of coordinates or a name and a rank, to look a value up by two things at once.

## Exercise 1.14.7

**Never Change a Key**

What goes wrong when a list or string is modified while it's a key: the Standard leaves the consequences unspecified, so the exercise explains it in prose rather than showing one implementation's result.  Copying a key before storing it, pointing back to shared structure in Exercise 1.4.18.

## Exercise 1.14.8

**Counting and Grouping**

The two idioms you'll use most: `(incf (gethash key table 0))` to count, and `(push item (gethash key table))` to group, pointing back to `incf` in Exercise 1.8.13 and `push` in Exercise 1.4.10.

## Exercise 1.14.9

**MAPHASH**

Calling a function on every key and value; `maphash` always returns `NIL`, so collect results in a variable the function closes over, as in Chapter 1.10.  The Standard promises no order, so sort the keys when the order matters: `sort`, introduced here because no earlier exercise uses it, and why it can destroy the list you give it.

## Exercise 1.14.10

**Changing a Table While You Walk It**

The only two changes that are safe during `maphash`: giving the current entry a new value, and removing the current entry.  Collecting the keys first when you need to do anything else.

## Exercise 1.14.11

**WITH-HASH-TABLE-ITERATOR**

Asking for one entry at a time, and stopping early, with a recursive helper like those in Chapter 1.11, since `loop` comes later; the three values each call returns.  When `maphash` is simpler, which is most of the time.

## Exercise 1.14.12

**From ALISTs to Hash Tables, and Back**

A function for each direction, and what is lost on the way: the order of the entries, and the hidden duplicates.  Comparing two tables with `equalp`, which looks inside them, where `equal` doesn't.

## Exercise 1.14.13

**Hash Table, ALIST, or PLIST?**

How to choose, picking up from Exercise 1.5.8: the number of entries, whether order matters, whether you need to type the data in or print it, and whether several versions share structure.  The same lookup timed in a long alist and in a hash table; your times will be different.  `:size` as a hint.

## Extra Credit Exercise 1.14.14

**How Hash Tables Work: Writing Your Own**

A small hash table built from what you already know: a vector of buckets from Chapter 1.7, each an alist from Chapter 1.5, with `sxhash` and `mod` choosing the bucket.  What a collision is, and why the table has to grow.

## Extra Credit Exercise 1.14.15

**Alexandria's Hash Table Utilities**

`alist-hash-table`, `hash-table-alist`, `hash-table-keys`, `hash-table-values` and `ensure-gethash`, compared with the versions you wrote in Exercise 1.14.12, with Alexandria loaded as in Exercise 1.12.17.

## Extra Credit Exercise 1.14.16

**Serapeum: Building and Walking Tables**

`dict`, a constructor that takes keys and values together and uses `equal` by default; `href` and `@` for reaching into tables inside tables, and changing them with `setf`; `href-default` when a table along the way might be missing; `pophash`, `merge-tables` and `do-hash-table`.

## Extra Credit Exercise 1.14.17

**One Reference for Every Structure: GENERALIZED-REFERENCE**

`ref` and `$`, which look a key up the same way in a hash table, an alist, a plist or a vector, and through any mixture of them; how it reports a missing key with `:not-found`, next to `gethash`'s second value.  It only reads, so change a table with `gethash` or `href`.

<ul class="pager">
  <li class="previous"><a href="/book/1-13-21-destructuring-case/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-15-00-text-adventure/">Next &raquo;</a><li>
</ul>
