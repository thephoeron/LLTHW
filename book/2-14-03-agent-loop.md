<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-14-00-agent-oriented/">Agent-Oriented Programming</a></li>
  <li class="active">The Agent Loop</li>
</ol>

## Exercise 2.14.3

# The Agent Loop


An agent's life is a loop: perceive, decide, act, and again, for as long as it runs.  Meanwhile the world changes on its own, between the agent's steps, which is the point of having an agent at all: if the world never changed, a program could work out everything once.  `run` runs a list of agents for a number of turns, and applies *events*, functions that change the world, at the start of the turns they're given for, and returns what each agent did on each turn.

Add to the end of `agents.lisp`:

```lisp
(defun run (agents world turns &optional events)
  "Run each of AGENTS in WORLD for TURNS turns, calling each of EVENTS, a list of a turn and a function of WORLD,
at the start of its turn.  Return the actions taken, as lists of the turn, the agent's name and the action."
  (loop for turn from 1 to turns
        do (dolist (event events)
             (when (= (first event) turn)
               (funcall (second event) world)))
        nconc (loop for agent in agents
                    for action = (step-agent agent world)
                    when action
                      collect (list turn (agent-name agent) action))))
```

### In the REPL

```lisp
(load "agents.lisp")

(defclass housekeeper (agent) ()
  (:documentation "An agent that keeps a house warm."))

(defmethod perceive ((agent housekeeper) world)
  (dolist (fact (belief-list agent))
    (when (eq (first fact) 'temperature)
      (forget agent fact)))
  (believe agent (list 'temperature (gethash 'temperature world))))

(defmethod decide ((agent housekeeper))
  (let ((reading (find 'temperature (belief-list agent) :key #'first)))
    (when (< (second reading) 20)
      '(heat 2))))

(defmethod act ((agent housekeeper) action world)
  (destructuring-bind (name degrees) action
    (ecase name
      (heat (incf (gethash 'temperature world) degrees)))))

(defparameter *house* (make-world 'temperature 18))

(defparameter *minerva* (make-instance 'housekeeper :name "Minerva"))

(run (list *minerva*) *house* 8
     (list (list 4 (lambda (world) (decf (gethash 'temperature world) 6)))
           (list 7 (lambda (world) (decf (gethash 'temperature world) 1)))))

(gethash 'temperature *house*)
```

### What You Should See

```lisp
* (load "agents.lisp")
T

* (defclass housekeeper (agent) ()
    (:documentation "An agent that keeps a house warm."))
#<STANDARD-CLASS HOUSEKEEPER>

* (defmethod perceive ((agent housekeeper) world)
    (dolist (fact (belief-list agent))
      (when (eq (first fact) 'temperature)
        (forget agent fact)))
    (believe agent (list 'temperature (gethash 'temperature world))))
#<STANDARD-METHOD PERCEIVE (HOUSEKEEPER T) {120CBD6603}>

* (defmethod decide ((agent housekeeper))
    (let ((reading (find 'temperature (belief-list agent) :key #'first)))
      (when (< (second reading) 20)
        '(heat 2))))
#<STANDARD-METHOD DECIDE (HOUSEKEEPER) {120CC46623}>

* (defmethod act ((agent housekeeper) action world)
    (destructuring-bind (name degrees) action
      (ecase name
        (heat (incf (gethash 'temperature world) degrees)))))
#<STANDARD-METHOD ACT (HOUSEKEEPER T T) {120CD12F53}>

* (defparameter *house* (make-world 'temperature 18))
*HOUSE*

* (defparameter *minerva* (make-instance 'housekeeper :name "Minerva"))
*MINERVA*

* (run (list *minerva*) *house* 8
       (list (list 4 (lambda (world) (decf (gethash 'temperature world) 6)))
             (list 7 (lambda (world) (decf (gethash 'temperature world) 1)))))
((1 "Minerva" (HEAT 2)) (4 "Minerva" (HEAT 2)) (5 "Minerva" (HEAT 2))
 (6 "Minerva" (HEAT 2)) (7 "Minerva" (HEAT 2)))

* (gethash 'temperature *house*)
21
T
```

Minerva heated the house on the first turn, then did nothing while it was warm.  On turn 4, Lazarus opened a window, an event, and the temperature dropped by six degrees; she noticed on the same turn, because events come before the agents' steps, and heated it back up over the next turns.  On turn 7, a smaller draught dropped it below twenty again, and she responded once more.  The loop and the events produced behaviour that no single function call describes: an agent keeping a condition true in a world that keeps disturbing it.

This `perceive` forgets every old temperature reading before believing the new one, which is a common pattern: some beliefs are about the current state of something, and should be replaced, not added to.  Other beliefs, such as "Ira is a guest", stay until something says otherwise.  Deciding which beliefs are which is part of designing an agent.

<ul class="pager">
  <li class="previous"><a href="/book/2-14-02-agents-as-objects/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-14-04-reactive/">Next &raquo;</a><li>
</ul>
