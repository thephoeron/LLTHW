<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-hash-tables/">Hash Tables</a></li>
  <li class="active">Never Change a Key</li>
</ol>

## Exercise 1.14.7

# Never Change a Key

A hash table decides where an entry belongs by looking at its key, when you store it.  So what happens if the key changes afterwards?

The Standard has an answer, and it isn't a comforting one: once you modify a key in a way that the table's test can see, the consequences of using it are *unspecified*.  The entry might be found, or it might seem to vanish while `hash-table-count` still counts it, and it can differ from one Lisp to the next.  That's why there's no transcript of it here.  There's nothing you *should* see.

What you can see is how to avoid it.

### In the REPL

```lisp
(defparameter *position* (list 3 4))

(defparameter *contacts* (make-hash-table :test 'equal))

(setf (gethash (copy-list *position*) *contacts*) :asteroid)

(setf (first *position*) 5)

*position*

(gethash '(3 4) *contacts*)

(gethash *position* *contacts*)

(defparameter *owners* (make-hash-table :test 'eq))

(setf (gethash *position* *owners*) :randolph)

(setf (first *position*) 6)

(gethash *position* *owners*)

(gethash (list 6 4) *owners*)
```

### What You Should See

```lisp
* (defparameter *position* (list 3 4))
*POSITION*

* (defparameter *contacts* (make-hash-table :test 'equal))
*CONTACTS*

* (setf (gethash (copy-list *position*) *contacts*) :asteroid)
:ASTEROID

* (setf (first *position*) 5)
5

* *position*
(5 4)

* (gethash '(3 4) *contacts*)
:ASTEROID
T

* (gethash *position* *contacts*)
NIL
NIL

* (defparameter *owners* (make-hash-table :test 'eq))
*OWNERS*

* (setf (gethash *position* *owners*) :randolph)
:RANDOLPH

* (setf (first *position*) 6)
6

* (gethash *position* *owners*)
:RANDOLPH
T

* (gethash (list 6 4) *owners*)
NIL
NIL
```

`copy-list` is what makes this safe.  The key in `*contacts*` is a new list, which nothing else refers to, so changing `*position*` can't touch it.  Without the copy, the table and the variable would share one list, the kind of shared structure you met in Exercise 1.4.18, and changing one would change the other.  `copy-list` only copies the top level, so if your key has lists or strings inside it, copy those, too: `copy-tree` copies a list all the way down, as you saw in Exercise 1.5.9, and `copy-seq` makes a new copy of a string, or of any other sequence.

`*owners*` shows the exception.  An `eq` table doesn't look inside its keys; it only asks whether they're the same object.  Changing the list's contents doesn't change which list it is, so the table still finds it.  The other side of that bargain is the last form: another list with the same contents is a different key.

The rule is easy to follow in practice.  Symbols, numbers and characters can't be modified, so they're always safe.  When you use a list or a string as a key in an `equal` or `equalp` table, either copy it first, or never change it again.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-06-lists-as-keys/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-08-counting-grouping/">Next &raquo;</a><li>
</ul>
