<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-03-00-structured/">Structured Programming</a></li>
  <li class="active">Named Loops</li>
</ol>

## Exercise 2.3.8

# Named Loops


`return` leaves the innermost loop, which is usually what you want.  When you're in an inner loop and the answer means the outer loop is done too, you need a name for the outer loop, and Common Lisp gives you two ways to make one: `loop named`, which names the block that `loop` makes, and an explicit `block` around loops that make their own blocks named `nil`.

Here's a search for two crates, one from each of two holds, whose masses add up to exactly what the ship can still carry.

### In the REPL

```lisp
(defparameter *fore-hold* '(12 30 45 61))

(defparameter *aft-hold* '(8 22 37 50))

(loop named search
      for fore in *fore-hold*
      do (loop for aft in *aft-hold*
               when (= (+ fore aft) 82)
                 do (return-from search (list fore aft))))

(block search
  (dolist (fore *fore-hold*)
    (dolist (aft *aft-hold*)
      (when (= (+ fore aft) 82)
        (return-from search (list fore aft))))))

(block search
  (dolist (fore *fore-hold*)
    (dolist (aft *aft-hold*)
      (when (= (+ fore aft) 1000)
        (return-from search (list fore aft))))))

(let ((found nil))
  (dolist (fore *fore-hold*)
    (unless found
      (dolist (aft *aft-hold*)
        (when (and (not found) (= (+ fore aft) 82))
          (setf found (list fore aft))))))
  found)
```

### What You Should See

```lisp
* (defparameter *fore-hold* '(12 30 45 61))
*FORE-HOLD*

* (defparameter *aft-hold* '(8 22 37 50))
*AFT-HOLD*

* (loop named search
        for fore in *fore-hold*
        do (loop for aft in *aft-hold*
                 when (= (+ fore aft) 82)
                   do (return-from search (list fore aft))))
(45 37)

* (block search
    (dolist (fore *fore-hold*)
      (dolist (aft *aft-hold*)
        (when (= (+ fore aft) 82)
          (return-from search (list fore aft))))))
(45 37)

* (block search
    (dolist (fore *fore-hold*)
      (dolist (aft *aft-hold*)
        (when (= (+ fore aft) 1000)
          (return-from search (list fore aft))))))
NIL

* (let ((found nil))
    (dolist (fore *fore-hold*)
      (unless found
        (dolist (aft *aft-hold*)
          (when (and (not found) (= (+ fore aft) 82))
            (setf found (list fore aft))))))
    found)
(45 37)
```

The first two searches are the same program: a named outer loop, an inner loop, and one `return-from` that leaves both as soon as the pair is found.  The 45 and the 37 make 82, and the 61 is never paired with anything.  When nothing adds up, the outer loop runs to its end, and the block's value is `NIL`.

The last version is how you'd write it without named exits: a flag variable, `found`, tested at the top of each loop and in the condition, so that once it's set, both loops run on doing nothing until they finish.  It gives the same answer, but there are three tests of the flag to get right instead of one jump, and the loops keep running after the answer is known.  A named exit is still structured, because it goes out to the end of a block that encloses it, and it's both shorter and faster than the flag.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-07-leaving-early/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-09-unwind-protect/">Next &raquo;</a><li>
</ul>
