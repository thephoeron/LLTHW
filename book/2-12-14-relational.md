<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-12-00-data-persistence/">Persistence and Databases</a></li>
  <li class="active">Relational Databases</li>
</ol>

## Exercise 2.12.14

# Relational Databases


A *relational database* keeps data in tables of rows and columns, outside any program, where many programs can share it, and where the database itself enforces rules about the data.  It's queried with SQL, the Structured Query Language.  PostgreSQL is a widely used, free relational database, and Postmodern is the Common Lisp library for it, written for PostgreSQL alone, so it can use PostgreSQL's features directly.

This exercise needs a running PostgreSQL server.  Install it with your operating system's package manager, or the installer from the PostgreSQL website, and start it.  Then make a user and a database for the ledger, from a shell, as PostgreSQL's administrator, who is usually the user `postgres`:

```sh
psql -U postgres -c "create role you login password 'secret'"
createdb -U postgres --owner you ledger
```

Use your own name and a better password for anything but practice; the transcripts here use these.

### In the REPL

```lisp
(ql:quickload "postmodern" :silent t)

(postmodern:connect-toplevel "ledger" "you" "secret" "localhost")

(postmodern:query "drop table if exists contracts")

(postmodern:query "create table contracts (id serial primary key,
                                          labourer text not null,
                                          debt integer not null check (debt >= 0),
                                          signed date not null)")

(postmodern:query "insert into contracts (labourer, debt, signed) values ('Humphrey Wingate', 85, '2105-03-01')")

(postmodern:query "insert into contracts (labourer, debt, signed) values ('Sam Houston Jones', 120, '2104-11-15')")

(postmodern:query "select labourer, debt from contracts order by debt desc")

(postmodern:query "select sum(debt) from contracts" :single)

(postmodern:query "insert into contracts (labourer, debt, signed) values ('Nobody', -5, '2105-01-01')")

(postmodern:query "select count(*) from contracts" :single)

(postmodern:disconnect-toplevel)
```

### What You Should See

```lisp
* (ql:quickload "postmodern" :silent t)
("postmodern")

* (postmodern:connect-toplevel "ledger" "you" "secret" "localhost")

* (postmodern:query "drop table if exists contracts")
NIL

* (postmodern:query "create table contracts (id serial primary key,
                                          labourer text not null,
                                          debt integer not null check (debt >= 0),
                                          signed date not null)")
NIL

* (postmodern:query "insert into contracts (labourer, debt, signed) values ('Humphrey Wingate', 85, '2105-03-01')")
NIL
1

* (postmodern:query "insert into contracts (labourer, debt, signed) values ('Sam Houston Jones', 120, '2104-11-15')")
NIL
1

* (postmodern:query "select labourer, debt from contracts order by debt desc")
(("Sam Houston Jones" 120) ("Humphrey Wingate" 85))
2

* (postmodern:query "select sum(debt) from contracts" :single)
205
1

* (postmodern:query "insert into contracts (labourer, debt, signed) values ('Nobody', -5, '2105-01-01')")
;; Error (ERROR): Database error 23514: new row for relation "contracts" violates check constraint "contracts_debt_check" DETAIL: Failing row contains (3, Nobody, -5, 2105-01-01). QUERY: insert into contracts (labourer, debt, signed) values ('Nobody', -5, '2105-01-01')

* (postmodern:query "select count(*) from contracts" :single)
2
1

* (postmodern:disconnect-toplevel)
NIL
```

`connect-toplevel` opened a connection that every later query uses, until `disconnect-toplevel` closes it.  The `create table` describes the columns and their types, and two rules: every column must have a value, and a debt can't be negative.  `query` returns rows as lists, or a single value with `:single`, and a second value, the number of rows the statement affected or returned.  The first query, which drops the table if it's there, so that the exercise can be run again, returns nothing.

The negative debt was refused by the database itself, with an error naming the rule it broke, so the table still has two rows.  That's validation, from Exercise 2.12.2, done once, in the place where the data lives, where no program that uses the database can get round it.  Rules like this in the database don't replace validation in the program, which can give better messages, but they're a last line of defence for every program at once.

Writing SQL as text in strings works, but it's easy to get wrong, and dangerous when the text includes data from outside, as the next exercise shows.

<ul class="pager">
  <li class="previous"><a href="/book/2-12-13-snapshots/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-12-15-s-sql/">Next &raquo;</a><li>
</ul>
