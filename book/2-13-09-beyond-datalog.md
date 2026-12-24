<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-13-00-logic-programming/">Logic Programming</a></li>
  <li class="active">Beyond Datalog</li>
</ol>

## Exercise 2.13.9

# Beyond Datalog


Datalog's facts contain only constants, such as `oz` or `3`.  Logic programming in general also has *terms* built from *function symbols*: `(succ zero)` is a term standing for "the successor of zero", which is to say one, and `(cons home (cons oz nil))` is a term standing for a list of two universes.  A function symbol doesn't compute anything; `succ` is just a label on a structure, the way a list's first element can be.  Terms let rules build new values, which is what Datalog can't do.

They also break Datalog's way of running.  A rule that builds a term, such as "if n is a number, so is (succ n)", produces a new fact from each old one, and evaluating it bottom-up, as Datalog does, never runs out of new facts.  This exercise shows that with a few rounds, each counted, since the rounds wouldn't stop on their own.

### In the REPL

```lisp
(defun next-numbers (facts)
  "Apply the rule (number (succ ?n)) if (number ?n) to FACTS, a list of NUMBER facts, and return what it derives."
  (mapcar (lambda (fact) (list 'number (list 'succ (second fact)))) facts))

(defparameter *facts* (list '(number zero)))

(dotimes (round 3 *facts*)
  (setf *facts* (union *facts* (next-numbers *facts*) :test #'equal)))

(length *facts*)

(dotimes (round 20 (length *facts*))
  (setf *facts* (union *facts* (next-numbers *facts*) :test #'equal)))

(defun number-term-p (term)
  "Return true if TERM is a number term, working backwards from it: ZERO is one, and so is (SUCC n) if n is."
  (or (eq term 'zero)
      (and (consp term) (eq (first term) 'succ) (number-term-p (second term)))))

(number-term-p '(succ (succ (succ zero))))

(number-term-p '(succ (succ oz)))
```

### What You Should See

```lisp
* (defun next-numbers (facts)
    "Apply the rule (number (succ ?n)) if (number ?n) to FACTS, a list of NUMBER facts, and return what it derives."
    (mapcar (lambda (fact) (list 'number (list 'succ (second fact)))) facts))
NEXT-NUMBERS

* (defparameter *facts* (list '(number zero)))
*FACTS*

* (dotimes (round 3 *facts*)
    (setf *facts* (union *facts* (next-numbers *facts*) :test #'equal)))
((NUMBER (SUCC (SUCC (SUCC ZERO)))) (NUMBER (SUCC (SUCC ZERO)))
 (NUMBER (SUCC ZERO)) (NUMBER ZERO))

* (length *facts*)
4

* (dotimes (round 20 (length *facts*))
    (setf *facts* (union *facts* (next-numbers *facts*) :test #'equal)))
24

* (defun number-term-p (term)
    "Return true if TERM is a number term, working backwards from it: ZERO is one, and so is (SUCC n) if n is."
    (or (eq term 'zero)
        (and (consp term) (eq (first term) 'succ) (number-term-p (second term)))))
NUMBER-TERM-P

* (number-term-p '(succ (succ (succ zero))))
T

* (number-term-p '(succ (succ oz)))
NIL
```

Each round of bottom-up evaluation added one more number, and after twenty-three rounds there were twenty-four, with no end in sight: the rule describes infinitely many facts, so working forwards from the facts can't finish.  But the question "is three a number?" has a short answer, found by working *backwards* from the question: `(succ (succ (succ zero)))` is a number if `(succ (succ zero))` is, and so on down to `zero`, which is a fact.  Working backwards, the question itself says which facts and rules matter.

That's how Prolog runs, and the next three exercises build it: *unification*, to match a question against the head of a rule when both may contain variables; *resolution*, to replace a question with the questions in a rule's body; and *backtracking*, to try each rule in turn and find every answer.  Datalog stays useful, because it always finishes and has no order to worry about; terms and backward reasoning are what you give up those guarantees for.

<ul class="pager">
  <li class="previous"><a href="/book/2-13-08-recursion/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-13-10-unification/">Next &raquo;</a><li>
</ul>
