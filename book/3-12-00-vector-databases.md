<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Vector Databases</li>
</ol>

## Chapter 3.12

# Vector Databases

**Revision Note:** *Moved from Part Two (Decision 42, 2026-12-25), where it was Chapter 2.20. Its exercises are finished, and kept here as they were written, as the source for the Case Study, Project and Example Implementation that will replace them when this chapter is recast in Phase 4 (STYLE.md, Section 9).*

> "A generation which ignores history has no past—and no future."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph, quoted from memory from Lazarus Long's notebooks, and the names taken from the book (Lazarus Long, Ira Weatheral, Minerva, Galahad, Ishtar, Hamadryad), have not been checked against it. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  Library support checked: the 2026-11-29 Quicklisp dist has no vector-database or approximate-nearest-neighbour library and no pgvector binding, so the chapter computes in plain Common Lisp and talks to pgvector through Postmodern's SQL, as Chapter 2.13 does.  Its transcripts use pgvector 0.6.0, from Ubuntu's postgresql-16-pgvector package, on PostgreSQL 16.  Exercises 3.12.1 to 3.12.18 are regular; 3.12.19 and 3.12.20 are Extra Credit, and build only on this chapter. -->

Every database in Chapter 2.13 answered questions of exact match: the record whose name is this, the rows whose date is after that.  A *vector database* answers a different question: which records are most *like* this one.  Each record carries a vector, a list of numbers that places it in a space of many dimensions, where things that are alike lie close together, and a query is a vector too; the answer is the records whose vectors are nearest to it.  The vectors can come from anywhere: hand-chosen features, measurements, or, as in Chapter 3.22, the *embeddings* that machine-learning models compute from text and images.

Lazarus Long's notebooks are the chapter's data.  Each entry gets a small vector, made by hand, of how much it's about each of a few topics, and the chapter searches them: first by measuring the distance to every entry, which is exact and slow, then in PostgreSQL with the pgvector extension, through Postmodern, then with indexes that find nearly the nearest entries much faster, by giving up a little accuracy.

The chapter's language is a `vector-query` form that states a nearest-neighbour query, its table, its vector column, its distance measure, filters and limit, and compiles it to SQL for pgvector at macroexpansion time, checking the measure, the clauses and the limit before anything is sent to the database.

This chapter contains:

* [Vector Databases](/book/3-12-01-vector-databases/)
* [Vectors as Data](/book/3-12-02-vectors-as-data/)
* [Distance](/book/3-12-03-distance/)
* [Similarity](/book/3-12-04-similarity/)
* [Nearest Neighbours by Brute Force](/book/3-12-05-brute-force/)
* [An In-Memory Store](/book/3-12-06-store/)
* [Filtering](/book/3-12-07-filtering/)
* [Vectors in PostgreSQL](/book/3-12-08-postgresql/)
* [Querying with pgvector](/book/3-12-09-querying/)
* [Why Approximate?](/book/3-12-10-approximate/)
* [Random Projections](/book/3-12-11-random-projections/)
* [A Navigable Small World](/book/3-12-12-small-world/)
* [Indexes in pgvector](/book/3-12-13-pg-indexes/)
* [Recall](/book/3-12-14-recall/)
* [A Language of Vector Queries](/book/3-12-15-language/)
* [Checking Vector Queries](/book/3-12-16-checking/)
* [Searching the Notebooks](/book/3-12-17-searching/)
* [What Vector Search Costs](/book/3-12-18-costs/)
* Extra Credit: [Quantization](/book/3-12-19-quantization/)
* Extra Credit: [Hybrid Search](/book/3-12-20-hybrid/)

<ul class="pager">
  <li class="previous"><a href="/book/3-11-00-data/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-12-01-vector-databases/">Next &raquo;</a><li>
</ul>
