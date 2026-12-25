<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-cooperative/">Cooperative Programming</a></li>
  <li class="active">Producers and Consumers</li>
</ol>

## Exercise 2.10.11

# Producers and Consumers

The program that Conway described was made of parts that each wanted to be in charge.  One of them reads its input and has values to give, a *producer*, and another one wants values and does something with them, a *consumer*.  When you write both as ordinary functions, one has to call the other, and the one that's called has to be turned inside out, like the countdown of Exercise 2.10.2.  With coroutines, each of them can have its own loop.

You can connect them in either direction.  In a *pull* pipeline, the consumer resumes the producer whenever it needs a value, and in a *push* pipeline, the producer resumes the consumer whenever it has one.

### In the REPL

```lisp
(load "coroutines.lisp")

(defun fuel-readings (readings)
  "Return a coroutine that yields READINGS, one at a time."
  (coroutine ()
    (dolist (reading readings)
      (yield reading))))

(defun plausible (source)
  "Return a coroutine that yields the values from SOURCE that a real gauge could show."
  (coroutine ()
    (loop
      (let ((reading (resume source)))
        (when (done-p source) (return))
        (when (<= 0 reading 100) (yield reading))))))

(defun in-groups (size source)
  "Return a coroutine that yields the values from SOURCE in lists of SIZE."
  (coroutine ()
    (let ((group '()))
      (loop
        (let ((value (resume source)))
          (when (done-p source) (return))
          (setq group (cons value group))
          (when (= (length group) size)
            (yield (reverse group))
            (setq group '()))))
      (when group (yield (reverse group))))))

(collect-values (in-groups 3 (plausible (fuel-readings '(98 97 512 95 94 -1 91 90 88)))))

(defun low-fuel-alarm (limit)
  "Return a coroutine that takes readings, and yields :LOW after three in a row under LIMIT."
  (coroutine (reading)
    (let ((low 0))
      (loop
        (setq low (if (< reading limit) (1+ low) 0))
        (setq reading (yield (if (>= low 3) :low :ok)))))))

(let ((alarm (low-fuel-alarm 95)))
  (loop for reading in '(98 94 93 96 94 93 91 90)
        collect (resume alarm reading)))
```

### What You Should See

```lisp
* (load "coroutines.lisp")
T

* (defun fuel-readings (readings)
    "Return a coroutine that yields READINGS, one at a time."
    (coroutine ()
      (dolist (reading readings)
        (yield reading))))
FUEL-READINGS

* (defun plausible (source)
    "Return a coroutine that yields the values from SOURCE that a real gauge could show."
    (coroutine ()
      (loop
        (let ((reading (resume source)))
          (when (done-p source) (return))
          (when (<= 0 reading 100) (yield reading))))))
PLAUSIBLE

* (defun in-groups (size source)
    "Return a coroutine that yields the values from SOURCE in lists of SIZE."
    (coroutine ()
      (let ((group '()))
        (loop
          (let ((value (resume source)))
            (when (done-p source) (return))
            (setq group (cons value group))
            (when (= (length group) size)
              (yield (reverse group))
              (setq group '()))))
        (when group (yield (reverse group))))))
IN-GROUPS

* (collect-values (in-groups 3 (plausible (fuel-readings '(98 97 512 95 94 -1 91 90 88)))))
((98 97 95) (94 91 90) (88))

* (defun low-fuel-alarm (limit)
    "Return a coroutine that takes readings, and yields :LOW after three in a row under LIMIT."
    (coroutine (reading)
      (let ((low 0))
        (loop
          (setq low (if (< reading limit) (1+ low) 0))
          (setq reading (yield (if (>= low 3) :low :ok)))))))
LOW-FUEL-ALARM

* (let ((alarm (low-fuel-alarm 95)))
    (loop for reading in '(98 94 93 96 94 93 91 90)
          collect (resume alarm reading)))
(:OK :OK :OK :OK :OK :OK :LOW :LOW)
```

The first pipeline pulls.  `collect-values` asks `in-groups` for a group, which asks `plausible` for one reading after another until it has three, and `plausible` asks `fuel-readings`, twice in a row when the first answer is nonsense.  Each of the three is written as though it were the whole program, with a loop of its own, and only one value at a time is ever on its way between them.  The last group has a single reading in it, since the coroutine still has code to run after its loop ends.

The alarm is pushed.  It's a consumer, so its `yield` is mostly there to receive: `(setq reading (yield ...))` hands back the alarm's opinion of the last reading, and waits for the next one.  Remembering how many low readings there have been in a row takes one local variable.

In Exercise 2.9.13, you built a pipeline like this one with a thread for each stage and a queue between them.  The stages here take turns on one thread, so they won't run any faster on a computer with more processors, but there's nothing to lock, no queue to fill up, and the results come out in the same order every time.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-10-generators/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-12-scheduler/">Next &raquo;</a><li>
</ul>
