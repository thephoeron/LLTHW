<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-27-00-foreign-libs/">Foreign Libraries in Lisp</a></li>
  <li class="active">SQLite: Opening a Database</li>
</ol>

## Exercise 2.27.7

# SQLite: Opening a Database


SQLite is a database engine in a library: no server, no network, no administrator, just a C library that reads and writes a database kept in a single file, or in memory, with SQL.  It's in phones, browsers, operating systems and countless applications, and binding it is a good example of what a foreign library binding looks like from the outside, since the `sqlite` system, from the `cl-sqlite` project, wraps its C interface in Lisp functions that take Lisp values and return Lisp data, and hides the foreign calls.  The library itself comes from your operating system, `libsqlite3`, as SDL2 did in Chapter 2.25.

`sqlite:connect` opens a database, creating it if it doesn't exist, and returns a handle; `sqlite:disconnect` closes it.  The file name goes to C, which resolves a relative name against the process's *working directory*, the operating system's idea of where the program is, and not against `*default-pathname-defaults*`, Lisp's own; the two are often the same, and not always, so the name given here is made absolute first, with `merge-pathnames`.  `sqlite:execute-non-query` runs a statement that returns no rows, and `sqlite:execute-to-list` one that does, returning each row as a list.  The special file name `:memory:` opens a database that lives in memory only, and disappears when it's closed.

### In the REPL

```lisp
(ql:quickload "sqlite" :silent t)

(defparameter *journey* (namestring (merge-pathnames "journey.db")))

(defparameter *db* (sqlite:connect *journey*))

(sqlite:execute-non-query *db* "drop table if exists travellers")

(sqlite:execute-non-query *db* "create table travellers (name text primary key, home text, worlds integer)")

(sqlite:execute-non-query *db* "insert into travellers values ('Alec', 'Kansas', 12)")

(sqlite:execute-non-query *db* "insert into travellers values ('Margrethe', 'Denmark', 12)")

(sqlite:execute-to-list *db* "select name, home from travellers order by name")

(sqlite:execute-single *db* "select sqlite_version()")

(sqlite:disconnect *db*)

(probe-file *journey*)
```

### What You Should See

```lisp
* (ql:quickload "sqlite" :silent t)
("sqlite")

* (defparameter *journey* (namestring (merge-pathnames "journey.db")))
*JOURNEY*

* (defparameter *db* (sqlite:connect *journey*))
*DB*

* (sqlite:execute-non-query *db* "drop table if exists travellers")
NIL

* (sqlite:execute-non-query *db* "create table travellers (name text primary key, home text, worlds integer)")
NIL

* (sqlite:execute-non-query *db* "insert into travellers values ('Alec', 'Kansas', 12)")
NIL

* (sqlite:execute-non-query *db* "insert into travellers values ('Margrethe', 'Denmark', 12)")
NIL

* (sqlite:execute-to-list *db* "select name, home from travellers order by name")
(("Alec" "Kansas") ("Margrethe" "Denmark"))

* (sqlite:execute-single *db* "select sqlite_version()")
"3.45.1"

* (sqlite:disconnect *db*)
#<SQLITE:SQLITE-HANDLE {1207446543}>

* (probe-file *journey*)
#P"/home/you/foreign/journey.db"
```

The database was created as a file, a table made, two rows inserted, and the rows came back as Lisp lists of Lisp strings, converted from SQLite's own representation by the binding.  `sqlite:execute-single` returns the first column of the first row, and SQLite itself reported its version, which is the version of the C library your system has, not of the Lisp binding.

After disconnecting, the file stays, holding everything written to it; the next exercise opens it again.  Disconnecting is the program's job, since the connection is a foreign object holding an open file, which Exercise 2.27.9 comes back to.

<ul class="pager">
  <li class="previous"><a href="/book/2-27-06-errors/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-27-08-sqlite-statements/">Next &raquo;</a><li>
</ul>
