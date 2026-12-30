<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-hash-tables/">Hash Tables</a></li>
  <li class="active">Counting and Grouping</li>
</ol>

## Exercise 1.14.8

# Counting and Grouping

Two jobs come up so often that you should learn their solutions by heart: counting how many times each thing appears, and sorting things into groups.  Both take one line with a hash table, because a call to `gethash` is a place, and macros that work on places, like `incf` from Exercise 1.8.13 and `push` from Exercise 1.4.10, work on it, too.

### In the REPL

```lisp
(defparameter *roster*
  '((max :earth) (sam :earth) (ellie :nova-terra) (chips :halcyon)))

(defun count-homes (roster)
  (let ((counts (make-hash-table)))
    (dolist (person roster counts)
      (incf (gethash (second person) counts 0)))))

(defparameter *counts* (count-homes *roster*))

(gethash :earth *counts*)

(gethash :nova-terra *counts*)

(gethash :mars *counts* 0)

(incf (gethash :mars *counts*))

(defun group-by-home (roster)
  (let ((groups (make-hash-table)))
    (dolist (person roster groups)
      (push (first person) (gethash (second person) groups)))))

(defparameter *groups* (group-by-home *roster*))

(gethash :earth *groups*)

(gethash :mars *groups*)
```

### What You Should See

```lisp
* (defparameter *roster*
    '((max :earth) (sam :earth) (ellie :nova-terra) (chips :halcyon)))
*ROSTER*

* (defun count-homes (roster)
    (let ((counts (make-hash-table)))
      (dolist (person roster counts)
        (incf (gethash (second person) counts 0)))))
COUNT-HOMES

* (defparameter *counts* (count-homes *roster*))
*COUNTS*

* (gethash :earth *counts*)
2
T

* (gethash :nova-terra *counts*)
1
T

* (gethash :mars *counts* 0)
0
NIL

* (incf (gethash :mars *counts*))
;; Error (TYPE-ERROR): The value NIL is not of type NUMBER

* (defun group-by-home (roster)
    (let ((groups (make-hash-table)))
      (dolist (person roster groups)
        (push (first person) (gethash (second person) groups)))))
GROUP-BY-HOME

* (defparameter *groups* (group-by-home *roster*))
*GROUPS*

* (gethash :earth *groups*)
(SAM MAX)
T

* (gethash :mars *groups*)
NIL
NIL
```

`count-homes` steps through the roster with `dolist`, and adds 1 to the count for each person's home world.  The default is what makes it work.  The first time a world comes up, there's no entry for it, so `gethash` returns `0`, `incf` adds 1, and the result is stored under the new key.  Leave the default out, as in `(incf (gethash :mars *counts*))`, and `incf` tries to add 1 to `NIL`, which isn't a number.

`group-by-home` doesn't need a default, because the one you get for free is exactly right.  `NIL` is the empty list, so `push` can add the first person to it.  Since `push` adds to the front, each group comes out in the reverse of the roster's order: Sam, then Max.  When the order matters, `reverse` each group when you're done.

Both functions give the table as `dolist`'s third element, its result form, so it's returned once the list runs out.  You could write either of them with an alist, but you'd have to search it once for every person.  With a hash table, each person takes about the same time, however many worlds there are.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-07-never-change-key/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-09-maphash/">Next &raquo;</a><li>
</ul>
