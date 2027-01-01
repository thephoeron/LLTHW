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

<!-- Drafted by Claude (2027-01-01) from the outline approved in commit e4966b7.  Verified in the workspace, on Ubuntu 24.04 with SBCL 2.7.0, the 2026-12-26 Quicklisp dist, PostgreSQL 16.16 and pgvector 1.0.0: every stage of the Project and both Extra Credit Projects, replayed as an ordinary user against a snapshot of the project at the end of that stage, with every number in the transcripts drawn from a seed or from the dist, except for the recall of pgvector's HNSW index on Stage 5's points, which changed between replays (0.939, 0.947 and 0.951 at the default search width), since pgvector places each vector in its graph's layers at random.  Not run, and marked TODO(verify) where it matters: LispWorks and Common SQL; other Lisps; the claim that ocicl keeps no local index of systems.

Changes from the outline: the commands are `libraries-like` and `missing-from`, not `like`, which is the Lisp function that they call; the system is called pete, and the collection of every library's vector an atlas, since `space` is a Common Lisp symbol; projects' test systems are left out of the index, since their dependencies are on test frameworks, and FiveAM would otherwise be the second most popular library; the last Extra Credit Project makes its vectors from the words in a project's systems' names, not from its description, since descriptions are only in the downloaded releases, and downloading all of them is a great deal to ask of a reader; comparing with CLML needs SBCL started with a larger heap, and seeds CL-ISAAC's generator only for Pete's own points, since CLML draws its hyperplanes from `cl:random`, seeded through SBCL's `sb-ext:seed-random-state`; and the Example Implementation measured that pgvector's index, once the table is analysed, is quicker than the search in Lisp for a thousand libraries, not slower, as the outline expected, at 512 numbers as well as at 2,048; without an index, Lisp is quicker, and the pages say so.

Regular chapters it builds on: 1.27 (Exercises 1.27.12 and 1.27.13, vectors and the angles between them), 2.13 (Postmodern, and the query language of Exercises 2.13.17 and 2.13.18), 2.18 (chance and CL-ISAAC), and Chapter 3.10 (hit rates with Wilson's interval, held-out data, and paired comparisons with the bootstrap).  Chapters 3.12 and 3.22 build on it, for search by meaning and for handing a language model something to read. -->

<!-- Code examples take their names from The Door into Summer (STYLE.md, Section 4): Petronius the Arbiter, Dan Davis's cat, called Pete, who tries every door in winter, looking for the one that leads to summer, gives his name to the library, and his full name to the Example Implementation.  To be verified by the author: the cat's name, and the description of his search for the door, in the Project's first paragraph, against the novel. -->

You're using a library, and it doesn't quite do what you want.  What else is there?  You can't search for it by name, because you don't know its name.  You can't search for it by keyword either, because whoever wrote it described it in different words, or in none at all.  What you want to ask is *what's like this one?*, and none of the databases in Chapter 2.13 can answer that, because none of them knows what *like* means.

A *vector database* does, in one very particular sense.  Every record gets a *vector*, a list of numbers that places it in a space, where things that are alike are close together.  Then *what's like this one?* turns into *what's near here?*, which is geometry, and you already know how to measure an angle.  All of the difficulty has moved into two other questions: where the numbers come from, and how to find what's near without looking at everything.

In this chapter, you'll answer both, with data that's already on your computer.  Quicklisp keeps a list of every system that it knows about, and what each one depends on: thousands of decisions, by the people who write Lisp libraries, about which libraries belong together.  You'll turn it into a program that suggests libraries, find out whether it's any good, as Chapter 3.10 taught you to, and ask the same questions of PostgreSQL.

This chapter contains:

* Case Study: [Customers Who Bought This](/book/3-11-01-customers/)
* Project: [Libraries Like This One](/book/3-11-02-libraries-like-this-one/)
* Example Implementation: [Petronius the Arbiter](/book/3-11-03-petronius/)
* Extra Credit Project: [Smaller Numbers](/book/3-11-04-smaller-numbers/)
* Extra Credit Project: [What It Says About Itself](/book/3-11-05-what-it-says/)

<ul class="pager">
  <li class="previous"><a href="/book/3-10-04-resampling/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-11-01-customers/">Next &raquo;</a><li>
</ul>
