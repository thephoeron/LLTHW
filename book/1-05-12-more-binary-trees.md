<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-05-00-lookups-trees/">Look-up Lists and Trees</a></li>
  <li class="active">More Binary Trees</li>
</ol>

## Exercise 1.5.12

# More Binary Trees

Because a binary search tree keeps its values in order, you can get them all back out in sorted order: first everything in the left subtree, then the node's own value, then everything in the right subtree.  This is called an *in-order traversal*.

How fast a binary tree is depends on its *depth*---the number of nodes on the longest path from the root to a leaf---because that's how many nodes a lookup might have to visit.  This exercise uses `tree-insert` from the previous exercise, so if you're starting a fresh session, define it again first.

### In the REPL

```lisp
(defun list-to-tree (numbers tree)
  (if (null numbers)
      tree
      (list-to-tree (rest numbers) (tree-insert (first numbers) tree))))

(defun tree-to-list (tree)
  (if (null tree)
      nil
      (append (tree-to-list (second tree))
              (list (first tree))
              (tree-to-list (third tree)))))

(defun tree-depth (tree)
  (if (null tree)
      0
      (+ 1 (max (tree-depth (second tree))
                (tree-depth (third tree))))))

(list-to-tree '(5 3 8 1 4 9 2) nil)

(tree-to-list (list-to-tree '(5 3 8 1 4 9 2) nil))

(tree-depth (list-to-tree '(5 3 8 1 4 9 2) nil))

(list-to-tree '(1 2 3 4 5) nil)

(tree-depth (list-to-tree '(1 2 3 4 5) nil))
```

### What You Should See

```lisp
* (defun list-to-tree (numbers tree)
    (if (null numbers)
        tree
        (list-to-tree (rest numbers) (tree-insert (first numbers) tree))))
LIST-TO-TREE

* (defun tree-to-list (tree)
    (if (null tree)
        nil
        (append (tree-to-list (second tree))
                (list (first tree))
                (tree-to-list (third tree)))))
TREE-TO-LIST

* (defun tree-depth (tree)
    (if (null tree)
        0
        (+ 1 (max (tree-depth (second tree))
                  (tree-depth (third tree))))))
TREE-DEPTH

* (list-to-tree '(5 3 8 1 4 9 2) nil)
(5 (3 (1 NIL (2 NIL NIL)) (4 NIL NIL)) (8 NIL (9 NIL NIL)))

* (tree-to-list (list-to-tree '(5 3 8 1 4 9 2) nil))
(1 2 3 4 5 8 9)

* (tree-depth (list-to-tree '(5 3 8 1 4 9 2) nil))
4

* (list-to-tree '(1 2 3 4 5) nil)
(1 NIL (2 NIL (3 NIL (4 NIL (5 NIL NIL)))))

* (tree-depth (list-to-tree '(1 2 3 4 5) nil))
5
```

`list-to-tree` inserts each number from a list in turn, and `tree-to-list` performs an in-order traversal with `append`, which you met in Exercise 1.4.15.  The numbers went in as `5 3 8 1 4 9 2` and came out as `(1 2 3 4 5 8 9)`: building a binary tree and walking it in order is a way of sorting.  That tree has seven values but a depth of only 4.

Now look at the last two forms.  When the numbers go in already sorted, every new value is greater than everything before it, so each one goes to the right of the last, and the tree grows into a single long branch:

```mermaid
flowchart TD
    one["1"] --> two["2"] --> three["3"] --> four["4"] --> five["5"]
```

Its depth is 5, the same as its length---a lookup in this tree is no faster than walking a list.  The order you insert values in matters, and real programs use *balanced* trees that rearrange themselves to stay shallow.  Those are beyond the scope of this chapter, but now you know why they exist.

<ul class="pager">
  <li class="previous"><a href="/book/1-05-11-binary-trees/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-05-13-trees-as-code/">Next &raquo;</a><li>
</ul>
