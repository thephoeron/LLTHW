<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-11-00-reactive/">Reactive Programming</a></li>
  <li class="active">Events from Another Thread</li>
</ol>

## Exercise 2.11.12

# Events from Another Thread


Real instruments don't wait for the REPL.  On the *Dora*, each instrument would run in a thread of its own, from Chapter 2.9, and send its readings when it has them.  Event streams, as written, run their subscribers in whatever thread calls `emit`, which is the wrong place for them: the subscribers update shared state, such as a log, and would need locks; and a slow subscriber would hold up the instrument.

The usual design puts a queue between the two.  The instrument's thread only pushes each reading onto the queue, and one *dispatcher* thread pops them and emits them, so that all the subscribers run in one thread, one event at a time, in the order the readings arrived.  This is the event loop of Exercise 2.9.14 again, driven by a queue.

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(load "events.lisp")

(defparameter *queue* (lparallel.queue:make-queue))

(defparameter *readings* (make-event-stream))

(defparameter *seen* (collect-events (map-events (lambda (reading)
                                                  (list reading (bt:thread-name (bt:current-thread))))
                                                *readings*)))

(defparameter *dispatcher*
  (bt:make-thread (lambda ()
                    (loop for reading = (lparallel.queue:pop-queue *queue*)
                          until (eq reading :stop)
                          do (emit *readings* reading)))
                  :name "dispatcher"))

(defparameter *instruments*
  (loop for name in '("air" "fuel")
        for start in '(3000 900)
        collect (let ((name name) (start start))
                  (bt:make-thread (lambda ()
                                    (dotimes (i 3)
                                      (lparallel.queue:push-queue (list name (- start (* i 10))) *queue*)
                                      (sleep 0.05)))
                                  :name name))))

(mapc #'bt:join-thread *instruments*)

(lparallel.queue:push-queue :stop *queue*)

(bt:join-thread *dispatcher*)

(length (funcall *seen*))

(remove-duplicates (mapcar #'second (funcall *seen*)) :test #'string=)

(remove "fuel" (mapcar #'first (funcall *seen*)) :key #'first :test #'string=)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (load "events.lisp")
T

* (defparameter *queue* (lparallel.queue:make-queue))
*QUEUE*

* (defparameter *readings* (make-event-stream))
*READINGS*

* (defparameter *seen* (collect-events (map-events (lambda (reading)
                                                    (list reading (bt:thread-name (bt:current-thread))))
                                                  *readings*)))
*SEEN*

* (defparameter *dispatcher*
    (bt:make-thread (lambda ()
                      (loop for reading = (lparallel.queue:pop-queue *queue*)
                            until (eq reading :stop)
                            do (emit *readings* reading)))
                    :name "dispatcher"))
*DISPATCHER*

* (defparameter *instruments*
    (loop for name in '("air" "fuel")
          for start in '(3000 900)
          collect (let ((name name) (start start))
                    (bt:make-thread (lambda ()
                                      (dotimes (i 3)
                                        (lparallel.queue:push-queue (list name (- start (* i 10))) *queue*)
                                        (sleep 0.05)))
                                    :name name))))
*INSTRUMENTS*

* (mapc #'bt:join-thread *instruments*)
(#<SB-THREAD:THREAD tid=27733 "air" FINISHED values: NIL {1204B050C3}>
 #<SB-THREAD:THREAD tid=27734 "fuel" FINISHED values: NIL {1204B052C3}>)

* (lparallel.queue:push-queue :stop *queue*)

* (bt:join-thread *dispatcher*)
NIL

* (length (funcall *seen*))
6

* (remove-duplicates (mapcar #'second (funcall *seen*)) :test #'string=)
("dispatcher")

* (remove "fuel" (mapcar #'first (funcall *seen*)) :key #'first :test #'string=)
(("air" 3000) ("air" 2990) ("air" 2980))
```

Two instruments sent three readings each, from their own threads, and all six reached the subscribers, every one of them in the thread named "dispatcher".  The air readings arrived in the order the air instrument sent them.  How the air and fuel readings interleave depends on the threads' timing, which is why the transcript shows the count and the air readings rather than the whole list; on your computer, the interleaving may differ.

Because the subscribers all run in the dispatcher's thread, they need no locks among themselves, and the cells of the earlier exercises, which have no locks, are safe to update from subscribers.  The queue is the only thing the threads share, and lparallel's queues are thread-safe.  That's the shape of most reactive systems that deal with the world: many sources pushing into queues, and one thread, or a few, running the reactions.

<ul class="pager">
  <li class="previous"><a href="/book/2-11-11-pull-push/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-13-frp/">Next &raquo;</a><li>
</ul>
