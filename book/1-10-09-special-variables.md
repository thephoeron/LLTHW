<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-10-00-closures/">Closures</a></li>
  <li class="active">Closures and Special Variables</li>
</ol>

## Exercise 1.10.9

# Closures and Special Variables

Closures capture lexical bindings, but never dynamic ones.  A closure that refers to a special variable uses whichever binding is in effect when it's *called*, just like any other function that refers to that variable, as you saw in Exercise 1.8.10.  To capture a special variable's value at the moment a closure is made, copy it into a lexical variable first.

### In the REPL

```lisp
(defparameter *location* "Luna City")

(defun make-reporter ()
  (lambda () *location*))

(defparameter *report* (make-reporter))

(funcall *report*)

(let ((*location* "Mars"))
  (funcall *report*))

(defun make-snapshot ()
  (let ((where *location*))
    (lambda () where)))

(defparameter *snapshot* (make-snapshot))

(let ((*location* "Mars"))
  (list (funcall *report*) (funcall *snapshot*)))
```

### What You Should See

```lisp
* (defparameter *location* "Luna City")
*LOCATION*

* (defun make-reporter ()
    (lambda () *location*))
MAKE-REPORTER

* (defparameter *report* (make-reporter))
*REPORT*

* (funcall *report*)
"Luna City"

* (let ((*location* "Mars"))
    (funcall *report*))
"Mars"

* (defun make-snapshot ()
    (let ((where *location*))
      (lambda () where)))
MAKE-SNAPSHOT

* (defparameter *snapshot* (make-snapshot))
*SNAPSHOT*

* (let ((*location* "Mars"))
    (list (funcall *report*) (funcall *snapshot*)))
("Mars" "Luna City")
```

The closure in `*report*` refers to `*location*`, which is special, so it captures nothing: inside a `let` that rebinds `*location*` to `"Mars"`, the closure sees `"Mars"`.  `make-snapshot` copies the value of `*location*` into the lexical variable `where`, and its closure captures that binding instead, so it still reports `"Luna City"` even while `*location*` is `"Mars"`.

Both behaviours are useful.  A closure that follows a special variable can be told what to do by whoever calls it, while a snapshot remembers how things were when it was made.  Just be sure you know which one you're writing---the earmuffs on `*location*` are your warning.

<ul class="pager">
  <li class="previous"><a href="/book/1-10-08-bindings-not-values/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-10-10-defun-closures/">Next &raquo;</a><li>
</ul>
