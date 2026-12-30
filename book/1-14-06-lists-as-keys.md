<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-hash-tables/">Hash Tables</a></li>
  <li class="active">Lists as Keys</li>
</ol>

## Exercise 1.14.6

# Lists as Keys

A key can be any object at all.  In an `equal` table, that includes lists, and it gives you a simple way to look something up by two things at once: put them both in a list, and use the list as the key.

### In the REPL

```lisp
(defparameter *chart* (make-hash-table :test 'equal))

(setf (gethash '(3 4) *chart*) :asteroid)

(setf (gethash '(0 7) *chart*) :beacon)

(gethash (list 3 4) *chart*)

(gethash '(4 3) *chart*)

(defun scan-sector (x y)
  (gethash (list x y) *chart* :empty-space))

(scan-sector 0 7)

(scan-sector 5 5)

(setf (gethash '(:charity "South Pole") *chart*) :colony)

(gethash '(:charity "South Pole") *chart*)

(gethash '(:charity "south pole") *chart*)
```

### What You Should See

```lisp
* (defparameter *chart* (make-hash-table :test 'equal))
*CHART*

* (setf (gethash '(3 4) *chart*) :asteroid)
:ASTEROID

* (setf (gethash '(0 7) *chart*) :beacon)
:BEACON

* (gethash (list 3 4) *chart*)
:ASTEROID
T

* (gethash '(4 3) *chart*)
NIL
NIL

* (defun scan-sector (x y)
    (gethash (list x y) *chart* :empty-space))
SCAN-SECTOR

* (scan-sector 0 7)
:BEACON
T

* (scan-sector 5 5)
:EMPTY-SPACE
NIL

* (setf (gethash '(:charity "South Pole") *chart*) :colony)
:COLONY

* (gethash '(:charity "South Pole") *chart*)
:COLONY
T

* (gethash '(:charity "south pole") *chart*)
NIL
NIL
```

Each `(list 3 4)` is a new list, but `equal` compares lists by their contents, so the table finds the asteroid anyway.  The order of the elements counts: `(4 3)` is a different key.

`scan-sector` hides the list from the rest of your program.  Whoever calls it passes two numbers, and never needs to know how the chart stores them.  Its default value does something useful, too.  Most of space is empty, so the chart only needs entries for the sectors that have something in them.  You could do the same job with a two-dimensional array, from Chapter 1.7, but an array needs an element for every sector, whether there's anything there or not.

The elements of the list don't have to be numbers, or even all of the same type, as `(:charity "South Pole")` shows.  They're compared with `equal`, all the way down, so strings inside a key still have to match in case.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-05-equalp-tables/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-07-never-change-key/">Next &raquo;</a><li>
</ul>
