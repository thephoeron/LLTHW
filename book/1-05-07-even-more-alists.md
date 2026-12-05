<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-05-00-lookups-trees/">Look-up Lists and Trees</a></li>
  <li class="active">Even More ALISTs</li>
</ol>

## Exercise 1.5.7

# Even More ALISTs

To remove an entry from an alist without changing the original, you can use `remove` with `:key #'car`, which tells `remove` to compare each pair's car against the key.  To change a value in place, use `setf` on the `cdr` of the pair that `assoc` returns.

Changing an alist in place brings back the shared-structure question from Exercise 1.4.18: who else can see the pairs you are changing?

### In the REPL

```lisp
(defparameter *config* (list (cons :colour "teal") (cons :size 12) (cons :font "mono")))

(remove :size *config* :key #'car)

*config*

(setf (cdr (assoc :colour *config*)) "orange")

*config*

(defparameter *backup* (copy-alist *config*))

(defparameter *shallow* (copy-list *config*))

(setf (cdr (assoc :size *config*)) 14)

*backup*

*shallow*

(setf (cdr (assoc :weight *config*)) "bold")
```

### What You Should See

```lisp
* (defparameter *config* (list (cons :colour "teal") (cons :size 12) (cons :font "mono")))
*CONFIG*

* (remove :size *config* :key #'car)
((:COLOUR . "teal") (:FONT . "mono"))

* *config*
((:COLOUR . "teal") (:SIZE . 12) (:FONT . "mono"))

* (setf (cdr (assoc :colour *config*)) "orange")
"orange"

* *config*
((:COLOUR . "orange") (:SIZE . 12) (:FONT . "mono"))

* (defparameter *backup* (copy-alist *config*))
*BACKUP*

* (defparameter *shallow* (copy-list *config*))
*SHALLOW*

* (setf (cdr (assoc :size *config*)) 14)
14

* *backup*
((:COLOUR . "orange") (:SIZE . 12) (:FONT . "mono"))

* *shallow*
((:COLOUR . "orange") (:SIZE . 14) (:FONT . "mono"))

* (setf (cdr (assoc :weight *config*)) "bold")
;; Error (TYPE-ERROR): The value NIL is not of type CONS
```

`remove` returns a copy of `*config*` without the `:size` entry, and `*config*` itself is unchanged.  `(setf (cdr (assoc :colour *config*)) "orange")` is different: it changes the cdr of the existing pair, so `*config*` really does change.

The next part shows why that matters.  `copy-alist` copies the list *and* every pair in it, while `copy-list` only copies the list's own cells, so its elements are the very same pairs as in `*config*`.  When you change the `:size` pair in `*config*`, `*backup*` keeps the old value, but `*shallow*` sees the change.  If you plan to change pairs in place, copy the alist with `copy-alist`.

The last form is a counterexample.  There is no `:weight` entry, so `assoc` returns `NIL`, and you can't set the `cdr` of `NIL`.  Before changing a value in place, make sure the pair exists---or add a new pair with `push` or `acons`, as you did in the last two exercises.

<ul class="pager">
  <li class="previous"><a href="/book/1-05-06-more-alists/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-05-08-efficiency/">Next &raquo;</a><li>
</ul>
