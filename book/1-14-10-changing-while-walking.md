<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-hash-tables/">Hash Tables</a></li>
  <li class="active">Changing a Table While You Walk It</li>
</ol>

## Exercise 1.14.10

# Changing a Table While You Walk It

You can change a hash table while `maphash` is walking through it, but only in two ways.  Your function may store a new value under the *current* key, and it may remove the *current* entry.  The Standard leaves the consequences of adding any other key, or removing any other entry, unspecified: the walk might miss entries, visit some of them twice, or go wrong altogether.

For anything else, collect what you need during the walk, and make your changes once it's over.

### In the REPL

```lisp
(defparameter *air* (make-hash-table :test 'equal))

(setf (gethash "Matt" *air*) 10)

(setf (gethash "Tex" *air*) 3)

(setf (gethash "Oscar" *air*) 8)

(maphash (lambda (name hours)
           (setf (gethash name *air*) (1- hours)))
         *air*)

(gethash "Matt" *air*)

(maphash (lambda (name hours)
           (when (< hours 5)
             (remhash name *air*)))
         *air*)

(gethash "Tex" *air*)

(defun add-spares (table)
  (let ((names '()))
    (maphash (lambda (name hours)
               (when (plusp hours)
                 (push name names)))
             table)
    (dolist (name names (hash-table-count table))
      (setf (gethash (list name :spare) table) 12))))

(add-spares *air*)

(gethash (list "Matt" :spare) *air*)
```

### What You Should See

```lisp
* (defparameter *air* (make-hash-table :test 'equal))
*AIR*

* (setf (gethash "Matt" *air*) 10)
10

* (setf (gethash "Tex" *air*) 3)
3

* (setf (gethash "Oscar" *air*) 8)
8

* (maphash (lambda (name hours)
             (setf (gethash name *air*) (1- hours)))
           *air*)
NIL

* (gethash "Matt" *air*)
9
T

* (maphash (lambda (name hours)
             (when (< hours 5)
               (remhash name *air*)))
           *air*)
NIL

* (gethash "Tex" *air*)
NIL
NIL

* (defun add-spares (table)
    (let ((names '()))
      (maphash (lambda (name hours)
                 (when (plusp hours)
                   (push name names)))
               table)
      (dolist (name names (hash-table-count table))
        (setf (gethash (list name :spare) table) 12))))
ADD-SPARES

* (add-spares *air*)
4

* (gethash (list "Matt" :spare) *air*)
12
T
```

The first walk takes an hour of air from everyone, by storing a new value under the key it's looking at.  The second removes anyone with less than five hours left, again only touching the current entry, and Tex, who was down to two, is gone from the table.  He's back aboard, refilling his tanks.  Both are allowed.

`add-spares` needs to add new keys, which isn't, so it works in two steps.  First it walks the table and only collects names.  Then, with the walk finished, `dolist` goes through the names and adds a spare tank for each.  Two cadets with a spare each make four entries.

The same rule holds for every way of walking a table that you'll meet in this book, not just `maphash`.  If you're ever unsure whether a change is safe, collecting first always is.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-09-maphash/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-11-with-hash-table-iterator/">Next &raquo;</a><li>
</ul>
