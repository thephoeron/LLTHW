<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-conditions/">Conditions and Error Handling</a></li>
  <li class="active">Watching without Handling</li>
</ol>

## Exercise 1.19.10

# Watching without Handling

Declining isn't a failure.  A handler can look at a condition, do something useful, and then return, and the program will go on as if the handler had never been there.  That makes `handler-bind` perfect for keeping a log.

### In the REPL

```lisp
(defparameter *journal* '())

(defun write-journal (condition)
  (push (princ-to-string condition) *journal*))

(defun gather-food (place)
  (when (eq place :swamp)
    (error "Nothing grows in the swamp."))
  (when (eq place :forest)
    (warn "These berries look strange."))
  (list :food :from place))

(defun supper (place)
  (handler-case (handler-bind ((condition #'write-journal))
                  (gather-food place))
    (error () :no-supper)))

(supper :hill)

(supper :forest)

(supper :swamp)

(reverse *journal*)

(handler-bind ((warning #'muffle-warning))
  (gather-food :forest))

(handler-bind ((error (lambda (condition)
                        (declare (ignore condition))
                        (format t "Outer.~%"))))
  (handler-bind ((error (lambda (condition)
                          (declare (ignore condition))
                          (format t "Inner.~%"))))
    (gather-food :swamp)))

(handler-bind ((error (lambda (condition)
                        (error "No room to write: ~A" condition))))
  (gather-food :swamp))
```

### What You Should See

```lisp
* (defparameter *journal* '())
*JOURNAL*

* (defun write-journal (condition)
    (push (princ-to-string condition) *journal*))
WRITE-JOURNAL

* (defun gather-food (place)
    (when (eq place :swamp)
      (error "Nothing grows in the swamp."))
    (when (eq place :forest)
      (warn "These berries look strange."))
    (list :food :from place))
GATHER-FOOD

* (defun supper (place)
    (handler-case (handler-bind ((condition #'write-journal))
                    (gather-food place))
      (error () :no-supper)))
SUPPER

* (supper :hill)
(:FOOD :FROM :HILL)

* (supper :forest)
WARNING: These berries look strange.
(:FOOD :FROM :FOREST)

* (supper :swamp)
:NO-SUPPER

* (reverse *journal*)
("These berries look strange." "Nothing grows in the swamp.")

* (handler-bind ((warning #'muffle-warning))
    (gather-food :forest))
(:FOOD :FROM :FOREST)

* (handler-bind ((error (lambda (condition)
                          (declare (ignore condition))
                          (format t "Outer.~%"))))
    (handler-bind ((error (lambda (condition)
                            (declare (ignore condition))
                            (format t "Inner.~%"))))
      (gather-food :swamp)))
Inner.
Outer.
;; Error (SIMPLE-ERROR): Nothing grows in the swamp.

* (handler-bind ((error (lambda (condition)
                          (error "No room to write: ~A" condition))))
    (gather-food :swamp))
;; Error (SIMPLE-ERROR): No room to write: Nothing grows in the swamp.
```

`write-journal` saw both the warning and the error, wrote them down, and declined.  The warning was then printed as usual, and the error went on to the `handler-case` outside, which handled it.  `gather-food` never had to know that a journal was being kept.

`muffle-warning` is a function that stops a warning from being printed.  Used as a handler, it silences every warning that's signalled inside the form.  Give it a more specific type than `warning`, and it silences only those, and lets the rest through.  As with errors, it's better to silence one warning that you understand than all of them.

The next form has one handler inside another, and shows the order: the innermost goes first.  Both of them declined, so the error reached the debugger.

In the last form, the handler runs into trouble of its own.  You might expect the new error to call the same handler, which would signal another one, and so on forever.  It doesn't, because a handler isn't active while it's running.  Only the handlers outside it are, and here, there are none.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-09-handler-bind/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-11-choosing-restarts/">Next &raquo;</a><li>
</ul>
