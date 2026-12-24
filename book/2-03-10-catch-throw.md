<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-03-00-structured/">Structured Programming</a></li>
  <li class="active">CATCH and THROW</li>
</ol>

## Exercise 2.3.10

# CATCH and THROW


`block` and `return-from` are *lexical*: the `return-from` has to be written inside the block it leaves.  `catch` and `throw` are the dynamic version.  `(catch tag body...)` evaluates its tag, usually a quoted symbol, and runs its body; `(throw tag value)`, anywhere that runs while that body is running, in any function, unwinds to the innermost `catch` with that tag, and the `catch` returns the value.  The `throw` doesn't have to be in the same function, or know where the `catch` is, only its tag.

That makes `catch` and `throw` the tool for stopping a search that's deep in a recursion, where every level would otherwise have to check for an answer and pass it back up.

### In the REPL

```lisp
(defparameter *ship*
  '(ship (bridge (console) (chair) (chart lazarus))
         (hold (crate water) (crate seeds) (crate (box key)))
         (engine (drive) (tank fuel)))
  "The parts of Lazarus's ship, as a tree.")

(defun find-in-tree (item tree &optional path)
  "Throw to :FOUND the path to the first ITEM in TREE.  PATH holds the
names of the branches above TREE, nearest first."
  (cond ((eq tree item) (throw :found (reverse path)))
        ((consp tree)
         (dolist (branch (rest tree))
           (find-in-tree item branch (cons (first tree) path))))))

(catch :found
  (find-in-tree 'key *ship*)
  :nowhere)

(catch :found
  (find-in-tree 'gold *ship*)
  :nowhere)

(defun search-and-log (item)
  "Search *SHIP* for ITEM, and say when the search is over."
  (catch :found
    (unwind-protect (progn (find-in-tree item *ship*) :nowhere)
      (format t "~&Search for ~S over.~%" item))))

(search-and-log 'fuel)

(throw :found 'nothing)
```

### What You Should See

```lisp
* (defparameter *ship*
    '(ship (bridge (console) (chair) (chart lazarus))
           (hold (crate water) (crate seeds) (crate (box key)))
           (engine (drive) (tank fuel)))
    "The parts of Lazarus's ship, as a tree.")
*SHIP*

* (defun find-in-tree (item tree &optional path)
    "Throw to :FOUND the path to the first ITEM in TREE.  PATH holds the
names of the branches above TREE, nearest first."
    (cond ((eq tree item) (throw :found (reverse path)))
          ((consp tree)
           (dolist (branch (rest tree))
             (find-in-tree item branch (cons (first tree) path))))))
FIND-IN-TREE

* (catch :found
    (find-in-tree 'key *ship*)
    :nowhere)
(SHIP HOLD CRATE BOX)

* (catch :found
    (find-in-tree 'gold *ship*)
    :nowhere)
:NOWHERE

* (defun search-and-log (item)
    "Search *SHIP* for ITEM, and say when the search is over."
    (catch :found
      (unwind-protect (progn (find-in-tree item *ship*) :nowhere)
        (format t "~&Search for ~S over.~%" item))))
SEARCH-AND-LOG

* (search-and-log 'fuel)
Search for FUEL over.
(SHIP ENGINE TANK)

* (throw :found 'nothing)
;; Error (CONTROL-ERROR): attempt to THROW to a tag that does not exist: :FOUND
```

`find-in-tree` walks the tree with ordinary recursion, carrying the names of the branches above it.  When it finds the item, it throws that path straight out to the `catch`, past every level of the recursion at once, so no level has to check for an answer or pass one back.  When the item isn't there, nothing is thrown, the walk finishes, and the outer `catch`'s body returns `:nowhere`.  `search-and-log` shows that a `throw` unwinds like any other exit, so the `unwind-protect` cleanup runs on the way past.

The last form throws to a tag that no `catch` has set up, and SBCL signals a `control-error`, because a `throw` with no `catch` has nowhere to go.

Use `block` and `return-from` when the exit is in the same function, because the compiler can check them; use `catch` and `throw` when the exit has to cross functions that don't know about each other.  A `throw` is still a structured exit, because it goes outwards, to a `catch` that's still running, and every `unwind-protect` on the way gets its turn.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-09-unwind-protect/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-11-conditions/">Next &raquo;</a><li>
</ul>
