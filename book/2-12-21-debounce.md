<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-12-00-reactive/">Reactive Programming</a></li>
  <li class="active">Debouncing and Throttling</li>
</ol>

## Extra Credit Exercise 2.12.21

# Debouncing and Throttling


Some event streams fire far more often than anyone needs: a sensor that reports every millisecond, a key held down, a window being resized.  Two combinators tame them.  *Throttling* passes on at most one event per period, dropping the rest.  *Debouncing* waits for a burst of events to end, and passes on only the last one, once a period has gone by with nothing new.

Both need time.  To keep the results the same on every run, the events here carry their own times, as `(time . value)` pairs, rather than reading a clock; a stream from a real sensor would read the clock when each event arrived.  A debounced stream can only know that a burst has ended when the next event comes, or when it's told that time has moved on, so `debounce-events` returns a second function that flushes the last waiting event.

Add to the end of `events.lisp`:

```lisp
(defun throttle-events (period stream)
  "Return a stream that passes on an event of STREAM only if PERIOD has passed since the last one it passed.
Each event is a (time . value) pair."
  (let ((result (make-event-stream))
        (last nil))
    (subscribe stream (lambda (event)
                        (when (or (null last) (>= (- (car event) last) period))
                          (setf last (car event))
                          (emit result event))))
    result))

(defun debounce-events (period stream)
  "Return a stream that passes on the last event of each burst from STREAM, where a burst ends after PERIOD with no events,
and a function that passes on the waiting event, if any, when called with the current time."
  (let ((result (make-event-stream))
        (waiting nil))
    (flet ((flush (now)
             (when (and waiting (>= (- now (car waiting)) period))
               (emit result (shiftf waiting nil)))))
      (subscribe stream (lambda (event)
                          (flush (car event))
                          (setf waiting event)))
      (values result #'flush))))
```

### In the REPL

```lisp
(load "events.lisp")

(defparameter *gauge* (make-event-stream)
  "The fuel gauge, which reports every 100 milliseconds while the fuel moves.")

(defparameter *throttled* (collect-events (throttle-events 500 *gauge*)))

(defparameter *debounce* (multiple-value-list (debounce-events 300 *gauge*))
  "The debounced stream, and the function that flushes it.")

(defparameter *debounced* (collect-events (first *debounce*)))

(dolist (event '((0 . 900) (100 . 899) (200 . 898) (300 . 897) (400 . 896) (500 . 895) (600 . 894)
                 (2000 . 600) (2100 . 590) (2200 . 580)))
  (emit *gauge* event))

(funcall (second *debounce*) 3000)

(funcall *throttled*)

(funcall *debounced*)
```

### What You Should See

```lisp
* (load "events.lisp")
T

* (defparameter *gauge* (make-event-stream)
    "The fuel gauge, which reports every 100 milliseconds while the fuel moves.")
*GAUGE*

* (defparameter *throttled* (collect-events (throttle-events 500 *gauge*)))
*THROTTLED*

* (defparameter *debounce* (multiple-value-list (debounce-events 300 *gauge*))
    "The debounced stream, and the function that flushes it.")
*DEBOUNCE*

* (defparameter *debounced* (collect-events (first *debounce*)))
*DEBOUNCED*

* (dolist (event '((0 . 900) (100 . 899) (200 . 898) (300 . 897) (400 . 896) (500 . 895) (600 . 894)
                   (2000 . 600) (2100 . 590) (2200 . 580)))
    (emit *gauge* event))
NIL

* (funcall (second *debounce*) 3000)
(2200 . 580)

* (funcall *throttled*)
((0 . 900) (500 . 895) (2000 . 600))

* (funcall *debounced*)
((600 . 894) (2200 . 580))
```

The gauge reported ten times, in two bursts: one while the fuel drained slowly, and one, later, while it was pumped out quickly.  Throttled to one event per 500 milliseconds, it passed on the first reading, the reading at 500 milliseconds, and the first of the second burst.  Debounced with 300 milliseconds of quiet, it passed on the last reading of each burst: the first when the second burst began, more than 300 milliseconds later, and the second when the flush function was told that it was 3000 milliseconds.

Throttling suits a display, which should keep moving while the fuel does, but needn't redraw ten times a second.  Debouncing suits an action that should happen once things have settled, such as logging the fuel level after refuelling, or searching after someone stops typing.  Both are small closures over a stream, like the other combinators, which is the strength of event streams: each new behaviour is a function from streams to streams.

<ul class="pager">
  <li class="previous"><a href="/book/2-12-20-weak-observers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-13-00-data-persistence/">Next &raquo;</a><li>
</ul>
