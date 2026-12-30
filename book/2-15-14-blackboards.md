<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-agent-oriented/">Agent-Oriented Programming</a></li>
  <li class="active">Blackboards</li>
</ol>

## Exercise 2.15.14

# Blackboards


Not all cooperation is conversation.  In a *blackboard system*, agents, called *knowledge sources*, cooperate through a shared store of facts, the *blackboard*: each watches the blackboard for facts it knows how to use, and writes the conclusions it can draw, which other sources may then build on, until nobody can add anything.  The design comes from the Hearsay-II speech recognition system of the 1970s, where sources for sounds, syllables, words and phrases each added their own level of interpretation to a shared picture.

Here, planning a dinner for Lazarus's guests is split among three sources: one decides the dishes from the guests' tastes, one lists the ingredients for each dish, and one checks the ingredients against the pantry, to make a shopping list.  None of them talks to the others, and none knows the others exist.

### In the REPL

```lisp
(load "agents.lisp")

(defun make-blackboard (&rest facts)
  "Return a blackboard, an agent whose beliefs are the shared facts, starting with FACTS."
  (let ((blackboard (make-instance 'agent :name "blackboard")))
    (dolist (fact facts blackboard)
      (believe blackboard fact))))

(defun source (conditions conclusion)
  "Return a knowledge source that writes CONCLUSION, filled in, wherever CONDITIONS hold on the blackboard."
  (lambda (blackboard)
    (loop for bindings in (holds blackboard conditions)
          for fact = (instantiate conclusion bindings)
          unless (believes-p blackboard fact)
            collect (believe blackboard fact))))

(defparameter *sources*
  (list (source '((guest ?who) (likes ?who ?dish)) '(serve ?dish))
        (source '((serve ?dish) (recipe ?dish ?ingredient)) '(need ?ingredient))
        (source '((need ?ingredient) (not-in-pantry ?ingredient)) '(buy ?ingredient))))

(defparameter *board*
  (make-blackboard '(guest zaccur) '(guest ford) '(likes zaccur steak) '(likes ford salad)
                   '(recipe steak beef) '(recipe steak salt) '(recipe salad lettuce) '(recipe salad salt)
                   '(not-in-pantry beef) '(not-in-pantry lettuce)))

(loop for round from 1
      for added = (loop for source in (reverse *sources*) nconc (funcall source *board*))
      while added
      collect (list round added))

(holds *board* '((buy ?ingredient)))
```

### What You Should See

```lisp
* (load "agents.lisp")
T

* (defun make-blackboard (&rest facts)
    "Return a blackboard, an agent whose beliefs are the shared facts, starting with FACTS."
    (let ((blackboard (make-instance 'agent :name "blackboard")))
      (dolist (fact facts blackboard)
        (believe blackboard fact))))
MAKE-BLACKBOARD

* (defun source (conditions conclusion)
    "Return a knowledge source that writes CONCLUSION, filled in, wherever CONDITIONS hold on the blackboard."
    (lambda (blackboard)
      (loop for bindings in (holds blackboard conditions)
            for fact = (instantiate conclusion bindings)
            unless (believes-p blackboard fact)
              collect (believe blackboard fact))))
SOURCE

* (defparameter *sources*
    (list (source '((guest ?who) (likes ?who ?dish)) '(serve ?dish))
          (source '((serve ?dish) (recipe ?dish ?ingredient)) '(need ?ingredient))
          (source '((need ?ingredient) (not-in-pantry ?ingredient)) '(buy ?ingredient))))
*SOURCES*

* (defparameter *board*
    (make-blackboard '(guest zaccur) '(guest ford) '(likes zaccur steak) '(likes ford salad)
                     '(recipe steak beef) '(recipe steak salt) '(recipe salad lettuce) '(recipe salad salt)
                     '(not-in-pantry beef) '(not-in-pantry lettuce)))
*BOARD*

* (loop for round from 1
        for added = (loop for source in (reverse *sources*) nconc (funcall source *board*))
        while added
        collect (list round added))
((1 ((SERVE SALAD) (SERVE STEAK))) (2 ((NEED LETTUCE) (NEED SALT) (NEED BEEF)))
 (3 ((BUY BEEF) (BUY LETTUCE))))

* (holds *board* '((buy ?ingredient)))
(((?INGREDIENT . BEEF)) ((?INGREDIENT . LETTUCE)))
```

The sources are run in reverse order, the shopping source first, so that each round only the sources whose facts are already there can contribute: in the first round, the dishes; in the second, the ingredients; in the third, the shopping list; and in the fourth, nothing, which ends the loop.  The final list has beef and lettuce, since the salt is in the pantry.  Each source is a rule, a condition and a conclusion, and the blackboard is a belief base that they all share.

Blackboards suit problems where many kinds of expertise each add a piece, in no fixed order, and where the pieces are naturally facts.  They avoid the protocols of message passing, at the price of a shared store that every source depends on, which in a program with threads would need a lock, or a single thread to run the sources, as here.  The sources are also, in effect, Datalog rules, which is the link to the next exercise.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-13-contract-net/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-15-reasoning/">Next &raquo;</a><li>
</ul>
