<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> This was Exercise 3.11.17 of Vector Databases, before the chapter was recast as a Case Study and Project (<code>3-11-00-vector-databases.md</code>), where its material goes to Stage 8 and the Case Study. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">Searching the Notebooks</li>
</ol>

## Exercise 3.11.17

# Searching the Notebooks


Ira Weatheral is collecting Lazarus Long's sayings, and when Lazarus says something new, Ira wants to know which old entries it's most like, so it can be filed beside them.  The new saying gets a vector, like the others, by judgement of its topics, and the search runs twice: in memory, on the store of Exercise 3.11.6, and in PostgreSQL, through the chapter's language.  The two should agree, since both search the same vectors by the same measure, exactly; agreement between two independent implementations is the best test either has.

Then the new saying is filed: inserted into the table with its vector, so that the next search can find it.

Create `ira.lisp`:

```lisp
;;;; ira.lisp --- filing Lazarus Long's new sayings beside the most similar old ones

(defun similar-in-memory (store vector k)
  "Return the names of the K entries in STORE nearest VECTOR by cosine distance."
  (mapcar (lambda (pair) (string-downcase (first (car pair))))
          (search-store store vector k :distance #'cosine-distance)))

(defun similar-in-postgresql (vector k)
  "Return the names of the K entries in the database's ENTRIES table nearest VECTOR by cosine distance."
  (subseq (mapcar #'first (vector-query (:from entries) (:column topics) (:near vector) (:measure :cosine) (:select name) (:limit 10)))
          0 k))

(defun file-saying (name description vector)
  "Insert a new saying, NAME with DESCRIPTION and topic VECTOR, into the database's ENTRIES table; return its id."
  (postmodern:query "insert into entries (name, description, topics) values ($1, $2, $3::vector) returning id"
                    name description (pg-vector vector) :single))
```

### In the REPL

```lisp
(ql:quickload "postmodern" :silent t)

(load "vectors.lisp")

(load "query.lisp")

(load "ira.lisp")

(postmodern:connect-toplevel "notebooks" "you" "secret" "localhost")

(defparameter *store* (notebook-store))

(defparameter *new-saying* (make-topic-vector 0.1 0.6 0.1 0.2 0.4))

(similar-in-memory *store* *new-saying* 3)

(similar-in-postgresql *new-saying* 3)

(equal (similar-in-memory *store* *new-saying* 3) (similar-in-postgresql *new-saying* 3))

(file-saying "rations" "What a crew eats on a long voyage, and who pays for it." *new-saying*)

(similar-in-postgresql (make-topic-vector 0.1 0.55 0.1 0.2 0.45) 2)

(postmodern:query "delete from entries where name = 'rations'")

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

* (load "ira.lisp")
T

* (postmodern:connect-toplevel "notebooks" "you" "secret" "localhost")

* (defparameter *store* (notebook-store))
*STORE*

* (defparameter *new-saying* (make-topic-vector 0.1 0.6 0.1 0.2 0.4))
*NEW-SAYING*

* (similar-in-memory *store* *new-saying* 3)
("bargains" "debts" "taxes")

* (similar-in-postgresql *new-saying* 3)
("bargains" "debts" "taxes")

* (equal (similar-in-memory *store* *new-saying* 3) (similar-in-postgresql *new-saying* 3))
T

* (file-saying "rations" "What a crew eats on a long voyage, and who pays for it." *new-saying*)
13
1

* (similar-in-postgresql (make-topic-vector 0.1 0.55 0.1 0.2 0.45) 2)
("rations" "bargains")

* (postmodern:query "delete from entries where name = 'rations'")
NIL
1

* (postmodern:disconnect-toplevel)
NIL
```

A new saying mostly about money, with some food, is most like the bargains, then debts and taxes, by cosine distance, in memory and in PostgreSQL alike; the food in it isn't enough to bring in the cooking entry, which has no money in it at all.  Filed as "rations", it's found first by a later search for a saying much like it.  The last query deletes it again, so the exercises after this one find the table as it was.

`similar-in-postgresql` asks the database for ten and keeps the first k, because the limit in `vector-query` must be written in the query, as Exercise 3.11.16 insisted, and can't come from a variable.  That's a real limitation of the language as it stands, and a better version would accept a form for the limit, sent as a parameter, and check it at run time instead.

<ul class="pager">
  <li class="previous"><a href="/book/3-XX-16-checking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-XX-18-costs/">Next &raquo;</a><li>
</ul>
