<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> This was Exercise 3.11.13 of Vector Databases, before the chapter was recast as a Case Study and Project (<code>3-11-00-vector-databases.md</code>), where its material goes to Stage 6. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">Indexes in pgvector</li>
</ol>

## Exercise 3.11.13

# Indexes in pgvector


pgvector offers two kinds of approximate index.  *HNSW*, a hierarchical navigable small world, is the graph of the last exercise with layers above it; it's built with `create index ... using hnsw`, and two settings, `m`, the number of links per node, and `ef_construction`, the beam width used while building.  *IVFFlat*, an *inverted file* index, divides the vectors into `lists` clusters around centres found from the data, and a query searches only the vectors of the clusters nearest it; it's faster to build, and must be built after the table has data, since it learns its clusters from them.

Each index is built for one distance, named by an *operator class*: `vector_l2_ops` for Euclidean, `vector_cosine_ops` for cosine, and `vector_ip_ops` for inner product; a query whose `order by` uses a different operator won't use the index.  PostgreSQL's planner decides whether an index is worth using, and for a table of twelve rows, it won't bother; turning sequential scans off, for one session, with `set enable_seqscan = off`, makes it show what it would do on a larger table.  `explain` shows the plan without running the query.

### In the REPL

```lisp
(ql:quickload "postmodern" :silent t)

(load "vectors.lisp")

(postmodern:connect-toplevel "notebooks" "you" "secret" "localhost")

(postmodern:query "drop index if exists entries_topics_hnsw")

(postmodern:query "create index entries_topics_hnsw on entries using hnsw (topics vector_l2_ops) with (m = 8, ef_construction = 32)")

(defparameter *query* (pg-vector (make-topic-vector 0.1 0.2 0.7 0.5 0)))

(mapcar #'first (postmodern:query "explain select name from entries order by topics <-> $1::vector limit 3" *query*))

(postmodern:query "set enable_seqscan = off")

(mapcar #'first (postmodern:query "explain select name from entries order by topics <-> $1::vector limit 3" *query*))

(postmodern:query "select name from entries order by topics <-> $1::vector limit 3" *query*)

(mapcar #'first (postmodern:query "explain select name from entries order by topics <=> $1::vector limit 3" *query*))

(postmodern:query "set enable_seqscan = on")

(postmodern:query "drop index entries_topics_hnsw")

(postmodern:disconnect-toplevel)
```

### What You Should See

```lisp
* (ql:quickload "postmodern" :silent t)
("postmodern")

* (load "vectors.lisp")
T

* (postmodern:connect-toplevel "notebooks" "you" "secret" "localhost")

* (postmodern:query "drop index if exists entries_topics_hnsw")
NIL

* (postmodern:query "create index entries_topics_hnsw on entries using hnsw (topics vector_l2_ops) with (m = 8, ef_construction = 32)")
NIL

* (defparameter *query* (pg-vector (make-topic-vector 0.1 0.2 0.7 0.5 0)))
*QUERY*

* (mapcar #'first (postmodern:query "explain select name from entries order by topics <-> $1::vector limit 3" *query*))
("Limit  (cost=1.31..1.31 rows=3 width=40)"
 "  ->  Sort  (cost=1.31..1.34 rows=12 width=40)"
 "        Sort Key: ((topics <-> '[0.1,0.2,0.7,0.5,0]'::vector))"
 "        ->  Seq Scan on entries  (cost=0.00..1.15 rows=12 width=40)")

* (postmodern:query "set enable_seqscan = off")
NIL

* (mapcar #'first (postmodern:query "explain select name from entries order by topics <-> $1::vector limit 3" *query*))
("Limit  (cost=8.09..9.13 rows=3 width=40)"
 "  ->  Index Scan using entries_topics_hnsw on entries  (cost=8.09..12.24 rows=12 width=40)"
 "        Order By: (topics <-> '[0.1,0.2,0.7,0.5,0]'::vector)")

* (postmodern:query "select name from entries order by topics <-> $1::vector limit 3" *query*)
(("wars") ("courage") ("specialists"))
3

* (mapcar #'first (postmodern:query "explain select name from entries order by topics <=> $1::vector limit 3" *query*))
("Limit  (cost=10000000001.31..10000000001.31 rows=3 width=40)"
 "  ->  Sort  (cost=10000000001.31..10000000001.34 rows=12 width=40)"
 "        Sort Key: ((topics <=> '[0.1,0.2,0.7,0.5,0]'::vector))"
 "        ->  Seq Scan on entries  (cost=10000000000.00..10000000001.15 rows=12 width=40)"
 "JIT:" "  Functions: 3"
 "  Options: Inlining true, Optimization true, Expressions true, Deforming true")

* (postmodern:query "set enable_seqscan = on")
NIL

* (postmodern:query "drop index entries_topics_hnsw")
NIL

* (postmodern:disconnect-toplevel)
NIL
```

With sequential scans allowed, the planner reads all twelve rows and sorts them, which for twelve is fastest.  With them turned off, the plan for the Euclidean query is a scan of the HNSW index, in order of distance, cut off by the `limit`, and the query returns the same three entries as before.  The cosine query can't use an index built for Euclidean distance, and the planner falls back to reading the table, because there's no other way, even with sequential scans discouraged.

The index is dropped at the end, so that the exercises after this one start from the plain table.  On a real collection, the HNSW index would stay, and the planner would use it on its own, once the table was large enough; pgvector's `hnsw.ef_search` setting, the width of the search beam, trades speed for recall at query time, as `ef` did in the last exercise.

<ul class="pager">
  <li class="previous"><a href="/book/3-XX-12-small-world/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-XX-14-recall/">Next &raquo;</a><li>
</ul>
