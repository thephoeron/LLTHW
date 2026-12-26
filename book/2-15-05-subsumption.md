<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-agent-oriented/">Agent-Oriented Programming</a></li>
  <li class="active">Layers of Behaviour</li>
</ol>

## Exercise 2.15.5

# Layers of Behaviour


Rodney Brooks, building robots at MIT in the 1980s, organized reactive behaviour in *layers*, which he called the *subsumption architecture*.  Each layer is a complete, simple behaviour, which suggests an action or nothing; the layers are stacked by priority, and a higher layer that has something to say *subsumes* the ones below it, overriding them, while a layer with nothing to say lets the ones below act.  The lowest layer might keep a robot wandering, a higher one avoid obstacles, and a higher one still head for a charger when the battery is low.

The layers here are functions of the agent's beliefs, each returning an action or `nil`, and the agent takes the first action, from the top.  Unlike the flat rule list, each layer is a self-contained behaviour that can be designed and tested on its own, and a new layer can be added on top without changing the ones below.

### In the REPL

```lisp
(load "agents.lisp")

(defclass layered-agent (agent)
  ((layers :initarg :layers :reader layers
           :documentation "Functions of the agent, highest priority first, each returning an action or NIL."))
  (:documentation "An agent whose highest layer with an action to suggest subsumes the layers below it."))

(defmethod perceive ((agent layered-agent) world)
  (clrhash (beliefs agent))
  (maphash (lambda (name value) (believe agent (list name value))) world))

(defun reading (agent name)
  "Return the value AGENT believes NAME has, or NIL."
  (second (find name (belief-list agent) :key #'first)))

(defmethod decide ((agent layered-agent))
  (some (lambda (layer) (funcall layer agent)) (layers agent)))

(defmethod act ((agent layered-agent) action world)
  (destructuring-bind (name &optional argument) action
    (ecase name
      (wander (setf (gethash 'room world) argument))
      (avoid (setf (gethash 'obstacle world) nil))
      (recharge (setf (gethash 'battery world) 100)))
    (decf (gethash 'battery world) 30)))

(defun wander (agent)
  "Layer 0: move to the next room, for ever."
  (let ((rooms '(hall kitchen library garden)))
    (list 'wander (or (second (member (reading agent 'room) rooms)) (first rooms)))))

(defun avoid (agent)
  "Layer 1: deal with an obstacle before moving."
  (when (reading agent 'obstacle) '(avoid)))

(defun recharge (agent)
  "Layer 2: recharge when the battery is low, before anything else."
  (when (< (reading agent 'battery) 40) '(recharge)))

(defparameter *cleaner* (make-instance 'layered-agent :name "Cleaner"
                                                      :layers (list #'recharge #'avoid #'wander)))

(defparameter *house* (make-world 'room 'hall 'obstacle nil 'battery 100))

(run (list *cleaner*) *house* 7
     (list (list 2 (lambda (world) (setf (gethash 'obstacle world) 'cat)))))
```

### What You Should See

```lisp
* (load "agents.lisp")
T

* (defclass layered-agent (agent)
    ((layers :initarg :layers :reader layers
             :documentation "Functions of the agent, highest priority first, each returning an action or NIL."))
    (:documentation "An agent whose highest layer with an action to suggest subsumes the layers below it."))
#<STANDARD-CLASS LAYERED-AGENT>

* (defmethod perceive ((agent layered-agent) world)
    (clrhash (beliefs agent))
    (maphash (lambda (name value) (believe agent (list name value))) world))
#<STANDARD-METHOD PERCEIVE (LAYERED-AGENT T) {120D9A2EF3}>

* (defun reading (agent name)
    "Return the value AGENT believes NAME has, or NIL."
    (second (find name (belief-list agent) :key #'first)))
READING

* (defmethod decide ((agent layered-agent))
    (some (lambda (layer) (funcall layer agent)) (layers agent)))
#<STANDARD-METHOD DECIDE (LAYERED-AGENT) {120DA06E03}>

* (defmethod act ((agent layered-agent) action world)
    (destructuring-bind (name &optional argument) action
      (ecase name
        (wander (setf (gethash 'room world) argument))
        (avoid (setf (gethash 'obstacle world) nil))
        (recharge (setf (gethash 'battery world) 100)))
      (decf (gethash 'battery world) 30)))
#<STANDARD-METHOD ACT (LAYERED-AGENT T T) {1200D31093}>

* (defun wander (agent)
    "Layer 0: move to the next room, for ever."
    (let ((rooms '(hall kitchen library garden)))
      (list 'wander (or (second (member (reading agent 'room) rooms)) (first rooms)))))
WANDER

* (defun avoid (agent)
    "Layer 1: deal with an obstacle before moving."
    (when (reading agent 'obstacle) '(avoid)))
AVOID

* (defun recharge (agent)
    "Layer 2: recharge when the battery is low, before anything else."
    (when (< (reading agent 'battery) 40) '(recharge)))
RECHARGE

* (defparameter *cleaner* (make-instance 'layered-agent :name "Cleaner"
                                                        :layers (list #'recharge #'avoid #'wander)))
*CLEANER*

* (defparameter *house* (make-world 'room 'hall 'obstacle nil 'battery 100))
*HOUSE*

* (run (list *cleaner*) *house* 7
       (list (list 2 (lambda (world) (setf (gethash 'obstacle world) 'cat)))))
((1 "Cleaner" (WANDER KITCHEN)) (2 "Cleaner" (AVOID))
 (3 "Cleaner" (WANDER LIBRARY)) (4 "Cleaner" (RECHARGE))
 (5 "Cleaner" (WANDER GARDEN)) (6 "Cleaner" (WANDER HALL))
 (7 "Cleaner" (RECHARGE)))
```

The household's cleaning robot wandered from room to room, the lowest layer, until a cat got in the way on turn 2, when the avoidance layer took over for a turn.  When the battery fell below forty, the recharging layer subsumed both, and then wandering resumed.  Each action costs thirty units of battery, recharging included, so the pattern repeats.

`some` does the subsumption: it calls each layer from the top, and returns the first action, so a higher layer only has to return `nil` to let lower ones act.  Brooks's robots wired layers together more subtly, with one layer able to suppress or replace particular signals of another, but the idea is the same, and it's still how many robots handle reflexes: competent behaviour from simple parts, without a central plan.  For goals that need planning, agents need beliefs they reason about, and intentions they keep, which is the next part of the chapter.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-04-reactive/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-06-beliefs/">Next &raquo;</a><li>
</ul>
