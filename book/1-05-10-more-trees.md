<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-05-00-lookups-trees/">Look-up Lists and Trees</a></li>
  <li class="active">More Trees</li>
</ol>

## Exercise 1.5.10

# More Trees

`subst` replaces every occurrence of one item with another, anywhere in a tree, and returns a new tree, leaving the original unchanged---though the two may share any parts that didn't need changing.  `sublis` does the same thing for several replacements at once, taking them from an alist---which shows how naturally alists and trees work together.

To do your own processing on a tree, you can write a function that handles a leaf directly, and handles a subtree by calling itself on the car and the cdr.  Like `split-string` in Exercise 1.3.10, such a function is *recursive*.  You will learn much more about writing recursive functions in Chapter 1.11; for now, read `count-leaves` carefully, line by line.

### In the REPL

```lisp
(defparameter *sentence* '(the (quick brown) fox (jumps (over (the lazy dog)))))

(subst 'cat 'dog *sentence*)

(subst 'a 'the *sentence*)

(sublis '((quick . slow) (lazy . energetic)) *sentence*)

*sentence*

(length *sentence*)

(defun count-leaves (tree)
  (if (atom tree)
      (if (null tree) 0 1)
      (+ (count-leaves (car tree))
         (count-leaves (cdr tree)))))

(count-leaves *sentence*)

(count-leaves 'dog)

(count-leaves nil)
```

### What You Should See

```lisp
* (defparameter *sentence* '(the (quick brown) fox (jumps (over (the lazy dog)))))
*SENTENCE*

* (subst 'cat 'dog *sentence*)
(THE (QUICK BROWN) FOX (JUMPS (OVER (THE LAZY CAT))))

* (subst 'a 'the *sentence*)
(A (QUICK BROWN) FOX (JUMPS (OVER (A LAZY DOG))))

* (sublis '((quick . slow) (lazy . energetic)) *sentence*)
(THE (SLOW BROWN) FOX (JUMPS (OVER (THE ENERGETIC DOG))))

* *sentence*
(THE (QUICK BROWN) FOX (JUMPS (OVER (THE LAZY DOG))))

* (length *sentence*)
4

* (defun count-leaves (tree)
    (if (atom tree)
        (if (null tree) 0 1)
        (+ (count-leaves (car tree))
           (count-leaves (cdr tree)))))
COUNT-LEAVES

* (count-leaves *sentence*)
9

* (count-leaves 'dog)
1

* (count-leaves nil)
0
```

`subst` replaces `dog` with `cat` deep inside the sentence, and replaces *both* occurrences of `the`, at different levels.  `sublis` makes two replacements in one pass.  None of these change `*sentence*` itself.

`length` says `*sentence*` has 4 elements, because it only counts the top level.  `count-leaves` counts every atom in the whole tree.  It works like this: if the tree is an atom, it counts `0` for `nil`---the empty list at the end of every list---and `1` for anything else.  Otherwise, the tree is a cons-cell, so it adds up the leaves in its car and the leaves in its cdr.  Each call works on a smaller piece of the tree, until every piece is an atom.

Did you notice that `count-leaves` also works on a single atom, `dog`, and on `nil`?  Those are exactly the two cases that stop the recursion, and it's worth checking that a recursive function handles its simplest cases correctly before trusting it with anything bigger.

<ul class="pager">
  <li class="previous"><a href="/book/1-05-09-trees/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-05-11-binary-trees/">Next &raquo;</a><li>
</ul>
