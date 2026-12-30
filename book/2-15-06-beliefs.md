<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-agent-oriented/">Agent-Oriented Programming</a></li>
  <li class="active">Beliefs</li>
</ol>

## Exercise 2.15.6

# Beliefs


An agent's beliefs are facts, and the most useful thing to do with facts is ask questions with variables in them: who are the guests, which rooms are cold.  The matcher from Chapter 2.14's Datalog engine does exactly that: a pattern like `(guest ?who)` matches a fact like `(guest zaccur)` with `?who` bound to `zaccur`.  `beliefs-matching` returns the bindings for every belief that matches, and `holds` checks a list of patterns at once, as a rule's body, returning every set of bindings that makes them all believed.

Beliefs also need revising.  Some come straight from perception and replace the last reading, as in the earlier exercises; others last until they're contradicted.  `perceive-facts` takes a list of facts the agent can see and the predicates whose facts it should replace, which is simple *belief revision*: new observations of those predicates replace old ones, and the rest are added.

Add to the end of `agents.lisp`:

```lisp
(defun variable-p (x)
  "Return true if X is a pattern variable, a symbol whose name starts with ?."
  (and (symbolp x) (plusp (length (symbol-name x))) (char= (char (symbol-name x) 0) #\?)))

(defun match (pattern fact bindings)
  "Return BINDINGS extended so that PATTERN matches FACT, or :FAIL."
  (cond ((eq bindings :fail) :fail)
        ((and (null pattern) (null fact)) bindings)
        ((or (null pattern) (null fact)) :fail)
        ((variable-p (first pattern))
         (let ((binding (assoc (first pattern) bindings)))
           (cond ((null binding) (match (rest pattern) (rest fact) (acons (first pattern) (first fact) bindings)))
                 ((equal (cdr binding) (first fact)) (match (rest pattern) (rest fact) bindings))
                 (t :fail))))
        ((equal (first pattern) (first fact)) (match (rest pattern) (rest fact) bindings))
        (t :fail)))

(defun instantiate (pattern bindings)
  "Return PATTERN, a tree, with each of its variables replaced by its value in BINDINGS."
  (cond ((variable-p pattern) (let ((binding (assoc pattern bindings))) (if binding (cdr binding) pattern)))
        ((consp pattern) (cons (instantiate (car pattern) bindings) (instantiate (cdr pattern) bindings)))
        (t pattern)))

(defun holds (agent patterns &optional (bindings '()))
  "Return every extension of BINDINGS under which AGENT believes all of PATTERNS."
  (if (null patterns)
      (list bindings)
      (loop for fact in (belief-list agent)
            for extended = (match (first patterns) fact bindings)
            unless (eq extended :fail)
              nconc (holds agent (rest patterns) extended))))

(defun perceive-facts (agent facts replaced)
  "Make AGENT believe FACTS, first forgetting its beliefs whose predicates are in REPLACED."
  (dolist (belief (belief-list agent))
    (when (member (first belief) replaced)
      (forget agent belief)))
  (dolist (fact facts)
    (believe agent fact)))
```

### In the REPL

```lisp
(load "agents.lisp")

(defparameter *mary* (make-instance 'agent :name "Mary"))

(perceive-facts *mary* '((guest zaccur) (guest ford) (room zaccur library) (room ford garden)
                            (cold library))
                '(room cold))

(holds *mary* '((guest ?who)))

(holds *mary* '((guest ?who) (room ?who ?where) (cold ?where)))

(perceive-facts *mary* '((room zaccur garden) (room ford garden)) '(room cold))

(belief-list *mary*)

(holds *mary* '((guest ?who) (room ?who ?where) (cold ?where)))
```

### What You Should See

```lisp
* (load "agents.lisp")
T

* (defparameter *mary* (make-instance 'agent :name "Mary"))
*MARY*

* (perceive-facts *mary* '((guest zaccur) (guest ford) (room zaccur library) (room ford garden)
                              (cold library))
                  '(room cold))
NIL

* (holds *mary* '((guest ?who)))
(((?WHO . FORD)) ((?WHO . ZACCUR)))

* (holds *mary* '((guest ?who) (room ?who ?where) (cold ?where)))
(((?WHERE . LIBRARY) (?WHO . ZACCUR)))

* (perceive-facts *mary* '((room zaccur garden) (room ford garden)) '(room cold))
NIL

* (belief-list *mary*)
((GUEST FORD) (GUEST ZACCUR) (ROOM FORD GARDEN) (ROOM ZACCUR GARDEN))

* (holds *mary* '((guest ?who) (room ?who ?where) (cold ?where)))
NIL
```

The first query found both guests; the second found the guest who's in a cold room, which took three beliefs joined by their shared variables, the same join a Datalog rule does.  Then Mary perceived again: the guests' rooms and the cold rooms are current-state predicates, so the new observations replaced the old ones, while the guests, who weren't replaced, stayed believed.  Zaccur had moved to the garden, nothing was cold any more, and the query found no one.

`instantiate` is a little more general than Chapter 2.14's: it walks a whole tree, not just a flat list, because the plans of the next exercises have actions nested inside them.  With beliefs that can be queried, an agent can have goals that depend on what it believes, which is the next step.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-05-subsumption/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-07-desires-intentions/">Next &raquo;</a><li>
</ul>
