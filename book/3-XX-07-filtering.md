<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> This was Exercise 3.11.7 of Vector Databases, before the chapter was recast as a Case Study and Project (<code>3-11-00-vector-databases.md</code>), where its material goes to Stage 3. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">Filtering</li>
</ol>

## Exercise 3.11.7

# Filtering


Real queries combine likeness with conditions: the sayings most like this one, but only those about money; the products most like this one, but only those in stock.  There are two ways to do it.  *Post-filtering* finds the k nearest, then removes the ones that fail the condition, which is fast, but can leave fewer than k, or none, if the nearest ones mostly fail.  *Pre-filtering* applies the condition first, and searches only the records that pass, which always finds k if there are k to find, at the cost of a search that has to know about the condition.

With brute force, pre-filtering is easy: skip the records that fail.  With the approximate indexes later in the chapter, it's hard, because an index built over all the records doesn't know which of them a query will allow, and filtered search is one of the open problems that vector databases still argue about.

Add to the end of `vectors.lisp`:

```lisp
(defun search-store-if (test store query k &key (distance #'euclidean-distance))
  "Return the K records of STORE that satisfy TEST whose vectors are nearest to QUERY by DISTANCE,
as conses of record and distance, nearest first, filtering before searching."
  (mapcar (lambda (pair) (cons (aref (store-records store) (car pair)) (cdr pair)))
          (nearest query
                   (loop for i below (length (store-vectors store))
                         when (funcall test (aref (store-records store) i)) collect i)
                   k
                   :key (lambda (i) (aref (store-vectors store) i))
                   :distance distance)))
```

### In the REPL

```lisp
(load "vectors.lisp")

(defparameter *store* (notebook-store))

(defparameter *query* (make-topic-vector 0.1 0.1 0.8 0.4 0))

(defun money-p (record)
  "Return true if the notebook entry RECORD is one of the entries about money."
  (member (first record) '(:debts :bargains :taxes)))

(mapcar (lambda (pair) (first (car pair))) (search-store *store* *query* 3))

(remove-if-not #'money-p (mapcar #'car (search-store *store* *query* 3)))

(mapcar (lambda (pair) (first (car pair))) (search-store-if #'money-p *store* *query* 3))

(mapcar (lambda (pair) (first (car pair))) (search-store-if #'money-p *store* *query* 5))
```

### What You Should See

```lisp
* (load "vectors.lisp")
T

* (defparameter *store* (notebook-store))
*STORE*

* (defparameter *query* (make-topic-vector 0.1 0.1 0.8 0.4 0))
*QUERY*

* (defun money-p (record)
    "Return true if the notebook entry RECORD is one of the entries about money."
    (member (first record) '(:debts :bargains :taxes)))
MONEY-P

* (mapcar (lambda (pair) (first (car pair))) (search-store *store* *query* 3))
(:COURAGE :WARS :SPECIALISTS)

* (remove-if-not #'money-p (mapcar #'car (search-store *store* *query* 3)))
NIL

* (mapcar (lambda (pair) (first (car pair))) (search-store-if #'money-p *store* *query* 3))
(:TAXES :BARGAINS :DEBTS)

* (mapcar (lambda (pair) (first (car pair))) (search-store-if #'money-p *store* *query* 5))
(:TAXES :BARGAINS :DEBTS)
```

The three entries nearest a query about war are courage, wars and the specialists, and post-filtering them for money leaves none at all.  Pre-filtering searched only the three money entries, and returned all three, taxes first, since taxes have some war in them; asking for five returned only three, because there are only three to find.

The test here is a Lisp function, which can check anything about a record.  Databases restrict filters to conditions they can evaluate fast, on columns they can index, such as a category or a date, which in PostgreSQL is an ordinary `where` clause, as the next exercises show; combined with an approximate index, PostgreSQL can apply the `where` after the index has found its candidates, which is post-filtering, with the same risk of too few results.

<ul class="pager">
  <li class="previous"><a href="/book/3-XX-06-store/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-XX-08-postgresql/">Next &raquo;</a><li>
</ul>
