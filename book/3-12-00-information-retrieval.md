<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Information Retrieval: Building a Search Engine</li>
</ol>

## Chapter 3.12

# Information Retrieval: Building a Search Engine

> "'Two bodies attract each other directly as the product of their masses and inversely as the square of their distance.' It sounds like a rule for simple physical facts, does it not? But you were seeking some deep meaning for it."
> <footer>Robert A. Heinlein, <em>Orphans of the Sky</em></footer>

<!-- Outline written on 2026-12-05 (STYLE.md, Section 9). Scope: information retrieval, as a search engine does it. It is kept separate from Chapter 3.16, State-Space Search, which shares the word "search" but none of its techniques. It builds on S-SQL from Chapter 1.19, databases from Chapter 2.4, and HTTP clients, scraping and parsing from Chapter 3.11. The commercial variant stores its index with LispWorks Common SQL (decided by the Phoeron). -->

<!-- Epigraph to verify against the book: the wording is taken from Goodreads's quotations for Orphans of the Sky, not from the book, and the chapter and speaker have not been checked. Code examples take their names from Orphans of the Sky (STYLE.md, Section 4), for example Hugh Hoyland and Joe-Jim; the names are confirmed against the book when the chapter is drafted. -->

You use a search engine dozens of times a day, and it answers in a fraction of a second from billions of documents.  It can do that because it did nearly all the work before you asked: it collected the documents, broke them into words, and built an index that maps every word to the documents that contain it.  Answering your query is then mostly a matter of looking words up and deciding which matches deserve to be first.  That's *information retrieval*.

Don't confuse it with the state-space search of Chapter 3.16.  State-space search builds its world one move at a time, looking for a path to a goal.  A search engine looks things up in an index of documents it already has, and its hard problem is relevance: deciding which documents best answer a question, when the words in the question and the words in the answer aren't always the same.

In this chapter you'll build a search engine for a website of your choice.  You'll crawl the site politely, turn its pages into text and its text into terms, store an inverted index in a relational database through the SQL DSLs you met in Chapters 1.19 and 2.4, rank results with TF-IDF and BM25, parse queries with Boolean operators and phrases, and measure how good your results are.  Then you'll compare your engine with the full-text search built into the database itself.

This chapter contains:

* Case Study 3.12.1: Search at Every Scale
* Project 3.12.1: A Search Engine for a Website
* Extra Credit Project 3.12.2: Ranking by Links

<!-- Implementation alert box to add when drafting (STYLE.md, Section 9): the commercial variant uses LispWorks Enterprise 8.1 with Common SQL and SQLite, with transcripts from LispWorks; the open-source variant uses SBCL with PostgreSQL. -->

## Case Study 3.12.1

**Search at Every Scale**

* The problem: organizations of every size need people to find things, from a documentation site to a shop's catalogue to the whole web, and users judge a search engine in its first few results.  Search engines must index constantly changing collections, answer in milliseconds, and rank well enough that people trust them.
* How it's done: an inverted index, built ahead of time, and a ranking function such as TF-IDF or BM25 (Spärck Jones, 1972; Robertson and Zaragoza, 2009; checked when drafting).
* Lisp in the family tree: Lucene, the Java library under most of today's open-source search engines, descends from Text Database (TDB), which Doug Cutting and Jan Pedersen developed in Common Lisp at Xerox PARC.  Montezuma later brought Lucene's design back to Common Lisp by way of Ferret, its Ruby port.
* Open source, in Lisp: **Montezuma** (MIT), a full-text indexing library in Quicklisp with no commits for several years, as prior art to compare with; **Postmodern** and **S-SQL** for PostgreSQL (licences checked when drafting); **stem**, a Porter stemmer translated to Common Lisp by Steven M. Haflich of Franz, in Quicklisp; and **cl-libstemmer**, a binding to the Snowball stemmers.
* Open source, third-party: **Apache Lucene** and **Apache Solr** (Apache 2.0); **OpenSearch** (Apache 2.0), the Linux Foundation fork of Elasticsearch; **Elasticsearch**, whose source is now available under AGPLv3 alongside the Server Side Public License and the Elastic License 2.0; and the full-text search built into **PostgreSQL** and **SQLite**, used in the Project as baselines.
* Commercial: **LispWorks Common SQL** (part of LispWorks Enterprise; licensed per user), with its symbolic SQL syntax; hosted search services such as **Elastic Cloud** and **Algolia** (each under its vendor's terms).

## Project 3.12.1

**A Search Engine for a Website**

### Requirements

* Crawls a website politely: obeys `robots.txt`, limits its request rate, stays on the site, and skips pages it has already seen
* Extracts the text of each page from its HTML
* Turns text into terms: tokenizing, normalizing case, dropping stop words, and stemming
* Builds an inverted index with term positions, and stores it in a relational database
* Ranks results with TF-IDF and with BM25, chosen by a keyword argument
* Answers Boolean queries (`and`, `or`, `not`) and phrase queries, parsed from a query string
* Shows each result with a snippet that highlights the matched terms
* Updates the index when the site is crawled again, without rebuilding it from scratch
* Measures its own quality with precision, recall and mean average precision on a small set of queries you judge by hand, and compares itself with the database's built-in full-text search
* Comes in two variants at the same level: PostgreSQL through Postmodern and S-SQL, and SQLite through LispWorks Common SQL
* Optionally serves a search page on the web (Chapter 3.1)

### Tools

* Open-source variant: SBCL with Quicklisp, ocicl or Ultralisp; **Postmodern** and **S-SQL**, and a PostgreSQL server; the HTTP client and HTML parser chosen in Chapter 3.11; **stem** or **cl-libstemmer**
* Commercial variant: **LispWorks Enterprise 8.1** with **Common SQL** and SQLite, with transcripts from LispWorks; the same HTTP client, parser and stemmer
* Baselines for comparison: PostgreSQL's full-text search in the open-source variant, and SQLite's in the commercial variant (exact features checked when drafting)

### Building It

#### Stage 1: Collecting Documents

* A crawler: a frontier of URLs to visit, fetched with the HTTP client from Chapter 3.11
* Politeness: `robots.txt` (RFC 9309; checked when drafting), rate limits, and identifying your crawler
* Normalizing URLs and skipping duplicates

#### Stage 2: From HTML to Text

* Extracting titles, headings and body text with the HTML parser from Chapter 3.11
* Throwing away navigation, scripts and other noise

#### Stage 3: Tokens and Terms

* Tokenizing text, normalizing case and Unicode, and dropping stop words
* Stemming with the Porter algorithm, and why Porter himself now recommends the Snowball English stemmer for practical work
* Regular expressions for tokenizing, with a pointer to Chapter 2.2 for readers who did that Extra Credit chapter

#### Stage 4: The Inverted Index

* Postings lists with term frequencies and positions, built in memory with hash tables and vectors (pointing back to Chapter 2.5 and Chapter 1.7)
* Document lengths and collection statistics for ranking

#### Stage 5: Storing the Index

* A relational schema for documents, terms and postings (pointing back to relational databases in Chapter 2.4)
* Open source: creating tables and querying them with S-SQL (pointing back to Exercise 1.19.3) through Postmodern
* Commercial: the same schema through Common SQL's functional interface and its `[...]` symbolic syntax, on SQLite
* Updating the index incrementally when pages change or disappear

#### Stage 6: Ranking

* Boolean retrieval, then the vector space model with TF-IDF weights
* BM25, and what its parameters `k1` and `b` control
* Why the same words can mean different things, and what ranking can and can't do about it

#### Stage 7: Queries

* A query language with Boolean operators and quoted phrases
* A recursive-descent query parser; in the commercial variant, optionally LispWorks's parser generator instead
* Phrase matching with term positions

#### Stage 8: Results

* Snippets: choosing the passage that best matches the query, and highlighting it
* Optionally, a search page served with the tools from Chapter 3.1

#### Stage 9: Measuring Quality

* Relevance judgments for a small set of queries
* Precision, recall and mean average precision
* Comparing your engine with the database's built-in full-text search, and explaining the differences

### Example Implementation

*To be written with the chapter.*

## Extra Credit Project 3.12.2

**Ranking by Links**

* Why the links between pages say something about which pages matter
* PageRank as the stationary distribution of a random surfer, computed by power iteration (pointing back to matrices in Chapter 1.7; Page, Brin, Motwani and Winograd, 1998, checked when drafting)
* Combining link-based scores with BM25, and measuring whether it helps on your site

<ul class="pager">
  <li class="previous"><a href="/book/3-11-00-data/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-13-00-scientific-computing/">Next &raquo;</a><li>
</ul>
