<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-09-00-concurrency/">Concurrency</a></li>
  <li class="active">Threads</li>
</ol>

## Exercise 2.9.2

# Threads


A *thread* is an independent sequence of steps running inside one Lisp image, sharing its memory with every other thread.  `bt:make-thread` starts one: it takes a function of no arguments and runs it in a new thread, returning the thread object at once, while the function carries on in the background.  `bt:join-thread` waits for a thread to finish and returns the function's value.  A name, given with `:name`, shows up in the debugger and in lists of threads, which makes it worth giving every thread you make.

### In the REPL

```lisp
(ql:quickload "bordeaux-threads" :silent t)

(defun slow-square (n)
  "Return the square of N, after half a second's thought."
  (sleep 0.5)
  (* n n))

(defparameter *worker*
  (bt:make-thread (lambda () (slow-square 12)) :name "Eunice's sums"))

(bt:thread-name *worker*)

(bt:join-thread *worker*)

(time (let ((threads (loop for n from 1 to 4
                           collect (let ((n n))
                                     (bt:make-thread (lambda () (slow-square n))
                                                     :name (format nil "square ~D" n))))))
        (mapcar #'bt:join-thread threads)))

(time (mapcar #'slow-square '(1 2 3 4)))

(bt:thread-alive-p *worker*)
```

### What You Should See

```lisp
* (ql:quickload "bordeaux-threads" :silent t)
("bordeaux-threads")

* (defun slow-square (n)
    "Return the square of N, after half a second's thought."
    (sleep 0.5)
    (* n n))
SLOW-SQUARE

* (defparameter *worker*
    (bt:make-thread (lambda () (slow-square 12)) :name "Eunice's sums"))
*WORKER*

* (bt:thread-name *worker*)
"Eunice's sums"

* (bt:join-thread *worker*)
144

* (time (let ((threads (loop for n from 1 to 4
                             collect (let ((n n))
                                       (bt:make-thread (lambda () (slow-square n))
                                                       :name (format nil "square ~D" n))))))
          (mapcar #'bt:join-thread threads)))
Evaluation took:
  0.504 seconds of real time
  0.001434 seconds of total run time (0.001175 user, 0.000259 system)
  0.20% CPU
  1,052,086,064 processor cycles
  262,016 bytes consed

(1 4 9 16)

* (time (mapcar #'slow-square '(1 2 3 4)))
Evaluation took:
  2.004 seconds of real time
  0.000205 seconds of total run time (0.000205 user, 0.000000 system)
  0.00% CPU
  4,202,078,760 processor cycles
  0 bytes consed

(1 4 9 16)

* (bt:thread-alive-p *worker*)
NIL
```

`*worker*` was started, named, and joined, which waited for its half-second sleep and returned 144.  The four threads in the `time` form all sleep at once, so the whole form takes about half a second, against two seconds for the `mapcar` that squares the numbers one after another.  Sleeping doesn't need a processor, so even a computer with one core would show the same difference; Exercise 2.9.12 measures work that does.

The `let` inside the `loop` gives each thread its own `n`.  Without it, every closure would capture the loop's one variable, which the loop keeps changing, and the threads might all see its last value; that's Exercise 1.10.8's lesson about closures capturing bindings, with threads making it worse, because the closures run while the loop is still going.

After it's joined, `*worker*` isn't alive any more.  A thread that's never joined still runs to the end; joining is only how you get its value, and how you know it's finished.  The next exercise shows what happens when threads do more than return values: when they share something and change it.

<ul class="pager">
  <li class="previous"><a href="/book/2-09-01-concurrency/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-09-03-races/">Next &raquo;</a><li>
</ul>
