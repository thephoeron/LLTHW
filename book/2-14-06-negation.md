<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-14-00-logic-programming/">Logic Programming</a></li>
  <li class="active">Negation</li>
</ol>

## Exercise 2.14.6

# Negation


Some questions need "not": which universes are safe, meaning not hostile, or which travellers have no spouse aboard.  A negated literal, `(not (hostile ?u))`, is true for a set of bindings when the fact it describes isn't in the database.  That's the *closed-world assumption*: whatever isn't known to be true is taken to be false, which is reasonable for a database that's meant to be complete, like a list of the universes the travellers have mapped.

Negation needs a safety rule, which Chapter 1.29's Extra Credit introduced.  A negated literal can only be checked once all its variables have values, so every variable in it must also appear in a positive literal of the same rule; otherwise a rule like "?u is safe if ?u is not hostile" would ask for every thing in the world that isn't hostile, which isn't a finite answer.  The same goes for the head: every variable in it must appear in a positive literal, or the rule could derive facts about things it never looked at.  `safe-rule-p` checks both.  The body's positive literals come first in the rules below, so that `solutions` has values for the variables by the time it reaches a negation.

Add to the end of `logic.lisp`:

```lisp
(defun literal-variables (literal)
  "Return the variables in LITERAL, looking inside a negation."
  (remove-if-not #'variable-p (if (negative-p literal) (second literal) literal)))

(defun safe-rule-p (rule)
  "Return true if every variable in RULE's head and in its negated literals appears in a positive literal of its body."
  (let ((bound (loop for literal in (rest rule)
                     unless (negative-p literal) append (literal-variables literal))))
    (every (lambda (variable) (member variable bound))
           (append (literal-variables (first rule))
                   (loop for literal in (rest rule)
                         when (negative-p literal) append (literal-variables literal))))))
```

### In the REPL

```lisp
(load "logic.lisp")

(defparameter *database* (make-database))

(dolist (fact '((universe home) (universe oz) (universe lilliput) (universe barsoom)
                (hostile barsoom)))
  (add-fact fact *database*))

(defparameter *rules* '(((safe ?u) (universe ?u) (not (hostile ?u)))))

(every #'safe-rule-p *rules*)

(semi-naive-evaluate *rules* *database*)

(query '(safe ?u) *database*)

(safe-rule-p '((safe ?u) (not (hostile ?u))))

(safe-rule-p '((visit ?who ?u) (universe ?u)))
```

### What You Should See

```lisp
* (load "logic.lisp")
T

* (defparameter *database* (make-database))
*DATABASE*

* (dolist (fact '((universe home) (universe oz) (universe lilliput) (universe barsoom)
                  (hostile barsoom)))
    (add-fact fact *database*))
NIL

* (defparameter *rules* '(((safe ?u) (universe ?u) (not (hostile ?u)))))
*RULES*

* (every #'safe-rule-p *rules*)
T

* (semi-naive-evaluate *rules* *database*)
2

* (query '(safe ?u) *database*)
((SAFE HOME) (SAFE LILLIPUT) (SAFE OZ))

* (safe-rule-p '((safe ?u) (not (hostile ?u))))
NIL

* (safe-rule-p '((visit ?who ?u) (universe ?u)))
NIL
```

Barsoom is hostile, and the rest are safe.  The two unsafe rules show the two ways to break the safety rule: a negation whose variable nothing binds, and a head variable, `?who`, that the body never mentions.  Neither rule can be evaluated with a finite answer, and an engine should refuse them before it tries, as Sorites, the chapter's language, will.

`safe-rule-p` collects variables with `loop`'s `append`, which copies the lists it joins.  `mapcan` would be shorter, but it joins lists destructively, and `remove-if-not` is allowed to return a tail of the list it was given, so `mapcan` could join the rule's own literals together, and quietly change the rule it was only meant to check.

The closed-world assumption is a choice, not a law of logic.  If the travellers haven't mapped Oz's dangers yet, "not known to be hostile" isn't the same as "safe", and a program that confuses the two will send them somewhere it shouldn't.  Logic programming systems make the assumption because it's what makes negation computable, so it's the programmer's job to make sure the facts really are complete, for the predicates that are negated.

<ul class="pager">
  <li class="previous"><a href="/book/2-14-05-semi-naive/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-14-07-stratification/">Next &raquo;</a><li>
</ul>
