<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-agent-oriented/">Agent-Oriented Programming</a></li>
  <li class="active">Checking Agents</li>
</ol>

## Exercise 2.15.17

# Checking Agents


An agent described in one form can be checked as a whole, at macroexpansion time.  Four mistakes are easy to make, and silent when the agent runs.  A plan step that names an action the agent doesn't have would only fail when `act` reached it, perhaps deep into a run.  A desire with no plan for it is a goal the agent can adopt as an option, and never act on.  A step that uses a variable which neither the plan's goal nor its context binds would carry an unfilled `?variable` into `act`.  And a class that isn't a kind of `bdi-agent` wouldn't know what to do with desires and plans at all.

Add to the end of `agent-language.lisp`:

```lisp
(defun pattern-variables (tree)
  "Return the pattern variables in TREE."
  (cond ((variable-p tree) (list tree))
        ((consp tree) (union (pattern-variables (car tree)) (pattern-variables (cdr tree))))
        (t '())))

(defun check-agent (class actions desires plans)
  "Signal an error, at macroexpansion time, if the agent described by CLASS, ACTIONS, DESIRES and PLANS can't work."
  (unless (and (find-class class nil) (subtypep class 'bdi-agent))
    (error "~S isn't a kind of BDI-AGENT, so it can't have desires and plans." class))
  (dolist (plan plans)
    (destructuring-bind (goal context steps) plan
      (let ((bound (union (pattern-variables goal) (pattern-variables context))))
        (dolist (step steps)
          (unless (member (first step) actions)
            (error "The plan for ~S uses ~S, which isn't one of the agent's actions, ~{~S~^, ~}."
                   goal (first step) actions))
          (dolist (variable (pattern-variables step))
            (unless (member variable bound)
              (error "In the plan for ~S, the step ~S uses ~S, which neither the goal nor the context binds."
                     goal step variable)))))))
  (dolist (desire desires)
    (unless (find-if (lambda (plan) (not (eq (match (first plan) (first desire) '()) :fail))) plans)
      (unless (find-if (lambda (plan) (not (eq (match (first desire) (first plan) '()) :fail))) plans)
        (error "The agent desires ~S, but has no plan for it." (first desire))))))
```

Replace `agent` in `agent-language.lisp` with:

```lisp
(defmacro agent (class name &key actions beliefs desires plans (commitment :open))
  "Return a new agent of CLASS, a kind of BDI-AGENT, called NAME, with the given beliefs, desires and plans.
Refuse, at macroexpansion time, plans with steps that aren't among ACTIONS or use unbound variables,
desires with no plan, and classes that aren't kinds of BDI-AGENT."
  (check-agent class actions desires plans)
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
  (:documentation "A BDI agent that looks after a house."))

(macroexpand-1 '(agent housekeeper "Minerva"
                  :actions (open-door greet)
                  :plans (((welcomed ?who) ((arrived ?who)) ((open-door) (close-door) (greet ?who))))))

(macroexpand-1 '(agent housekeeper "Minerva"
                  :actions (open-door greet close-door)
                  :desires (((welcomed ?who) (guest ?who) (arrived ?who)) ((warm ?place) (cold ?place)))
                  :plans (((welcomed ?who) ((arrived ?who)) ((open-door) (close-door) (greet ?who))))))

(macroexpand-1 '(agent housekeeper "Minerva"
                  :actions (greet)
                  :plans (((welcomed ?who) ((arrived ?who)) ((greet ?guest))))))

(macroexpand-1 '(agent messenger "Minerva" :actions (greet)))

(agent-name (agent housekeeper "Minerva"
              :actions (open-door greet close-door)
              :desires (((welcomed ?who) (guest ?who) (arrived ?who)))
              :plans (((welcomed ?who) ((arrived ?who)) ((open-door) (close-door) (greet ?who))))))
```

### What You Should See

```lisp
* (load "agents.lisp")
T

* (load "agent-language.lisp")
T

* (defclass housekeeper (bdi-agent) ()
    (:documentation "A BDI agent that looks after a house."))
#<STANDARD-CLASS HOUSEKEEPER>

* (macroexpand-1 '(agent housekeeper "Minerva"
                    :actions (open-door greet)
                    :plans (((welcomed ?who) ((arrived ?who)) ((open-door) (close-door) (greet ?who))))))
;; Error (SIMPLE-ERROR): The plan for (WELCOMED ?WHO) uses CLOSE-DOOR, which isn't one of the agent's actions, OPEN-DOOR, GREET.

* (macroexpand-1 '(agent housekeeper "Minerva"
                    :actions (open-door greet close-door)
                    :desires (((welcomed ?who) (guest ?who) (arrived ?who)) ((warm ?place) (cold ?place)))
                    :plans (((welcomed ?who) ((arrived ?who)) ((open-door) (close-door) (greet ?who))))))
;; Error (SIMPLE-ERROR): The agent desires (WARM ?PLACE), but has no plan for it.

* (macroexpand-1 '(agent housekeeper "Minerva"
                    :actions (greet)
                    :plans (((welcomed ?who) ((arrived ?who)) ((greet ?guest))))))
;; Error (SIMPLE-ERROR): In the plan for (WELCOMED ?WHO), the step (GREET ?GUEST) uses ?GUEST, which neither the goal nor the context binds.

* (macroexpand-1 '(agent messenger "Minerva" :actions (greet)))
;; Error (SIMPLE-ERROR): MESSENGER isn't a kind of BDI-AGENT, so it can't have desires and plans.

* (agent-name (agent housekeeper "Minerva"
                :actions (open-door greet close-door)
                :desires (((welcomed ?who) (guest ?who) (arrived ?who)))
                :plans (((welcomed ?who) ((arrived ?who)) ((open-door) (close-door) (greet ?who))))))
"Minerva"
```

Each of the four mistakes was refused while the macro expanded: the step `close-door`, which wasn't listed as an action; the desire to warm a place, with no plan; the step that greets `?guest`, a variable nothing binds, where `?who` was meant; and `messenger`, which isn't a BDI agent.  The correct agent was made as before.

The desire check tries matching both ways, the plan's goal against the desire's and the desire's against the plan's, so that a general plan, `(welcomed ?who)`, covers a specific desire, `(welcomed ira)`, and a specific plan still counts for a general desire, which it covers some of the time.  The class check uses `find-class` and `subtypep` at macroexpansion time, so the class has to be defined before the form is compiled, which is the usual situation for classes and the agents made from them.  Like the languages of the earlier chapters, this one catches what it can know from the description, and leaves the rest, such as whether a plan actually achieves its goal, to running and testing.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-16-agent-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-18-secundus/">Next &raquo;</a><li>
</ul>
