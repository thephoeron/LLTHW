<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-09-00-concurrency/">Concurrency</a></li>
  <li class="active">Checking for Deadlock</li>
</ol>

## Exercise 2.9.17

# Checking for Deadlock


Tasks that wait for each other's values in a cycle can never finish: the first waits for the second, which waits for the first.  With futures written by hand, that's a deadlock, found by waiting for it.  With `task-let`, the cycle is in the names, which the macro can see, so it can refuse the tasks at macroexpansion time, as Exercise 2.9.5 couldn't.  While it's there, it can refuse a name defined twice, which would leave one of the two tasks unreachable.

Finding a cycle is a depth-first walk, like `task-order`, that remembers the path it took: if it reaches a task that's already on the path, the part of the path from that task on is a cycle.

Add to the end of `tasks.lisp`:

```lisp
(defun find-cycle (bindings)
  "Return a list of task names that wait for each other in a cycle, or NIL."
  (let ((names (mapcar #'first bindings)))
    (labels ((walk (name path)
               (if (member name path)
                   (reverse (cons name (ldiff path (rest (member name path)))))
                   (some (lambda (needed) (walk needed (cons name path)))
                         (mentions (second (assoc name bindings)) names)))))
      (some (lambda (name) (walk name '())) names))))

(defun check-tasks (bindings)
  "Signal an error if BINDINGS name a task twice, or wait for each other in a cycle."
  (loop for (name . rest) on (mapcar #'first bindings)
        when (member name rest)
          do (error "The task ~S is defined twice." name))
  (let ((cycle (find-cycle bindings)))
    (when cycle
      (if (= (length cycle) 2)
          (error "The task ~S waits for itself." (first cycle))
          (error "These tasks wait for each other, and would deadlock: ~{~S~^ -> ~}."
                 cycle)))))
```

Replace `task-let` in `tasks.lisp` with:

```lisp
(defmacro task-let ((&rest bindings) &body body)
  "Check BINDINGS, run each one's expression as a parallel task, and BODY with
the names bound to their results.  A task that mentions another task's name
waits for it."
  (check-tasks bindings)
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

(load "tasks.lisp")

(macroexpand-1 '(task-let ((verdict (decide appeal))
                           (appeal (file-against verdict)))
                  verdict))

(macroexpand-1 '(task-let ((will (amend will)))
                  will))

(macroexpand-1 '(task-let ((a (1+ b)) (b (1+ c)) (c (1+ a)) (d 1))
                  d))

(macroexpand-1 '(task-let ((fuel 40) (fuel 50))
                  fuel))

(find-cycle '((fuel 40) (course (list fuel)) (launch (list course fuel))))
```

### What You Should See

```lisp
* (ql:quickload "lparallel" :silent t)
("lparallel")

* (load "tasks.lisp")
T

* (macroexpand-1 '(task-let ((verdict (decide appeal))
                             (appeal (file-against verdict)))
                    verdict))
;; Error (SIMPLE-ERROR): These tasks wait for each other, and would deadlock: VERDICT -> APPEAL -> VERDICT.

* (macroexpand-1 '(task-let ((will (amend will)))
                    will))
;; Error (SIMPLE-ERROR): The task WILL waits for itself.

* (macroexpand-1 '(task-let ((a (1+ b)) (b (1+ c)) (c (1+ a)) (d 1))
                    d))
;; Error (SIMPLE-ERROR): These tasks wait for each other, and would deadlock: A -> B -> C -> A.

* (macroexpand-1 '(task-let ((fuel 40) (fuel 50))
                    fuel))
;; Error (SIMPLE-ERROR): The task FUEL is defined twice.

* (find-cycle '((fuel 40) (course (list fuel)) (launch (list course fuel))))
NIL
```

The verdict waits for the appeal and the appeal for the verdict, and the macro names the cycle: `VERDICT -> APPEAL -> VERDICT`.  A task that uses its own name waits for itself, and a longer cycle, through three tasks, is found and printed in order, while `d`, which waits for nothing, is no part of it.  The duplicate `fuel` is refused too.  The last form finds no cycle in the pre-flight checks, so it returns `NIL`.

None of these would have hung the REPL, because none was ever run.  That's the difference between the deadlocks of Exercise 2.9.5 and these: a lock's deadlock depends on the timing of threads, which no compiler can see, but a cycle of tasks waiting for each other's values is in the program's text, and a macro that reads the text can find it.  It's the same move every language in Part Two has made: turn a run-time failure into a compile-time error, where the frame's structure makes it visible.

<ul class="pager">
  <li class="previous"><a href="/book/2-09-16-compiling-tasks/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-09-18-web-server/">Next &raquo;</a><li>
</ul>
