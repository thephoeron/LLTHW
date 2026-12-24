<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-12-00-data-persistence/">Persistence and Databases</a></li>
  <li class="active">Documents in PostgreSQL</li>
</ol>

## Extra Credit Exercise 2.12.20

# Documents in PostgreSQL


Not all data fits neatly in columns.  A labourer's file might have a list of debts, a set of skills, and notes that vary from one person to the next.  *Document databases* store each record as a whole document, usually in JSON, and query inside the documents; PostgreSQL can do the same in an ordinary table, with a column of type `jsonb`, which stores JSON in a form it can index and search.

The documents go in as JSON text, as parameters, and PostgreSQL's operators reach inside them: `->` gets a field as JSON, `->>` gets it as text, and `@>` tests whether one document contains another.

### In the REPL

```lisp
(ql:quickload "postmodern" :silent t)

(postmodern:connect-toplevel "ledger" "you" "secret" "localhost")

(postmodern:query "drop table if exists files")

(postmodern:query "create table files (id serial primary key, body jsonb not null)")

(dolist (document '("{\"labourer\": \"Humphrey Wingate\", \"debts\": [85, 40], \"skills\": [\"accounts\"]}"
                    "{\"labourer\": \"Sam Houston Jones\", \"debts\": [120], \"skills\": [\"surveying\", \"mining\"]}"
                    "{\"labourer\": \"Labourer 4471\", \"debts\": [], \"notes\": \"Works in the swamp.\"}"))
  (postmodern:query "insert into files (body) values ($1::jsonb)" document))

(postmodern:query "select body->>'labourer' from files order by id" :column)

(postmodern:query "select body->>'labourer' from files where body @> $1::jsonb"
                  "{\"skills\": [\"surveying\"]}" :column)

(postmodern:query "select body->>'labourer', (select sum(value::int) from jsonb_array_elements_text(body->'debts'))
                   from files order by id")

(postmodern:query "select body->>'labourer' from files where body ? 'notes'" :column)

(postmodern:disconnect-toplevel)
```

### What You Should See

```lisp
* (ql:quickload "postmodern" :silent t)
("postmodern")

* (postmodern:connect-toplevel "ledger" "you" "secret" "localhost")

* (postmodern:query "drop table if exists files")
NIL

* (postmodern:query "create table files (id serial primary key, body jsonb not null)")
NIL

* (dolist (document '("{\"labourer\": \"Humphrey Wingate\", \"debts\": [85, 40], \"skills\": [\"accounts\"]}"
                      "{\"labourer\": \"Sam Houston Jones\", \"debts\": [120], \"skills\": [\"surveying\", \"mining\"]}"
                      "{\"labourer\": \"Labourer 4471\", \"debts\": [], \"notes\": \"Works in the swamp.\"}"))
    (postmodern:query "insert into files (body) values ($1::jsonb)" document))
NIL

* (postmodern:query "select body->>'labourer' from files order by id" :column)
("Humphrey Wingate" "Sam Houston Jones" "Labourer 4471")
3

* (postmodern:query "select body->>'labourer' from files where body @> $1::jsonb"
                    "{\"skills\": [\"surveying\"]}" :column)
("Sam Houston Jones")
1

* (postmodern:query "select body->>'labourer', (select sum(value::int) from jsonb_array_elements_text(body->'debts'))
                   from files order by id")
(("Humphrey Wingate" 125) ("Sam Houston Jones" 120) ("Labourer 4471" :NULL))
3

* (postmodern:query "select body->>'labourer' from files where body ? 'notes'" :column)
("Labourer 4471")
1

* (postmodern:disconnect-toplevel)
NIL
```

Each labourer's file had a different shape, and the table took all three without a change to its definition.  The containment query found the one labourer with surveying among his skills, without any column for skills; the sum reached into each document's list of debts, giving `:null`, which is how Postmodern returns SQL's null, for the labourer with none; and the `?` operator found the file that has notes at all.

Documents trade the database's checks for flexibility: the table no longer says what a labourer's file must contain, so the program has to validate documents itself, as in Exercise 2.12.2.  A common design keeps the fields every record has, and that the database should check, in ordinary columns, and the rest in a `jsonb` column beside them.

<ul class="pager">
  <li class="previous"><a href="/book/2-12-19-costs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-12-21-graphs/">Next &raquo;</a><li>
</ul>
