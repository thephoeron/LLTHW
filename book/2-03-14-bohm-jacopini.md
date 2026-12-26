<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-03-00-structured/">Structured Programming</a></li>
  <li class="active">Böhm and Jacopini by Hand</li>
</ol>

## Exercise 2.3.14

# Böhm and Jacopini by Hand


The structured program theorem doesn't only say that jumps can be removed; its proof shows how.  Number the steps of the program.  Keep the number of the next step in a variable.  Then write one loop, which runs while there's a next step, and inside it, a selection on the variable that runs the step with that number and sets the variable to the number of the step after it.  Every jump becomes an assignment to the variable, and the program has one loop and one selection, with no labels.

Here's the lunch counter from Exercise 2.2.9, rewritten by that recipe.  Its states, `waiting`, `served` and `refund`, become the values of a variable, and each `go` becomes a `setf`.

### In the REPL

```lisp
(defun lunch-counter (coins &optional (price 25))
  "Take COINS one at a time until they pay for a lunch at PRICE.  Return
the change and the coins that weren't needed."
  (let ((paid 0) (state 'waiting) (result nil))
    (loop while state
          do (ecase state
               (waiting
                (cond ((null coins) (setf state 'refund))
                      (t (incf paid (pop coins))
                         (when (>= paid price)
                           (setf state 'served)))))
               (served
                (format t "~&Lunch served, ~D paid.~%" paid)
                (setf result (list (- paid price) coins)
                      state nil))
               (refund
                (format t "~&Not enough: ~D of ~D.  Refunded.~%" paid price)
                (setf result (list paid '())
                      state nil))))
    (values-list result)))

(lunch-counter '(10 10 5))

(lunch-counter '(10 10 10 5))

(lunch-counter '(5 5))
```

### What You Should See

```lisp
* (defun lunch-counter (coins &optional (price 25))
    "Take COINS one at a time until they pay for a lunch at PRICE.  Return
the change and the coins that weren't needed."
    (let ((paid 0) (state 'waiting) (result nil))
      (loop while state
            do (ecase state
                 (waiting
                  (cond ((null coins) (setf state 'refund))
                        (t (incf paid (pop coins))
                           (when (>= paid price)
                             (setf state 'served)))))
                 (served
                  (format t "~&Lunch served, ~D paid.~%" paid)
                  (setf result (list (- paid price) coins)
                        state nil))
                 (refund
                  (format t "~&Not enough: ~D of ~D.  Refunded.~%" paid price)
                  (setf result (list paid '())
                        state nil))))
      (values-list result)))
LUNCH-COUNTER

* (lunch-counter '(10 10 5))
Lunch served, 25 paid.
0
NIL

* (lunch-counter '(10 10 10 5))
Lunch served, 30 paid.
5
(5)

* (lunch-counter '(5 5))
Not enough: 10 of 25.  Refunded.
10
NIL
```

The answers are the same as in Exercise 2.2.9, and there isn't a `go` in sight.  The `loop` is the iteration, the `ecase` is the selection, and each branch is a sequence, so the whole function is built from the three structures.  The state that the `tagbody` version kept in the position of the program counter is now in a variable you can print, test and set.

Something was lost, though.  The old version returned from inside each final state; this one can't, because a structured loop has one way out, so it needs a `result` variable to carry the answer to the end, and a `nil` state that means "stop".  The jumps have turned into assignments, and to follow the program you now have to track the value of `state` in your head, which is the same work as following the jumps.  The theorem guarantees that a structured version exists; it doesn't guarantee that the structured version is clearer.  You'll see the same trade in Exercise 2.3.18, when a function applies this recipe to whole BASIC programs.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-13-refinement/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-15-language/">Next &raquo;</a><li>
</ul>
