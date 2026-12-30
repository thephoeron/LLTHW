<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Constraint Programming</li>
</ol>

## Exercise 2.1.21

# Constraint Programming


In *constraint programming*, you describe a problem by its variables, the values each of them can take, and the constraints that the values must satisfy together, and a solver finds the values for you.  It's declarative, like logic programming, but its home is search problems with numbers and choices: timetables, puzzles, schedules and layouts.

Here is a small one.  Four rooms in the Lerners' house, from Chapter 1.30, have to be painted, with three colours, and rooms that share a wall can't be the same colour.  The solver is a plain backtracking search: give the next room a colour, check the constraints so far, and back up when they fail.

### In the REPL

```lisp
(defparameter *walls*
  '((kitchen hall) (kitchen pantry) (hall pantry) (hall study))
  "The pairs of rooms that share a wall.")

(defun consistent-p (assignment)
  "True if no two rooms in ASSIGNMENT that share a wall have the same colour."
  (loop for (a b) in *walls*
        for colour-a = (cdr (assoc a assignment))
        for colour-b = (cdr (assoc b assignment))
        never (and colour-a colour-b (eq colour-a colour-b))))

(defun solve (rooms colours &optional assignment)
  "Return an assignment of COLOURS to ROOMS that satisfies every constraint,
or NIL if there is none."
  (if (null rooms)
      (reverse assignment)
      (loop for colour in colours
            for next = (acons (first rooms) colour assignment)
            when (consistent-p next)
              do (let ((solution (solve (rest rooms) colours next)))
                   (when solution (return solution))))))

(solve '(kitchen hall pantry study) '(red green blue))

(solve '(kitchen hall pantry study) '(red green))
```

### What You Should See

```lisp
* (defparameter *walls*
    '((kitchen hall) (kitchen pantry) (hall pantry) (hall study))
    "The pairs of rooms that share a wall.")
*WALLS*

* (defun consistent-p (assignment)
    "True if no two rooms in ASSIGNMENT that share a wall have the same colour."
    (loop for (a b) in *walls*
          for colour-a = (cdr (assoc a assignment))
          for colour-b = (cdr (assoc b assignment))
          never (and colour-a colour-b (eq colour-a colour-b))))
CONSISTENT-P

* (defun solve (rooms colours &optional assignment)
    "Return an assignment of COLOURS to ROOMS that satisfies every constraint,
or NIL if there is none."
    (if (null rooms)
        (reverse assignment)
        (loop for colour in colours
              for next = (acons (first rooms) colour assignment)
              when (consistent-p next)
                do (let ((solution (solve (rest rooms) colours next)))
                     (when solution (return solution))))))
SOLVE

* (solve '(kitchen hall pantry study) '(red green blue))
((KITCHEN . RED) (HALL . GREEN) (PANTRY . BLUE) (STUDY . RED))

* (solve '(kitchen hall pantry study) '(red green))
NIL
```

With three colours, the search finds a painting where no two neighbouring rooms match.  With two, it finds none, and it can tell you so for certain, because it has tried every possibility that the constraints didn't rule out: the kitchen, the hall and the pantry all share walls with each other, so they need three different colours.  Nothing in the code knows that; the search finds it out.

The code that describes the problem, `*walls*` and `consistent-p`, says nothing about how to search, and `solve` says nothing about rooms or walls.  That separation is the constraint frame, and it's what lets real solvers be clever.  They can prune the choices for every room as soon as one is made, choose the most constrained room first, and handle thousands of variables.  Chapter 2.17 covers constraint programming in full: propagation, search strategies, constraints over numbers, and a small constraint language of your own.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-20-agents/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-22-probabilistic/">Next &raquo;</a><li>
</ul>
