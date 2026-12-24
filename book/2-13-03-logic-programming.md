<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-13-00-logic-programming/">Logic Programming</a></li>
  <li class="active">Logic Programming</li>
</ol>

## Exercise 2.13.3

# Logic Programming


In Chapter 1.29, you wrote programs as facts and rules, and ran them by asking questions.  That's *logic programming*: a program is a set of logical statements, and running it means deducing the answers to queries from them.  Its two kinds of statement are *facts*, things that are simply true, such as "Jake is Deety's parent", and *rules*, which say that one thing is true whenever some others are, such as "x is y's grandparent if x is a parent of some z, and z is a parent of y".  Variables in a rule stand for anything, as the x in a quantifier of the last exercise does: a rule is a statement "for all" its variables.

What makes it a paradigm is what's missing: there's no order of steps, no loop, and no description of how to find an answer.  The same facts and rules answer many different questions, in different directions: who are Deety's parents, whose parent is Jake, and is Jake anyone's grandparent.  The system works out how.  In a sense it's the furthest Part Two goes from Chapter 2.2's imperative programming, where the program is nothing but the order of steps.

### In the REPL

```lisp
(defparameter *facts* '((parent jake deety) (married zeb deety) (married jake hilda))
  "What's simply true about the travellers.")

(defun lookup (predicate first second)
  "Return the facts in *FACTS* for PREDICATE that agree with FIRST and SECOND, where NIL matches anything."
  (remove-if-not (lambda (fact)
                   (and (eq (first fact) predicate)
                        (or (null first) (eq (second fact) first))
                        (or (null second) (eq (third fact) second))))
                 *facts*))

(lookup 'parent 'jake nil)

(lookup 'parent nil 'deety)

(lookup 'married nil nil)

(defun in-laws (person)
  "Return the parents of PERSON's spouse, by hand: the kind of question a rule would answer."
  (loop for (nil spouse) in (append (mapcar #'cdr (lookup 'married person nil))
                                    (mapcar #'reverse (mapcar #'cdr (lookup 'married nil person))))
        nconc (mapcar #'second (lookup 'parent nil spouse))))

(in-laws 'zeb)
```

### What You Should See

```lisp
* (defparameter *facts* '((parent jake deety) (married zeb deety) (married jake hilda))
    "What's simply true about the travellers.")
*FACTS*

* (defun lookup (predicate first second)
    "Return the facts in *FACTS* for PREDICATE that agree with FIRST and SECOND, where NIL matches anything."
    (remove-if-not (lambda (fact)
                     (and (eq (first fact) predicate)
                          (or (null first) (eq (second fact) first))
                          (or (null second) (eq (third fact) second))))
                   *facts*))
LOOKUP

* (lookup 'parent 'jake nil)
((PARENT JAKE DEETY))

* (lookup 'parent nil 'deety)
((PARENT JAKE DEETY))

* (lookup 'married nil nil)
((MARRIED ZEB DEETY) (MARRIED JAKE HILDA))

* (defun in-laws (person)
    "Return the parents of PERSON's spouse, by hand: the kind of question a rule would answer."
    (loop for (nil spouse) in (append (mapcar #'cdr (lookup 'married person nil))
                                      (mapcar #'reverse (mapcar #'cdr (lookup 'married nil person))))
          nconc (mapcar #'second (lookup 'parent nil spouse))))
IN-LAWS

* (in-laws 'zeb)
(JAKE)
```

The same three facts answered questions in both directions: Jake's children and Deety's parents come from one `parent` fact, read either way.  `in-laws` is the kind of question that a rule answers in one line, "x is y's parent-in-law if y is married to z, and x is z's parent", written here by hand: it has to look the marriage up in both directions, since a fact only says it one way, and join the result with the parent facts.  It found Jake, Zeb's father-in-law.

Every question like this one means another function, written with the same lookups and joins.  A logic programming system writes them for you: you state the rule, and the engine does the joining, in whatever direction the question needs.  The next exercise builds that engine.

<ul class="pager">
  <li class="previous"><a href="/book/2-13-02-quantifiers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-13-04-engine/">Next &raquo;</a><li>
</ul>
