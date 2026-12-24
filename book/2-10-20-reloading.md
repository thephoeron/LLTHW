<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-interactive/">Interactive Programming</a></li>
  <li class="active">Reloading Files When They Change</li>
</ol>

## Extra Credit Exercise 2.10.20

# Reloading Files When They Change


Evaluating changes from your editor is the usual way to update a running image, but sometimes there's no editor attached: a program on a server, say, whose files you update by copying new versions over.  A thread that watches the files can do the rest, by checking each file's write date now and then, and loading any file whose date has changed.  `file-write-date` returns the date as a universal time, from Exercise 1.26.8, which counts whole seconds, so the watcher can only see changes more than a second apart.

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(load "catapult.lisp")

(defun write-speeds (speed)
  "Write a file called speeds.lisp that defines LAUNCH-SPEED to return SPEED."
  (with-open-file (out "speeds.lisp" :direction :output :if-exists :supersede)
    (format out "(defun launch-speed (cargo)~%  \"Return the speed, in km/s, to give CARGO.\"~%  (declare (ignore cargo))~%  ~A)~%" speed)))

(defvar *watching* t
  "True while the watcher should keep watching.")

(defun watch (files)
  "Load each of FILES whose write date changes, checking every fifth of a second until *WATCHING* is false."
  (let ((dates (mapcar #'file-write-date files)))
    (loop while *watching*
          do (loop for file in files
                   for cell on dates
                   for date = (file-write-date file)
                   unless (eql date (first cell))
                     do (setf (first cell) date)
                        (load file)
                        (note "Reloaded ~A." file))
             (sleep 1/5))))

(write-speeds 2.4)

(load "speeds.lisp")

(defparameter *watcher*
  (let ((package *package*))
    (bt:make-thread (lambda ()
                      (let ((*package* package))
                        (watch (list "speeds.lisp"))))
                    :name "watcher")))

(defparameter *wheat* (make-instance 'cargo :what "wheat" :mass 100))

(launch-speed *wheat*)

(sleep 1.1)

(write-speeds 2.5)

(sleep 0.5)

(list (recent 1) (launch-speed *wheat*))

(setf *watching* nil)

(bt:join-thread *watcher*)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (load "catapult.lisp")
T

* (defun write-speeds (speed)
    "Write a file called speeds.lisp that defines LAUNCH-SPEED to return SPEED."
    (with-open-file (out "speeds.lisp" :direction :output :if-exists :supersede)
      (format out "(defun launch-speed (cargo)~%  \"Return the speed, in km/s, to give CARGO.\"~%  (declare (ignore cargo))~%  ~A)~%" speed)))
WRITE-SPEEDS

* (defvar *watching* t
    "True while the watcher should keep watching.")
*WATCHING*

* (defun watch (files)
    "Load each of FILES whose write date changes, checking every fifth of a second until *WATCHING* is false."
    (let ((dates (mapcar #'file-write-date files)))
      (loop while *watching*
            do (loop for file in files
                     for cell on dates
                     for date = (file-write-date file)
                     unless (eql date (first cell))
                       do (setf (first cell) date)
                          (load file)
                          (note "Reloaded ~A." file))
               (sleep 1/5))))
WATCH

* (write-speeds 2.4)
NIL

* (load "speeds.lisp")
T

* (defparameter *watcher*
    (let ((package *package*))
      (bt:make-thread (lambda ()
                        (let ((*package* package))
                          (watch (list "speeds.lisp"))))
                      :name "watcher")))
*WATCHER*

* (defparameter *wheat* (make-instance 'cargo :what "wheat" :mass 100))
*WHEAT*

* (launch-speed *wheat*)
2.4

* (sleep 1.1)
NIL

* (write-speeds 2.5)
NIL

* (sleep 0.5)
NIL

* (list (recent 1) (launch-speed *wheat*))
(("Reloaded speeds.lisp.") 2.5)

* (setf *watching* nil)
NIL

* (bt:join-thread *watcher*)
NIL
```

The watcher saw `speeds.lisp` change, loaded it, and logged it, and the next call to `launch-speed` got the new speed, with nothing typed at the REPL but the file's new contents.  The `sleep` before the second write keeps the two write dates more than a second apart, so that the watcher can tell them apart.

`load` reads a file in whatever package is current, and a new thread sees only the global value of `*package*`, as Exercise 2.9.8 showed, which may not be the REPL's package.  So the lambda that starts the watcher captures the REPL's package when it's made, and binds `*package*` to it in the watcher's thread; without that, the new `launch-speed` could have been defined in another package, and the REPL would never have seen it.  A file for a real program would start with an `in-package`, as in Chapter 1.12, which settles the question for that file.  A watcher in a real program would also catch errors while loading, so a file saved half-finished, with unbalanced parentheses, doesn't end the thread, and would ask the operating system to report changes rather than checking dates, through a library that wraps the operating system's file notifications, which don't depend on the clock's resolution.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-19-costs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-21-rolling-back/">Next &raquo;</a><li>
</ul>
