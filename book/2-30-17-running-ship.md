<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-30-00-review/">Term Project: Part Two in Review</a></li>
  <li class="active">Changing a Running Ship</li>
</ol>

## Exercise 2.30.17

# Changing a Running Ship


A ship at sea can't stop to be rebuilt, and neither can a long-running Lisp program: Chapter 2.11 changed programs while they ran, by redefining their functions in the live image.  A function called by name, through its symbol, is looked up each time it's called, so a thread that calls `watch-report` in a loop calls whichever definition `watch-report` has at that moment.  Redefining it at the REPL changes what a running thread does, from its next call, without stopping it.

Here the officer of the watch is a thread that writes a report every twentieth of a second, until told to stop by a variable it checks.  The report is redefined while it runs, and the thread picks up the change without being told.

### In the REPL

```lisp
(ql:quickload "watch-bill" :silent t)

(in-package :watch-bill)

(load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))

(defun watch-report ()
  "Return the officer of the watch's report."
  (format nil "~D troopers aboard, all quiet" (length *crew*)))

(defvar *reports* '())

(defvar *at-sea* t)

(defparameter *officer*
  (bt:make-thread (lambda ()
                    (loop while *at-sea*
                          do (push (watch-report) *reports*)
                             (sleep 1/20)))
                  :name "officer of the watch"))

(sleep 1/4)

(defun watch-report ()
  "Return the officer of the watch's report, with who can take the bridge."
  (format nil "~D troopers aboard, ~{~(~A~)~^ and ~} fit for the bridge"
          (length *crew*) (standing-candidates 'bridge)))

(sleep 1/4)

(setf *at-sea* nil)

(bt:join-thread *officer*)

(remove-duplicates *reports* :test #'string= :from-end t)
```

### What You Should See

```lisp
* (ql:quickload "watch-bill" :silent t)
("watch-bill")

* (in-package :watch-bill)
#<PACKAGE "WATCH-BILL">

* (load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))
T

* (defun watch-report ()
    "Return the officer of the watch's report."
    (format nil "~D troopers aboard, all quiet" (length *crew*)))
WATCH-REPORT

* (defvar *reports* '())
*REPORTS*

* (defvar *at-sea* t)
*AT-SEA*

* (defparameter *officer*
    (bt:make-thread (lambda ()
                      (loop while *at-sea*
                            do (push (watch-report) *reports*)
                               (sleep 1/20)))
                    :name "officer of the watch"))
*OFFICER*

* (sleep 1/4)
NIL

* (defun watch-report ()
    "Return the officer of the watch's report, with who can take the bridge."
    (format nil "~D troopers aboard, ~{~(~A~)~^ and ~} fit for the bridge"
            (length *crew*) (standing-candidates 'bridge)))
WATCH-REPORT

* (sleep 1/4)
NIL

* (setf *at-sea* nil)
NIL

* (bt:join-thread *officer*)
NIL

* (remove-duplicates *reports* :test #'string= :from-end t)
("7 troopers aboard, carmen and rasczak and rico fit for the bridge"
 "7 troopers aboard, all quiet")
```

The officer's thread ran for half a second, writing about ten reports, and the distinct ones, newest first, show the redefinition taking effect between one report and the next: the thread called `watch-report` by name each time round its loop, and found the new definition there.  It never stopped, and nothing told it the function had changed.  Setting `*at-sea*` to false ended its loop, and `join-thread` waited for it to finish, returning its last value.

The same holds for a function in the system's files: recompile it, with `C-c C-c` in your editor, or by reloading the system, and the running threads take the new definition.  What doesn't change by itself is a function a thread was *given* as an object, a closure or `#'watch-report` evaluated once, which is why long-running loops should call their parts by name.

### Your Own Schedule

Start a thread that keeps reporting on your schedule, and change what it reports while it runs.  Then change one of your system's functions while the thread uses it.

<ul class="pager">
  <li class="previous"><a href="/book/2-30-16-aspects/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-30-18-fast/">Next &raquo;</a><li>
</ul>
