<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-11-00-functions/">Functions and Macros</a></li>
  <li class="active">Mutual Recursion</li>
</ol>

## Exercise 1.11.7

# Mutual Recursion

Functions are *mutually recursive* when they call each other.  The functions in Exercise 1.5.15 were mutually recursive: `find-path` called `find-path-via`, which called `find-path` again.  You can define mutually recursive functions locally with `labels`, or globally with `defun`.

### In the REPL

```lisp
(labels ((zeb-turn (n)
           (if (zerop n) "Zeb" (deety-turn (1- n))))
         (deety-turn (n)
           (if (zerop n) "Deety" (zeb-turn (1- n)))))
  (list (zeb-turn 0) (zeb-turn 1) (zeb-turn 4) (zeb-turn 7)))

(defun is-even (n)
  (if (zerop n) t (is-odd (1- n))))

(defun is-odd (n)
  (if (zerop n) nil (is-even (1- n))))

(is-even 10)

(is-odd 7)
```

### What You Should See

```lisp
* (labels ((zeb-turn (n)
             (if (zerop n) "Zeb" (deety-turn (1- n))))
           (deety-turn (n)
             (if (zerop n) "Deety" (zeb-turn (1- n)))))
    (list (zeb-turn 0) (zeb-turn 1) (zeb-turn 4) (zeb-turn 7)))
("Zeb" "Deety" "Zeb" "Deety")

* (defun is-even (n)
    (if (zerop n) t (is-odd (1- n))))
IS-EVEN

* (defun is-odd (n)
    (if (zerop n) nil (is-even (1- n))))
IS-ODD

* (is-even 10)
T

* (is-odd 7)
T
```

Zeb and Deety take turns telling the story.  `zeb-turn` asks whose turn it is after `n` more turns, starting with Zeb: if no turns are left, it's Zeb's turn, and otherwise it's whatever `deety-turn` says after one fewer.  `deety-turn` is its mirror image.  Neither function can work without the other, and `labels` lets them see each other, as Exercise 1.11.4 promised.

`is-even` and `is-odd` are the same idea with `defun`.  When you define `is-even`, SBCL warns, in a style warning, that the function `is-odd` is undefined; it doesn't exist yet.  That's only a warning, because the function will exist by the time `is-even` actually calls it, and the warning doesn't come back once `is-odd` is defined.  You'll see this warning whenever you define mutually recursive global functions one at a time at the REPL; in a file compiled as a whole, it doesn't appear.

These functions are far too slow to use in earnest---`evenp` and `oddp` are built in, after all---but they show the shape of mutual recursion clearly.  In practice, mutual recursion is most common when the data has two kinds of parts that contain each other, like nodes and their lists of neighbours in Exercise 1.5.15.

<ul class="pager">
  <li class="previous"><a href="/book/1-11-06-tree-recursion/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-11-08-tail-calls/">Next &raquo;</a><li>
</ul>
