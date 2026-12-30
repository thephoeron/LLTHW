<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-14-00-logic-programming/">Logic Programming</a></li>
  <li class="active">Predicates and Quantifiers</li>
</ol>

## Exercise 2.14.2

# Predicates and Quantifiers


Propositional logic treats "Deety is a mathematician" as one indivisible proposition.  *Predicate logic* looks inside it: a *predicate*, `mathematician`, applied to a thing, Deety.  Then it can say things about all things, or some, with *quantifiers*: "for all x, if x is a mathematician then x can compute a trajectory", or "there exists an x who can fly the car".  Written with symbols, these are ∀x and ∃x.

Over a finite set of things, a *domain*, the quantifiers are `every` and `some`: "for all x in the domain, P(x)" is `(every #'p domain)`.  Predicates are Lisp functions that return true or false, and a predicate of two things, such as "x is married to y", is a *relation*.

### In the REPL

```lisp
(defun implies (p q)
  "Return true unless P is true and Q is false."
  (or (not p) q))

(defparameter *travellers* '(zeb deety jake hilda)
  "The domain: the four travellers.")

(defun mathematician-p (person)
  "Return true if PERSON is a mathematician."
  (member person '(deety jake)))

(defun pilot-p (person)
  "Return true if PERSON can fly Gay Deceiver."
  (member person '(zeb deety)))

(defun married-p (x y)
  "Return true if X and Y are married to each other."
  (member (list x y) '((zeb deety) (deety zeb) (jake hilda) (hilda jake)) :test #'equal))

(some #'pilot-p *travellers*)

(every #'pilot-p *travellers*)

(every (lambda (x) (some (lambda (y) (married-p x y)) *travellers*)) *travellers*)

(some (lambda (x) (every (lambda (y) (or (eq x y) (married-p x y))) *travellers*)) *travellers*)

(remove-if-not (lambda (x) (and (mathematician-p x) (pilot-p x))) *travellers*)

(every (lambda (x) (implies (pilot-p x) (some (lambda (y) (and (married-p x y) (mathematician-p y))) *travellers*)))
       *travellers*)
```

### What You Should See

```lisp
* (defun implies (p q)
    "Return true unless P is true and Q is false."
    (or (not p) q))
IMPLIES

* (defparameter *travellers* '(zeb deety jake hilda)
    "The domain: the four travellers.")
*TRAVELLERS*

* (defun mathematician-p (person)
    "Return true if PERSON is a mathematician."
    (member person '(deety jake)))
MATHEMATICIAN-P

* (defun pilot-p (person)
    "Return true if PERSON can fly Gay Deceiver."
    (member person '(zeb deety)))
PILOT-P

* (defun married-p (x y)
    "Return true if X and Y are married to each other."
    (member (list x y) '((zeb deety) (deety zeb) (jake hilda) (hilda jake)) :test #'equal))
MARRIED-P

* (some #'pilot-p *travellers*)
(ZEB DEETY)

* (every #'pilot-p *travellers*)
NIL

* (every (lambda (x) (some (lambda (y) (married-p x y)) *travellers*)) *travellers*)
T

* (some (lambda (x) (every (lambda (y) (or (eq x y) (married-p x y))) *travellers*)) *travellers*)
NIL

* (remove-if-not (lambda (x) (and (mathematician-p x) (pilot-p x))) *travellers*)
(DEETY)

* (every (lambda (x) (implies (pilot-p x) (some (lambda (y) (and (married-p x y) (mathematician-p y))) *travellers*)))
         *travellers*)
NIL
```

Someone can fly the car, but not everyone can.  Everyone is married to someone among the travellers, but no one is married to everyone else, which shows how much the order of quantifiers matters: "for all x there exists y" and "there exists x for all y" are different statements.  Deety alone is both a mathematician and a pilot, and the last line checks a more complicated claim, that every pilot is married to a mathematician, and finds it false: Deety is a pilot, and is married to Zeb, who isn't.

Over a finite domain, quantifiers are loops, and every question can be answered by checking every case, as with truth tables.  Logic programming works with relations like `married-p`, but stores them as facts, rather than functions, so that it can search them in any direction, and derive new facts from rules, as the rest of this chapter does.

<ul class="pager">
  <li class="previous"><a href="/book/2-14-01-formal-logic/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-14-03-logic-programming/">Next &raquo;</a><li>
</ul>
