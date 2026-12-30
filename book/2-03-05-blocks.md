<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-03-00-structured/">Structured Programming</a></li>
  <li class="active">Blocks</li>
</ol>

## Exercise 2.3.5

# Blocks


You met `block` and `return-from` in Exercise 1.11.2.  In the structured frame, they're the one jump the frame is built around.  `(block name body...)` runs its body as a sequence, and `(return-from name value)` anywhere inside it leaves at once, with `value` as the block's value.  The jump only goes one way: out, to the end of a block that encloses the `return-from`.  Nothing can jump into a block, and nothing can jump sideways from one block into another.

That's the difference between `return-from` and `go`.  A `go` names a point in the middle of some code; a `return-from` names a whole structure, and leaves it.  Whatever was true at the end of the block is true after it, however the block was left.

### In the REPL

```lisp
(block checks
  (format t "~&Checking fuel.~%")
  (format t "~&Checking hull.~%")
  (return-from checks :hull-breached)
  (format t "~&Checking crew.~%")
  :all-clear)

(block outer
  (block inner
    (return-from outer :from-inner))
  :after-inner)

(block outer
  (block inner
    (return-from inner :from-inner))
  :after-inner)

(defun first-warning (readings)
  "Return the first reading in READINGS above 90, or NIL."
  (block search
    (dolist (reading readings)
      (when (> reading 90)
        (return-from search reading)))
    nil))

(first-warning '(40 70 95 99))

(first-warning '(40 70))

(return-from nowhere 1)
```

### What You Should See

```lisp
* (block checks
    (format t "~&Checking fuel.~%")
    (format t "~&Checking hull.~%")
    (return-from checks :hull-breached)
    (format t "~&Checking crew.~%")
    :all-clear)
Checking fuel.
Checking hull.
:HULL-BREACHED

* (block outer
    (block inner
      (return-from outer :from-inner))
    :after-inner)
:FROM-INNER

* (block outer
    (block inner
      (return-from inner :from-inner))
    :after-inner)
:AFTER-INNER

* (defun first-warning (readings)
    "Return the first reading in READINGS above 90, or NIL."
    (block search
      (dolist (reading readings)
        (when (> reading 90)
          (return-from search reading)))
      nil))
FIRST-WARNING

* (first-warning '(40 70 95 99))
95

* (first-warning '(40 70))
NIL

* (return-from nowhere 1)
;; Error (PROGRAM-ERROR): return for unknown block: NOWHERE
```

The first block stops at the hull, and its value is the value carried out by `return-from`; the crew is never checked.  The two nested blocks show that the name decides how far the jump goes: from inside `inner`, `return-from outer` leaves both blocks, and `return-from inner` leaves only the inner one, after which `outer` carries on to its last form.

`first-warning` uses a block as the way out of a search: the loop stops at the first reading above 90, and the block's last form, `nil`, is the value when there's none.  The last example is the rule that keeps blocks structured.  A `return-from` has to be inside the block it names, in the source code, so a `return-from` to a block that isn't there is an error before the program runs at all: SBCL reports it as a `program-error` when it compiles the form.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-04-iteration/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-06-hidden-blocks/">Next &raquo;</a><li>
</ul>
