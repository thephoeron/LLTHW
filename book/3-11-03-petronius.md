<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">Petronius the Arbiter</li>
</ol>

## Example Implementation 3.11.3

# Petronius the Arbiter

<!-- Figures measured on 2027-01-01, on Ubuntu 24.04 with SBCL 2.7.0, the 2026-12-26 Quicklisp dist, PostgreSQL 16.16 and pgvector 1.0.0, as an ordinary user, with the finished project from the last Extra Credit Project, by a script of Claude's kept outside the book; each time is the best of five runs of a few hundred calls each, and the graph's build time is a single run.  The hit rates are the ones in the transcripts of Stage 4 and the Extra Credit Projects, each from a seed; the lines were counted with wc, and include comments and documentation.  On the same computer, the time for pgvector's index on the libraries was 5.9 milliseconds, the same as with no index, until the table was analysed, and 0.5 milliseconds after; why PostgreSQL's plan for the query with its parameter changed wasn't looked into, TODO(verify). -->

Pete's full name, Petronius the Arbiter, comes from the Roman courtier whom Nero trusted as his judge of taste, which suits a program whose job is to say what goes with what.  The finished project is about 1,130 lines of Lisp, with 250 more of tests, in layers, each of which depends only on the ones below:

* **The index,** `src/index.lisp`, about 90 lines: Quicklisp's `systems.txt` read into projects, with their dependencies and users, and without their tests.
* **Vectors,** `src/vectors.lisp`, about 150 lines: cosines, random signatures from CL-ISAAC, and the atlas, with a vector for each library, the sums that it's made from, and the projects that made it.
* **Searching,** `src/nearest.lisp`, `src/approximate.lisp` and `src/clml.lisp`, about 240 lines: the nearest ten, with filters, before or after; random hyperplanes, the graph, recall with an interval, and CLML's hashing for comparison, in a system of its own.
* **Judging,** `src/evaluate.lisp`, about 90 lines: three-way splits, hidden dependencies, the popularity baseline, hit rates with Wilson's interval, paired differences with the bootstrap, and tuning.
* **The database,** `src/database.lisp` and `src/query.lisp`, about 210 lines, in a system of their own: storing an atlas or points in pgvector, the index and its recall, and `vector-query`.
* **Keeping up,** `src/update.lisp`, about 115 lines: bringing an atlas up to date with a new index, and the two commands.
* **The Extra Credit Projects,** `src/smaller.lisp` and `src/names.lisp`, about 160 lines: octets, bits and reranking; and vectors from names, with reciprocal rank fusion.

Every function that uses chance takes a seed, and nothing prints except the commands' messages, so every measurement in the Project can be repeated exactly, in a loop, on another split.

### How Good It Is

Hit rates at ten, on the 191 hidden dependencies of Stage 4's test set, which no tuning saw; each difference is paired with the chosen recommender's, case by case, with a bootstrap interval.

| Recommender | Hit rate | Difference from the chosen one |
|---|---|---|
| The ten most popular libraries | 35.6% (29.2% to 42.6%) | −17.3 points (−25.1 to −9.4) |
| **Chosen: 2,048 numbers, every project counting the same, boost 0.02** | **52.9% (45.8% to 59.8%)** | — |
| The same, in octets | 52.9% | 0 |
| The same, in bits | 47.1% | −5.8 points (−9.4 to −2.6) |
| Bits, then the best 100 reranked with the full vectors | 52.4% | −0.5 points (−1.6 to 0) |
| Names alone | 6.8% | — |
| Use and names, joined by rank, equally | 41.9% | −11.0 points (−16.8 to −5.2) |

On the tuning set, where the settings were chosen, 128 numbers with no boost scored 20.9%, and the best eight settings were between 42.9% and 50.3%: 2,048 numbers beat 512, every project counting the same beat the square root's damping, and a boost of 0.02 beat none.  On five other random splits, the chosen settings scored between 50% and 58%, and popularity between 32% and 38%.

### What It Costs

| What | How long it takes |
|---|---|
| Reading the index, 2,445 projects | 13.5 ms |
| Making an atlas of 512 numbers a library | 23 ms |
| Making an atlas of 2,048 | 71 ms, and 18 MB of the heap |
| The nearest ten, in Lisp, of 1,075 vectors of 512 | 0.35 ms |
| The same in PostgreSQL, exactly, and with an HNSW index | 5.8 ms and 0.49 ms |
| The nearest ten, in Lisp, of 1,075 vectors of 2,048 | 1.26 ms |
| The same in PostgreSQL, as `halfvec`, exactly, and with an index | 6.7 ms and 0.62 ms |
| Stage 5's 20,000 points of 128: exact, in Lisp | 1.8 ms |
| Random hyperplanes, 8 tables of 8: to build, and to search | 111 ms and 0.30 ms |
| The graph, 16 links, searching 32 wide: to build, and to search | 6.2 s and 0.17 ms |
| PostgreSQL, exactly | 3.7 ms |
| PostgreSQL's index, with its defaults: to build, and to search | 1.5 s and 0.31 ms, finding all of the true ten |

The outline of this chapter expected the list in memory to beat the trip to the database, for a thousand libraries, and it doesn't, once the database has an index: PostgreSQL answers in half a millisecond, with the trip, where measuring all 1,075 vectors in Lisp takes from a third of a millisecond to more than one, depending on their length.  Without the index, the database is two to seventeen times slower than Lisp, since it reads every row from its pages, where Lisp's vectors are already in memory, as arrays of single floats.  And the index only helped once PostgreSQL had analysed the table: before that, the same query, with the library's name as its parameter, took as long as without it.  So run `analyze` after loading a table, or leave enough time for PostgreSQL's autovacuum to do it, before measuring anything.

The graph in Lisp is the slowest thing to build, since each point searches the graph so far, in Lisp that declares its types only in `dot` and `add-into`, and pgvector's, in C, is four times quicker; searching it is as quick as pgvector's.  For the 20,000 points, with its defaults, pgvector's index found every one of the true ten nearest for every query; Stage 6's smaller index, with 8 links built 16 wide, is what it took to make it miss.

### Suggestions for Improving It

* **Better signatures.**  Random ±1 signatures are the simplest kind; sparse ones, with most numbers zero and a few ±1, are what random indexing usually uses, and make the sums quicker to update.  More usefully, a project's signature could be weighted by how unusual its dependencies are, as the names in the last Extra Credit Project are weighted, so that depending on Alexandria says less than depending on something rare.
* **Complements and substitutes.**  Co-use finds libraries that go together; it never finds the other JSON library.  Two libraries that are used *with the same things* but *not with each other* are probably substitutes, and the second-order similarity, of their neighbours' lists, would find them.
* **The graph, properly.**  The graph here has one layer and never removes a link; HNSW's layers, and its rule for choosing links that point in different directions, would make it quicker to build and better at finding the true ten, and Malkov and Yashunin's paper describes both.
* **Common SQL.**  The commercial variant of Stages 6 and 7, with LispWorks Enterprise, would send the same SQL through `sql:query`; `vector-query` would need only a different expansion, with the rest of the macro unchanged, TODO(verify).
* **A real old dist.**  Stage 8 simulates an old dist by leaving projects out; Quicklisp can install any of its previous dists, and updating from one to the next, with the projects whose dependencies really changed, would be a better test.

<ul class="pager">
  <li class="previous"><a href="/book/3-11-02-libraries-like-this-one/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-11-04-smaller-numbers/">Next &raquo;</a><li>
</ul>
