<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-12-00-reactive/">Reactive Programming</a></li>
  <li class="active">Event Streams</li>
</ol>

## Exercise 2.12.10

# Event Streams


Cells hold values that are always there, like the crew count.  Some things aren't values but *events*: a door opening, a reading arriving, a message from Earth.  An event happens at a moment, and then it's over; there's no "current door opening".  An *event stream* is a source of events that other code can subscribe to, and combinators turn one stream into another: mapping a function over each event, keeping only some, or merging two streams into one.

This is the push-based relative of Series, from Chapter 2.8: the same mapping and filtering, but applied to each value as it arrives, instead of to values pulled from a source.

Create `events.lisp`:

```lisp
;;;; events.lisp --- event streams: sources of events, and combinators over them

(defclass event-stream ()
  ((subscribers :initform '() :accessor subscribers
                :documentation "Functions to call with each event, oldest subscription first."))
  (:documentation "A source of events that functions can subscribe to."))

(defun make-event-stream ()
  "Return a new event stream with no subscribers."
  (make-instance 'event-stream))

(defun subscribe (stream function)
  "Call FUNCTION with each event that STREAM emits from now on, and return STREAM."
  (setf (subscribers stream) (append (subscribers stream) (list function)))
  stream)

(defun emit (stream event)
  "Pass EVENT to every subscriber of STREAM, and return EVENT."
  (dolist (subscriber (subscribers stream) event)
    (funcall subscriber event)))

(defun map-events (function stream)
  "Return a stream that emits FUNCTION's result for each event of STREAM."
  (let ((result (make-event-stream)))
    (subscribe stream (lambda (event) (emit result (funcall function event))))
    result))

(defun filter-events (predicate stream)
  "Return a stream that emits the events of STREAM that satisfy PREDICATE."
  (let ((result (make-event-stream)))
    (subscribe stream (lambda (event)
                        (when (funcall predicate event)
                          (emit result event))))
    result))

(defun merge-events (&rest streams)
  "Return a stream that emits every event of each of STREAMS."
  (let ((result (make-event-stream)))
    (dolist (stream streams result)
      (subscribe stream (lambda (event) (emit result event))))))

(defun collect-events (stream)
  "Return a function that returns, oldest first, the events STREAM has emitted since now."
  (let ((events '()))
    (subscribe stream (lambda (event) (push event events)))
    (lambda () (reverse events))))
```

### In the REPL

```lisp
(load "events.lisp")

(defparameter *doors* (make-event-stream))

(defparameter *radio* (make-event-stream))

(defparameter *log* (collect-events (merge-events (map-events (lambda (door) (format nil "Door ~A opened." door))
                                                              *doors*)
                                                  (filter-events (lambda (message) (search "Dora" message))
                                                                 *radio*))))

(emit *doors* "airlock")

(emit *radio* "Message for Hamadryad.")

(emit *radio* "Dora, you are cleared to land.")

(emit *doors* "galley")

(funcall *log*)
```

### What You Should See

```lisp
* (load "events.lisp")
T

* (defparameter *doors* (make-event-stream))
*DOORS*

* (defparameter *radio* (make-event-stream))
*RADIO*

* (defparameter *log* (collect-events (merge-events (map-events (lambda (door) (format nil "Door ~A opened." door))
                                                                *doors*)
                                                    (filter-events (lambda (message) (search "Dora" message))
                                                                   *radio*))))
*LOG*

* (emit *doors* "airlock")
"airlock"

* (emit *radio* "Message for Hamadryad.")
"Message for Hamadryad."

* (emit *radio* "Dora, you are cleared to land.")
"Dora, you are cleared to land."

* (emit *doors* "galley")
"galley"

* (funcall *log*)
("Door airlock opened." "Dora, you are cleared to land." "Door galley opened.")
```

The log has the two doors, described by the mapping function, and only the radio message for the *Dora*, which the filter let through, all in the order they happened, interleaved from the two sources by the merge.  Each combinator returns a new stream and subscribes to its source, so a chain of them is a graph of subscriptions, built once, that each event flows through.

Event streams and cells are two halves of one idea.  A cell can be *held* from a stream, by setting it to each event as it arrives, so that it always holds the latest one; and a stream can be made from a cell, with an observer that emits each change.  Exercise 2.12.13 makes the pair precise, as behaviours and events.

<ul class="pager">
  <li class="previous"><a href="/book/2-12-09-cell-observers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-12-11-pull-push/">Next &raquo;</a><li>
</ul>
