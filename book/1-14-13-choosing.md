<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-hash-tables/">Hash Tables</a></li>
  <li class="active">Hash Table, ALIST, or PLIST?</li>
</ol>

## Exercise 1.14.13

# Hash Table, ALIST, or PLIST?

You now have three ways to look up a value by its key.  Exercise 1.5.8 promised that hash tables find a key in roughly the same time, however many entries they hold.  Before you choose between them, it's worth seeing that for yourself.

`get-internal-real-time` returns the time as a whole number of small units, so calling it before and after some work, and subtracting, tells you how long the work took.

### In the REPL

```lisp
(defparameter *long-alist* '())

(defparameter *big-table* (make-hash-table :size 10000))

(dotimes (n 10000)
  (push (cons n (* n n)) *long-alist*)
  (setf (gethash n *big-table*) (* n n)))

(cdr (assoc 12 *long-alist*))

(gethash 12 *big-table*)

(defun time-lookups (lookup)
  (let ((start (get-internal-real-time)))
    (dotimes (n 10000)
      (funcall lookup))
    (- (get-internal-real-time) start)))

(time-lookups (lambda () (assoc 12 *long-alist*)))

(time-lookups (lambda () (gethash 12 *big-table*)))
```

### What You Should See

```lisp
* (defparameter *long-alist* '())
*LONG-ALIST*

* (defparameter *big-table* (make-hash-table :size 10000))
*BIG-TABLE*

* (dotimes (n 10000)
    (push (cons n (* n n)) *long-alist*)
    (setf (gethash n *big-table*) (* n n)))
NIL

* (cdr (assoc 12 *long-alist*))
144

* (gethash 12 *big-table*)
144
T

* (defun time-lookups (lookup)
    (let ((start (get-internal-real-time)))
      (dotimes (n 10000)
        (funcall lookup))
      (- (get-internal-real-time) start)))
TIME-LOOKUPS

* (time-lookups (lambda () (assoc 12 *long-alist*)))
236000

* (time-lookups (lambda () (gethash 12 *big-table*)))
0
```

Your times will be different, and they'll change every time you try it, but the gap between them won't go away.  In SBCL, the units are millionths of a second; the constant `internal-time-units-per-second` tells you how many there are in your Lisp.  The key `12` was added early, so `push` left it near the end of the alist, and every `assoc` had to walk past almost ten thousand entries to reach it.  `gethash` went almost straight there, so quickly that the clock may not have moved at all.

`:size` is a hint: it tells the table roughly how many entries to expect, so that it doesn't have to grow as you add them.  The table still grows if it needs to, and your implementation is free to ignore the hint.

So why not use hash tables for everything?  Because for a handful of entries, walking a short list is just as quick, and lists can do things that tables can't:

* Use an *alist* for small collections, when the order matters, when you want to type the data into your program or print it back out, or when you want to add an entry to the front without changing the list that others are using.
* Use a *plist* for a few properties of one thing, especially when the keys are keywords, or when you want to pass the whole list to a function as keyword arguments.
* Use a *hash table* when there are more than a few dozen entries, when you'll look things up again and again, or when you're counting and grouping.

If you're not sure, start with the one that makes your code easiest to read.  When only a few functions touch the data directly, as with `scan-sector` in Exercise 1.14.6, changing your mind later means changing only those functions.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-12-alists-and-back/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-14-writing-your-own/">Next &raquo;</a><li>
</ul>
