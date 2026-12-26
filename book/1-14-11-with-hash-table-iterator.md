<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-hash-tables/">Hash Tables</a></li>
  <li class="active">WITH-HASH-TABLE-ITERATOR</li>
</ol>

## Exercise 1.14.11

# WITH-HASH-TABLE-ITERATOR

`maphash` is in charge of the walk: it calls your function, once for every entry, until there are none left.  `with-hash-table-iterator` puts you in charge instead.  It takes a name of your choosing and a table, and within its body, each call to that name gives you the next entry.

Each call returns three values.  The first is true if there was another entry, and the other two are its key and its value.  When the entries run out, you get a single `NIL`.

### In the REPL

```lisp
(defparameter *watch* (make-hash-table))

(setf (gethash 'matt *watch*) 4)

(with-hash-table-iterator (next-entry *watch*)
  (list (multiple-value-list (next-entry))
        (multiple-value-list (next-entry))))

(setf (gethash 'tex *watch*) 8)

(setf (gethash 'oscar *watch*) 0)

(defun find-entry (test table)
  (with-hash-table-iterator (next-entry table)
    (labels ((search-on ()
               (multiple-value-bind (more key value) (next-entry)
                 (cond ((not more) nil)
                       ((funcall test value) (list key value))
                       (t (search-on))))))
      (search-on))))

(find-entry #'zerop *watch*)

(find-entry #'minusp *watch*)
```

### What You Should See

```lisp
* (defparameter *watch* (make-hash-table))
*WATCH*

* (setf (gethash 'matt *watch*) 4)
4

* (with-hash-table-iterator (next-entry *watch*)
    (list (multiple-value-list (next-entry))
          (multiple-value-list (next-entry))))
((T MATT 4) (NIL))

* (setf (gethash 'tex *watch*) 8)
8

* (setf (gethash 'oscar *watch*) 0)
0

* (defun find-entry (test table)
    (with-hash-table-iterator (next-entry table)
      (labels ((search-on ()
                 (multiple-value-bind (more key value) (next-entry)
                   (cond ((not more) nil)
                         ((funcall test value) (list key value))
                         (t (search-on))))))
        (search-on))))
FIND-ENTRY

* (find-entry #'zerop *watch*)
(OSCAR 0)

* (find-entry #'minusp *watch*)
NIL
```

`multiple-value-list` collects all of a form's values into a list, which lets you see them.  With one entry in the table, the first call to `next-entry` returns true, the key and the value, and the second returns only `NIL`.  Once you've had that `NIL`, stop: the Standard leaves the consequences of asking again undefined.

`find-entry` looks for an entry whose value passes a test, and stops as soon as it finds one.  It uses a local recursive function, made with `labels` as in Exercise 1.11.4.  Each call to `search-on` asks for one entry and then does one of three things: gives up, returns what it found, or tries again.  You'll learn neater ways to repeat something in Chapter 1.16.

`next-entry` looks like a function, but it's a macro that exists only inside the body.  You can call it, but you can't pass it to another function with `#'next-entry`, and you can't use it after `with-hash-table-iterator` returns.

Most of the time, `maphash` is simpler, and it's what you should reach for.  You can even stop it early, with `return-from`, as you learned in Exercise 1.11.2.  Save `with-hash-table-iterator` for when you need to decide for yourself when to take the next entry, such as when you're stepping through two tables at once.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-10-changing-while-walking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-12-alists-and-back/">Next &raquo;</a><li>
</ul>
