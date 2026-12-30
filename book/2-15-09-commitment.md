<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-agent-oriented/">Agent-Oriented Programming</a></li>
  <li class="active">Commitment and Reconsideration</li>
</ol>

## Exercise 2.15.9

# Commitment and Reconsideration


An agent that never reconsiders its intentions finishes what it starts, even when the reason for starting has gone; an agent that reconsiders everything at every step never finishes anything.  Rao and Georgeff named the common strategies.  A *blindly committed* agent keeps an intention until it has carried out its plan.  An *open-minded* agent keeps an intention only while it still has reason to, here while the plan's context is still believed, and drops it once the goal is achieved, or the context fails.

`reconsider` drops the intentions that an agent's commitment strategy no longer supports: any intention whose goal it believes achieved, and, unless the agent is blindly committed, any whose context it no longer believes.  `next-step` now reconsiders before it does anything else.

Add to the end of `agents.lisp`:

```lisp
(defun reconsider (agent)
  "Drop AGENT's intentions whose goals it believes achieved, and, unless it's blindly committed, those whose contexts it no longer believes."
  (setf (intentions agent)
        (remove-if (lambda (intention)
                     (destructuring-bind (goal steps context) intention
                       (declare (ignore steps))
                       (or (believes-p agent goal)
                           (and (not (eq (commitment agent) :blind))
                                (null (holds agent context))))))
                   (intentions agent))))
```

Replace `next-step` in `agents.lisp` with:

```lisp
(defun next-step (agent)
  "Reconsider AGENT's intentions, adopt one if it has none and can, and return the next step of its current intention, or NIL."
  (reconsider agent)
  (unless (intentions agent)
    (dolist (option (options agent))
      (multiple-value-bind (steps context) (find-plan agent option)
        (when steps
          (push (list option steps context) (intentions agent))
          (return)))))
  (let ((intention (first (intentions agent))))
    (when intention
      (prog1 (pop (second intention))
        (when (null (second intention))
          (pop (intentions agent)))))))
```

### In the REPL

```lisp
(load "agents.lisp")

(defclass housekeeper (bdi-agent) ()
  (:documentation "A BDI agent that looks after a house whose state is a list of facts."))

(defmethod perceive ((agent housekeeper) world)
  (perceive-facts agent (gethash 'facts world) '(arrived door-open)))

(defmethod act ((agent housekeeper) action world)
  (let ((facts (gethash 'facts world)))
    (setf (gethash 'facts world)
          (ecase (first action)
            (open-door (cons '(door-open) facts))
            (close-door (remove '(door-open) facts :test #'equal))
            (greet (progn (believe agent (list 'welcomed (second action))) facts))))))

(defun make-housekeeper (name commitment)
  "Return a housekeeper called NAME, with COMMITMENT, who welcomes Zaccur when he arrives."
  (let ((agent (make-instance 'housekeeper
                              :name name
                              :commitment commitment
                              :desires '(((welcomed ?who) (guest ?who) (arrived ?who)))
                              :plans '(((welcomed ?who) ((arrived ?who)) ((open-door) (close-door) (greet ?who)))))))
    (believe agent '(guest zaccur))
    agent))

(defparameter *events*
  (list (list 1 (lambda (world) (push '(arrived zaccur) (gethash 'facts world))))
        (list 2 (lambda (world) (setf (gethash 'facts world) (remove '(arrived zaccur) (gethash 'facts world) :test #'equal))))))

(run (list (make-housekeeper "Blind" :blind)) (make-world 'facts '()) 4 *events*)

(let ((world (make-world 'facts '())))
  (list (run (list (make-housekeeper "Open" :open)) world 4 *events*)
        (gethash 'facts world)))
```

### What You Should See

```lisp
* (load "agents.lisp")
T

* (defclass housekeeper (bdi-agent) ()
    (:documentation "A BDI agent that looks after a house whose state is a list of facts."))
#<STANDARD-CLASS HOUSEKEEPER>

* (defmethod perceive ((agent housekeeper) world)
    (perceive-facts agent (gethash 'facts world) '(arrived door-open)))
#<STANDARD-METHOD PERCEIVE (HOUSEKEEPER T) {1203392AE3}>

* (defmethod act ((agent housekeeper) action world)
    (let ((facts (gethash 'facts world)))
      (setf (gethash 'facts world)
            (ecase (first action)
              (open-door (cons '(door-open) facts))
              (close-door (remove '(door-open) facts :test #'equal))
              (greet (progn (believe agent (list 'welcomed (second action))) facts))))))
#<STANDARD-METHOD ACT (HOUSEKEEPER T T) {1203450CC3}>

* (defun make-housekeeper (name commitment)
    "Return a housekeeper called NAME, with COMMITMENT, who welcomes Zaccur when he arrives."
    (let ((agent (make-instance 'housekeeper
                                :name name
                                :commitment commitment
                                :desires '(((welcomed ?who) (guest ?who) (arrived ?who)))
                                :plans '(((welcomed ?who) ((arrived ?who)) ((open-door) (close-door) (greet ?who)))))))
      (believe agent '(guest zaccur))
      agent))
MAKE-HOUSEKEEPER

* (defparameter *events*
    (list (list 1 (lambda (world) (push '(arrived zaccur) (gethash 'facts world))))
          (list 2 (lambda (world) (setf (gethash 'facts world) (remove '(arrived zaccur) (gethash 'facts world) :test #'equal))))))
*EVENTS*

* (run (list (make-housekeeper "Blind" :blind)) (make-world 'facts '()) 4 *events*)
((1 "Blind" (OPEN-DOOR)) (2 "Blind" (CLOSE-DOOR)) (3 "Blind" (GREET ZACCUR)))

* (let ((world (make-world 'facts '())))
    (list (run (list (make-housekeeper "Open" :open)) world 4 *events*)
          (gethash 'facts world)))
(((1 "Open" (OPEN-DOOR))) ((DOOR-OPEN)))
```

Zaccur arrived on turn 1 and left again on turn 2, after the door had opened.  The blindly committed housekeeper carried on with the plan regardless: it closed the door, and greeted Zaccur, who was no longer there.  The open-minded one noticed that the plan's context, Zaccur having arrived, no longer held, dropped the intention, and did nothing more; and it left the door open, because closing it was part of the plan it abandoned.

Neither strategy is right everywhere, which is the lesson.  Blind commitment wastes effort when the world changes, and open-mindedness can leave things half done, as the open door shows; a better plan library would include a plan for tidying up after an abandoned intention.  Real BDI systems, such as the Procedural Reasoning System and its successors, let each plan say what to do when it fails or is dropped, and let the programmer choose how often to reconsider, which is a trade between how quickly the agent responds and how much it gets done.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-08-plans/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-10-speech-acts/">Next &raquo;</a><li>
</ul>
