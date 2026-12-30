<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-09-00-concurrency/">Concurrency</a></li>
  <li class="active">Counterpoint: A Language of Tasks</li>
</ol>

## Exercise 2.9.15

# Counterpoint: A Language of Tasks


Counterpoint, the language for this chapter's frame, goes back to Qlisp.  Gabriel and McCarthy's `qlet` was a `let` whose bindings were computed in parallel, and it captured the commonest pattern in parallel programs: several values that can be computed independently, followed by a computation that uses them.  `task-let` is the same idea with dependencies: each binding is a *task*, and a task whose expression uses another task's name waits for that task's value, so that tasks form a graph, and everything that can run at the same time does.

As in every chapter of Part Two, design it on paper first, from what it has to describe, as Exercise 1.29.16 describes.  The pre-flight checks of a ship are a good example: some checks are independent, and the decision to launch needs all of them.

* `(task-let ((name expression) ...) body ...)` runs each expression as a task, in parallel where it can;
* inside an expression, the name of another task stands for that task's value, and the task waits for it;
* the body runs with every name bound to its task's value.

The order of the bindings doesn't matter; the names say what waits for what.

### In the REPL

```lisp
(defparameter *preflight*
  '((fuel (check-fuel))
    (hull (check-hull))
    (crew (muster-crew))
    (course (plot-course fuel))
    (launch (and fuel hull crew course)))
  "The pre-flight checks, as task bindings.")

(defun mentions (form names)
  "Return the members of NAMES that appear in FORM, outside quoted data."
  (cond ((symbolp form) (if (member form names) (list form) '()))
        ((atom form) '())
        ((eq (first form) 'quote) '())
        (t (remove-duplicates (loop for part in form append (mentions part names))))))

(let ((names (mapcar #'first *preflight*)))
  (loop for (name expression) in *preflight*
        collect (list name :waits-for (mentions expression names))))
```

### What You Should See

```lisp
* (defparameter *preflight*
    '((fuel (check-fuel))
      (hull (check-hull))
      (crew (muster-crew))
      (course (plot-course fuel))
      (launch (and fuel hull crew course)))
    "The pre-flight checks, as task bindings.")
*PREFLIGHT*

* (defun mentions (form names)
    "Return the members of NAMES that appear in FORM, outside quoted data."
    (cond ((symbolp form) (if (member form names) (list form) '()))
          ((atom form) '())
          ((eq (first form) 'quote) '())
          (t (remove-duplicates (loop for part in form append (mentions part names))))))
MENTIONS

* (let ((names (mapcar #'first *preflight*)))
    (loop for (name expression) in *preflight*
          collect (list name :waits-for (mentions expression names))))
((FUEL :WAITS-FOR NIL) (HULL :WAITS-FOR NIL) (CREW :WAITS-FOR NIL)
 (COURSE :WAITS-FOR (FUEL)) (LAUNCH :WAITS-FOR (FUEL HULL CREW COURSE)))
```

`mentions` finds, for each task, the other tasks it uses: checking the fuel, the hull and the crew wait for nothing, plotting the course waits for the fuel, and the launch decision waits for all four.  That's the task graph, read straight from the bindings, and it says that the three checks can start at once, the course as soon as the fuel is checked, and the decision last.

`mentions` is a simple walk, like the ones in Chapters 2.2 and 2.3: any occurrence of a task's name, outside quoted data, counts as a use.  It would be fooled by a local variable with the same name as a task, which is a limit worth knowing, and the reason to give tasks distinctive names.

The design leaves out what the frame doesn't need: there's no way to cancel a task, to give it a priority, or to wait for some tasks but not others.  It's a `let`, with parallelism, and the next exercise compiles it into the futures of Exercise 2.9.10.

<ul class="pager">
  <li class="previous"><a href="/book/2-09-14-event-loops/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-09-16-compiling-tasks/">Next &raquo;</a><li>
</ul>
