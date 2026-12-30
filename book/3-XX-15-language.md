<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> This was Exercise 3.11.15 of Vector Databases, before the chapter was recast as a Case Study and Project (<code>3-11-00-vector-databases.md</code>), where its material goes to Stage 7. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">A Language of Vector Queries</li>
</ol>

## Exercise 3.11.15

# A Language of Vector Queries


Every pgvector query so far has been SQL in a string, written by hand, with the vector converted, the distance operator chosen and repeated, and the parameters numbered, all correctly, every time.  The chapter's language states a nearest-neighbour query by its parts, and the macro writes the SQL:

```lisp
(vector-query (:from entries)
              (:column topics)
              (:near query)
              (:measure :cosine)
              (:select name description)
              (:where name :<> "taxes")
              (:limit 3))
```

`:from` names the table and `:column` its vector column, `:near` gives a Lisp form for the query vector, `:measure` chooses `:euclidean`, `:cosine` or `:inner`, `:select` the other columns to return, each `:where` a column, an operator and a Lisp form for the value, and `:limit` the number of neighbours.  Table and column names are symbols, written in Lisp's style, which the macro turns into SQL's, with hyphens as underscores; values are always sent as parameters, never pasted into the SQL.  The SQL string is built when the macro expands, so at run time the query only converts the vector and sends it.

Create `query.lisp`:

```lisp
;;;; query.lisp --- nearest-neighbour queries for pgvector, compiled to SQL at macroexpansion time

(defparameter *measures* '((:euclidean . "<->") (:cosine . "<=>") (:inner . "<#>"))
  "Each distance measure a query may use, and pgvector's operator for it.")

(defun sql-name (symbol)
  "Return SYMBOL's name as an SQL identifier: lower case, with hyphens as underscores."
  (substitute #\_ #\- (string-downcase (symbol-name symbol))))

(defun clause (key clauses)
  "Return the arguments of the clause of CLAUSES whose key is KEY."
  (rest (assoc key clauses)))

(defun query-sql (clauses)
  "Return the SQL for the nearest-neighbour query CLAUSES state, and the forms for its parameters after the vector."
  (let* ((operator (cdr (assoc (or (first (clause :measure clauses)) :euclidean) *measures*)))
         (wheres (remove :where clauses :key #'first :test-not #'eq))
         (columns (mapcar #'sql-name (clause :select clauses))))
    (values (format nil "select ~{~A, ~}~A ~A $1::vector as distance from ~A~:[~; where ~:*~{~A~^ and ~}~] order by distance limit ~D"
                    columns
                    (sql-name (first (clause :column clauses)))
                    operator
                    (sql-name (first (clause :from clauses)))
                    (loop for (nil column test nil) in wheres
                          for n from 2
                          collect (format nil "~A ~A $~D" (sql-name column) (symbol-name test) n))
                    (or (first (clause :limit clauses)) 10))
            (mapcar #'fourth wheres))))

(defmacro vector-query (&body clauses)
  "Return the rows nearest the vector of the :NEAR clause, in the table and vector column of the :FROM
and :COLUMN clauses, by the :MEASURE clause's distance, each with the :SELECT clause's columns and the
distance, filtered by every :WHERE clause, up to the :LIMIT clause's number of rows."
  (multiple-value-bind (sql parameters) (query-sql clauses)
    `(postmodern:query ,sql (pg-vector ,(first (clause :near clauses))) ,@parameters)))
```

### In the REPL

```lisp
(ql:quickload "postmodern" :silent t)

(load "vectors.lisp")

(load "query.lisp")

(postmodern:connect-toplevel "notebooks" "you" "secret" "localhost")

(defparameter *query* (make-topic-vector 0.1 0.2 0.7 0.5 0))

(macroexpand-1 '(vector-query (:from entries) (:column topics) (:near *query*)
                              (:measure :cosine) (:select name) (:where name :<> "taxes") (:limit 3)))

(vector-query (:from entries) (:column topics) (:near *query*) (:select name) (:limit 3))

(vector-query (:from entries) (:column topics) (:near *query*)
              (:measure :cosine) (:select name description) (:where name :<> "wars") (:limit 2))

(vector-query (:from entries) (:column topics) (:near (make-topic-vector 0.9 0 0 0 0.5))
              (:select name) (:where name :<> "lovers") (:where name :<> "feasts") (:limit 3))

(postmodern:disconnect-toplevel)
```

### What You Should See

```lisp
* (ql:quickload "postmodern" :silent t)
("postmodern")

* (load "vectors.lisp")
T

* (load "query.lisp")
T

* (postmodern:connect-toplevel "notebooks" "you" "secret" "localhost")

* (defparameter *query* (make-topic-vector 0.1 0.2 0.7 0.5 0))
*QUERY*

* (macroexpand-1 '(vector-query (:from entries) (:column topics) (:near *query*)
                                (:measure :cosine) (:select name) (:where name :<> "taxes") (:limit 3)))
(POSTMODERN:QUERY
 "select name, topics <=> $1::vector as distance from entries where name <> $2 order by distance limit 3"
 (PG-VECTOR *QUERY*) "taxes")
T

* (vector-query (:from entries) (:column topics) (:near *query*) (:select name) (:limit 3))
(("wars" 0.26457514574994345d0) ("courage" 0.36055514159804963d0)
 ("specialists" 0.42426407714129816d0))
3

* (vector-query (:from entries) (:column topics) (:near *query*)
                (:measure :cosine) (:select name description) (:where name :<> "wars") (:limit 2))
(("courage" "Courage, and dying well when it can't be helped."
  0.08058570873835558d0)
 ("specialists" "A person should be able to do many things, not just one."
  0.0871620772367494d0))
2

* (vector-query (:from entries) (:column topics) (:near (make-topic-vector 0.9 0 0 0 0.5))
                (:select name) (:where name :<> "lovers") (:where name :<> "feasts") (:limit 3))
(("children" 0.4582575786003438d0) ("cooking" 0.7280109283418249d0)
 ("specialists" 1.0148891424139734d0))
3

* (postmodern:disconnect-toplevel)
NIL
```

The expansion is a call to `postmodern:query` with the whole SQL string already written: the selected column, the cosine operator, the parameter for the vector as `$1` and the filter's value as `$2`, and the limit.  The first query finds the same three entries as the hand-written one in Exercise 3.11.9; the second excludes wars, and returns descriptions as well; the third has two filters, joined with `and`, and so excludes the two nearest entries to a query about love and food.

The operators in `:where` are keywords, written as SQL writes them, `:<>` for "not equal", and their names go into the SQL as they are.  That's convenient, and dangerous: any keyword at all would be pasted into the SQL, so a mistyped operator, or a malicious one, would be sent to the database as written.  The next exercise checks them, along with everything else that can be checked before the query runs.

<ul class="pager">
  <li class="previous"><a href="/book/3-XX-14-recall/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-XX-16-checking/">Next &raquo;</a><li>
</ul>
