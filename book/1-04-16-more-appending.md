<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-04-00-lists/">Lists and List Operations</a></li>
  <li class="active">More Appending</li>
</ol>

## Exercise 1.4.16

# More Appending

`append` copies every list except the last one, so it never changes its arguments.  Copying takes time and memory, though, and sometimes you know you won't need the original lists any more.  `nconc` joins lists *destructively*: instead of copying, it changes the cdr of the last cell of each list to point to the next list.  As you might remember from Chapter 1.1, destructive functions in Common Lisp often have names beginning with `n`.

### In the REPL

```lisp
(defparameter *front* (list 1 2))

(defparameter *back* (list 3 4))

(append *front* *back*)

*front*

(nconc *front* *back*)

*front*

(eq (cddr *front*) *back*)

(defparameter *empty* nil)

(nconc *empty* (list 5))

*empty*
```

### What You Should See

```lisp
* (defparameter *front* (list 1 2))
*FRONT*

* (defparameter *back* (list 3 4))
*BACK*

* (append *front* *back*)
(1 2 3 4)

* *front*
(1 2)

* (nconc *front* *back*)
(1 2 3 4)

* *front*
(1 2 3 4)

* (eq (cddr *front*) *back*)
T

* (defparameter *empty* nil)
*EMPTY*

* (nconc *empty* (list 5))
(5)

* *empty*
NIL
```

After `append`, `*front*` is still `(1 2)`.  After `nconc`, `*front*` is `(1 2 3 4)`---its last cell now points to the first cell of `*back*`, and `eq` confirms that the tail of `*front*` *is* `*back*`, not a copy of it:

```mermaid
flowchart LR
    front(["*front*"]) --> a["1 | •"] --> b["2 | •"] --> c["3 | •"] --> d["4 | NIL"]
    back(["*back*"]) --> c
```

The last three forms show a trap.  `*empty*` holds `nil`, and `nil` has no last cell to change, so `nconc` simply returns the other list---and `*empty*` is still `NIL` afterwards.  With destructive functions, always use the return value, as in `(setf *empty* (nconc *empty* (list 5)))`, rather than counting on the variable being updated.

Never use `nconc` on a quoted literal list, either.  Just as you saw in Exercise 1.4.7, modifying a literal has undefined consequences, and the bugs it causes can be very hard to track down.

<ul class="pager">
  <li class="previous"><a href="/book/1-04-15-appending/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-04-17-circular-lists/">Next &raquo;</a><li>
</ul>
