<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-03-00-structured/">Structured Programming</a></li>
  <li class="active">UNWIND-PROTECT, Structured</li>
</ol>

## Exercise 2.3.9

# UNWIND-PROTECT, Structured


A structure with one way in and one way out is only as good as its promise that the way out is always taken.  Early exits, `throw` in the next exercise, and errors all leave a structure in the middle, and if the structure opened a file or set up some state, something has to close it.  You met the tool in Exercise 1.19.8: `unwind-protect` runs its cleanup forms however its first form is left, and in the structured frame, that's the guarantee that makes the other exits safe.

Here's a log for Dora, the ship's computer, opened and closed around a body by a `with-` macro, so that the log is closed whether the body finishes, returns early or fails.

### In the REPL

```lisp
(defmacro with-dora-log ((stream path) &body body)
  "Open a log at PATH as STREAM around BODY, and close it however BODY is left."
  `(let ((,stream (open ,path :direction :output :if-exists :append
                              :if-does-not-exist :create)))
     (unwind-protect (progn ,@body)
       (format ,stream "~&Log closed.~%")
       (close ,stream))))

(defun log-lines (path)
  "Return the lines of the log at PATH."
  (with-open-file (in path)
    (loop for line = (read-line in nil)
          while line
          collect line)))

(with-dora-log (log "dora.log")
  (format log "~&Pre-flight started.~%")
  :finished)

(block preflight
  (with-dora-log (log "dora.log")
    (format log "~&Fuel low, stopping.~%")
    (return-from preflight :stopped)
    (format log "~&Never written.~%")))

(handler-case
    (with-dora-log (log "dora.log")
      (format log "~&Checking the drive.~%")
      (error "The drive is offline."))
  (error () :failed))

(log-lines "dora.log")
```

### What You Should See

```lisp
* (defmacro with-dora-log ((stream path) &body body)
    "Open a log at PATH as STREAM around BODY, and close it however BODY is left."
    `(let ((,stream (open ,path :direction :output :if-exists :append
                                :if-does-not-exist :create)))
       (unwind-protect (progn ,@body)
         (format ,stream "~&Log closed.~%")
         (close ,stream))))
WITH-DORA-LOG

* (defun log-lines (path)
    "Return the lines of the log at PATH."
    (with-open-file (in path)
      (loop for line = (read-line in nil)
            while line
            collect line)))
LOG-LINES

* (with-dora-log (log "dora.log")
    (format log "~&Pre-flight started.~%")
    :finished)
:FINISHED

* (block preflight
    (with-dora-log (log "dora.log")
      (format log "~&Fuel low, stopping.~%")
      (return-from preflight :stopped)
      (format log "~&Never written.~%")))
:STOPPED

* (handler-case
      (with-dora-log (log "dora.log")
        (format log "~&Checking the drive.~%")
        (error "The drive is offline."))
    (error () :failed))
:FAILED

* (log-lines "dora.log")
("Pre-flight started." "Log closed." "Fuel low, stopping." "Log closed."
 "Checking the drive." "Log closed.")
```

The log has three runs in it, and each ends with "Log closed.": the first finished normally, the second left by `return-from`, and the third by an error, which the `handler-case` outside caught.  "Never written." isn't there, because the `return-from` left before it.

`with-dora-log` is the pattern behind `with-open-file` itself, and behind most of the `with-` macros you'll write: set something up, run a body as a single structured step, and put the cleanup in `unwind-protect`, so that it runs on every way out.  It's what lets you use early exits freely in the body without thinking about the log, because the structure around them keeps its promise.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-08-named-loops/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-10-catch-throw/">Next &raquo;</a><li>
</ul>
