<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-11-00-interactive/">Interactive Programming</a></li>
  <li class="active">Looking Inside a Running Program</li>
</ol>

## Exercise 2.11.12

# Looking Inside a Running Program


Before you fix a running program, you have to find out what it's doing, without disturbing it more than you must.  Much of that is ordinary REPL work: reading global variables, like the log and the queue, and calling `describe` or `inspect` on the objects they hold, as in Chapter 1.30.  What a thread is doing *right now*, though, lives in the thread itself, in its dynamic bindings and its stack, where the REPL can't see.

`bt:interrupt-thread` makes another thread run a function, in the middle of whatever it's doing, and then carry on.  The function runs in that thread's dynamic environment, so it sees the thread's bindings, such as the catapult's `*cargo*`.  Paired with a promise to carry the answer back, it lets you ask the thread a question.

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(load "catapult.lisp")

(defun ask-thread (thread function)
  "Run FUNCTION in THREAD, and return what it returns there."
  (let ((answer (lparallel:promise)))
    (bt:interrupt-thread thread (lambda () (lparallel:fulfill answer (funcall function))))
    (lparallel:force answer)))

(defun launch-speed (cargo)
  "Return the speed, in km/s, to give CARGO, after a long calculation."
  (sleep 1)
  (if (> (mass cargo) 80) 2.5 2.4))

(defparameter *catapult* (start-catapult))

(ship "wheat" 100)

(sleep 0.2)

(bt:thread-alive-p *catapult*)

(list *cargo* (ask-thread *catapult* (lambda () *cargo*)))

(ask-thread *catapult* (lambda () (bt:thread-name (bt:current-thread))))

(sleep 1)

(ask-thread *catapult* (lambda () *cargo*))

(stop-catapult *catapult*)

(recent 2)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (load "catapult.lisp")
T

* (defun ask-thread (thread function)
    "Run FUNCTION in THREAD, and return what it returns there."
    (let ((answer (lparallel:promise)))
      (bt:interrupt-thread thread (lambda () (lparallel:fulfill answer (funcall function))))
      (lparallel:force answer)))
ASK-THREAD

* (defun launch-speed (cargo)
    "Return the speed, in km/s, to give CARGO, after a long calculation."
    (sleep 1)
    (if (> (mass cargo) 80) 2.5 2.4))
LAUNCH-SPEED

* (defparameter *catapult* (start-catapult))
*CATAPULT*

* (ship "wheat" 100)
"wheat"

* (sleep 0.2)
NIL

* (bt:thread-alive-p *catapult*)
T

* (list *cargo* (ask-thread *catapult* (lambda () *cargo*)))
(NIL #<CARGO wheat, 100 t>)

* (ask-thread *catapult* (lambda () (bt:thread-name (bt:current-thread))))
"catapult"

* (sleep 1)
NIL

* (ask-thread *catapult* (lambda () *cargo*))
NIL

* (stop-catapult *catapult*)
:STOPPED

* (recent 2)
("wheat: 100 t at 2.5 km/s" "Catapult stopped.")
```

At the REPL, `*cargo*` is `nil`, its global value, but in the catapult's thread, in the middle of a slow `launch-speed`, it's the wheat, which the interrupting function read and handed back.  The second question confirms where the function ran: in the thread named "catapult".  Once the wheat was launched, the thread was back waiting on the queue, outside the `let`, and `*cargo*` was `nil` there too.  The interruptions didn't disturb the launch, which finished as usual.

Interrupting a thread is powerful, and the Standard says nothing about it: it's the implementation's feature, which Bordeaux Threads makes portable.  It's also risky: the function runs at whatever point the thread had reached, which might be inside `with-lock-held`, or in the middle of changing a data structure.  Keep interrupting functions short, have them only read, and never have them take a lock that the thread might already hold.  For anything more, SLIME's and Sly's thread lists can show any thread's stack in their debugger, which is the safest way to look.

<ul class="pager">
  <li class="previous"><a href="/book/2-11-11-live-hacking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-13-inline/">Next &raquo;</a><li>
</ul>
