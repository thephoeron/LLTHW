<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-05-00-lookups-trees/">Look-up Lists and Trees</a></li>
  <li class="active">Binary Trees</li>
</ol>

## Exercise 1.5.11

# Binary Trees

A *binary search tree* keeps its elements in order as you add them, so you can find them again quickly.  Each node holds a value, a left subtree, and a right subtree.  Everything in the left subtree is smaller than the node's value, and everything in the right subtree is greater or equal.  To find a value, you start at the top and go left or right at each node, so you only ever look at one path through the tree.

In this exercise, a node is a list of three elements, `(value left right)`, and an empty tree is `nil`.  `tree-insert` returns a new tree with a value added, and `tree-member` checks whether a value is in a tree.  Both are recursive; Chapter 1.10 covers recursion in detail.

### In the REPL

```lisp
(defun tree-insert (value tree)
  (if (null tree)
      (list value nil nil)
      (let ((root (first tree)))
        (if (< value root)
            (list root (tree-insert value (second tree)) (third tree))
            (list root (second tree) (tree-insert value (third tree)))))))

(defun tree-member (value tree)
  (if (null tree)
      nil
      (let ((root (first tree)))
        (if (= value root)
            t
            (if (< value root)
                (tree-member value (second tree))
                (tree-member value (third tree)))))))

(defparameter *numbers* nil)

(setf *numbers* (tree-insert 5 *numbers*))

(setf *numbers* (tree-insert 3 *numbers*))

(setf *numbers* (tree-insert 8 *numbers*))

(setf *numbers* (tree-insert 1 *numbers*))

(setf *numbers* (tree-insert 4 *numbers*))

(tree-member 4 *numbers*)

(tree-member 7 *numbers*)
```

### What You Should See

```lisp
* (defun tree-insert (value tree)
    (if (null tree)
        (list value nil nil)
        (let ((root (first tree)))
          (if (< value root)
              (list root (tree-insert value (second tree)) (third tree))
              (list root (second tree) (tree-insert value (third tree)))))))
TREE-INSERT

* (defun tree-member (value tree)
    (if (null tree)
        nil
        (let ((root (first tree)))
          (if (= value root)
              t
              (if (< value root)
                  (tree-member value (second tree))
                  (tree-member value (third tree)))))))
TREE-MEMBER

* (defparameter *numbers* nil)
*NUMBERS*

* (setf *numbers* (tree-insert 5 *numbers*))
(5 NIL NIL)

* (setf *numbers* (tree-insert 3 *numbers*))
(5 (3 NIL NIL) NIL)

* (setf *numbers* (tree-insert 8 *numbers*))
(5 (3 NIL NIL) (8 NIL NIL))

* (setf *numbers* (tree-insert 1 *numbers*))
(5 (3 (1 NIL NIL) NIL) (8 NIL NIL))

* (setf *numbers* (tree-insert 4 *numbers*))
(5 (3 (1 NIL NIL) (4 NIL NIL)) (8 NIL NIL))

* (tree-member 4 *numbers*)
T

* (tree-member 7 *numbers*)
NIL
```

The first value, `5`, becomes the *root* of the tree, with two empty subtrees.  `3` is smaller than `5`, so it goes to the left; `8` is greater, so it goes to the right.  `1` is smaller than `5` and smaller than `3`, so it ends up to the left of `3`, and `4` ends up to its right.  After the five insertions, the tree looks like this:

```mermaid
flowchart TD
    five["5"] --> three["3"]
    five --> eight["8"]
    three --> one["1"]
    three --> four["4"]
```

`tree-member` follows the same path.  To find `4`, it goes left at `5` and right at `3`, and there it is.  To look for `7`, it goes right at `5`, then left at `8`, and finds an empty tree, so `7` isn't there---without ever looking at the left half of the tree.

Notice that `tree-insert` doesn't change the old tree.  It builds new nodes along the path to the new value and shares everything else with the old tree, which is why you store the result back in `*numbers*` with `setf` each time.

<ul class="pager">
  <li class="previous"><a href="/book/1-05-10-more-trees/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-05-12-more-binary-trees/">Next &raquo;</a><li>
</ul>
