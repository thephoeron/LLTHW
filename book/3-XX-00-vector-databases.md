<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> The old outline of Vector Databases, a chapter of exercises, replaced by the Case Study and Project outline in <code>3-11-00-vector-databases.md</code>. Its exercises are in <code>3-XX-01-vector-databases.md</code> to <code>3-XX-20-hybrid.md</code>. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Vector Databases</li>
</ol>

## Chapter 3.11

# Vector Databases

> "A generation which ignores history has no past—and no future."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph, quoted from memory from Lazarus Long's notebooks, and the names taken from the book (Lazarus Long, Ira Weatheral, Minerva, Galahad, Ishtar, Hamadryad), have not been checked against it. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  Library support checked: the 2026-11-29 Quicklisp dist has no vector-database or approximate-nearest-neighbour library and no pgvector binding, so the chapter computes in plain Common Lisp and talks to pgvector through Postmodern's SQL, as Chapter 2.13 does.  Its transcripts use pgvector 0.6.0, from Ubuntu's postgresql-16-pgvector package, on PostgreSQL 16.  Exercises 3.11.1 to 3.11.18 are regular; 3.11.19 and 3.11.20 are Extra Credit, and build only on this chapter. -->

Every database in Chapter 2.13 answered questions of exact match: the record whose name is this, the rows whose date is after that.  A *vector database* answers a different question: which records are most *like* this one.  Each record carries a vector, a list of numbers that places it in a space of many dimensions, where things that are alike lie close together, and a query is a vector too; the answer is the records whose vectors are nearest to it.  The vectors can come from anywhere: hand-chosen features, measurements, or, as in Chapter 3.22, the *embeddings* that machine-learning models compute from text and images.

Lazarus Long's notebooks are the chapter's data.  Each entry gets a small vector, made by hand, of how much it's about each of a few topics, and the chapter searches them: first by measuring the distance to every entry, which is exact and slow, then in PostgreSQL with the pgvector extension, through Postmodern, then with indexes that find nearly the nearest entries much faster, by giving up a little accuracy.

The chapter's language is a `vector-query` form that states a nearest-neighbour query, its table, its vector column, its distance measure, filters and limit, and compiles it to SQL for pgvector at macroexpansion time, checking the measure, the clauses and the limit before anything is sent to the database.

This chapter will cover:

* Vectors as a data type in general-purpose databases, and dedicated vector databases
* Distance and similarity measures, building on the linear algebra of Chapter 1.27
* Nearest-neighbour search by brute force, and with filters
* Storing vectors and running nearest-neighbour queries with pgvector through Postmodern, building on Chapter 2.13
* Approximate nearest-neighbour indexes: random projections, navigable small-world graphs, and pgvector's HNSW and IVFFlat
* Measuring recall
* Small hand-made vectors, since embeddings come in Chapter 3.22; Chapters 3.12 and 3.22 point back here
* A small DSL for vector queries, with checks at macroexpansion time

## Exercise 3.11.1

**Vector Databases**

Questions of likeness instead of exact match, and how vectors answer them.

## Exercise 3.11.2

**Vectors as Data**

Describing Lazarus Long's notebook entries with hand-made vectors of topics.

## Exercise 3.11.3

**Distance**

Euclidean and Manhattan distance between vectors.

## Exercise 3.11.4

**Similarity**

The dot product, cosine similarity, and normalizing vectors.

## Exercise 3.11.5

**Nearest Neighbours by Brute Force**

Measuring the distance to every vector, and keeping the k nearest.

## Exercise 3.11.6

**An In-Memory Store**

A class for vectors with their records, and searching it.

## Exercise 3.11.7

**Filtering**

Nearest neighbours among only the records that pass a test.

## Exercise 3.11.8

**Vectors in PostgreSQL**

The pgvector extension, the `vector` type, and storing vectors through Postmodern.

## Exercise 3.11.9

**Querying with pgvector**

Distance operators, ordering by distance, and limits.

## Exercise 3.11.10

**Why Approximate?**

The curse of dimensionality, and why exact indexes stop helping.

## Exercise 3.11.11

**Random Projections**

Locality-sensitive hashing: buckets of vectors that are probably near each other.

## Exercise 3.11.12

**A Navigable Small World**

A graph of near neighbours, searched greedily.

## Exercise 3.11.13

**Indexes in pgvector**

HNSW and IVFFlat indexes, and seeing PostgreSQL use them.

## Exercise 3.11.14

**Recall**

Measuring how many of the true nearest neighbours an approximate search finds.

## Exercise 3.11.15

**A Language of Vector Queries**

The `vector-query` form: a nearest-neighbour query compiled to SQL at macroexpansion time.

## Exercise 3.11.16

**Checking Vector Queries**

Refusing unknown measures, clauses and limits, and vectors of the wrong length, at macroexpansion time.

## Exercise 3.11.17

**Searching the Notebooks**

Finding the entries most like a new saying, in memory and in PostgreSQL.

## Exercise 3.11.18

**What Vector Search Costs**

Brute force against indexes: time, memory and recall.

## Extra Credit Exercise 3.11.19

**Quantization**

Storing vectors in fewer bits, and what it does to distances.

## Extra Credit Exercise 3.11.20

**Hybrid Search**

Combining similarity with keyword matches in one ranking.

<ul class="pager">
  <li class="previous"><a href="/book/3-10-00-data/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-12-00-information-retrieval/">Next &raquo;</a><li>
</ul>
