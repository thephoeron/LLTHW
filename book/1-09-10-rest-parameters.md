<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-09-00-lambda-lists/">Lambda Lists</a></li>
  <li class="active">Rest Parameters: &REST</li>
</ol>

## Exercise 1.9.10

# Rest Parameters: &REST

A parameter after `&rest` collects all the remaining arguments into a list, so a function can accept any number of them.  You first saw `&rest` in Exercises 1.1.5 and 1.1.7, where functions used it to take any number of numbers; now you can see where it fits in a lambda list.

### In the REPL

```lisp
(defun total (&rest scores)
  (apply #'+ scores))

(total)

(total 120 90 150)

(defun table (dealer &rest others)
  (list :dealer dealer :others others))

(table "Hugh")

(table "Hugh" "Barbara" "Karen" "Duke")
```

### What You Should See

```lisp
* (defun total (&rest scores)
    (apply #'+ scores))
TOTAL

* (total)
0

* (total 120 90 150)
360

* (defun table (dealer &rest others)
    (list :dealer dealer :others others))
TABLE

* (table "Hugh")
(:DEALER "Hugh" :OTHERS NIL)

* (table "Hugh" "Barbara" "Karen" "Duke")
(:DEALER "Hugh" :OTHERS ("Barbara" "Karen" "Duke"))
```

`total` accepts any number of scores, including none at all, and passes their list to `+` with `apply`, from Exercise 1.9.6.  `table` requires a dealer and collects any other players into `others`, which is `NIL`, the empty list, when there aren't any.

There's one thing you must never do with a rest list: change it.  When a function is called through `apply`, the Standard allows its rest list to share structure with the last argument to `apply`---the very list the caller passed in.  A function can't tell how it was called, so changing its rest list with `setf` or a destructive function might change the caller's data too, the kind of sharing you met in Exercise 1.4.18.  If you need a changed version, make a copy first with `copy-list`.

<ul class="pager">
  <li class="previous"><a href="/book/1-09-09-default-values/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-09-11-keyword-parameters/">Next &raquo;</a><li>
</ul>
