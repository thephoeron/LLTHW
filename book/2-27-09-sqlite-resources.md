<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-27-00-foreign-libs/">Foreign Libraries in Lisp</a></li>
  <li class="active">SQLite: Foreign Resources</li>
</ol>

## Exercise 2.27.9

# SQLite: Foreign Resources


A database connection and a prepared statement are foreign objects, allocated by SQLite, and freed only when the program says so: a connection left open keeps its file open, and may keep a write half-finished, and a statement left unfinalized keeps memory and locks inside SQLite.  The garbage collector can't help, since the Lisp handle is all it sees, and a binding that frees foreign objects by finalizer, when the collector notices their Lisp handles are garbage, frees them at a time the program doesn't choose.  So foreign resources are handled the way Lisp handles open files: with a macro that opens the resource, runs its body, and closes it with `unwind-protect`, however the body exits.

`sqlite:with-open-database` does that for a connection, and `sqlite:with-transaction` runs its body in a transaction, committing it if the body finishes and rolling it back if it exits with an error, so that a group of changes happens entirely or not at all.  `with-statement` here does the same for a prepared statement, which the binding doesn't provide.

### In the REPL

```lisp
(ql:quickload "sqlite" :silent t)

(defparameter *journey* (namestring (merge-pathnames "journey.db")))

(defmacro with-statement ((statement database sql) &body body)
  "Evaluate BODY with STATEMENT bound to SQL prepared in DATABASE, finalizing it afterwards."
  `(let ((,statement (sqlite:prepare-statement ,database ,sql)))
     (unwind-protect (progn ,@body)
       (sqlite:finalize-statement ,statement))))

(sqlite:with-open-database (db *journey*)
  (with-statement (count db "select count(*) from travellers")
    (sqlite:step-statement count)
    (sqlite:statement-column-value count 0)))

(handler-case
    (sqlite:with-open-database (db *journey*)
      (sqlite:with-transaction db
        (sqlite:execute-non-query db "update travellers set worlds = worlds + 1 where name = 'Alec'")
        (sqlite:execute-non-query db "insert into travellers values ('Margrethe', 'Denmark', 13)")))
  (sqlite:sqlite-error (condition) (type-of condition)))

(sqlite:with-open-database (db *journey*)
  (sqlite:execute-to-list db "select name, worlds from travellers where name in ('Alec', 'Margrethe')"))

(sqlite:with-open-database (db *journey*)
  (sqlite:with-transaction db
    (sqlite:execute-non-query db "update travellers set worlds = worlds + 1 where name = 'Alec'"))
  (sqlite:execute-single db "select worlds from travellers where name = 'Alec'"))
```

### What You Should See

```lisp
* (ql:quickload "sqlite" :silent t)
("sqlite")

* (defparameter *journey* (namestring (merge-pathnames "journey.db")))
*JOURNEY*

* (defmacro with-statement ((statement database sql) &body body)
    "Evaluate BODY with STATEMENT bound to SQL prepared in DATABASE, finalizing it afterwards."
    `(let ((,statement (sqlite:prepare-statement ,database ,sql)))
       (unwind-protect (progn ,@body)
         (sqlite:finalize-statement ,statement))))
WITH-STATEMENT

* (sqlite:with-open-database (db *journey*)
    (with-statement (count db "select count(*) from travellers")
      (sqlite:step-statement count)
      (sqlite:statement-column-value count 0)))
5

* (handler-case
      (sqlite:with-open-database (db *journey*)
        (sqlite:with-transaction db
          (sqlite:execute-non-query db "update travellers set worlds = worlds + 1 where name = 'Alec'")
          (sqlite:execute-non-query db "insert into travellers values ('Margrethe', 'Denmark', 13)")))
    (sqlite:sqlite-error (condition) (type-of condition)))
SQLITE:SQLITE-CONSTRAINT-ERROR

* (sqlite:with-open-database (db *journey*)
    (sqlite:execute-to-list db "select name, worlds from travellers where name in ('Alec', 'Margrethe')"))
(("Alec" 12) ("Margrethe" 12))

* (sqlite:with-open-database (db *journey*)
    (sqlite:with-transaction db
      (sqlite:execute-non-query db "update travellers set worlds = worlds + 1 where name = 'Alec'"))
    (sqlite:execute-single db "select worlds from travellers where name = 'Alec'"))
13
```

The count came back through a statement that was finalized as soon as it had been read.  The transaction that added a world to Alec and then tried to insert a second Margrethe failed on the second statement, since the name is the table's primary key, and SQLite signalled its error through the binding as a Lisp condition; the transaction was rolled back, so Alec's count, read afterwards, hadn't changed.  The transaction with only the update committed, and the count went up by one.

Every connection here was closed, and every statement finalized, by the macros, even the ones whose bodies failed, and that's the whole discipline of foreign resources: decide who owns each one, and give it a scope it can't outlive.

<ul class="pager">
  <li class="previous"><a href="/book/2-27-08-sqlite-statements/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-27-10-yaml/">Next &raquo;</a><li>
</ul>
