<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-agent-oriented/">Agent-Oriented Programming</a></li>
  <li class="active">Desires and Intentions</li>
</ol>

## Exercise 2.15.7

# Desires and Intentions


The *belief-desire-intention* model, BDI for short, comes from Michael Bratman's philosophy of practical reasoning, and Anand Rao and Michael Georgeff turned it into an agent architecture in the early 1990s.  An agent has *beliefs*, what it takes to be true; *desires*, the states of the world it would like, many of them, some in conflict; and *intentions*, the few desires it has actually committed to pursuing.  The difference between a desire and an intention is commitment: an agent can desire many things, but it intends only what it's working on, and it keeps working on an intention until it succeeds, or has a good reason to stop.

Here, a desire is a goal with conditions: "I desire that ?who is welcomed, whenever I believe ?who is a guest who has arrived".  The *options* are the desires whose conditions the agent believes now, with their variables filled in, leaving out any goal it already believes achieved, or already intends.  A `bdi-agent` keeps desires, plans, which the next exercise uses, intentions, and a *commitment strategy*, which Exercise 2.15.9 uses.

Add to the end of `agents.lisp`:

```lisp
(defclass bdi-agent (agent)
  ((desires :initarg :desires :initform '() :reader desires
            :documentation "A list of (goal condition...) lists: the goal is desired while the conditions are believed.")
   (plans :initarg :plans :initform '() :reader plans
          :documentation "A list of (goal context steps) lists.")
   (intentions :initform '() :accessor intentions
               :documentation "The goals committed to, each with its remaining steps and its plan's context.")
   (commitment :initarg :commitment :initform :blind :reader commitment
               :documentation ":BLIND to keep every intention until its steps are done, or :OPEN to reconsider."))
  (:documentation "A belief-desire-intention agent."))

(defun options (agent)
  "Return the goals AGENT desires now, filled in, that it neither believes achieved nor already intends."
  (remove-duplicates
   (loop for (goal . conditions) in (desires agent)
         nconc (loop for bindings in (holds agent conditions)
                     for option = (instantiate goal bindings)
                     unless (or (believes-p agent option)
                                (find option (intentions agent) :key #'first :test #'equal))
                       collect option))
   :test #'equal))
```

### In the REPL

```lisp
(load "agents.lisp")

(defparameter *minerva*
  (make-instance 'bdi-agent
                 :name "Minerva"
                 :desires '(((welcomed ?who) (guest ?who) (arrived ?who))
                            ((warm ?place) (cold ?place) (room ?anyone ?place)))))

(perceive-facts *minerva* '((guest ira) (guest ishtar) (arrived ira)
                            (room ira library) (cold library) (cold cellar))
                '())

(options *minerva*)

(believe *minerva* '(welcomed ira))

(options *minerva*)

(push (list '(warm library) '() '()) (intentions *minerva*))

(options *minerva*)
```

### What You Should See

```lisp
* (load "agents.lisp")
T

* (defparameter *minerva*
    (make-instance 'bdi-agent
                   :name "Minerva"
                   :desires '(((welcomed ?who) (guest ?who) (arrived ?who))
                              ((warm ?place) (cold ?place) (room ?anyone ?place)))))
*MINERVA*

* (perceive-facts *minerva* '((guest ira) (guest ishtar) (arrived ira)
                              (room ira library) (cold library) (cold cellar))
                  '())
NIL

* (options *minerva*)
((WELCOMED IRA) (WARM LIBRARY))

* (believe *minerva* '(welcomed ira))
(WELCOMED IRA)

* (options *minerva*)
((WARM LIBRARY))

* (push (list '(warm library) '() '()) (intentions *minerva*))
(((WARM LIBRARY) NIL NIL))

* (options *minerva*)
NIL
```

Minerva had two options: to welcome Ira, who has arrived, though not Ishtar, who hasn't; and to warm the library, which is cold and has someone in it, though not the cellar, which is cold but empty.  Once she believed Ira was welcomed, that option went, because it was achieved; and once she intended to warm the library, that option went too, because she was already committed to it.  An intention here is a list of the goal, the steps left, and the context, of which only the goal matters yet.

Options are cheap to compute, and change with every change of belief; intentions are what the agent actually works on, and they shouldn't change so readily, or it would never finish anything.  Turning an option into an intention needs a plan for achieving it, which is the next exercise.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-06-beliefs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-08-plans/">Next &raquo;</a><li>
</ul>
