<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-cooperative/">Cooperative Programming</a></li>
  <li class="active">The Rest of the Computation</li>
</ol>

## Exercise 2.10.3

# The Rest of the Computation

In Exercise 1.10.13, you wrote functions that took a *continuation*, a closure that stands for everything still to be done, and called it with their result.  A coroutine can use the same closure differently.  When it stops, it stores the continuation instead of calling it, and returns; when you resume it, the stored continuation is what runs.  The number of the next step isn't needed any more, because the continuation is the next step, along with all of the variables that it closes over.

A continuation takes an argument, so you can also send a value back in when you resume the coroutine, and that value becomes the result of the step where it stopped.

### In the REPL

```lisp
(defun make-launch ()
  "Return a closure that carries out the next step of the launch on each call."
  (let ((rest nil))
    (setf rest (lambda ()
                 (setf rest (lambda ()
                              (setf rest (lambda () :already-gone))
                              :liftoff))
                 :seal-the-locks))
    (lambda () (funcall rest))))

(let ((launch (make-launch)))
  (loop repeat 4 collect (funcall launch)))

(defun make-running-total ()
  "Return a closure that adds the number it's called with to a running total."
  (let ((rest nil))
    (labels ((wait-with (total)
               (setf rest (lambda (number) (wait-with (+ total number))))
               total))
      (wait-with 0)
      (lambda (number) (funcall rest number)))))

(let ((fuel (make-running-total)))
  (list (funcall fuel 100) (funcall fuel 20) (funcall fuel 3)))

(let ((fuel (make-running-total)) (water (make-running-total)))
  (funcall fuel 100)
  (funcall water 7)
  (list (funcall fuel 1) (funcall water 1)))
```

### What You Should See

```lisp
* (defun make-launch ()
    "Return a closure that carries out the next step of the launch on each call."
    (let ((rest nil))
      (setf rest (lambda ()
                   (setf rest (lambda ()
                                (setf rest (lambda () :already-gone))
                                :liftoff))
                   :seal-the-locks))
      (lambda () (funcall rest))))
MAKE-LAUNCH

* (let ((launch (make-launch)))
    (loop repeat 4 collect (funcall launch)))
(:SEAL-THE-LOCKS :LIFTOFF :ALREADY-GONE :ALREADY-GONE)

* (defun make-running-total ()
    "Return a closure that adds the number it's called with to a running total."
    (let ((rest nil))
      (labels ((wait-with (total)
                 (setf rest (lambda (number) (wait-with (+ total number))))
                 total))
        (wait-with 0)
        (lambda (number) (funcall rest number)))))
MAKE-RUNNING-TOTAL

* (let ((fuel (make-running-total)))
    (list (funcall fuel 100) (funcall fuel 20) (funcall fuel 3)))
(100 120 123)

* (let ((fuel (make-running-total)) (water (make-running-total)))
    (funcall fuel 100)
    (funcall water 7)
    (list (funcall fuel 1) (funcall water 1)))
(101 8)
```

The new launch has no `case` and no step numbers.  Each `setf` stores the rest of the launch as a closure, and then the step's own value is returned, so the code nests one level deeper every time that it stops.  This launch only has two steps before it's gone, since the nesting is already hard to follow.

`make-running-total` has a loop in it, and it needs none of the bookkeeping from the last exercise.  `wait-with` stores a continuation that adds the next number and calls `wait-with` again, and returns the total so far.  Notice that `total` is never assigned to: each turn of the loop makes a new closure over a new binding, as in Chapter 2.4, and the total you see is the one in the closure that's waiting.  The last form shows two of them side by side, each with its own place and its own total.

Every step now has the same shape, whatever the program is: store the rest, and return a value.  That regularity is what makes it possible for a macro to write these closures for you.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-02-state-machine/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-04-life/">Next &raquo;</a><li>
</ul>
