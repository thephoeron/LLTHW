<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-13-00-logic-programming/">Logic Programming</a></li>
  <li class="active">Resolution</li>
</ol>

## Exercise 2.13.11

# Resolution


A *Horn clause* is a fact or a rule with one head, as in Datalog, but its terms may contain function symbols.  To answer a question, called a *goal*, the system finds a clause whose head unifies with the goal, and then, in place of the goal, proves the clause's body, with the bindings that unification made.  A fact has an empty body, so unifying with it finishes the goal.  That's *resolution*, and done goal by goal, left to right, it's how Prolog works.

One detail matters: each time a clause is used, its variables have to be renamed to fresh ones, because the `?n` in one use of a rule is a different variable from the `?n` in the next use, perhaps deeper in the same proof.  `rename-variables` replaces each variable with a new symbol from `gensym`, given a name that still starts with `?`, so that `variable-p` still recognizes it.

`prove` returns a list of every set of bindings that proves its goal, by trying every clause whose head unifies with it; `prove-all` proves a list of goals, each with the bindings that proved the ones before it.  It also stops with an error if a proof goes deeper than `*depth-limit*`, a safety net that Exercise 2.13.19 will need.

Add to the end of `prolog.lisp`:

```lisp
(defvar *clauses* (make-hash-table)
  "The clauses known so far, each a list of a head and body goals, by the predicate of the head.")

(defvar *depth-limit* 200
  "How deep a proof may go before PROVE gives up.")

(defun add-clause (clause)
  "Add CLAUSE, a list of a head and body goals, to *CLAUSES*, after the others for its predicate."
  (let ((predicate (first (first clause))))
    (setf (gethash predicate *clauses*) (append (gethash predicate *clauses*) (list clause)))
    predicate))

(defun rename-variables (term)
  "Return TERM with each of its variables replaced by a new one, the same new one for each occurrence."
  (let ((renamed '()))
    (labels ((fresh (x)
               (cond ((variable-p x)
                      (or (cdr (assoc x renamed))
                          (let ((new (gensym (symbol-name x))))
                            (push (cons x new) renamed)
                            new)))
                     ((consp x) (cons (fresh (car x)) (fresh (cdr x))))
                     (t x))))
      (fresh term))))

(defun prove (goal bindings depth)
  "Return a list of every extension of BINDINGS that proves GOAL from *CLAUSES*."
  (when (> depth *depth-limit*)
    (error "Gave up proving ~S after ~D levels of rules." goal depth))
  (loop for clause in (gethash (first goal) *clauses*)
        for renamed = (rename-variables clause)
        for unified = (unify goal (first renamed) bindings)
        unless (eq unified :fail)
          nconc (prove-all (rest renamed) unified (1+ depth))))

(defun prove-all (goals bindings depth)
  "Return a list of every extension of BINDINGS that proves all of GOALS, in order."
  (if (null goals)
      (list bindings)
      (loop for solution in (prove (first goals) bindings depth)
            nconc (prove-all (rest goals) solution depth))))

(defun ask (goal)
  "Return GOAL with its variables filled in, once for each way of proving it."
  (mapcar (lambda (bindings) (substitute-bindings bindings goal))
          (prove goal '() 0)))
```

### In the REPL

```lisp
(load "prolog.lisp")

(add-clause '((number zero)))

(add-clause '((number (succ ?n)) (number ?n)))

(ask '(number (succ (succ (succ zero)))))

(ask '(number (succ (succ oz))))

(add-clause '((plus zero ?n ?n)))

(add-clause '((plus (succ ?m) ?n (succ ?sum)) (plus ?m ?n ?sum)))

(ask '(plus (succ (succ zero)) (succ zero) ?total))

(ask '(plus ?a ?b (succ (succ zero))))

(rename-variables '((plus (succ ?m) ?n (succ ?sum)) (plus ?m ?n ?sum)))
```

### What You Should See

```lisp
* (load "prolog.lisp")
T

* (add-clause '((number zero)))
NUMBER

* (add-clause '((number (succ ?n)) (number ?n)))
NUMBER

* (ask '(number (succ (succ (succ zero)))))
((NUMBER (SUCC (SUCC (SUCC ZERO)))))

* (ask '(number (succ (succ oz))))
NIL

* (add-clause '((plus zero ?n ?n)))
PLUS

* (add-clause '((plus (succ ?m) ?n (succ ?sum)) (plus ?m ?n ?sum)))
PLUS

* (ask '(plus (succ (succ zero)) (succ zero) ?total))
((PLUS (SUCC (SUCC ZERO)) (SUCC ZERO) (SUCC (SUCC (SUCC ZERO)))))

* (ask '(plus ?a ?b (succ (succ zero))))
((PLUS ZERO (SUCC (SUCC ZERO)) (SUCC (SUCC ZERO)))
 (PLUS (SUCC ZERO) (SUCC ZERO) (SUCC (SUCC ZERO)))
 (PLUS (SUCC (SUCC ZERO)) ZERO (SUCC (SUCC ZERO))))

* (rename-variables '((plus (succ ?m) ?n (succ ?sum)) (plus ?m ?n ?sum)))
((PLUS (SUCC #:?M719) #:?N720 (SUCC #:?SUM721))
 (PLUS #:?M719 #:?N720 #:?SUM721))
```

Three is a number, proved by three uses of the rule and one of the fact, while `(succ (succ oz))` isn't: no clause's head unifies with `(number oz)`, so `ask` found no proofs.  The `plus` clauses define addition on these numbers, and the same two clauses add two and one, giving three, and, asked the other way round, find every pair of numbers that adds up to two.  Nothing in the clauses says which arguments are inputs and which are outputs; unification works either way, which is one of logic programming's real advantages.

Each use of a clause renamed its variables, as the last line shows: `?m` became a symbol like `?M` followed by a number, the same throughout the clause, and printed with `#:` because symbols made by `gensym` belong to no package, so that it can't clash with the `?m` of any other use.  The numbers will differ on your computer.

<ul class="pager">
  <li class="previous"><a href="/book/2-13-10-unification/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-13-12-backtracking/">Next &raquo;</a><li>
</ul>
