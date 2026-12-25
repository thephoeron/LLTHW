<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Vector Databases</li>
</ol>

## Chapter 2.20

# Vector Databases

> "A generation which ignores history has no past—and no future."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph, quoted from memory from Lazarus Long's notebooks, and the names taken from the book (Lazarus Long, Ira Weatheral, Minerva, Galahad, Ishtar, Hamadryad), have not been checked against it. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  Library support checked: the 2026-11-29 Quicklisp dist has no vector-database or approximate-nearest-neighbour library and no pgvector binding, so the chapter computes in plain Common Lisp and talks to pgvector through Postmodern's SQL, as Chapter 2.12 does.  Its transcripts use pgvector 0.6.0, from Ubuntu's postgresql-16-pgvector package, on PostgreSQL 16.  Exercises 2.20.1 to 2.20.18 are regular; 2.20.19 and 2.20.20 are Extra Credit, and build only on this chapter. -->

Every database in Chapter 2.12 answered questions of exact match: the record whose name is this, the rows whose date is after that.  A *vector database* answers a different question: which records are most *like* this one.  Each record carries a vector, a list of numbers that places it in a space of many dimensions, where things that are alike lie close together, and a query is a vector too; the answer is the records whose vectors are nearest to it.  The vectors can come from anywhere: hand-chosen features, measurements, or, as in Chapter 3.21, the *embeddings* that machine-learning models compute from text and images.

Lazarus Long's notebooks are the chapter's data.  Each entry gets a small vector, made by hand, of how much it's about each of a few topics, and the chapter searches them: first by measuring the distance to every entry, which is exact and slow, then in PostgreSQL with the pgvector extension, through Postmodern, then with indexes that find nearly the nearest entries much faster, by giving up a little accuracy.

The chapter's language is a `vector-query` form that states a nearest-neighbour query, its table, its vector column, its distance measure, filters and limit, and compiles it to SQL for pgvector at macroexpansion time, checking the measure, the clauses and the limit before anything is sent to the database.

This chapter contains:

* [Vector Databases](/book/2-20-01-vector-databases/)
* [Vectors as Data](/book/2-20-02-vectors-as-data/)
* [Distance](/book/2-20-03-distance/)
* [Similarity](/book/2-20-04-similarity/)
* [Nearest Neighbours by Brute Force](/book/2-20-05-brute-force/)
* [An In-Memory Store](/book/2-20-06-store/)
* [Filtering](/book/2-20-07-filtering/)
* [Vectors in PostgreSQL](/book/2-20-08-postgresql/)
* [Querying with pgvector](/book/2-20-09-querying/)
* [Why Approximate?](/book/2-20-10-approximate/)
* [Random Projections](/book/2-20-11-random-projections/)
* [A Navigable Small World](/book/2-20-12-small-world/)
* [Indexes in pgvector](/book/2-20-13-pg-indexes/)
* [Recall](/book/2-20-14-recall/)
* [A Language of Vector Queries](/book/2-20-15-language/)
* [Checking Vector Queries](/book/2-20-16-checking/)
* [Searching the Notebooks](/book/2-20-17-searching/)
* [What Vector Search Costs](/book/2-20-18-costs/)
* Extra Credit: [Quantization](/book/2-20-19-quantization/)
* Extra Credit: [Hybrid Search](/book/2-20-20-hybrid/)

<ul class="pager">
  <li class="previous"><a href="/book/2-19-20-real/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-20-01-vector-databases/">Next &raquo;</a><li>
</ul>
