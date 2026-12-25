<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-27-00-foreign-libs/">Foreign Libraries in Lisp</a></li>
  <li class="active">SQLite: Statements</li>
</ol>

## Exercise 2.27.8

# SQLite: Statements


Every SQL statement SQLite runs is first *prepared*, compiled into a program for SQLite's own virtual machine, and then *stepped*, one row at a time.  The convenient functions of the last exercise did both at once, and threw the prepared statement away; for a statement run many times, preparing it once and running it with different *parameters* is faster, and it's also the safe way to put values into SQL.  A parameter is a `?` in the statement, and its value is bound separately, so it's never read as SQL; building statements by putting strings together is how *SQL injection* happens, as Chapter 2.13 explained for PostgreSQL.

`sqlite:prepare-statement` prepares a statement; `sqlite:bind-parameter` binds a parameter by its position, from 1; `sqlite:step-statement` runs it to the next row, returning true while there is one; `sqlite:statement-column-value` reads a column of the current row, from 0; `sqlite:reset-statement` makes it ready to run again; and `sqlite:finalize-statement` frees it.  The convenient functions also take parameters, after the SQL, and bind them the same way.

### In the REPL

```lisp
(ql:quickload "sqlite" :silent t)

(defparameter *db* (sqlite:connect (namestring (merge-pathnames "journey.db"))))

(defparameter *insert* (sqlite:prepare-statement *db* "insert into travellers values (?, ?, ?)"))

(loop for (name home worlds) in '(("Ada" "Denmark" 3) ("Tom" "Kansas" 1) ("Lee" "Kansas" 0))
      do (sqlite:bind-parameter *insert* 1 name)
         (sqlite:bind-parameter *insert* 2 home)
         (sqlite:bind-parameter *insert* 3 worlds)
         (sqlite:step-statement *insert*)
         (sqlite:reset-statement *insert*))

(sqlite:finalize-statement *insert*)

(let ((select (sqlite:prepare-statement *db* "select name, worlds from travellers where home = ? order by worlds desc")))
  (sqlite:bind-parameter select 1 "Kansas")
  (prog1 (loop while (sqlite:step-statement select)
               collect (list (sqlite:statement-column-value select 0) (sqlite:statement-column-value select 1)))
    (sqlite:finalize-statement select)))

(sqlite:execute-to-list *db* "select name from travellers where name = ?" "Robert'); drop table travellers; --")

(sqlite:execute-single *db* "select count(*) from travellers")

(sqlite:disconnect *db*)
```

### What You Should See

```lisp
* (ql:quickload "sqlite" :silent t)
("sqlite")

* (defparameter *db* (sqlite:connect (namestring (merge-pathnames "journey.db"))))
*DB*

* (defparameter *insert* (sqlite:prepare-statement *db* "insert into travellers values (?, ?, ?)"))
*INSERT*

* (loop for (name home worlds) in '(("Ada" "Denmark" 3) ("Tom" "Kansas" 1) ("Lee" "Kansas" 0))
        do (sqlite:bind-parameter *insert* 1 name)
           (sqlite:bind-parameter *insert* 2 home)
           (sqlite:bind-parameter *insert* 3 worlds)
           (sqlite:step-statement *insert*)
           (sqlite:reset-statement *insert*))
NIL

* (sqlite:finalize-statement *insert*)
#<SQLITE:SQLITE-STATEMENT {12079CE693}>

* (let ((select (sqlite:prepare-statement *db* "select name, worlds from travellers where home = ? order by worlds desc")))
    (sqlite:bind-parameter select 1 "Kansas")
    (prog1 (loop while (sqlite:step-statement select)
                 collect (list (sqlite:statement-column-value select 0) (sqlite:statement-column-value select 1)))
      (sqlite:finalize-statement select)))
(("Alec" 12) ("Tom" 1) ("Lee" 0))

* (sqlite:execute-to-list *db* "select name from travellers where name = ?" "Robert'); drop table travellers; --")
NIL

* (sqlite:execute-single *db* "select count(*) from travellers")
5

* (sqlite:disconnect *db*)
#<SQLITE:SQLITE-HANDLE {12079CD6E3}>
```

One prepared statement inserted three rows, bound with different values each time, and was freed.  The query, prepared with a parameter for the home, stepped through its rows one at a time, in order of the worlds column, each column read back as a Lisp value of the right type, a string for the name and an integer for the number.

The name that looks like an attack was bound as a parameter, so SQLite looked for a traveller with that exact, strange name, found none, and ran nothing it contained: the table is still there, with all five rows.

<ul class="pager">
  <li class="previous"><a href="/book/2-27-07-sqlite-open/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-27-09-sqlite-resources/">Next &raquo;</a><li>
</ul>
