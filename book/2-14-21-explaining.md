<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-14-00-logic-programming/">Logic Programming</a></li>
  <li class="active">Explaining Answers</li>
</ol>

## Extra Credit Exercise 2.14.21

# Explaining Answers


A logic program that can answer "is Pellucidar a trap?" ought to be able to answer "why?", and a Datalog engine has what it needs: every derived fact came from a rule, applied to some facts.  If the engine records, for each new fact, the rule's head and the facts its body matched, then the *proof* of any fact can be printed as a tree, down to the facts that were simply given.  Chapter 3.18 builds on this idea, to explain what went wrong in a program.

The recording is a hash table from each derived fact to the facts that proved it, kept by a version of `semi-naive-evaluate` that also remembers why: in place of matching each rule's body again to find the facts, it instantiates the body's positive literals with the same bindings that made the head.

### In the REPL

```lisp
(load "logic.lisp")

(defparameter *why* (make-hash-table :test 'equal)
  "For each derived fact, the facts that its rule's positive literals matched.")

(defun derive-with-reasons (rules database)
  "Evaluate RULES on DATABASE naively, recording in *WHY* the reasons for each new fact."
  (loop for new = (loop for rule in rules
                        nconc (loop for bindings in (solutions (rest rule) database)
                                    for fact = (instantiate (first rule) bindings)
                                    when (add-fact fact database)
                                      do (setf (gethash fact *why*)
                                               (mapcar (lambda (literal)
                                                         (if (negative-p literal)
                                                             (list 'not (instantiate (second literal) bindings))
                                                             (instantiate literal bindings)))
                                                       (rest rule)))
                                      and collect fact))
        while new))

(defun explain (fact &optional (depth 0))
  "Print the proof of FACT as an indented tree."
  (format t "~&~A~S~@[ (given)~]~%" (make-string (* 2 depth) :initial-element #\Space) fact
          (and (not (eq (first fact) 'not)) (not (gethash fact *why*))))
  (dolist (reason (gethash fact *why*))
    (explain reason (1+ depth))))

(defparameter *database* (make-database))

(dolist (fact '((door home oz) (door oz home) (door oz lilliput) (door lilliput oz)
                (door lilliput pellucidar)))
  (add-fact fact *database*))

(dolist (stratum (stratify '(((route ?a ?b) (door ?a ?b))
                              ((route ?a ?c) (route ?a ?b) (door ?b ?c))
                              ((trap ?u) (route home ?u) (not (route ?u home))))))
  (derive-with-reasons stratum *database*))

(query '(trap ?u) *database*)

(explain '(trap pellucidar))
```

### What You Should See

```lisp
* (load "logic.lisp")
T

* (defparameter *why* (make-hash-table :test 'equal)
    "For each derived fact, the facts that its rule's positive literals matched.")
*WHY*

* (defun derive-with-reasons (rules database)
    "Evaluate RULES on DATABASE naively, recording in *WHY* the reasons for each new fact."
    (loop for new = (loop for rule in rules
                          nconc (loop for bindings in (solutions (rest rule) database)
                                      for fact = (instantiate (first rule) bindings)
                                      when (add-fact fact database)
                                        do (setf (gethash fact *why*)
                                                 (mapcar (lambda (literal)
                                                           (if (negative-p literal)
                                                               (list 'not (instantiate (second literal) bindings))
                                                               (instantiate literal bindings)))
                                                         (rest rule)))
                                        and collect fact))
          while new))
DERIVE-WITH-REASONS

* (defun explain (fact &optional (depth 0))
    "Print the proof of FACT as an indented tree."
    (format t "~&~A~S~@[ (given)~]~%" (make-string (* 2 depth) :initial-element #\Space) fact
            (and (not (eq (first fact) 'not)) (not (gethash fact *why*))))
    (dolist (reason (gethash fact *why*))
      (explain reason (1+ depth))))
EXPLAIN

* (defparameter *database* (make-database))
*DATABASE*

* (dolist (fact '((door home oz) (door oz home) (door oz lilliput) (door lilliput oz)
                  (door lilliput pellucidar)))
    (add-fact fact *database*))
NIL

* (dolist (stratum (stratify '(((route ?a ?b) (door ?a ?b))
                                ((route ?a ?c) (route ?a ?b) (door ?b ?c))
                                ((trap ?u) (route home ?u) (not (route ?u home))))))
    (derive-with-reasons stratum *database*))
NIL

* (query '(trap ?u) *database*)
((TRAP PELLUCIDAR))

* (explain '(trap pellucidar))
(TRAP PELLUCIDAR)
  (ROUTE HOME PELLUCIDAR)
    (ROUTE HOME LILLIPUT)
      (ROUTE HOME OZ)
        (DOOR HOME OZ) (given)
      (DOOR OZ LILLIPUT) (given)
    (DOOR LILLIPUT PELLUCIDAR) (given)
  (NOT (ROUTE PELLUCIDAR HOME))
NIL
```

The explanation is the proof, read from the top: Pellucidar is a trap because there's a route from home to it, and no route back; the route is made of a route to Lilliput and a door, and so on down to the doors, which were given.  The negated literal appears as itself, `(not (route pellucidar home))`, because its reason is the absence of a fact, which has no proof to show.

`derive-with-reasons` is naive evaluation, run on one stratum at a time from `stratify`, so that the `trap` rule only runs once every route is known; a real engine would record reasons in its semi-naive evaluation in the same way.  A proof tree is one of logic programming's great advantages over other kinds of program: the answer comes with its justification, so a person can check it, or find which fact is wrong when the answer is.

<ul class="pager">
  <li class="previous"><a href="/book/2-14-20-occurs-check/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-00-agent-oriented/">Next &raquo;</a><li>
</ul>
