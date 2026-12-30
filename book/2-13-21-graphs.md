<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-13-00-data-persistence/">Persistence and Databases</a></li>
  <li class="active">Graphs in SQL</li>
</ol>

## Extra Credit Exercise 2.13.21

# Graphs in SQL


Some data is a network: who owes whom, which settlement supplies which, who reports to whom.  *Graph databases* specialise in following such links, but a relational database can follow them too, with a *recursive query*: a `with recursive` clause that starts from some rows, and repeatedly adds the rows linked to the ones found so far, until no new rows appear.

Here, debts on Venus pass along a chain: labourers owe the foremen who advance them scrip, foremen owe the company store, and the store owes the company.  The query follows the chain from one labourer, keeping the path so far as an array, and stopping if a name comes round again, so that a circle of debts can't make it run for ever.

### In the REPL

```lisp
(ql:quickload "postmodern" :silent t)

(postmodern:connect-toplevel "ledger" "you" "secret" "localhost")

(postmodern:query "drop table if exists owes")

(postmodern:query "create table owes (debtor text not null, creditor text not null, amount integer not null)")

(dolist (row '(("Humphrey Wingate" "Sam Houston Jones" 20) ("Sam Houston Jones" "the store" 150)
               ("Labourer 4471" "the store" 40) ("the store" "the Company" 900) ("the Company" "the store" 50)))
  (postmodern:query "insert into owes values ($1, $2, $3)" (first row) (second row) (third row)))

(postmodern:query "with recursive chain (person, path) as
                     (select creditor, array[debtor, creditor] from owes where debtor = $1
                      union all
                      select owes.creditor, chain.path || owes.creditor
                        from owes join chain on owes.debtor = chain.person
                       where not owes.creditor = any(chain.path))
                   select path from chain"
                  "Humphrey Wingate" :column)

(postmodern:disconnect-toplevel)
```

### What You Should See

```lisp
* (ql:quickload "postmodern" :silent t)
("postmodern")

* (postmodern:connect-toplevel "ledger" "you" "secret" "localhost")

* (postmodern:query "drop table if exists owes")
NIL

* (postmodern:query "create table owes (debtor text not null, creditor text not null, amount integer not null)")
NIL

* (dolist (row '(("Humphrey Wingate" "Sam Houston Jones" 20) ("Sam Houston Jones" "the store" 150)
                 ("Labourer 4471" "the store" 40) ("the store" "the Company" 900) ("the Company" "the store" 50)))
    (postmodern:query "insert into owes values ($1, $2, $3)" (first row) (second row) (third row)))
NIL

* (postmodern:query "with recursive chain (person, path) as
                     (select creditor, array[debtor, creditor] from owes where debtor = $1
                      union all
                      select owes.creditor, chain.path || owes.creditor
                        from owes join chain on owes.debtor = chain.person
                       where not owes.creditor = any(chain.path))
                   select path from chain"
                    "Humphrey Wingate" :column)
(#("Humphrey Wingate" "Sam Houston Jones")
 #("Humphrey Wingate" "Sam Houston Jones" "the store")
 #("Humphrey Wingate" "Sam Houston Jones" "the store" "the Company"))
3

* (postmodern:disconnect-toplevel)
NIL
```

Starting from Wingate, the query found each step of the chain in turn, Jones, then the store, then the Company, and each path came back as a vector of names.  The Company's own small debt to the store makes a circle, but the `not ... any(chain.path)` condition stopped the query from going round it, so it ended after three steps.

Recursive queries make SQL powerful enough for most graph questions on modest data, which is often all a program needs.  For large networks, and questions that follow many links at once, dedicated graph databases, which store the links themselves rather than rows that refer to each other, can be much faster, and Chapter 2.14's logic programming offers another way to ask such questions, as rules about relations.

<ul class="pager">
  <li class="previous"><a href="/book/2-13-20-documents/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-14-00-logic-programming/">Next &raquo;</a><li>
</ul>
