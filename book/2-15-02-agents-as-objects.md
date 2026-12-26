<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-agent-oriented/">Agent-Oriented Programming</a></li>
  <li class="active">Agents as Objects</li>
</ol>

## Exercise 2.15.2

# Agents as Objects


An agent needs a place for its beliefs, a name, and a record of what it has done, and it needs three things done to it, over and over: *perceive* the world, updating its beliefs; *decide* what to do; and *act*.  Each is a generic function, from Chapter 2.5, so that different kinds of agent can do each step their own way, with methods, while one function, `step-agent`, runs the three in order.

Beliefs are facts, lists like `(temperature 15)` or `(guest ira)`, kept in a hash table so that an agent can ask quickly whether it believes something.  The world the agents live in is a hash table too, from names to values, which the exercises change between steps.

Make a folder called `agents`, and start your Lisp there.

Create `agents.lisp`:

```lisp
;;;; agents.lisp --- agents: objects with beliefs that perceive, decide and act

(defclass agent ()
  ((name :initarg :name :reader agent-name :documentation "The agent's name.")
   (beliefs :initform (make-hash-table :test 'equal) :reader beliefs
            :documentation "The facts the agent believes, as keys.")
   (history :initform '() :accessor history
            :documentation "What the agent has done, newest first."))
  (:documentation "An agent: an object with beliefs, which perceives, decides and acts."))

(defmethod print-object ((agent agent) stream)
  (print-unreadable-object (agent stream :type t)
    (princ (agent-name agent) stream)))

(defun believe (agent fact)
  "Make AGENT believe FACT, and return FACT."
  (setf (gethash fact (beliefs agent)) t)
  fact)

(defun forget (agent fact)
  "Make AGENT stop believing FACT."
  (remhash fact (beliefs agent)))

(defun believes-p (agent fact)
  "Return true if AGENT believes FACT."
  (gethash fact (beliefs agent)))

(defun belief-list (agent)
  "Return AGENT's beliefs as a list, in alphabetical order."
  (sort (loop for fact being the hash-keys of (beliefs agent) collect fact)
        #'string< :key #'princ-to-string))

(defun make-world (&rest names-and-values)
  "Return a world, a hash table, with the NAMES-AND-VALUES given in pairs."
  (let ((world (make-hash-table)))
    (loop for (name value) on names-and-values by #'cddr
          do (setf (gethash name world) value))
    world))

(defgeneric perceive (agent world)
  (:documentation "Update AGENT's beliefs from what it can see of WORLD."))

(defgeneric decide (agent)
  (:documentation "Return the action AGENT chooses, as a list of an action's name and arguments, or NIL to do nothing."))

(defgeneric act (agent action world)
  (:documentation "Carry out ACTION, chosen by AGENT, in WORLD."))

(defun step-agent (agent world)
  "Run one perceive, decide and act cycle of AGENT in WORLD, and return the action it took, if any."
  (perceive agent world)
  (let ((action (decide agent)))
    (when action
      (act agent action world)
      (push action (history agent)))
    action))
```

### In the REPL

```lisp
(load "agents.lisp")

(defclass housekeeper (agent) ()
  (:documentation "An agent that keeps a house warm."))

(defmethod perceive ((agent housekeeper) world)
  (forget agent (list 'temperature (gethash 'last-temperature world)))
  (setf (gethash 'last-temperature world) (gethash 'temperature world))
  (believe agent (list 'temperature (gethash 'temperature world))))

(defmethod decide ((agent housekeeper))
  (if (some (lambda (fact) (and (eq (first fact) 'temperature) (< (second fact) 20)))
            (belief-list agent))
      '(heat 2)
      nil))

(defmethod act ((agent housekeeper) action world)
  (destructuring-bind (name degrees) action
    (ecase name
      (heat (incf (gethash 'temperature world) degrees)))))

(defparameter *house* (make-world 'temperature 15))

(defparameter *minerva* (make-instance 'housekeeper :name "Minerva"))

(step-agent *minerva* *house*)

(belief-list *minerva*)

(loop repeat 4 collect (step-agent *minerva* *house*))

(gethash 'temperature *house*)

(history *minerva*)
```

### What You Should See

```lisp
* (load "agents.lisp")
T

* (defclass housekeeper (agent) ()
    (:documentation "An agent that keeps a house warm."))
#<STANDARD-CLASS HOUSEKEEPER>

* (defmethod perceive ((agent housekeeper) world)
    (forget agent (list 'temperature (gethash 'last-temperature world)))
    (setf (gethash 'last-temperature world) (gethash 'temperature world))
    (believe agent (list 'temperature (gethash 'temperature world))))
#<STANDARD-METHOD PERCEIVE (HOUSEKEEPER T) {120C4DC233}>

* (defmethod decide ((agent housekeeper))
    (if (some (lambda (fact) (and (eq (first fact) 'temperature) (< (second fact) 20)))
              (belief-list agent))
        '(heat 2)
        nil))
#<STANDARD-METHOD DECIDE (HOUSEKEEPER) {120C53ECB3}>

* (defmethod act ((agent housekeeper) action world)
    (destructuring-bind (name degrees) action
      (ecase name
        (heat (incf (gethash 'temperature world) degrees)))))
#<STANDARD-METHOD ACT (HOUSEKEEPER T T) {120C623103}>

* (defparameter *house* (make-world 'temperature 15))
*HOUSE*

* (defparameter *minerva* (make-instance 'housekeeper :name "Minerva"))
*MINERVA*

* (step-agent *minerva* *house*)
(HEAT 2)

* (belief-list *minerva*)
((TEMPERATURE 15))

* (loop repeat 4 collect (step-agent *minerva* *house*))
((HEAT 2) (HEAT 2) NIL NIL)

* (gethash 'temperature *house*)
21
T

* (history *minerva*)
((HEAT 2) (HEAT 2) (HEAT 2))
```

The first step saw 15 degrees, believed it, decided to heat by two degrees, and did.  Two more steps heated the house to 21, after which Minerva believed it was warm, and decided to do nothing.  Her beliefs held one fact about the temperature at a time, because `perceive` forgets the last reading before believing the new one, and her history recorded every action.

Notice what each method knows.  `perceive` reads the world and writes beliefs; `decide` reads only beliefs, never the world; and `act` changes the world.  That separation is the core of the agent model: the agent decides from what it believes, which may be out of date or wrong, not from the world itself, which it can only observe.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-01-agents/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-03-agent-loop/">Next &raquo;</a><li>
</ul>
