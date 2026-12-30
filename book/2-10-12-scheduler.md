<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-cooperative/">Cooperative Programming</a></li>
  <li class="active">Taking Turns</li>
</ol>

## Exercise 2.10.12

# Taking Turns

So far, whoever wants a value resumes the coroutine that has it.  A *scheduler* resumes coroutines for no other reason than to let them run.  The simplest kind is called *round-robin*: it keeps a queue, resumes the coroutine at the front until it next stops, and puts it back at the end of the queue unless it's done.  This is *cooperative multitasking*, which gave this chapter's paradigm its name.  It ran whole operating systems before it was usual for them to interrupt a program, and it depends on every task giving up its turn.

Six relativists keep the *Sheffield*'s drive running with their minds, and none of them can do it for very long.

### In the REPL

```lisp
(load "coroutines.lisp")

(defun run-in-turn (coroutines)
  "Resume each of COROUTINES in turn, until they're all done, and return how
many turns it took."
  (loop with queue = coroutines
        while queue
        do (let ((coroutine (pop queue)))
             (resume coroutine)
             (unless (done-p coroutine)
               (setf queue (append queue (list coroutine)))))
        count t))

(defun relativist (name hours)
  "Return a coroutine that stands watch for HOURS, an hour at a time."
  (coroutine ()
    (dotimes (hour hours)
      (format t "~&~A has the drive, hour ~D.~%" name (1+ hour))
      (yield))
    (format t "~&~A is off duty.~%" name)))

(run-in-turn (list (relativist "Solomon" 2) (relativist "Hideo" 1) (relativist "London" 3)))

(defun hog (name hours)
  "Return a coroutine that stands watch for HOURS without a break."
  (coroutine ()
    (dotimes (hour hours)
      (format t "~&~A has the drive, hour ~D.~%" name (1+ hour)))
    (format t "~&~A is off duty.~%" name)))

(run-in-turn (list (relativist "Solomon" 2) (hog "Peter" 3) (relativist "London" 1)))
```

### What You Should See

```lisp
* (load "coroutines.lisp")
T

* (defun run-in-turn (coroutines)
    "Resume each of COROUTINES in turn, until they're all done, and return how
many turns it took."
    (loop with queue = coroutines
          while queue
          do (let ((coroutine (pop queue)))
               (resume coroutine)
               (unless (done-p coroutine)
                 (setf queue (append queue (list coroutine)))))
          count t))
RUN-IN-TURN

* (defun relativist (name hours)
    "Return a coroutine that stands watch for HOURS, an hour at a time."
    (coroutine ()
      (dotimes (hour hours)
        (format t "~&~A has the drive, hour ~D.~%" name (1+ hour))
        (yield))
      (format t "~&~A is off duty.~%" name)))
RELATIVIST

* (run-in-turn (list (relativist "Solomon" 2) (relativist "Hideo" 1) (relativist "London" 3)))
Solomon has the drive, hour 1.
Hideo has the drive, hour 1.
London has the drive, hour 1.
Solomon has the drive, hour 2.
Hideo is off duty.
London has the drive, hour 2.
Solomon is off duty.
London has the drive, hour 3.
London is off duty.
9

* (defun hog (name hours)
    "Return a coroutine that stands watch for HOURS without a break."
    (coroutine ()
      (dotimes (hour hours)
        (format t "~&~A has the drive, hour ~D.~%" name (1+ hour)))
      (format t "~&~A is off duty.~%" name)))
HOG

* (run-in-turn (list (relativist "Solomon" 2) (hog "Peter" 3) (relativist "London" 1)))
Solomon has the drive, hour 1.
Peter has the drive, hour 1.
Peter has the drive, hour 2.
Peter has the drive, hour 3.
Peter is off duty.
London has the drive, hour 1.
Solomon has the drive, hour 2.
London is off duty.
Solomon is off duty.
6
```

The three watches are interleaved an hour at a time.  Solomon and London both have the drive again after Hideo has gone off duty, and it took nine turns in all: one for each hour, and one more for each relativist to find out that the watch was over.

Run it as often as you like, and the lines always come out in this order.  The threads of Exercise 2.9.3 could interleave their steps in any way at all, and usually did it differently the next time, because the operating system decides when a thread stops.  Here, you can see every place where control can change hands, by looking for `yield`, and everything between two of them happens without interruption.

The hog has no `yield` in it.  Nothing makes it stop, so it keeps the drive for all three hours, and London has to wait until Peter has finished.  That's the price of cooperative multitasking: a task that never yields holds up everyone else, and a task stuck in an endless loop stops the whole program.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-11-pipelines/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-13-event-loop/">Next &raquo;</a><li>
</ul>
