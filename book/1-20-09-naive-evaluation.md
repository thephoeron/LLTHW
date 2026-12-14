<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-20-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">Rules and Naive Evaluation</li>
</ol>

## Exercise 1.20.9

# Rules and Naive Evaluation

Now for the heart of the language: applying rules.  To apply a rule, find every way to satisfy its body against the facts, and for each one, fill in the head to get a new fact.

Satisfying a body means matching its literals one at a time.  Start with one empty set of bindings.  Match the first literal against every fact; each fact it fits gives you a set of bindings to carry forward.  Then match the second literal against every fact again, once for each set you're carrying, starting from that set's bindings---so a variable bound by the first literal has to agree in the second.  Whatever sets survive the last literal are the solutions.

Add these definitions to the end of `datalog.lisp`.

### In the File

```lisp
(defun rule-head (rule) (first rule))

(defun rule-body (rule) (rest rule))

(defun literal-solutions (literal facts bindings-list)
  (loop for bindings in bindings-list
        append (loop for fact in facts
                     for new = (match literal fact bindings)
                     unless (eq new :fail)
                       collect new)))

(defun body-solutions (body facts)
  (let ((solutions (list '())))
    (dolist (literal body solutions)
      (setf solutions (literal-solutions literal facts solutions)))))

(defun apply-rule (rule facts)
  (loop for bindings in (body-solutions (rule-body rule) facts)
        collect (instantiate (rule-head rule) bindings)))

(defun naive-eval (rules facts)
  (let ((rounds 0))
    (loop
      (incf rounds)
      (let ((new '()))
        (dolist (rule rules)
          (dolist (fact (apply-rule rule facts))
            (unless (or (find fact facts :test #'equal)
                        (find fact new :test #'equal))
              (push fact new))))
        (if new
            (setf facts (append facts (reverse new)))
            (return (values facts rounds)))))))
```

Then make a second file in the same folder, `nest.lisp`, with the facts and rules of the example.

### In the File

```lisp
(in-package :datalog)

(dolist (fact '((shared-water mike jill)
                (shared-water mike ben)
                (shared-water mike jubal)
                (shared-water jubal anne)))
  (add-fact fact))

(defparameter *nest-rules*
  '(((water-brother ?x ?y) (shared-water ?x ?y))
    ((water-brother ?x ?y) (shared-water ?y ?x))
    ((nest ?x ?y) (water-brother ?x ?y))
    ((nest ?x ?z) (nest ?x ?y) (water-brother ?y ?z))))
```

### In the REPL

```lisp
(load "datalog.lisp")

(load "nest.lisp")

(in-package :datalog)

(body-solutions '((shared-water mike ?y) (shared-water ?y ?z)) *facts*)

(apply-rule (second *nest-rules*) *facts*)

(multiple-value-bind (facts rounds) (naive-eval *nest-rules* *facts*)
  (list (length facts) rounds))

(remove-if-not (lambda (fact) (eq (first fact) 'water-brother))
               (naive-eval *nest-rules* *facts*))

(remove-if-not (lambda (fact) (equal (subseq fact 0 2) '(nest anne)))
               (naive-eval *nest-rules* *facts*))
```

### What You Should See

```lisp
* (load "datalog.lisp")
T

* (load "nest.lisp")
T

* (in-package :datalog)
#<PACKAGE "DATALOG">

* (body-solutions '((shared-water mike ?y) (shared-water ?y ?z)) *facts*)
(((?Z . ANNE) (?Y . JUBAL)))

* (apply-rule (second *nest-rules*) *facts*)
((WATER-BROTHER ANNE JUBAL) (WATER-BROTHER JUBAL MIKE) (WATER-BROTHER BEN MIKE)
 (WATER-BROTHER JILL MIKE))

* (multiple-value-bind (facts rounds) (naive-eval *nest-rules* *facts*)
    (list (length facts) rounds))
(37 5)

* (remove-if-not (lambda (fact) (eq (first fact) 'water-brother))
                 (naive-eval *nest-rules* *facts*))
((WATER-BROTHER JUBAL ANNE) (WATER-BROTHER MIKE JUBAL) (WATER-BROTHER MIKE BEN)
 (WATER-BROTHER MIKE JILL) (WATER-BROTHER ANNE JUBAL)
 (WATER-BROTHER JUBAL MIKE) (WATER-BROTHER BEN MIKE) (WATER-BROTHER JILL MIKE))

* (remove-if-not (lambda (fact) (equal (subseq fact 0 2) '(nest anne)))
                 (naive-eval *nest-rules* *facts*))
((NEST ANNE JUBAL) (NEST ANNE ANNE) (NEST ANNE MIKE) (NEST ANNE BEN)
 (NEST ANNE JILL))
```

The first form shows a body with two literals.  `(shared-water mike ?y)` fits three facts, giving three sets of bindings for `?y`; only one of them, `jubal`, also fits `(shared-water ?y ?z)`, because Jubal is the only one of the three who shared water with anyone else.

`naive-eval` applies every rule to every fact it has, in *rounds*.  Each round collects the facts that aren't already known and appends them to the list, and the next round starts again from the top with the bigger list.  When a round finds nothing new, the facts can't change any more: applying the rules again would give exactly the same set.  That point is called a *fixpoint*, and the facts at the fixpoint are the answer to the program.  `naive-eval` returns two values, the facts and the number of rounds, with the `values` you met in Exercise 1.1.3.  At the REPL, `multiple-value-bind` binds a variable to each value in turn, much as `let` would, so the third form can count the facts and show the rounds together.  Where only one value is wanted, as in the last two forms, the second is simply ignored.

The second rule is *symmetric*: it says that water brotherhood runs both ways, so every `shared-water` fact gives two `water-brother` facts.  The fourth rule is the recursive one.  In each round, it reaches one step further along the chains of water brothers.  That's why the evaluation takes five rounds: the first finds the water brothers, the next three find nests one, two and three steps long---Anne is three steps from Jill and from Ben---and the fifth finds nothing new.  And it stops, even though the rule refers to itself, because every fact it can make is built from the five constants in the database.  There are only so many such facts, and once they've all been found, a round finds nothing new.

Anne turns up in her own nest, because Jubal is her water brother and she is his.  Every rule did exactly what it said, and the conclusion follows; whether it's what you meant is another matter, which you'll come back to when you write queries.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-08-matching/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-10-queries/">Next &raquo;</a><li>
</ul>
