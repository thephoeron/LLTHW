<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-09-00-concurrency/">Concurrency</a></li>
  <li class="active">Compiling Tasks into Futures</li>
</ol>

## Exercise 2.9.16

# Compiling Tasks into Futures


`task-let` compiles into lparallel futures, one for each task.  Each future's body is the task's expression, with every task name it mentions replaced by a `force` of that task's future, through `symbol-macrolet` from Exercise 2.7.7, so that using a task's name waits for its value.  The futures are made in an order where every task comes after the tasks it uses, worked out by a depth-first walk of the graph, a *topological sort*, so that each future's variable is bound before any future refers to it.  The body sees every name as a `force` too.

Create `tasks.lisp`:

```lisp
;;;; tasks.lisp -- TASK-LET, after Qlisp's QLET

(defun mentions (form names)
  "Return the members of NAMES that appear in FORM, outside quoted data."
  (cond ((symbolp form) (if (member form names) (list form) '()))
        ((atom form) '())
        ((eq (first form) 'quote) '())
        (t (remove-duplicates (loop for part in form append (mentions part names))))))

(defun task-order (bindings)
  "Return the names of BINDINGS sorted so that each comes after the tasks it uses."
  (let ((names (mapcar #'first bindings))
        (done '()))
    (labels ((visit (name)
               (unless (member name done)
                 (dolist (needed (mentions (second (assoc name bindings)) names))
                   (visit needed))
                 (push name done))))
      (mapc #'visit names))
    (reverse done)))

(defmacro task-let ((&rest bindings) &body body)
  "Run each binding's expression as a parallel task, and BODY with the names
bound to their results.  A task that mentions another task's name waits for it."
  (let* ((names (mapcar #'first bindings))
         (futures (mapcar (lambda (name) (gensym (symbol-name name))) names))
         (forced (mapcar (lambda (name future) `(,name (lparallel:force ,future)))
                         names futures)))
    `(let* ,(loop for name in (task-order bindings)
                  for expression = (second (assoc name bindings))
                  collect `(,(nth (position name names) futures)
                            (lparallel:future
                              (symbol-macrolet ,(remove-if-not
                                                 (lambda (entry)
                                                   (member (first entry) (mentions expression names)))
                                                 forced)
                                ,expression))))
       (symbol-macrolet ,forced
         ,@body))))
```

### In the REPL

```lisp
(ql:quickload "lparallel" :silent t)

(setf lparallel:*kernel* (lparallel:make-kernel 2))

(load "tasks.lisp")

(defun check (what result)
  "Spend half a second checking WHAT, and return RESULT."
  (sleep 0.5)
  result)

(task-order '((launch (list fuel hull)) (fuel 1) (hull 2)))

(macroexpand-1 '(task-let ((launch (list fuel hull))
                           (fuel (check :fuel 40))
                           (hull (check :hull :sealed)))
                  launch))

(time (task-let ((launch (list fuel hull))
                 (fuel (check :fuel 40))
                 (hull (check :hull :sealed)))
        launch))

(time (task-let ((fuel (check :fuel 40))
                 (course (check :course (list :burn fuel))))
        course))

(lparallel:end-kernel :wait t)
```

### What You Should See

```lisp
* (ql:quickload "lparallel" :silent t)
("lparallel")

* (setf lparallel:*kernel* (lparallel:make-kernel 2))
#<LPARALLEL.KERNEL:KERNEL :NAME "lparallel" :WORKER-COUNT 2 :USE-CALLER NIL :ALIVE T :SPIN-COUNT 2000 {1204D15DA3}>

* (load "tasks.lisp")
T

* (defun check (what result)
    "Spend half a second checking WHAT, and return RESULT."
    (sleep 0.5)
    result)
CHECK

* (task-order '((launch (list fuel hull)) (fuel 1) (hull 2)))
(FUEL HULL LAUNCH)

* (macroexpand-1 '(task-let ((launch (list fuel hull))
                             (fuel (check :fuel 40))
                             (hull (check :hull :sealed)))
                    launch))
(LET* ((#:FUEL701
        (LPARALLEL.PROMISE:FUTURE
          (SYMBOL-MACROLET ()
            (CHECK :FUEL 40))))
       (#:HULL702
        (LPARALLEL.PROMISE:FUTURE
          (SYMBOL-MACROLET ()
            (CHECK :HULL :SEALED))))
       (#:LAUNCH700
        (LPARALLEL.PROMISE:FUTURE
          (SYMBOL-MACROLET ((FUEL (LPARALLEL.PROMISE:FORCE #:FUEL701))
                            (HULL (LPARALLEL.PROMISE:FORCE #:HULL702)))
            (LIST FUEL HULL)))))
  (SYMBOL-MACROLET ((LAUNCH (LPARALLEL.PROMISE:FORCE #:LAUNCH700))
                    (FUEL (LPARALLEL.PROMISE:FORCE #:FUEL701))
                    (HULL (LPARALLEL.PROMISE:FORCE #:HULL702)))
    LAUNCH))
T

* (time (task-let ((launch (list fuel hull))
                   (fuel (check :fuel 40))
                   (hull (check :hull :sealed)))
          launch))
Evaluation took:
  0.503 seconds of real time
  0.000342 seconds of total run time (0.000339 user, 0.000003 system)
  0.00% CPU
  1,051,216,020 processor cycles
  0 bytes consed

(40 :SEALED)

* (time (task-let ((fuel (check :fuel 40))
                   (course (check :course (list :burn fuel))))
          course))
Evaluation took:
  1.004 seconds of real time
  0.000269 seconds of total run time (0.000269 user, 0.000000 system)
  0.00% CPU
  2,100,990,616 processor cycles
  0 bytes consed

(:BURN 40)

* (lparallel:end-kernel :wait t)
(#<BT2:THREAD "lparallel" {1204CFD173}> #<BT2:THREAD "lparallel" {1204CFD3F3}>)
```

`task-order` puts `fuel` and `hull` before `launch`, whatever order they were written in.  The expansion is a `let*` of three futures in that order, each with a `symbol-macrolet` for exactly the tasks it uses: the fuel and hull checks use none, and the launch task forces both.  The body forces `launch`.

The first `time` takes about half a second, not a second and a half: the fuel and hull checks run at once, in the kernel's two workers, and the launch task waits for both.  The second takes about a second, because the course really does need the fuel first, so its check can't start until the fuel check is done.  `task-let` found the parallelism in the first and the dependency in the second from the names alone.

The expansion is code you could have written yourself with futures, but `task-let` writes it in the right order and keeps the `force`s in the right places, which are exactly the details that go wrong when futures are written by hand.  One more thing goes wrong by hand, and the next exercise catches it.

<ul class="pager">
  <li class="previous"><a href="/book/2-09-15-task-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-09-17-deadlock-check/">Next &raquo;</a><li>
</ul>
