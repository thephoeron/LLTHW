<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-11-00-functions/">Functions and Macros</a></li>
  <li class="active">Recursion on Trees</li>
</ol>

## Exercise 1.11.6

# Recursion on Trees

In Exercise 1.5.10, you read `count-leaves`, which counts the leaves of a tree by calling itself on the car and the cdr of each cons.  That's the pattern for any tree built from conses: the base case is an atom, and the recursive case combines the results for the car and the cdr.  Since a function on a tree makes two recursive calls, not one, this is sometimes called *double recursion*.

### In the REPL

```lisp
(defun count-leaves (tree)
  (if (atom tree)
      (if (null tree) 0 1)
      (+ (count-leaves (car tree))
         (count-leaves (cdr tree)))))

(defparameter *family* '(jacob (hilda (deety)) (zeb deety) gay-deceiver))

(count-leaves *family*)

(defun flatten (tree)
  (if (atom tree)
      (if (null tree) nil (list tree))
      (append (flatten (car tree))
              (flatten (cdr tree)))))

(flatten *family*)

(defun depth (tree)
  (if (atom tree)
      0
      (max (1+ (depth (car tree)))
           (depth (cdr tree)))))

(depth *family*)

(depth '(jacob))
```

### What You Should See

```lisp
* (defun count-leaves (tree)
    (if (atom tree)
        (if (null tree) 0 1)
        (+ (count-leaves (car tree))
           (count-leaves (cdr tree)))))
COUNT-LEAVES

* (defparameter *family* '(jacob (hilda (deety)) (zeb deety) gay-deceiver))
*FAMILY*

* (count-leaves *family*)
6

* (defun flatten (tree)
    (if (atom tree)
        (if (null tree) nil (list tree))
        (append (flatten (car tree))
                (flatten (cdr tree)))))
FLATTEN

* (flatten *family*)
(JACOB HILDA DEETY ZEB DEETY GAY-DECEIVER)

* (defun depth (tree)
    (if (atom tree)
        0
        (max (1+ (depth (car tree)))
             (depth (cdr tree)))))
DEPTH

* (depth *family*)
3

* (depth '(jacob))
1
```

`*family*` is a tree of names, nested to show who descends from whom---at least roughly.  `count-leaves` finds its six names.  The two base cases are both atoms: `nil`, which ends a list and counts 0, and any other atom, which is a leaf and counts 1.

`flatten` uses the same shape to collect the leaves in a list, in order, by appending the results for the car and the cdr.  `depth` measures how deeply the tree is nested.  Going into a car goes one level deeper, so it adds 1; going along a cdr stays on the same level, so it doesn't; and `max` keeps the deeper of the two.  A plain list like `(jacob)` has depth 1, and `*family*` has depth 3, the depth of `deety`.

Notice how little the three functions differ.  Once you know the shape of a recursion on trees, writing a new one is mostly a matter of deciding what the base cases return and how to combine the two results.

<ul class="pager">
  <li class="previous"><a href="/book/1-11-05-recursion/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-11-07-mutual-recursion/">Next &raquo;</a><li>
</ul>
