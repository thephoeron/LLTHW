<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-03-00-structured/">Structured Programming</a></li>
  <li class="active">Iteration</li>
</ol>

## Exercise 2.3.4

# Iteration


Iteration repeats a step while a test holds.  As a structure, every loop has the same parts: some variables, a test that decides whether to go round again, a body, and a way out with a value.  The loops of Common Lisp differ in how many of these parts you write and how many they write for you: `dotimes` and `dolist` write nearly all of them, `do` makes you write each one in its own place, and `loop` lets you name them with words.

Here is one loop, which finds how many doublings it takes for a quantity to reach a limit, written three ways.

### In the REPL

```lisp
(defun doublings-do (start limit)
  "Return how many doublings take START to LIMIT or more, using DO."
  (do ((amount start (* 2 amount))
       (count 0 (1+ count)))
      ((>= amount limit) count)))

(defun doublings-loop (start limit)
  "Return how many doublings take START to LIMIT or more, using LOOP."
  (loop for amount = start then (* 2 amount)
        for count from 0
        until (>= amount limit)
        finally (return count)))

(defun doublings-dotimes (start limit)
  "Return how many doublings take START to LIMIT or more, using DOTIMES."
  (let ((amount start) (count 0))
    (dotimes (i 1000 count)
      (when (>= amount limit)
        (return count))
      (setf amount (* 2 amount))
      (incf count))))

(list (doublings-do 3 100) (doublings-loop 3 100) (doublings-dotimes 3 100))

(list (doublings-do 100 3) (doublings-loop 100 3) (doublings-dotimes 100 3))
```

### What You Should See

```lisp
* (defun doublings-do (start limit)
    "Return how many doublings take START to LIMIT or more, using DO."
    (do ((amount start (* 2 amount))
         (count 0 (1+ count)))
        ((>= amount limit) count)))
DOUBLINGS-DO

* (defun doublings-loop (start limit)
    "Return how many doublings take START to LIMIT or more, using LOOP."
    (loop for amount = start then (* 2 amount)
          for count from 0
          until (>= amount limit)
          finally (return count)))
DOUBLINGS-LOOP

* (defun doublings-dotimes (start limit)
    "Return how many doublings take START to LIMIT or more, using DOTIMES."
    (let ((amount start) (count 0))
      (dotimes (i 1000 count)
        (when (>= amount limit)
          (return count))
        (setf amount (* 2 amount))
        (incf count))))
DOUBLINGS-DOTIMES

* (list (doublings-do 3 100) (doublings-loop 3 100) (doublings-dotimes 3 100))
(6 6 6)

* (list (doublings-do 100 3) (doublings-loop 100 3) (doublings-dotimes 100 3))
(0 0 0)
```

All three agree: five doublings take 3 to 96, which is still short, and the sixth reaches 192.  When the start is already past the limit, all three return 0, because all three test before the body runs.

`do` shows the parts of the structure most plainly.  Its first list holds the variables, each with a start and a step; its second list holds the test and the value to return when the test is true; and the body, empty here, sits after them.  `loop` names the same parts with `for`, `until` and `finally`.  `dotimes` doesn't fit this loop, because it counts to a fixed number, so the version with it needs an arbitrary limit and an early `return`, which is a sign you've picked the wrong structure: when the loop you have to write fights the loop you've picked, choose another.

None of the three has a label, because the loop is the structure, and its test is its only way out.  The next exercises look at the exit that all three are hiding, the block around every loop.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-03-selection/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-05-blocks/">Next &raquo;</a><li>
</ul>
