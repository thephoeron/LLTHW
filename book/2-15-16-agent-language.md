<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-agent-oriented/">Agent-Oriented Programming</a></li>
  <li class="active">Hexapod: A Language of Agents</li>
</ol>

## Exercise 2.15.16

# Hexapod: A Language of Agents


A BDI agent is mostly data: its first beliefs, its desires, and its plans, which Exercises 2.15.7 and 2.15.8 passed to `make-instance` as quoted lists.  Hexapod, the chapter's language, puts that data in one form that reads like a description of the agent, with one more part, its *actions*: the things it can do, which its `act` method knows how to carry out.  An `agent` form names the agent's class, which supplies `perceive` and `act`, and its name, and then gives each part by keyword.

```lisp
(agent housekeeper "Minerva"
  :actions (open-door greet close-door)
  :beliefs ((guest ira))
  :desires (((welcomed ?who) (guest ?who) (arrived ?who)))
  :plans (((welcomed ?who) ((arrived ?who)) ((open-door) (close-door) (greet ?who)))))
```

The list of actions isn't used when the agent runs; it's there so that the next exercise can check the plans against it.  This exercise writes the macro, which expands into a `make-instance` and a few `believe` calls.

Create `agent-language.lisp`:

```lisp
;;;; agent-language.lisp --- Hexapod: a BDI agent described in one place

(defmacro agent (class name &key actions beliefs desires plans (commitment :open))
  "Return a new agent of CLASS, a kind of BDI-AGENT, called NAME, with the given beliefs, desires and plans.
ACTIONS lists what the agent can do."
  (declare (ignore actions))
  (let ((agent (gensym "AGENT")))
    `(let ((,agent (make-instance ',class :name ,name :desires ',desires :plans ',plans
                                          :commitment ,commitment)))
       (dolist (fact ',beliefs ,agent)
         (believe ,agent fact)))))
```

### In the REPL

```lisp
(load "agents.lisp")

(load "agent-language.lisp")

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

(macroexpand-1 '(agent housekeeper "Minerva"
                  :actions (open-door greet close-door)
                  :beliefs ((guest ira))
                  :desires (((welcomed ?who) (guest ?who) (arrived ?who)))
                  :plans (((welcomed ?who) ((arrived ?who)) ((open-door) (close-door) (greet ?who))))))

(defparameter *minerva*
  (agent housekeeper "Minerva"
    :actions (open-door greet close-door)
    :beliefs ((guest ira) (guest ishtar))
    :desires (((welcomed ?who) (guest ?who) (arrived ?who)))
    :plans (((welcomed ?who) ((arrived ?who)) ((open-door) (close-door) (greet ?who))))))

(run (list *minerva*) (make-world 'facts '((arrived ishtar))) 4)
```

### What You Should See

```lisp
* (load "agents.lisp")
T

* (load "agent-language.lisp")
T

* (defclass housekeeper (bdi-agent) ()
    (:documentation "A BDI agent that looks after a house whose state is a list of facts."))
#<STANDARD-CLASS HOUSEKEEPER>

* (defmethod perceive ((agent housekeeper) world)
    (perceive-facts agent (gethash 'facts world) '(arrived door-open)))
#<STANDARD-METHOD PERCEIVE (HOUSEKEEPER T) {120CB4FAE3}>

* (defmethod act ((agent housekeeper) action world)
    (let ((facts (gethash 'facts world)))
      (setf (gethash 'facts world)
            (ecase (first action)
              (open-door (cons '(door-open) facts))
              (close-door (remove '(door-open) facts :test #'equal))
              (greet (progn (believe agent (list 'welcomed (second action))) facts))))))
#<STANDARD-METHOD ACT (HOUSEKEEPER T T) {120CBDDB63}>

* (macroexpand-1 '(agent housekeeper "Minerva"
                    :actions (open-door greet close-door)
                    :beliefs ((guest ira))
                    :desires (((welcomed ?who) (guest ?who) (arrived ?who)))
                    :plans (((welcomed ?who) ((arrived ?who)) ((open-door) (close-door) (greet ?who))))))
(LET ((#:AGENT836
       (MAKE-INSTANCE 'HOUSEKEEPER :NAME "Minerva" :DESIRES
                      '(((WELCOMED ?WHO) (GUEST ?WHO) (ARRIVED ?WHO))) :PLANS
                      '(((WELCOMED ?WHO) ((ARRIVED ?WHO))
                         ((OPEN-DOOR) (CLOSE-DOOR) (GREET ?WHO))))
                      :COMMITMENT :OPEN)))
  (DOLIST (FACT '((GUEST IRA)) #:AGENT836) (BELIEVE #:AGENT836 FACT)))
T

* (defparameter *minerva*
    (agent housekeeper "Minerva"
      :actions (open-door greet close-door)
      :beliefs ((guest ira) (guest ishtar))
      :desires (((welcomed ?who) (guest ?who) (arrived ?who)))
      :plans (((welcomed ?who) ((arrived ?who)) ((open-door) (close-door) (greet ?who))))))
*MINERVA*

* (run (list *minerva*) (make-world 'facts '((arrived ishtar))) 4)
((1 "Minerva" (OPEN-DOOR)) (2 "Minerva" (CLOSE-DOOR))
 (3 "Minerva" (GREET ISHTAR)))
```

The expansion is the code you'd have written by hand, with the agent's parts quoted, and the agent it makes behaves as in Exercise 2.15.9: Ishtar had arrived, so Minerva welcomed her, with the three steps of her plan.  The commitment strategy defaults to open-minded, which suits most agents, and can be given with `:commitment`.

The form is a little longer than the `make-instance` it replaces, because of the actions.  They earn their place in the next exercise, where the macro uses them, and the rest of the description, to find mistakes in an agent before it ever runs.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-15-reasoning/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-17-checking-agents/">Next &raquo;</a><li>
</ul>
