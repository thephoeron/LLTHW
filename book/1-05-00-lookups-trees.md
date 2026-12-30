<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Look-up Lists and Trees</li>
</ol>

## Chapter 1.5

# Look-up Lists and Trees

<!-- To be verified by the author (2026-12-30): the names taken from Farmer in the Sky, written from memory: William (Bill) Lerner, Peggy, Hank, Leda as a town on Ganymede, and Supra-New-York and Luna City on the route from Earth (Exercises 1.5.14 to 1.5.16). -->

> TODO(epigraph): <em>Farmer in the Sky</em>, Ch. 9, pp. 90-91, "I looked it up later".
> <footer>Robert A. Heinlein, <em>Farmer in the Sky</em></footer>

In addition to the typical lists you saw throughout the exercises of the previous chapter, Lisp also has a couple special types of look-up lists that have more structure than just position.  They are called Association Lists and Property Lists, or `alists` and `plists` for short.  They are typically used for data and not code, because they both consist of key--value pairs; but this is Lisp, after all, so there are packages where these special data lists are repurposed as code, and later on you'll see how to do similar things yourself if you ever need or want to.

If you have never come across the concept of key--value pair data structures before, they are straightforward to use and understand---all they do is pair a value you specify with a key, so that you can add them to a list and get the value back later by its key instead of having to remember where in the list you put the value.  The same idea of looking values up by key turns up again in many other kinds of structured data, such as hash tables, structures, classes and database tables, all of which we'll be covering in this book.

This chapter contains:

* [Lookups: ALISTs and PLISTs](/book/1-05-01-lookups/)
* [PLISTs](/book/1-05-02-plists/)
* [More PLISTs](/book/1-05-03-more-plists/)
* [Even More PLISTs](/book/1-05-04-even-more-plists/)
* [ALISTs](/book/1-05-05-alists/)
* [More ALISTs](/book/1-05-06-more-alists/)
* [Even More ALISTs](/book/1-05-07-even-more-alists/)
* [Efficiency, and Alternatives to ALISTs and PLISTs](/book/1-05-08-efficiency/)
* [Trees](/book/1-05-09-trees/)
* [More Trees](/book/1-05-10-more-trees/)
* [Binary Trees](/book/1-05-11-binary-trees/)
* [More Binary Trees](/book/1-05-12-more-binary-trees/)
* [Trees as Code](/book/1-05-13-trees-as-code/)
* [Graphs](/book/1-05-14-graphs/)
* [Paths Through Graphs](/book/1-05-15-paths/)
* [Acyclic Graphs](/book/1-05-16-acyclic-graphs/)
* Extra Credit: [Tries](/book/1-05-17-tries/)

<ul class="pager">
  <li class="previous"><a href="/book/1-04-20-more-quoting/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-05-01-lookups/">Next &raquo;</a><li>
</ul>
