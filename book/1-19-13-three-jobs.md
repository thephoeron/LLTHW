<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-conditions/">Conditions and Error Handling</a></li>
  <li class="active">Three Jobs, Three Places</li>
</ol>

## Exercise 1.19.13

# Three Jobs, Three Places

This is the exercise that the chapter has been building up to.  Dealing with a problem takes three different jobs.  Something has to *notice* it.  Something has to know what the ways out are.  And something has to *decide* which one to take.

In many languages, the first job is done in one place, and the other two are stuck together in another, wherever you catch the error, and by then the work is already lost.  In Lisp, all three can be apart.  Here, `parse-supply` notices, `read-supplies` offers the ways out, and whoever calls `read-supplies` decides.

### In the REPL

```lisp
(defun parse-supply (line)
  (let ((space (position #\Space line)))
    (unless space
      (error "There's no amount in ~S." line))
    (cons (subseq line 0 space)
          (parse-integer line :start (1+ space)))))

(defun read-supplies (lines)
  (loop for line in lines
        for supply = (restart-case (parse-supply line)
                       (skip-record ()
                         :report "Skip this record."
                         nil)
                       (use-value (value)
                         :report "Use another value for this record."
                         :interactive (lambda ()
                                        (format *query-io* "New value: ")
                                        (finish-output *query-io*)
                                        (list (read *query-io*)))
                         value))
        when supply
          collect supply))

(defparameter *lines* '("water 6" "rope" "matches 40" "salt some"))

(read-supplies '("water 6" "matches 40"))

(read-supplies *lines*)

(defun read-good-supplies (lines)
  (let ((problems '()))
    (handler-bind ((error (lambda (condition)
                            (push (princ-to-string condition) problems)
                            (invoke-restart 'skip-record))))
      (let ((supplies (read-supplies lines)))
        (values supplies (reverse problems))))))

(read-good-supplies *lines*)

(handler-bind ((error (lambda (condition)
                        (use-value '("unknown" . 0) condition))))
  (read-supplies *lines*))
```

### What You Should See

```lisp
* (defun parse-supply (line)
    (let ((space (position #\Space line)))
      (unless space
        (error "There's no amount in ~S." line))
      (cons (subseq line 0 space)
            (parse-integer line :start (1+ space)))))
PARSE-SUPPLY

* (defun read-supplies (lines)
    (loop for line in lines
          for supply = (restart-case (parse-supply line)
                         (skip-record ()
                           :report "Skip this record."
                           nil)
                         (use-value (value)
                           :report "Use another value for this record."
                           :interactive (lambda ()
                                          (format *query-io* "New value: ")
                                          (finish-output *query-io*)
                                          (list (read *query-io*)))
                           value))
          when supply
            collect supply))
READ-SUPPLIES

* (defparameter *lines* '("water 6" "rope" "matches 40" "salt some"))
*LINES*

* (read-supplies '("water 6" "matches 40"))
(("water" . 6) ("matches" . 40))

* (read-supplies *lines*)
;; Error (SIMPLE-ERROR): There's no amount in "rope".

* (defun read-good-supplies (lines)
    (let ((problems '()))
      (handler-bind ((error (lambda (condition)
                              (push (princ-to-string condition) problems)
                              (invoke-restart 'skip-record))))
        (let ((supplies (read-supplies lines)))
          (values supplies (reverse problems))))))
READ-GOOD-SUPPLIES

* (read-good-supplies *lines*)
(("water" . 6) ("matches" . 40))
("There's no amount in \"rope\"." "junk in string \"salt some\"")

* (handler-bind ((error (lambda (condition)
                          (use-value '("unknown" . 0) condition))))
    (read-supplies *lines*))
(("water" . 6) ("unknown" . 0) ("matches" . 40) ("unknown" . 0))
```

`read-supplies` wraps the reading of each line in two restarts: one that leaves the line out, and one that puts something else in its place.  It doesn't choose between them, because it can't know which is right.  It only knows what's possible.

Now look at the three ways of using it on `*lines*`.  The first is strict: it handles nothing, so the first bad record stops everything, and somebody has to look at it.  `read-good-supplies` is lenient: it skips every bad record, makes a note of what was wrong with it, and returns the notes as a second value, so that nothing is lost in silence.  The last one fills the gaps, so that there's still one result for every line.  That's three policies, and not a word of `parse-supply` or `read-supplies` had to change.

Think about how you'd do this with `handler-case`.  If you put it around the call to `read-supplies`, the first bad record would throw away all the good ones.  If you put it inside the loop, you'd have to settle on a policy right there, and every caller would be stuck with it.

Try `(read-supplies *lines*)` again at the REPL, and look at the restarts in the debugger.  `SKIP-RECORD` and `USE-VALUE` are waiting for you, with the descriptions you gave them, so a person can decide in exactly the same place that a program can.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-12-own-restarts/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-14-define-condition/">Next &raquo;</a><li>
</ul>
