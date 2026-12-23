<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-hash-tables/">Hash Tables</a></li>
  <li class="active">Choosing a Test</li>
</ol>

## Exercise 1.14.4

# Choosing a Test

To find a key, a hash table has to decide whether two keys are the same, and Chapter 1.13 showed you that Common Lisp has four ways to do that.  You choose one when you make the table, with the `:test` argument: `eq`, `eql`, `equal` or `equalp`.  If you don't choose, you get `eql`.

That default leads to the mistake that nearly everyone makes with their first hash table.

### In the REPL

```lisp
(defparameter *ships* (make-hash-table))

(setf (gethash "Aes Triplex" *ships*) :patrol)

(gethash "Aes Triplex" *ships*)

(setf (gethash "Aes Triplex" *ships*) :patrol)

(hash-table-count *ships*)

(defparameter *fleet* (make-hash-table :test 'equal))

(setf (gethash "Aes Triplex" *fleet*) :patrol)

(gethash "Aes Triplex" *fleet*)

(gethash "AES TRIPLEX" *fleet*)

(setf (gethash "Aes Triplex" *fleet*) :patrol)

(hash-table-count *fleet*)

(hash-table-test *ships*)

(hash-table-test *fleet*)
```

### What You Should See

```lisp
* (defparameter *ships* (make-hash-table))
*SHIPS*

* (setf (gethash "Aes Triplex" *ships*) :patrol)
:PATROL

* (gethash "Aes Triplex" *ships*)
NIL
NIL

* (setf (gethash "Aes Triplex" *ships*) :patrol)
:PATROL

* (hash-table-count *ships*)
2

* (defparameter *fleet* (make-hash-table :test 'equal))
*FLEET*

* (setf (gethash "Aes Triplex" *fleet*) :patrol)
:PATROL

* (gethash "Aes Triplex" *fleet*)
:PATROL
T

* (gethash "AES TRIPLEX" *fleet*)
NIL
NIL

* (setf (gethash "Aes Triplex" *fleet*) :patrol)
:PATROL

* (hash-table-count *fleet*)
1

* (hash-table-test *ships*)
EQL

* (hash-table-test *fleet*)
EQUAL
```

You put the *Aes Triplex* in `*ships*`, and then couldn't find it.  Every time you type `"Aes Triplex"`, the reader makes a new string, and two separate strings are never `eql`, as you learned in Exercise 1.13.4.  So `gethash` looked for a key that isn't in the table, and storing the ship a second time added a second entry instead of replacing the first.  Now there are two ships in the table, and you can't reach either of them by typing its name.  Nothing signalled an error, either.

An `equal` table compares strings by their characters, so `*fleet*` finds the ship, and storing it again changes the entry that's already there.  It still cares about case, just as `equal` does.

You can't change a table's test once you've made it, but `hash-table-test` will tell you which one it has.  The same rule of thumb applies here as in Exercise 1.13.7: use the strictest test that gives the answer you mean.  For symbols, keywords, integers and characters, that's the default, `eql`.  For strings and lists, it's `equal`.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-03-changing-removing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-05-equalp-tables/">Next &raquo;</a><li>
</ul>
