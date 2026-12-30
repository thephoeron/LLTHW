<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-hash-tables/">Hash Tables</a></li>
  <li class="active">From ALISTs to Hash Tables, and Back</li>
</ol>

## Exercise 1.14.12

# From ALISTs to Hash Tables, and Back

Alists are easy to type, print and save in a file, and hash tables are quick to search, so it's common to keep data as an alist and turn it into a table when your program starts.  The Standard has no function for that, but you can write one in a few lines, and another to go back.

### In the REPL

```lisp
(defun alist-to-table (alist &key (test 'eql))
  (let ((table (make-hash-table :test test)))
    (dolist (entry (reverse alist) table)
      (setf (gethash (car entry) table) (cdr entry)))))

(defun table-to-alist (table)
  (let ((alist '()))
    (maphash (lambda (key value)
               (push (cons key value) alist))
             table)
    alist))

(defparameter *ranks*
  '(("Max" . :chartman) ("Hendrix" . :astrogator) ("Max" . :steward)))

(defparameter *rank-table* (alist-to-table *ranks* :test 'equal))

(cdr (assoc "Max" *ranks* :test #'equal))

(gethash "Max" *rank-table*)

(length *ranks*)

(hash-table-count *rank-table*)

(sort (table-to-alist *rank-table*) #'string< :key #'car)

(defparameter *copy*
  (alist-to-table (table-to-alist *rank-table*) :test 'equal))

(eql *rank-table* *copy*)

(equal *rank-table* *copy*)

(equalp *rank-table* *copy*)
```

### What You Should See

```lisp
* (defun alist-to-table (alist &key (test 'eql))
    (let ((table (make-hash-table :test test)))
      (dolist (entry (reverse alist) table)
        (setf (gethash (car entry) table) (cdr entry)))))
ALIST-TO-TABLE

* (defun table-to-alist (table)
    (let ((alist '()))
      (maphash (lambda (key value)
                 (push (cons key value) alist))
               table)
      alist))
TABLE-TO-ALIST

* (defparameter *ranks*
    '(("Max" . :chartman) ("Hendrix" . :astrogator) ("Max" . :steward)))
*RANKS*

* (defparameter *rank-table* (alist-to-table *ranks* :test 'equal))
*RANK-TABLE*

* (cdr (assoc "Max" *ranks* :test #'equal))
:CHARTMAN

* (gethash "Max" *rank-table*)
:CHARTMAN
T

* (length *ranks*)
3

* (hash-table-count *rank-table*)
2

* (sort (table-to-alist *rank-table*) #'string< :key #'car)
(("Hendrix" . :ASTROGATOR) ("Max" . :CHARTMAN))

* (defparameter *copy*
    (alist-to-table (table-to-alist *rank-table*) :test 'equal))
*COPY*

* (eql *rank-table* *copy*)
NIL

* (equal *rank-table* *copy*)
NIL

* (equalp *rank-table* *copy*)
T
```

Max appears twice in `*ranks*`: once as a chartman, and once as the steward's mate he used to be.  `assoc` finds the first entry, so the table should hold that one.  But when you store two values under one key, the *last* one wins.  That's why `alist-to-table` goes through a reversed copy of the list: the first entry is stored last, and the table agrees with `assoc`.  Take out the `reverse`, and Max is demoted.

Two things are lost on the way.  The hidden entry is gone, so three entries became two, and so is the order, since a table has none.  That's why the example sorts the alist it gets back.  If either of those matters to you, keep the original alist.

The last three forms compare the table with a copy of itself.  They're two objects, so they aren't `eql`, and `equal` doesn't look inside hash tables, so they aren't `equal`, either.  `equalp` does look inside.  It says yes when both tables have the same test and the same number of entries, and every key in one has a value in the other that's `equalp` to its own.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-11-with-hash-table-iterator/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-13-choosing/">Next &raquo;</a><li>
</ul>
