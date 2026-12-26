<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Truth Tables</li>
</ol>

## Exercise 1.27.2

# Truth Tables

A logical operator with two arguments only has four possible combinations of true and false to deal with, so you can describe it completely by listing its result for each one.  This list is called a *truth table*, and two operators with the same truth table are the same operator, no matter how differently they are written.

### In the File

Add to the end of `logic.lisp`:

```lisp
(defun truth-values (count)
  "Return a list of every combination of COUNT truth values."
  (if (zerop count)
      (list '())
      (loop with others = (truth-values (1- count))
            for value in '(t nil)
            append (loop for other in others
                         collect (cons value other)))))

(defun truth-table (function count)
  "Return a row for every combination of COUNT arguments to FUNCTION.
Each row is a list of the arguments, followed by the result, T or NIL."
  (loop for arguments in (truth-values count)
        for result = (if (apply function arguments) t nil)
        collect (append arguments (list result))))

(defun print-truth-table (function &rest names)
  "Print the truth table of FUNCTION, with NAMES for its arguments."
  (format t "~{~6A~}RESULT~%" names)
  (loop for row in (truth-table function (length names))
        do (format t "~{~6A~}~%" row)))
```

### In the REPL

```lisp
(load "logic.lisp")

(truth-values 2)

(print-truth-table #'implies "P" "Q")

(print-truth-table (lambda (p q r) (and p (or q r))) "P" "Q" "R")

(equal (truth-table #'exclusive-or 2)
       (truth-table (lambda (p q) (or (and p (not q)) (and q (not p)))) 2))

(equal (truth-table #'implies 2)
       (truth-table (lambda (p q) (implies q p)) 2))

(length (truth-values 10))
```

### What You Should See

```lisp
* (load "logic.lisp")
T

* (truth-values 2)
((T T) (T NIL) (NIL T) (NIL NIL))

* (print-truth-table #'implies "P" "Q")
P     Q     RESULT
T     T     T
T     NIL   NIL
NIL   T     T
NIL   NIL   T
NIL

* (print-truth-table (lambda (p q r) (and p (or q r))) "P" "Q" "R")
P     Q     R     RESULT
T     T     T     T
T     T     NIL   T
T     NIL   T     T
T     NIL   NIL   NIL
NIL   T     T     NIL
NIL   T     NIL   NIL
NIL   NIL   T     NIL
NIL   NIL   NIL   NIL
NIL

* (equal (truth-table #'exclusive-or 2)
         (truth-table (lambda (p q) (or (and p (not q)) (and q (not p)))) 2))
T

* (equal (truth-table #'implies 2)
         (truth-table (lambda (p q) (implies q p)) 2))
NIL

* (length (truth-values 10))
1024
```

`truth-values` is recursive.  To find every combination of three values, it starts with every combination of two, and adds a `T` to the front of each one, and then a `NIL`.  The recursion ends at zero values, where there is exactly one combination, the empty list.

With `apply`, `truth-table` can call a function with any number of arguments, so you can use it for operators of your own that depend on three conditions or more.  It also converts each result to `T` or `NIL`, which allows you to compare two tables with `equal`.

The first comparison shows that there is more than one way to write the same operator.  The second one shows that you can't exchange the two arguments of `implies`, as you can with `and` and `or`.  "If the ship is docked, then the hatch is open" is not the same claim as "if the hatch is open, then the ship is docked".

Each argument you add makes the table twice as long, so with ten of them, you already have over a thousand rows.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-01-operators/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-03-exhaustion/">Next &raquo;</a><li>
</ul>
