<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Cooperative Programming</li>
</ol>

## Exercise 2.1.16

# Cooperative Programming


The two threads of the last exercise got in each other's way because either of them could be stopped at any moment, without having any say in it.  In *cooperative programming*, control only changes hands where the program says so.  A program is made of tasks that take turns on a single thread, and each task runs until it gives up its turn of its own accord.

Here is the same counter with two tasks instead of two threads.  When a task gives up its turn, it returns a function for the rest of its work, and `take-turns` calls that function when the turn comes around again.

### In the REPL

```lisp
(defparameter *count* 0)

(defun count-up-task (times)
  "Return a function that adds 1 to *COUNT*, and returns the rest of the task,
or NIL once it has done so TIMES times."
  (lambda ()
    (incf *count*)
    (when (> times 1)
      (count-up-task (1- times)))))

(defun take-turns (&rest tasks)
  "Give each of TASKS a turn, again and again, until none of them has any more to do."
  (loop while tasks
        do (setf tasks (remove nil (mapcar #'funcall tasks)))))

(progn (take-turns (count-up-task 1000000) (count-up-task 1000000))
       *count*)

(defun careless-task (times)
  "Like COUNT-UP-TASK, but give up the turn between reading *COUNT* and changing it."
  (lambda ()
    (let ((seen *count*))
      (lambda ()
        (setf *count* (1+ seen))
        (when (> times 1)
          (careless-task (1- times)))))))

(loop repeat 3
      do (setf *count* 0)
         (take-turns (careless-task 1000000) (careless-task 1000000))
      collect *count*)
```

### What You Should See

```lisp
* (defparameter *count* 0)
*COUNT*

* (defun count-up-task (times)
    "Return a function that adds 1 to *COUNT*, and returns the rest of the task,
or NIL once it has done so TIMES times."
    (lambda ()
      (incf *count*)
      (when (> times 1)
        (count-up-task (1- times)))))
COUNT-UP-TASK

* (defun take-turns (&rest tasks)
    "Give each of TASKS a turn, again and again, until none of them has any more to do."
    (loop while tasks
          do (setf tasks (remove nil (mapcar #'funcall tasks)))))
TAKE-TURNS

* (progn (take-turns (count-up-task 1000000) (count-up-task 1000000))
         *count*)
2000000

* (defun careless-task (times)
    "Like COUNT-UP-TASK, but give up the turn between reading *COUNT* and changing it."
    (lambda ()
      (let ((seen *count*))
        (lambda ()
          (setf *count* (1+ seen))
          (when (> times 1)
            (careless-task (1- times)))))))
CARELESS-TASK

* (loop repeat 3
        do (setf *count* 0)
           (take-turns (careless-task 1000000) (careless-task 1000000))
        collect *count*)
(1000000 1000000 1000000)
```

Two million additions give 2000000, without a lock.  Nothing can come between the parts of an `incf` when a task never gives up its turn in the middle of one, and since there's no lock to take, there's nothing to deadlock on either.

`careless-task` does give up its turn in the middle, between reading the counter and writing it back.  Both tasks read the same number, both write the same number plus one, and one addition out of every two is lost, which is the same mistake that the threads made.  The difference is that it comes to 1000000 every time.  You can find a bug that never changes, and you can see where it is, because the only places where another task could have run are the ones where this one stopped.

Writing the rest of a task as a function by hand is only practical when the task is as small as these are.  Chapter 2.10 covers cooperative programming in full: *coroutines*, functions that can stop partway through and carry on later, a language called Fermata for writing them, and generators, schedulers and event loops made out of them.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-15-concurrency/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-17-interactive/">Next &raquo;</a><li>
</ul>
