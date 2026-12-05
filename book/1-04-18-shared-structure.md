<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-04-00-lists/">Lists and List Operations</a></li>
  <li class="active">Shared Structure</li>
</ol>

## Exercise 1.4.18

# Shared Structure

Circular lists are an extreme case of something much more common: *shared structure*, where two lists contain the very same cons-cells.  You have already seen it happen with `push`, `append`, and `nconc`.  Sharing saves time and memory, but it means that changing one list can change another.

### In the REPL

```lisp
(defparameter *tail* (list 3 4))

(defparameter *x* (cons 1 *tail*))

(defparameter *y* (cons 2 *tail*))

(eq (cdr *x*) (cdr *y*))

(setf (car *tail*) 'three)

*x*

*y*

(defparameter *z* (cons 2 (copy-list *tail*)))

(setf (car *tail*) 3)

*z*

(setf *print-circle* t)

(list *x* *y*)
```

### What You Should See

```lisp
* (defparameter *tail* (list 3 4))
*TAIL*

* (defparameter *x* (cons 1 *tail*))
*X*

* (defparameter *y* (cons 2 *tail*))
*Y*

* (eq (cdr *x*) (cdr *y*))
T

* (setf (car *tail*) 'three)
THREE

* *x*
(1 THREE 4)

* *y*
(2 THREE 4)

* (defparameter *z* (cons 2 (copy-list *tail*)))
*Z*

* (setf (car *tail*) 3)
3

* *z*
(2 THREE 4)

* (setf *print-circle* t)
T

* (list *x* *y*)
((1 . #1=(3 4)) (2 . #1#))
```

`*x*` and `*y*` each start with their own new cell, but their tails are the same list, `*tail*`---`eq` confirms it.  So when you change the car of `*tail*`, the change shows up in *both* lists:

```mermaid
flowchart LR
    x(["*x*"]) --> x1["1 | •"] --> t1["3 | •"] --> t2["4 | NIL"]
    y(["*y*"]) --> y1["2 | •"] --> t1
    tail(["*tail*"]) --> t1
```

`*z*` was built from `(copy-list *tail*)` instead, which makes fresh cons-cells with the same elements.  When you change `*tail*` back, `*z*` doesn't change: it still holds `THREE`, the value that was in `*tail*` when the copy was made.

The last form uses `*print-circle*` again.  With it turned on, the printer labels any structure it sees more than once, not just circular structure, so `#1=(3 4)` and `#1#` show you exactly which part of the two lists is shared.

Shared structure isn't a bug---much of Lisp's efficiency depends on it.  But before you change a list destructively, ask yourself whether anything else might be sharing it, and copy it first if you aren't sure.

<ul class="pager">
  <li class="previous"><a href="/book/1-04-17-circular-lists/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-04-19-quoting/">Next &raquo;</a><li>
</ul>
