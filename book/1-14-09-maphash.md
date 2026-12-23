<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-hash-tables/">Hash Tables</a></li>
  <li class="active">MAPHASH</li>
</ol>

## Exercise 1.14.9

# MAPHASH

Looking up one key at a time is what hash tables are best at, but sooner or later you'll want to see everything in one.  `maphash` takes a function of two arguments and a table, and calls the function on the key and value of every entry.

### In the REPL

```lisp
(defparameter *berths* (make-hash-table))

(setf (gethash 'matt *berths*) 3)

(setf (gethash 'tex *berths*) 1)

(setf (gethash 'oscar *berths*) 2)

(maphash (lambda (name berth)
           (format t "~A has berth ~D.~%" name berth))
         *berths*)

(defun table-entries (table)
  (let ((entries '()))
    (maphash (lambda (key value)
               (push (list key value) entries))
             table)
    entries))

(table-entries *berths*)

(sort (table-entries *berths*) #'< :key #'second)

(sort (table-entries *berths*) #'string< :key #'first)
```

### What You Should See

```lisp
* (defparameter *berths* (make-hash-table))
*BERTHS*

* (setf (gethash 'matt *berths*) 3)
3

* (setf (gethash 'tex *berths*) 1)
1

* (setf (gethash 'oscar *berths*) 2)
2

* (maphash (lambda (name berth)
             (format t "~A has berth ~D.~%" name berth))
           *berths*)
MATT has berth 3.
TEX has berth 1.
OSCAR has berth 2.
NIL

* (defun table-entries (table)
    (let ((entries '()))
      (maphash (lambda (key value)
                 (push (list key value) entries))
               table)
      entries))
TABLE-ENTRIES

* (table-entries *berths*)
((OSCAR 2) (TEX 1) (MATT 3))

* (sort (table-entries *berths*) #'< :key #'second)
((TEX 1) (OSCAR 2) (MATT 3))

* (sort (table-entries *berths*) #'string< :key #'first)
((MATT 3) (OSCAR 2) (TEX 1))
```

`maphash` is for side effects.  It always returns `NIL`, whatever your function returns, so to get anything back, you have to collect it yourself.  `table-entries` shows the usual way: the `lambda` closes over `entries`, as you learned in Chapter 1.10, and pushes a list for each entry onto it.

The Standard makes no promise about the order in which `maphash` visits the entries.  SBCL happens to visit these in the order you added them, but that's an accident of how its tables work inside, and your Lisp may do something else.  Never write code that depends on it.

When the order matters, sort the entries.  `sort` takes a sequence and a predicate that says whether one element belongs before another, and an optional `:key` function, which picks out the part of each element to compare.  Here `#'<` with `:key #'second` puts the berths in order, and `#'string<` with `:key #'first` puts the names in order; as you saw in Exercise 1.13.9, `string<` accepts symbols as well as strings.

Be careful with `sort`, though.  It's *destructive*: it's allowed to take apart the list you give it and reuse its conses, so afterwards a variable that held the original list may hold only part of it.  Always use the value `sort` returns, and if you need the original, too, sort a copy made with `copy-list`.  `table-entries` builds a new list every time you call it, so there's nothing here to lose.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-08-counting-grouping/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-10-changing-while-walking/">Next &raquo;</a><li>
</ul>
