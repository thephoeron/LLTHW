<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> This was Exercise 3.11.9 of Vector Databases, before the chapter was recast as a Case Study and Project (<code>3-11-00-vector-databases.md</code>), where its material goes to Stage 6. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">Querying with pgvector</li>
</ol>

## Exercise 3.11.9

# Querying with pgvector


pgvector adds three distance operators, each a function of two vectors: `<->` for Euclidean distance, `<=>` for cosine distance, and `<#>` for the *negative* inner product, the dot product with its sign flipped, so that, like the other two, smaller means nearer.  A nearest-neighbour query in SQL is an ordinary `select` that orders by the distance to a query vector and takes the first k rows with `limit`, and an ordinary `where` filters the rows first.  Without an index, PostgreSQL computes every row's distance, which is the brute-force search of Exercise 3.11.5, done inside the database.

Version 0.7 of pgvector added a Manhattan-distance operator, `<+>`, and more; the version here, 0.6.0, from Ubuntu's package, has the three.

### In the REPL

```lisp
(ql:quickload "postmodern" :silent t)

(load "vectors.lisp")

(postmodern:connect-toplevel "notebooks" "you" "secret" "localhost")

(defparameter *query* (pg-vector (make-topic-vector 0.1 0.2 0.7 0.5 0)))

(postmodern:query "select name, round((topics <-> $1::vector)::numeric, 3)::float8 from entries order by topics <-> $1::vector limit 3" *query*)

(postmodern:query "select name, round((topics <=> $1::vector)::numeric, 3)::float8 from entries order by topics <=> $1::vector limit 3" *query*)

(postmodern:query "select name, round((topics <#> $1::vector)::numeric, 3)::float8 from entries order by topics <#> $1::vector limit 3" *query*)

(postmodern:query "select name from entries where name in ('debts', 'bargains', 'taxes') order by topics <-> $1::vector limit 3" *query*)

(mapcar (lambda (pair) (string-downcase (entry-name (car pair))))
        (nearest (make-topic-vector 0.1 0.2 0.7 0.5 0) *entries* 3 :key #'entry-vector))

(postmodern:disconnect-toplevel)
```

### What You Should See

```lisp
* (ql:quickload "postmodern" :silent t)
("postmodern")

* (load "vectors.lisp")
T

* (postmodern:connect-toplevel "notebooks" "you" "secret" "localhost")

* (defparameter *query* (pg-vector (make-topic-vector 0.1 0.2 0.7 0.5 0)))
*QUERY*

* (postmodern:query "select name, round((topics <-> $1::vector)::numeric, 3)::float8 from entries order by topics <-> $1::vector limit 3" *query*)
(("wars" 0.265d0) ("courage" 0.361d0) ("specialists" 0.424d0))
3

* (postmodern:query "select name, round((topics <=> $1::vector)::numeric, 3)::float8 from entries order by topics <=> $1::vector limit 3" *query*)
(("wars" 0.008d0) ("courage" 0.081d0) ("specialists" 0.087d0))
3

* (postmodern:query "select name, round((topics <#> $1::vector)::numeric, 3)::float8 from entries order by topics <#> $1::vector limit 3" *query*)
(("wars" -0.99d0) ("courage" -0.74d0) ("history" -0.68d0))
3

* (postmodern:query "select name from entries where name in ('debts', 'bargains', 'taxes') order by topics <-> $1::vector limit 3" *query*)
(("taxes") ("debts") ("bargains"))
3

* (mapcar (lambda (pair) (string-downcase (entry-name (car pair))))
          (nearest (make-topic-vector 0.1 0.2 0.7 0.5 0) *entries* 3 :key #'entry-vector))
("wars" "courage" "specialists")

* (postmodern:disconnect-toplevel)
NIL
```

The Euclidean search found the same three entries as the Lisp search of Exercise 3.11.5, in the same order, which the last form confirms; the cosine search ranked them the same way, with the much smaller cosine distances, as it did there.  The inner product favours long vectors as well as well-aimed ones, so it finds entries that are strongly about the query's topics, which is what it's for when vectors are normalized, and a surprise when they aren't.  The `where` clause limited the search to the money entries first.

The distances are rounded in the SQL, with `round` on a `numeric`, and cast back to `float8`, so that Postmodern returns them as floats rather than exact rationals; pgvector computes them as double-precision numbers.  The query vector is sent once, as `$1`, and used twice, in the `select` and the `order by`, which PostgreSQL computes once per row.

<ul class="pager">
  <li class="previous"><a href="/book/3-XX-08-postgresql/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-XX-10-approximate/">Next &raquo;</a><li>
</ul>
