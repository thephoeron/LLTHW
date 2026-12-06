<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-10-00-closures/">Closures</a></li>
  <li class="active">Closures Capture Bindings, Not Values</li>
</ol>

## Exercise 1.10.8

# Closures Capture Bindings, Not Values

A closure doesn't capture the *values* of the variables it uses; it captures their *bindings*.  If the value in a binding changes later, the closure sees the new value.  Usually that's what you want---the counters in the last two exercises depend on it---but it can catch you out when you make closures in a loop.  This exercise uses `mapcar`, which calls a function on each element of a list and returns a list of the results; you'll learn it properly in Chapter 1.17.

### In the REPL

```lisp
(defparameter *callers* nil)

(dotimes (i 3)
  (push (lambda () i) *callers*))

(mapcar #'funcall *callers*)

(setf *callers* nil)

(dotimes (i 3)
  (let ((i i))
    (push (lambda () i) *callers*)))

(mapcar #'funcall *callers*)
```

### What You Should See

```lisp
* (defparameter *callers* nil)
*CALLERS*

* (dotimes (i 3)
    (push (lambda () i) *callers*))
NIL

* (mapcar #'funcall *callers*)
(3 3 3)

* (setf *callers* nil)
NIL

* (dotimes (i 3)
    (let ((i i))
      (push (lambda () i) *callers*)))
NIL

* (mapcar #'funcall *callers*)
(2 1 0)
```

The first loop makes three closures, each returning `i`, and pushes them onto `*callers*`.  You might expect them to return 2, 1 and 0, but in SBCL they all return 3.  The Standard says it is implementation-dependent whether `dotimes` makes a new binding of its variable on each iteration, or makes one binding and assigns it a new value each time.  SBCL does the second, so all three closures share a single binding of `i`, and by the time you call them, the loop has finished and left `i` at 3.  Another implementation may give you `(2 1 0)`; portable code can't rely on either.

The fix is to make a fresh binding yourself.  `(let ((i i)) ...)` binds a new variable named `i` on every iteration, initialized to the loop variable's current value, and each closure captures its own.  Now every implementation gives `(2 1 0)`, the last closure pushed coming first in the list.  Whenever you make closures in a loop, ask yourself which binding they'll capture.

<ul class="pager">
  <li class="previous"><a href="/book/1-10-07-sharing-state/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-10-09-special-variables/">Next &raquo;</a><li>
</ul>
