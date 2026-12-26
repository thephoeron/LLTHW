<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-04-00-pure-functional/">Pure Functional Programming</a></li>
  <li class="active">Testimony: A Pipeline Language for Anne</li>
</ol>

## Exercise 2.4.15

# Testimony: A Pipeline Language for Anne


Testimony, the language for this chapter's frame, is a small query language for Anne's observations.  A Fair Witness reports what she saw and nothing more, so her language has the same rule: a query can select, sort, count and compute, but it can never change a record.  As in Chapters 2.2 and 2.3, design it on paper first, from the questions it has to answer, as Exercise 1.29.16 describes.

A query is a *pipeline*, a chain of stages.  The first stage gets the list of records; each stage passes its result to the next; the last stage's result is the answer.  Each stage is a pure function from a list of records to a new list of records, except `count`, which ends the chain with a number:

* `(where test)` keeps the records for which the test is true;
* `(extend field expression)` adds a field to each record, computed from the others;
* `(select field ...)` keeps only the named fields of each record;
* `(sort-by field)` or `(sort-by field predicate)` sorts the records by a field, with `<` unless you name another predicate;
* `(take n)` keeps the first `n` records;
* `(count)` returns the number of records.

Inside a stage, a keyword stands for that field of the current record, so `(where (string= :where "pool"))` keeps the records whose `:where` is `"pool"`.  Any other Lisp expression works too.

The observations from Exercise 2.4.14 go in a file of their own, so that the next exercises can load them.

Create `observations.lisp`:

```lisp
;;;; observations.lisp -- what Anne saw

(defparameter *observations*
  '((:who "Jubal" :where "pool" :when 1400 :what "swimming")
    (:who "Jill" :where "kitchen" :when 900 :what "cooking")
    (:who "Mike" :where "pool" :when 1430 :what "watching")
    (:who "Jubal" :where "study" :when 1000 :what "dictating")
    (:who "Duke" :where "garage" :when 1100 :what "repairing")
    (:who "Anne" :where "study" :when 1015 :what "witnessing")
    (:who "Mike" :where "library" :when 1600 :what "reading"))
  "What Anne saw, one record for each observation.")
```

### In the REPL

```lisp
(load "observations.lisp")

(defparameter *queries*
  '(((where (string= :where "pool")) (select :who :when) (sort-by :when))
    ((where (> :when 1000)) (where (string= :who "Mike")) (count))
    ((extend :hour (floor :when 100)) (select :who :hour) (sort-by :hour) (take 3)))
  "The queries Anne has to answer, as data.")

(mapcar (lambda (query) (mapcar #'first query)) *queries*)

(length *observations*)

(getf (first *observations*) :who)
```

### What You Should See

```lisp
* (load "observations.lisp")
T

* (defparameter *queries*
    '(((where (string= :where "pool")) (select :who :when) (sort-by :when))
      ((where (> :when 1000)) (where (string= :who "Mike")) (count))
      ((extend :hour (floor :when 100)) (select :who :hour) (sort-by :hour) (take 3)))
    "The queries Anne has to answer, as data.")
*QUERIES*

* (mapcar (lambda (query) (mapcar #'first query)) *queries*)
((WHERE SELECT SORT-BY) (WHERE WHERE COUNT) (EXTEND SELECT SORT-BY TAKE))

* (length *observations*)
7

* (getf (first *observations*) :who)
"Jubal"
```

The three queries are lists of stages, so before there's a compiler, you can already see their shapes: who was at the pool and when, in time order; how many times Mike was seen after ten o'clock; and the first three people Anne saw that day, by the hour.  The records are property lists, read with `getf`, so a keyword in a stage, like `:when`, will compile into `(getf record :when)`.

What Testimony leaves out is the point.  There's no stage that sets a field, and `extend` adds a field to a *new* record instead of changing the old one, so every stage takes a list of records and returns a new list, and the records Anne was given are still there, unchanged, after any query.  That makes every stage a pure function, so a query is a composition of pure functions, and the next exercise compiles it into exactly that.  It also means that Testimony can promise something the rest of Lisp can't, and Exercise 2.4.17 makes the compiler keep that promise.

<ul class="pager">
  <li class="previous"><a href="/book/2-04-14-edges/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-04-16-compiling/">Next &raquo;</a><li>
</ul>
