<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-cooperative/">Cooperative Programming</a></li>
  <li class="active">Channels between Coroutines</li>
</ol>

## Extra Credit Exercise 2.10.22

# Channels between Coroutines

The threads of Exercise 2.9.13 sent each other messages through queues, and a thread that had nothing to receive would wait.  Coroutines can do the same, if the scheduler knows what each of them is waiting for.  Instead of nothing at all, they yield a request to send a value to a *channel*, or to receive one from it, and the scheduler only resumes a coroutine once its request can be carried out.

A channel here has a name and a capacity.  Sending to a full channel waits for somebody to receive from it, and receiving from an empty one waits for somebody to send.  Since the scheduler has every request in front of it, it can also tell when none of them will ever be carried out.

Create a file named `channels.lisp`:

```lisp
;;;; channels.lisp -- Coroutines that communicate through channels

(load "coroutines.lisp")

(defstruct channel
  "A queue of ITEMS that holds up to CAPACITY of them."
  name
  (capacity 1)
  (items '()))

(defstruct (task (:constructor make-task (name coroutine)))
  "A named coroutine, and the request that it's waiting for, or NIL."
  name
  coroutine
  (request nil))

(defun carry-out (request)
  "Carry out REQUEST if it's possible.  Return true if it was, and the value received."
  (if (null request)
      (values t nil)
      (destructuring-bind (operation channel &optional value) request
        (let ((items (channel-items channel)))
          (ecase operation
            (:send (when (< (length items) (channel-capacity channel))
                     (setf (channel-items channel) (append items (list value)))
                     (values t value)))
            (:receive (when items
                        (values t (pop (channel-items channel))))))))))

(defun report-deadlock (tasks)
  "Signal an error that says what each of TASKS is waiting for."
  (error 'coroutine-error
         :format-control "Deadlock: ~{~A is waiting to ~(~A~) on ~A~^, ~}."
         :format-arguments
         (list (loop for task in tasks
                     for (operation channel) = (task-request task)
                     append (list (task-name task) operation (channel-name channel))))))

(defun run-tasks (&rest tasks)
  "Run TASKS until they're all done, resuming each one when its request can be
carried out."
  (loop while tasks
        do (let ((progress nil))
             (dolist (task tasks)
               (multiple-value-bind (ready value) (carry-out (task-request task))
                 (when ready
                   (setf progress t
                         (task-request task) (resume (task-coroutine task) value)))))
             (setf tasks (remove-if #'done-p tasks :key #'task-coroutine))
             (unless (or progress (null tasks))
               (report-deadlock tasks)))))
```

### In the REPL

```lisp
(load "channels.lisp")

(let ((orders (make-channel :name "orders" :capacity 2))
      (meals (make-channel :name "meals")))
  (run-tasks
   (make-task "Joel" (coroutine ()
                       (dolist (dish '(soup salad stew))
                         (yield (list :send orders dish))
                         (format t "~&Joel orders ~(~A~).~%" dish))
                       (dotimes (i 3)
                         (let ((meal (yield (list :receive meals))))
                           (format t "~&Joel eats ~(~A~).~%" meal)))))
   (make-task "Evelyn" (coroutine ()
                         (dotimes (i 3)
                           (let ((dish (yield (list :receive orders))))
                             (yield (list :send meals dish))))))))

(let ((left (make-channel :name "the left channel"))
      (right (make-channel :name "the right channel")))
  (run-tasks
   (make-task "Joel" (coroutine ()
                       (yield (list :receive left))
                       (yield (list :send right :hello))))
   (make-task "Evelyn" (coroutine ()
                         (yield (list :receive right))
                         (yield (list :send left :hello))))))
```

### What You Should See

```lisp
* (load "channels.lisp")
T

* (let ((orders (make-channel :name "orders" :capacity 2))
        (meals (make-channel :name "meals")))
    (run-tasks
     (make-task "Joel" (coroutine ()
                         (dolist (dish '(soup salad stew))
                           (yield (list :send orders dish))
                           (format t "~&Joel orders ~(~A~).~%" dish))
                         (dotimes (i 3)
                           (let ((meal (yield (list :receive meals))))
                             (format t "~&Joel eats ~(~A~).~%" meal)))))
     (make-task "Evelyn" (coroutine ()
                           (dotimes (i 3)
                             (let ((dish (yield (list :receive orders))))
                               (yield (list :send meals dish))))))))
Joel orders soup.
Joel orders salad.
Joel orders stew.
Joel eats soup.
Joel eats salad.
Joel eats stew.
NIL

* (let ((left (make-channel :name "the left channel"))
        (right (make-channel :name "the right channel")))
    (run-tasks
     (make-task "Joel" (coroutine ()
                         (yield (list :receive left))
                         (yield (list :send right :hello))))
     (make-task "Evelyn" (coroutine ()
                           (yield (list :receive right))
                           (yield (list :send left :hello))))))
;; Error (COROUTINE-ERROR): Deadlock: Joel is waiting to receive on the left channel, Evelyn is waiting to receive on the right channel.
```

Joel orders three dishes before he eats anything, and never looks to see if there's room in the channel for another.  Evelyn, in the kitchen, has nothing to do until the first order comes in, and then she has to wait with the second meal, because the channel for meals only holds one, and Joel hasn't taken the first out of it yet.  Neither of them mentions the other, and all of the waiting is done by the scheduler.

In the second form, each of them is waiting to hear from the other one first.  Two threads that did this would sit there for as long as you let them, and as in Exercise 2.9.5, the program couldn't tell you why.  This scheduler goes through all of the tasks once, finds that not one of the requests can be carried out, and knows that nothing will change if it tries again, because there is nobody else who could change it.  The error says who is waiting, and for what.

`run-tasks` tries every request on every round, which is simple, and slow when there are thousands of tasks.  A more practical one would keep a queue of waiting tasks in each channel, and only look at the ones that a message could wake.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-21-costs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-23-cl-cont/">Next &raquo;</a><li>
</ul>
