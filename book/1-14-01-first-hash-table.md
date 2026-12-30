<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-hash-tables/">Hash Tables</a></li>
  <li class="active">Your First Hash Table</li>
</ol>

## Exercise 1.14.1

# Your First Hash Table

A *hash table* stores *entries*, each of them a key and its value, just like an alist.  The difference is how it finds them.  `assoc` starts at the front of a list and checks each entry in turn; a hash table works out from the key itself where the entry should be, and goes almost straight there.

You make a table with `make-hash-table`, and look up a key with `gethash`.  There's no separate function for adding an entry: a call to `gethash` is a *place*, like the ones you met in Exercise 1.8.12, so you store into it with `setf`.

The examples in this chapter borrow their names from *Starman Jones*: Max, Sam and Ellie, who travel on the starship *Asgard*, and Chips, Ellie's pet.

### In the REPL

```lisp
(defparameter *homes* (make-hash-table))

*homes*

(setf (gethash 'max *homes*) "Ozarks")

(setf (gethash 'sam *homes*) "Earth")

(setf (gethash 'ellie *homes*) "Nova Terra")

(gethash 'ellie *homes*)

(gethash 'chips *homes*)

*homes*

(hash-table-p *homes*)

(hash-table-p '((max . "Ozarks") (sam . "Earth")))
```

### What You Should See

```lisp
* (defparameter *homes* (make-hash-table))
*HOMES*

* *homes*
#<HASH-TABLE :TEST EQL :COUNT 0 {1201D9FB93}>

* (setf (gethash 'max *homes*) "Ozarks")
"Ozarks"

* (setf (gethash 'sam *homes*) "Earth")
"Earth"

* (setf (gethash 'ellie *homes*) "Nova Terra")
"Nova Terra"

* (gethash 'ellie *homes*)
"Nova Terra"
T

* (gethash 'chips *homes*)
NIL
NIL

* *homes*
#<HASH-TABLE :TEST EQL :COUNT 3 {1201D9FB93}>

* (hash-table-p *homes*)
T

* (hash-table-p '((max . "Ozarks") (sam . "Earth")))
NIL
```

Look at the order of the arguments: `gethash` takes the key first, then the table, as `assoc` does with its alist.  `getf`, from Exercise 1.5.2, takes them the other way around, so it's worth saying "get the hash of Ellie in homes" to yourself until it sticks.

Each lookup printed two lines, because `gethash` returns two values.  The first is the value you stored, or `NIL` if the key isn't there; the next exercise is all about the second.

A list prints as something you can type back in, but a hash table doesn't.  The Standard gives it no printed syntax, so what you see is up to your implementation.  SBCL shows you the table's test, which you'll learn about in Exercise 1.14.4, and the number of entries; the number in braces is an address, and yours will be different.  To Common Lisp, a hash table is a type of object all its own, which is why `hash-table-p` says that an alist isn't one, even when it holds the same data.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-00-hash-tables/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-02-found-not-found/">Next &raquo;</a><li>
</ul>
