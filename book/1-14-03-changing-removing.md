<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-hash-tables/">Hash Tables</a></li>
  <li class="active">Changing and Removing Entries</li>
</ol>

## Exercise 1.14.3

# Changing and Removing Entries

An alist can hold two entries with the same key, and `assoc` only ever finds the first, as you saw in Exercise 1.5.8.  A hash table never has that problem.  Each key has exactly one entry, so storing a value under a key that's already there replaces the old one.

Three more functions round out the basics: `hash-table-count` tells you how many entries there are, `remhash` removes one, and `clrhash` removes them all.

### In the REPL

```lisp
(defparameter *posts* (make-hash-table))

(setf (gethash :pilot *posts*) "Matt")

(setf (gethash :radio *posts*) "Tex")

(hash-table-count *posts*)

(setf (gethash :pilot *posts*) "Oscar")

(gethash :pilot *posts*)

(hash-table-count *posts*)

(remhash :radio *posts*)

(remhash :radio *posts*)

(gethash :radio *posts*)

(hash-table-count *posts*)

(hash-table-count (clrhash *posts*))

(gethash :pilot *posts*)
```

### What You Should See

```lisp
* (defparameter *posts* (make-hash-table))
*POSTS*

* (setf (gethash :pilot *posts*) "Matt")
"Matt"

* (setf (gethash :radio *posts*) "Tex")
"Tex"

* (hash-table-count *posts*)
2

* (setf (gethash :pilot *posts*) "Oscar")
"Oscar"

* (gethash :pilot *posts*)
"Oscar"
T

* (hash-table-count *posts*)
2

* (remhash :radio *posts*)
T

* (remhash :radio *posts*)
NIL

* (gethash :radio *posts*)
NIL
NIL

* (hash-table-count *posts*)
1

* (hash-table-count (clrhash *posts*))
0

* (gethash :pilot *posts*)
NIL
NIL
```

Oscar took over from Matt, and the count stayed at 2.  There's no hidden `"Matt"` waiting behind him, the way there would be if you had used `push` or `acons` to add a second entry to an alist.

`remhash` takes the key and then the table, like `gethash`, and returns a generalized boolean: true when there was an entry to remove, and false when there wasn't.  Removing a key that isn't there does no harm.  Don't store `NIL` when you mean to remove an entry, though.  As the last exercise showed, a key whose value is `NIL` is still in the table, and `hash-table-count` still counts it.

`clrhash` empties the table and returns it, which is why you can pass the result straight to `hash-table-count`.  It's the same table, not a new one, so every variable that refers to it now sees it empty.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-02-found-not-found/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-04-choosing-test/">Next &raquo;</a><li>
</ul>
