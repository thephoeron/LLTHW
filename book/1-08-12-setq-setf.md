<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-08-00-variables/">Variables, Parameters, and Constants</a></li>
  <li class="active">SETQ vs SETF</li>
</ol>

## Exercise 1.8.12

# SETQ vs SETF

Common Lisp has two operators for assignment.  `setq` is the older one: it assigns variables, and only variables.  `setf` is more general: it assigns any *place*, including variables, the elements of lists from Chapter 1.4 and of arrays from Chapter 1.7, and many more.  Both can take several pairs of places and values, and both assign them in order and return the last value.

### In the REPL

```lisp
(defparameter *kip* nil)

(defparameter *peewee* nil)

(setq *kip* "Kip" *peewee* "Peewee")

(list *kip* *peewee*)

(defparameter *tanks* (vector 10 10))

(setf (aref *tanks* 1) 50)

*tanks*

(setq (aref *tanks* 1) 50)
```

### What You Should See

```lisp
* (defparameter *kip* nil)
*KIP*

* (defparameter *peewee* nil)
*PEEWEE*

* (setq *kip* "Kip" *peewee* "Peewee")
"Peewee"

* (list *kip* *peewee*)
("Kip" "Peewee")

* (defparameter *tanks* (vector 10 10))
*TANKS*

* (setf (aref *tanks* 1) 50)
50

* *tanks*
#(10 50)

* (setq (aref *tanks* 1) 50)
;; Error (PROGRAM-ERROR): Variable name is not a symbol: (AREF *TANKS* 1).
```

`setq` assigns `*kip*` and then `*peewee*`, and returns the last value, `"Peewee"`.  `setf` assigns element 1 of `*tanks*`, which is a place but not a variable.  The same form with `setq` is a mistake, because `(aref *tanks* 1)` isn't a symbol, so it can't name a variable.  The Standard says only that `setq` takes symbols naming variables; SBCL refuses the form when it compiles it, and prints a compiler note before the error.

When the place is a variable, `setf` simply expands into `setq`, so there's no cost to using `setf` everywhere.  Most Lispers do, and so will this book.  You'll still see `setq` in older code, and in Emacs Lisp, so it's worth recognizing.

<ul class="pager">
  <li class="previous"><a href="/book/1-08-11-special-parameters/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-08-13-incf-decf/">Next &raquo;</a><li>
</ul>
