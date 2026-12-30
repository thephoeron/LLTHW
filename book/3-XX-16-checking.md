<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> This was Exercise 3.11.16 of Vector Databases, before the chapter was recast as a Case Study and Project (<code>3-11-00-vector-databases.md</code>), where its material goes to Stage 7. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">Checking Vector Queries</li>
</ol>

## Exercise 3.11.16

# Checking Vector Queries


The macro sees the whole query when it expands, so it can refuse, before anything is sent to the database:

* a clause it doesn't know, or one given twice, other than `:where`, which can be repeated;
* a query without `:from`, `:column` or `:near`;
* a table, column or selected column that isn't a symbol, so that only names, never strings of SQL, become identifiers;
* a measure that isn't `:euclidean`, `:cosine` or `:inner`;
* a `:where` whose operator isn't one of SQL's comparisons, `:=`, `:<>`, `:<`, `:>`, `:<=` and `:>=`, which keeps anything else out of the SQL;
* a limit that isn't a positive integer, written in the query;
* and, with an optional `:dimensions` clause, a query vector written literally, as `#(...)`, with the wrong number of dimensions.

The last check only applies when the vector is literal, since a vector computed at run time has no length to check until then; PostgreSQL checks it then, against the column's declared dimensions, as Exercise 3.11.8 showed.  The errors are of their own condition type, `query-error`.

Add to the end of `query.lisp`:

```lisp
(define-condition query-error (error)
  ((part :initarg :part :reader query-error-part :documentation "The part of the query at fault.")
   (reason :initarg :reason :reader query-error-reason :documentation "What is wrong with it."))
  (:report (lambda (condition stream)
             (format stream "~A: ~S" (query-error-reason condition) (query-error-part condition))))
  (:documentation "Signalled at macroexpansion time when a VECTOR-QUERY form states its query wrongly."))

(defun query-error (part reason)
  "Signal a QUERY-ERROR about PART, for REASON."
  (error 'query-error :part part :reason reason))

(defparameter *comparisons* '(:= :<> :< :> :<= :>=)
  "The operators a :WHERE clause may use.")

(defun identifier-p (object)
  "Return true if OBJECT can name a table or column: a symbol that isn't a keyword, NIL or T."
  (and (symbolp object) object (not (keywordp object)) (not (eq object t))))

(defun check-query (clauses)
  "Signal a QUERY-ERROR if CLAUSES don't state a nearest-neighbour query properly."
  (dolist (clause clauses)
    (unless (and (consp clause) (member (first clause) '(:from :column :near :measure :select :where :limit :dimensions)))
      (query-error clause "The clause isn't one of :from, :column, :near, :measure, :select, :where, :limit or :dimensions"))
    (unless (or (eq (first clause) :where) (= 1 (count (first clause) clauses :key #'first)))
      (query-error clause "The clause is given more than once")))
  (dolist (key '(:from :column :near))
    (unless (assoc key clauses)
      (query-error key "A query needs this clause")))
  (dolist (name (append (clause :from clauses) (clause :column clauses) (clause :select clauses)))
    (unless (identifier-p name)
      (query-error name "A table or column must be named by a symbol")))
  (let ((measure (clause :measure clauses)))
    (when (and measure (not (assoc (first measure) *measures*)))
      (query-error (first measure) "The measure isn't :euclidean, :cosine or :inner")))
  (dolist (where (remove :where clauses :key #'first :test-not #'eq))
    (unless (and (= (length where) 4) (identifier-p (second where)) (member (third where) *comparisons*))
      (query-error where "A :where clause is a column, one of := :<> :< :> :<= :>=, and a value")))
  (let ((limit (clause :limit clauses)))
    (when (and limit (not (typep (first limit) '(integer 1))))
      (query-error (first limit) "The limit must be a positive integer")))
  (let ((dimensions (first (clause :dimensions clauses)))
        (near (first (clause :near clauses))))
    (when (and dimensions (vectorp near) (/= (length near) dimensions))
      (query-error near (format nil "The query vector must have ~D dimensions" dimensions)))))
```

Replace `vector-query` in `query.lisp` with:

```lisp
(defmacro vector-query (&body clauses)
  "Return the rows nearest the vector of the :NEAR clause, in the table and vector column of the :FROM
and :COLUMN clauses, by the :MEASURE clause's distance, each with the :SELECT clause's columns and the
distance, filtered by every :WHERE clause, up to the :LIMIT clause's number of rows; signal a
QUERY-ERROR if the clauses don't state such a query."
  (check-query clauses)
  (multiple-value-bind (sql parameters) (query-sql clauses)
    `(postmodern:query ,sql (pg-vector ,(first (clause :near clauses))) ,@parameters)))
```

### In the REPL

```lisp
(ql:quickload "postmodern" :silent t)

(load "vectors.lisp")

(load "query.lisp")

(macroexpand-1 '(vector-query (:from entries) (:column topics) (:near q) (:measure :hamming)))

(macroexpand-1 '(vector-query (:from entries) (:column topics) (:near q) (:where name :like "d%")))

(macroexpand-1 '(vector-query (:from entries) (:column topics) (:near q) (:limit 0)))

(macroexpand-1 '(vector-query (:from "entries; drop table entries") (:column topics) (:near q)))

(macroexpand-1 '(vector-query (:from entries) (:near q)))

(macroexpand-1 '(vector-query (:from entries) (:column topics) (:near q) (:limit 3) (:limit 4)))

(macroexpand-1 '(vector-query (:from entries) (:column topics) (:near #(0.1 0.2 0.3)) (:dimensions 5)))

(handler-case (macroexpand-1 '(vector-query (:from entries) (:column topics) (:near q) (:order :desc)))
  (query-error (condition) (list (type-of condition) (query-error-part condition))))

(postmodern:connect-toplevel "notebooks" "you" "secret" "localhost")

(vector-query (:from entries) (:column topics) (:near #(0.1 0.2 0.7 0.5 0)) (:dimensions 5) (:select name) (:limit 2))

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

* (macroexpand-1 '(vector-query (:from entries) (:column topics) (:near q) (:measure :hamming)))
;; Error (ERROR): The measure isn't :euclidean, :cosine or :inner: :HAMMING

* (macroexpand-1 '(vector-query (:from entries) (:column topics) (:near q) (:where name :like "d%")))
;; Error (ERROR): A :where clause is a column, one of := :<> :< :> :<= :>=, and a value: (:WHERE NAME :LIKE "d%")

* (macroexpand-1 '(vector-query (:from entries) (:column topics) (:near q) (:limit 0)))
;; Error (ERROR): The limit must be a positive integer: 0

* (macroexpand-1 '(vector-query (:from "entries; drop table entries") (:column topics) (:near q)))
;; Error (ERROR): A table or column must be named by a symbol: "entries; drop table entries"

* (macroexpand-1 '(vector-query (:from entries) (:near q)))
;; Error (ERROR): A query needs this clause: :COLUMN

* (macroexpand-1 '(vector-query (:from entries) (:column topics) (:near q) (:limit 3) (:limit 4)))
;; Error (ERROR): The clause is given more than once: (:LIMIT 3)

* (macroexpand-1 '(vector-query (:from entries) (:column topics) (:near #(0.1 0.2 0.3)) (:dimensions 5)))
;; Error (ERROR): The query vector must have 5 dimensions: #(0.1 0.2 0.3)

* (handler-case (macroexpand-1 '(vector-query (:from entries) (:column topics) (:near q) (:order :desc)))
    (query-error (condition) (list (type-of condition) (query-error-part condition))))
(QUERY-ERROR (:ORDER :DESC))

* (postmodern:connect-toplevel "notebooks" "you" "secret" "localhost")

* (vector-query (:from entries) (:column topics) (:near #(0.1 0.2 0.7 0.5 0)) (:dimensions 5) (:select name) (:limit 2))
(("wars" 0.26457514574994345d0) ("courage" 0.36055514159804963d0))
2

* (postmodern:disconnect-toplevel)
NIL
```

Each malformed query was refused as it expanded: the unknown measure, the `:like` operator, which isn't in the list, the zero limit, the table named by a string, which is exactly how SQL injection would get in, the missing `:column`, the repeated `:limit`, and the three-dimensional literal vector in a query declared to use five.  The error object says which part was at fault.  The last query, well formed, ran.

The checks are all about form, and the database still has the last word on everything else: whether the table and columns exist, whether the column is a vector, whether a value suits its column's type.  That division is the right one.  The macro catches mistakes it can see in the source, where they're cheapest to fix, and the database checks the facts only it knows, when the query runs.

<ul class="pager">
  <li class="previous"><a href="/book/3-XX-15-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-XX-17-searching/">Next &raquo;</a><li>
</ul>
