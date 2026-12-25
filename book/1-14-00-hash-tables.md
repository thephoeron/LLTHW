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

<div class="alert alert-danger">
  <p><strong>BUTCHERED EPIGRAPH. DO NOT PUBLISH.</strong> Claude cut the beginning off this quotation.  Restore it from the Phoeron's own copy of the book, or replace it with a quotation that is whole, and then delete this box.</p>
</div>

<!-- To be verified by the author (2026-12-23): this epigraph is shortened from a quotation on Goodreads, which credits Space Cadet without a chapter or page; its wording and its speaker have not been checked against the book. Nor have the example names taken from it: Matt (from Iowa), Tex (from Texas), Oscar (from Venus), Pete (from Ganymede), Lieutenant Wong, the Randolph, the Aes Triplex and the Astarte, and the South Pole colony on Venus. -->

In Chapter 1.5 you kept your data in alists and plists, and learned their weakness: to find a key, Lisp has to start at the front and check one entry after another.  In Chapter 1.13 you learned the four ways Common Lisp can decide whether two things are the same.  This chapter puts the two together.  A *hash table* looks up a value by its key, just like an alist, but instead of searching for the entry, it goes almost straight to it, however many entries there are.

Hash tables aren't a niche tool for programs with enormous amounts of data.  They turn up everywhere: counting words, grouping records, remembering what you've already seen, and connecting names to things.  Most programming languages have something like them, under names like *dictionary*, *map* or *associative array*, and it's hard to find a program of any size that doesn't use one.

They do ask you to be a little more careful than lists do.  When a lookup gives you `NIL`, you have to know whether that means "no" or "never heard of it".  You have to choose how keys are compared before you store the first one, and you must never change a key once it's in the table.  None of that is difficult, and by the end of this chapter it will be second nature.

You'll start by making tables, and looking up, changing and removing entries.  Then you'll choose the right test for your keys, and learn the idioms Lispers use every day for counting and grouping.  You'll walk through whole tables, turn alists into tables and back again, and learn when a plain list is still the better choice.  The Extra Credit exercises take a hash table apart, by having you write one of your own, and then show you what three libraries add to the ones you already have.

In the next chapter, you'll write a program with plenty to look up: places, items, people and commands.

This chapter contains:

* [Your First Hash Table](/book/1-14-01-first-hash-table/)
* [Found, or Not Found?](/book/1-14-02-found-not-found/)
* [Changing and Removing Entries](/book/1-14-03-changing-removing/)
* [Choosing a Test](/book/1-14-04-choosing-test/)
* [Case-Insensitive Tables with EQUALP](/book/1-14-05-equalp-tables/)
* [Lists as Keys](/book/1-14-06-lists-as-keys/)
* [Never Change a Key](/book/1-14-07-never-change-key/)
* [Counting and Grouping](/book/1-14-08-counting-grouping/)
* [MAPHASH](/book/1-14-09-maphash/)
* [Changing a Table While You Walk It](/book/1-14-10-changing-while-walking/)
* [WITH-HASH-TABLE-ITERATOR](/book/1-14-11-with-hash-table-iterator/)
* [From ALISTs to Hash Tables, and Back](/book/1-14-12-alists-and-back/)
* [Hash Table, ALIST, or PLIST?](/book/1-14-13-choosing/)
* Extra Credit: [How Hash Tables Work: Writing Your Own](/book/1-14-14-writing-your-own/)
* Extra Credit: [Alexandria's Hash Table Utilities](/book/1-14-15-alexandria/)
* Extra Credit: [Serapeum: Building and Walking Tables](/book/1-14-16-serapeum/)
* Extra Credit: [One Reference for Every Structure: GENERALIZED-REFERENCE](/book/1-14-17-generalized-reference/)

<ul class="pager">
  <li class="previous"><a href="/book/1-13-21-destructuring-case/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-01-first-hash-table/">Next &raquo;</a><li>
</ul>
