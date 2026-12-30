<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-agent-oriented/">Agent-Oriented Programming</a></li>
  <li class="active">The New Frontiers</li>
</ol>

## Exercise 2.15.18

# The New Frontiers


The chapter's pieces come together in the household aboard the *New Frontiers*.  Three agents, Mary, Libby and Ford, each described with the `agent` form, share a world of facts.  Tasks arrive over time, each of a kind, cooking or cleaning; each agent believes which kinds of work it can do.  At the start of every turn, a contract net, run synchronously here, allocates each new task to the capable agent with the lightest load, counted as the steps left in its intentions, by adding an `(assigned task agent)` fact to the world.  Then each agent perceives the world, and, as a BDI agent with a desire to finish the tasks assigned to it, adopts an intention and carries out its plan.

### In the REPL

```lisp
(load "agents.lisp")

(load "agent-language.lisp")

(defclass household-agent (bdi-agent) ()
  (:documentation "A BDI agent in a household whose state is a list of facts."))

(defmethod perceive ((agent household-agent) world)
  (perceive-facts agent (gethash 'facts world) '(task kind assigned done)))

(defmethod act ((agent household-agent) action world)
  (when (eq (first action) 'finish)
    (push (list 'done (second action)) (gethash 'facts world))))

(defun make-household-agent (name self abilities)
  "Return a household agent called NAME, known in facts as SELF, that can do the kinds of work in ABILITIES."
  (let ((agent (agent household-agent name
                 :actions (start finish)
                 :desires (((done ?task) (self ?me) (assigned ?task ?me)))
                 :plans (((done ?task) ((self ?me) (assigned ?task ?me)) ((start ?task) (finish ?task)))))))
    (believe agent (list 'self self))
    (dolist (ability abilities agent)
      (believe agent (list 'can ability)))))

(defparameter *household*
  (list (make-household-agent "Mary" 'mary '(cook clean))
        (make-household-agent "Libby" 'libby '(clean))
        (make-household-agent "Ford" 'ford '(cook))))

(defun load-of (agent)
  "Return the number of steps left in AGENT's intentions."
  (reduce #'+ (intentions agent) :key (lambda (intention) (length (second intention)))))

(defun allocate (world)
  "Award each task in WORLD that isn't assigned yet to the capable agent of *HOUSEHOLD* with the lightest load."
  (let ((facts (gethash 'facts world)))
    (dolist (fact facts)
      (when (and (eq (first fact) 'task)
                 (not (find-if (lambda (other) (and (eq (first other) 'assigned) (eq (second other) (second fact))))
                               facts)))
        (let* ((kind (third fact))
               (bidders (remove-if-not (lambda (agent) (believes-p agent (list 'can kind))) *household*))
               (winner (first (sort (copy-list bidders)
                                    (lambda (a b) (or (< (load-of a) (load-of b))
                                                      (and (= (load-of a) (load-of b))
                                                           (string< (agent-name a) (agent-name b)))))))))
          (push (list 'assigned (second fact) (cdr (assoc '?me (first (holds winner '((self ?me)))))))
                (gethash 'facts world)))))))

(defparameter *new-frontiers* (make-world 'facts '((task dinner cook) (task laundry clean))))

(defparameter *events*
  (append (list (list 2 (lambda (world) (push '(task garden clean) (gethash 'facts world))))
                (list 3 (lambda (world) (push '(task pie cook) (gethash 'facts world)))))
          (loop for turn from 1 to 6 collect (list turn #'allocate)))
  "New tasks on turns 2 and 3, and the contract net at the start of every turn, after them.")

(run *household* *new-frontiers* 6 *events*)

(sort (loop for fact in (gethash 'facts *new-frontiers*)
            when (eq (first fact) 'done) collect (second fact))
      #'string<)
```

### What You Should See

```lisp
* (load "agents.lisp")
T

* (load "agent-language.lisp")
T

* (defclass household-agent (bdi-agent) ()
    (:documentation "A BDI agent in a household whose state is a list of facts."))
#<STANDARD-CLASS HOUSEHOLD-AGENT>

* (defmethod perceive ((agent household-agent) world)
    (perceive-facts agent (gethash 'facts world) '(task kind assigned done)))
#<STANDARD-METHOD PERCEIVE (HOUSEHOLD-AGENT T) {120200B0C3}>

* (defmethod act ((agent household-agent) action world)
    (when (eq (first action) 'finish)
      (push (list 'done (second action)) (gethash 'facts world))))
#<STANDARD-METHOD ACT (HOUSEHOLD-AGENT T T) {120205E5E3}>

* (defun make-household-agent (name self abilities)
    "Return a household agent called NAME, known in facts as SELF, that can do the kinds of work in ABILITIES."
    (let ((agent (agent household-agent name
                   :actions (start finish)
                   :desires (((done ?task) (self ?me) (assigned ?task ?me)))
                   :plans (((done ?task) ((self ?me) (assigned ?task ?me)) ((start ?task) (finish ?task)))))))
      (believe agent (list 'self self))
      (dolist (ability abilities agent)
        (believe agent (list 'can ability)))))
MAKE-HOUSEHOLD-AGENT

* (defparameter *household*
    (list (make-household-agent "Mary" 'mary '(cook clean))
          (make-household-agent "Libby" 'libby '(clean))
          (make-household-agent "Ford" 'ford '(cook))))
*HOUSEHOLD*

* (defun load-of (agent)
    "Return the number of steps left in AGENT's intentions."
    (reduce #'+ (intentions agent) :key (lambda (intention) (length (second intention)))))
LOAD-OF

* (defun allocate (world)
    "Award each task in WORLD that isn't assigned yet to the capable agent of *HOUSEHOLD* with the lightest load."
    (let ((facts (gethash 'facts world)))
      (dolist (fact facts)
        (when (and (eq (first fact) 'task)
                   (not (find-if (lambda (other) (and (eq (first other) 'assigned) (eq (second other) (second fact))))
                                 facts)))
          (let* ((kind (third fact))
                 (bidders (remove-if-not (lambda (agent) (believes-p agent (list 'can kind))) *household*))
                 (winner (first (sort (copy-list bidders)
                                      (lambda (a b) (or (< (load-of a) (load-of b))
                                                        (and (= (load-of a) (load-of b))
                                                             (string< (agent-name a) (agent-name b)))))))))
            (push (list 'assigned (second fact) (cdr (assoc '?me (first (holds winner '((self ?me)))))))
                  (gethash 'facts world)))))))
ALLOCATE

* (defparameter *new-frontiers* (make-world 'facts '((task dinner cook) (task laundry clean))))
*NEW-FRONTIERS*

* (defparameter *events*
    (append (list (list 2 (lambda (world) (push '(task garden clean) (gethash 'facts world))))
                  (list 3 (lambda (world) (push '(task pie cook) (gethash 'facts world)))))
            (loop for turn from 1 to 6 collect (list turn #'allocate)))
    "New tasks on turns 2 and 3, and the contract net at the start of every turn, after them.")
*EVENTS*

* (run *household* *new-frontiers* 6 *events*)
((1 "Libby" (START LAUNDRY)) (1 "Ford" (START DINNER))
 (2 "Mary" (START GARDEN)) (2 "Libby" (FINISH LAUNDRY))
 (2 "Ford" (FINISH DINNER)) (3 "Mary" (FINISH GARDEN)) (3 "Ford" (START PIE))
 (4 "Ford" (FINISH PIE)))

* (sort (loop for fact in (gethash 'facts *new-frontiers*)
              when (eq (first fact) 'done) collect (second fact))
        #'string<)
(DINNER GARDEN LAUNDRY PIE)
```

Read the actions turn by turn.  The dinner went to Ford, who can cook and, of the two idle cooks, comes first by name; the laundry went to Libby, who comes before Mary among the idle cleaners.  When the garden arrived on turn 2, Libby still had a step of the laundry left, so it went to Mary, who was idle; and when the pie arrived on turn 3, Ford had finished the dinner while Mary was still busy with the garden, so it went to Ford.  Every task was done, by an agent that could do it, with nobody telling any agent what to do except through the facts the contract net added to the world.

`allocate` is an event, run at the start of every turn, before the agents step, and it's the only part of the system that looks at more than one agent.  Each agent sees only its own beliefs, and its desire for its assigned tasks to be done, and the plan library does the rest.  This is the shape of most multi-agent systems: simple, local decisions, and a mechanism, here a market, that coordinates them.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-17-checking-agents/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-19-costs/">Next &raquo;</a><li>
</ul>
