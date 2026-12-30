<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> This was Exercise 3.11.8 of Vector Databases, before the chapter was recast as a Case Study and Project (<code>3-11-00-vector-databases.md</code>), where its material goes to Stage 6. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">Vectors in PostgreSQL</li>
</ol>

## Exercise 3.11.8

# Vectors in PostgreSQL


pgvector is an extension for PostgreSQL that adds a `vector` type, distance operators, and nearest-neighbour indexes.  A column of type `vector(5)` holds vectors of five single-float dimensions, and PostgreSQL checks the dimensions of every vector stored in it.  A vector is written, in SQL, as text in square brackets, `'[0.1,0.9,0,0.1,0]'`, and converted to the type with a cast, `::vector`.  Keeping vectors in an ordinary relational database means the rest of the record lives beside them, in ordinary columns, with transactions, joins and backups, which is why many applications don't need a dedicated vector database at all.

Installing pgvector is a job for the system's package manager: on Debian and Ubuntu, the package `postgresql-16-pgvector`, for PostgreSQL 16.  Then a superuser runs `create extension vector;` once in the database, since loading an extension's code into the server is a privileged act; after that, any user can use the type.  The transcripts here use a database called `notebooks`, owned by the role `you` from Chapter 2.13, where the extension was created by the `postgres` superuser, in `psql`:

```sql
create database notebooks owner you;
\c notebooks
create extension vector;
```

Postmodern sends a vector as text, and casts it in the SQL.  The function that writes a Lisp vector in pgvector's format uses `format`, with plenty of digits.

Add to the end of `vectors.lisp`:

```lisp
(defun pg-vector (vector)
  "Return VECTOR written as text in pgvector's format: its elements between square brackets, separated by commas."
  (format nil "[~{~F~^,~}]" (coerce vector 'list)))

(defun parse-pg-vector (text)
  "Return the vector that TEXT, in pgvector's format, describes."
  (map 'simple-vector (lambda (part) (float (let ((*read-default-float-format* 'single-float))
                                              (read-from-string part))
                                            1.0))
       (uiop:split-string (string-trim "[]" text) :separator ",")))
```

### In the REPL

```lisp
(ql:quickload "postmodern" :silent t)

(load "vectors.lisp")

(postmodern:connect-toplevel "notebooks" "you" "secret" "localhost")

(postmodern:query "select extversion from pg_extension where extname = 'vector'" :single)

(postmodern:query "drop table if exists entries")

(postmodern:query "create table entries (id serial primary key, name text not null, description text not null, topics vector(5) not null)")

(dolist (entry *entries*)
  (postmodern:query "insert into entries (name, description, topics) values ($1, $2, $3::vector)"
                    (string-downcase (entry-name entry)) (entry-description entry) (pg-vector (entry-vector entry))))

(postmodern:query "select count(*) from entries" :single)

(postmodern:query "select name, topics::text from entries where name = 'cooking'")

(parse-pg-vector (postmodern:query "select topics::text from entries where name = 'cooking'" :single))

(postmodern:query "insert into entries (name, description, topics) values ('short', 'Too short.', '[0.5,0.5]'::vector)")

(postmodern:disconnect-toplevel)
```

### What You Should See

```lisp
* (ql:quickload "postmodern" :silent t)
("postmodern")

* (load "vectors.lisp")
T

* (postmodern:connect-toplevel "notebooks" "you" "secret" "localhost")

* (postmodern:query "select extversion from pg_extension where extname = 'vector'" :single)
"0.6.0"
1

* (postmodern:query "drop table if exists entries")
NIL

* (postmodern:query "create table entries (id serial primary key, name text not null, description text not null, topics vector(5) not null)")
NIL

* (dolist (entry *entries*)
    (postmodern:query "insert into entries (name, description, topics) values ($1, $2, $3::vector)"
                      (string-downcase (entry-name entry)) (entry-description entry) (pg-vector (entry-vector entry))))
NIL

* (postmodern:query "select count(*) from entries" :single)
12
1

* (postmodern:query "select name, topics::text from entries where name = 'cooking'")
(("cooking" "[0.3,0.1,0,0,0.9]"))
1

* (parse-pg-vector (postmodern:query "select topics::text from entries where name = 'cooking'" :single))
#(0.3 0.1 0.0 0.0 0.9)

* (postmodern:query "insert into entries (name, description, topics) values ('short', 'Too short.', '[0.5,0.5]'::vector)")
;; Error (ERROR): Database error 22000: expected 5 dimensions, not 2 QUERY: insert into entries (name, description, topics) values ('short', 'Too short.', '[0.5,0.5]'::vector)

* (postmodern:disconnect-toplevel)
NIL
```

The extension reports its version, the table holds the twelve entries, and the cooking entry's vector comes back as pgvector's text, which `parse-pg-vector` turns back into a Lisp vector, equal to the one that went in.  The two-dimensional vector was refused by the database, because the column was declared with five dimensions, which is the same check `add-record` made in Exercise 3.11.6, now made by PostgreSQL.

The vector goes into the query as a parameter, `$3`, with the cast in the SQL, rather than pasted into the SQL text, for the reason Chapter 2.13 gave: parameters can't be mistaken for SQL, whatever they contain.  `~F` writes each element as a plain decimal, which pgvector reads; it parses text, not Lisp, so the default single-float format must not add Lisp's exponent markers, which `~F` never does.

<ul class="pager">
  <li class="previous"><a href="/book/3-XX-07-filtering/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-XX-09-querying/">Next &raquo;</a><li>
</ul>
