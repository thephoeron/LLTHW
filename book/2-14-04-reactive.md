<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-14-00-agent-oriented/">Agent-Oriented Programming</a></li>
  <li class="active">Reactive Agents</li>
</ol>

## Exercise 2.14.4

# Reactive Agents


The simplest agents don't plan or remember; they *react*.  A *reactive agent* has a list of *condition-action rules*, each a test on its beliefs and the action to take when the test passes, and on each step it takes the action of the first rule whose condition holds.  Insects and thermostats work this way, and so do many useful programs, since a well-chosen set of rules can produce surprisingly sensible behaviour.

Here the rules are data: a list of pairs of a function of the agent, which tests its beliefs, and an action.  A `reactive-agent` class holds them, and its `decide` method tries them in order.  Its `perceive` method takes every value in the world as a belief of the form `(name value)`, replacing the last reading of each.

### In the REPL

```lisp
(load "agents.lisp")

(defclass reactive-agent (agent)
  ((rules :initarg :rules :reader rules
          :documentation "A list of (test action) pairs, tried in order."))
  (:documentation "An agent that takes the action of the first rule whose test holds."))

(defmethod perceive ((agent reactive-agent) world)
  (clrhash (beliefs agent))
  (maphash (lambda (name value) (believe agent (list name value))) world))

(defun reading (agent name)
  "Return the value AGENT believes NAME has, or NIL."
  (second (find name (belief-list agent) :key #'first)))

(defmethod decide ((agent reactive-agent))
  (second (find-if (lambda (rule) (funcall (first rule) agent)) (rules agent))))

(defmethod act ((agent reactive-agent) action world)
  (destructuring-bind (name thing value) action
    (declare (ignore name))
    (setf (gethash thing world) value)))

(defparameter *door-keeper*
  (make-instance 'reactive-agent
                 :name "Minerva"
                 :rules (list (list (lambda (agent) (and (reading agent 'visitor) (not (reading agent 'door-open))))
                                    '(set door-open t))
                              (list (lambda (agent) (and (not (reading agent 'visitor)) (reading agent 'door-open)))
                                    '(set door-open nil))
                              (list (lambda (agent) (and (reading agent 'dark) (not (reading agent 'lights))))
                                    '(set lights t)))))

(defparameter *house* (make-world 'visitor nil 'door-open nil 'dark nil 'lights nil))

(run (list *door-keeper*) *house* 6
     (list (list 2 (lambda (world) (setf (gethash 'visitor world) 'ira)))
           (list 3 (lambda (world) (setf (gethash 'dark world) t)))
           (list 4 (lambda (world) (setf (gethash 'visitor world) nil)))))
```

### What You Should See

```lisp
* (load "agents.lisp")
T

* (defclass reactive-agent (agent)
    ((rules :initarg :rules :reader rules
            :documentation "A list of (test action) pairs, tried in order."))
    (:documentation "An agent that takes the action of the first rule whose test holds."))
#<STANDARD-CLASS REACTIVE-AGENT>

* (defmethod perceive ((agent reactive-agent) world)
    (clrhash (beliefs agent))
    (maphash (lambda (name value) (believe agent (list name value))) world))
#<STANDARD-METHOD PERCEIVE (REACTIVE-AGENT T) {120D24AE03}>

* (defun reading (agent name)
    "Return the value AGENT believes NAME has, or NIL."
    (second (find name (belief-list agent) :key #'first)))
READING

* (defmethod decide ((agent reactive-agent))
    (second (find-if (lambda (rule) (funcall (first rule) agent)) (rules agent))))
#<STANDARD-METHOD DECIDE (REACTIVE-AGENT) {120D2B7163}>

* (defmethod act ((agent reactive-agent) action world)
    (destructuring-bind (name thing value) action
      (declare (ignore name))
      (setf (gethash thing world) value)))
#<STANDARD-METHOD ACT (REACTIVE-AGENT T T) {120D392203}>

* (defparameter *door-keeper*
    (make-instance 'reactive-agent
                   :name "Minerva"
                   :rules (list (list (lambda (agent) (and (reading agent 'visitor) (not (reading agent 'door-open))))
                                      '(set door-open t))
                                (list (lambda (agent) (and (not (reading agent 'visitor)) (reading agent 'door-open)))
                                      '(set door-open nil))
                                (list (lambda (agent) (and (reading agent 'dark) (not (reading agent 'lights))))
                                      '(set lights t)))))
*DOOR-KEEPER*

* (defparameter *house* (make-world 'visitor nil 'door-open nil 'dark nil 'lights nil))
*HOUSE*

* (run (list *door-keeper*) *house* 6
       (list (list 2 (lambda (world) (setf (gethash 'visitor world) 'ira)))
             (list 3 (lambda (world) (setf (gethash 'dark world) t)))
             (list 4 (lambda (world) (setf (gethash 'visitor world) nil)))))
((2 "Minerva" (SET DOOR-OPEN T)) (3 "Minerva" (SET LIGHTS T))
 (4 "Minerva" (SET DOOR-OPEN NIL)))
```

When Ira arrived, Minerva opened the door; when it got dark, she turned the lights on, one rule per turn; and when Ira had gone in, she closed the door again.  Each step, she did the one thing her first applicable rule said, with no memory of what she had done before, and no plan: the right behaviour came from the rules and the order they're tried in.

The order matters, because only the first applicable rule fires: if a visitor arrived just as it got dark, Minerva would open the door first, and see to the lights only on the next turn, and if something kept the first rule's condition true, the lights would never come on.  Purely reactive agents are fast, simple and robust, but they can't pursue goals that take several steps, or weigh one need against another, which is where the rest of this chapter goes.  The next exercise shows a better way of combining reactive behaviours than one flat list.

<ul class="pager">
  <li class="previous"><a href="/book/2-14-03-agent-loop/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-14-05-subsumption/">Next &raquo;</a><li>
</ul>
