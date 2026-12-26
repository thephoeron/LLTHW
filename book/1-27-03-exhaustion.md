<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Proof by Exhaustion</li>
</ol>

## Exercise 1.27.3

# Proof by Exhaustion

In mathematics, testing a few examples isn't enough to prove that a statement is true.  When there are only a limited number of possibilities, however, you can test every one of them, and there is no room left for doubt.  This is called *proof by exhaustion*, and it's a kind of proof that computers are especially good at.

A statement about truth values that is true for every combination of its arguments is called a *tautology*.  In this exercise, we will be writing a function to look for a *counterexample*, a combination that makes the statement false, and when there isn't one, you have your proof.

### In the File

Add to the end of `logic.lisp`:

```lisp
(defun counterexample (function count)
  "Return the first COUNT truth values that make FUNCTION false, and T.
If there are none, return NIL and NIL."
  (loop for arguments in (truth-values count)
        unless (apply function arguments)
          do (return (values arguments t))
        finally (return (values nil nil))))

(defun tautology-p (function count)
  "Return true if FUNCTION is true for every COUNT truth values."
  (not (nth-value 1 (counterexample function count))))
```

### In the REPL

```lisp
(load "logic.lisp")

(tautology-p (lambda (p) (or p (not p))) 1)

(defun de-morgan (p q)
  (equivalent (not (and p q))
              (or (not p) (not q))))

(tautology-p #'de-morgan 2)

(tautology-p (lambda (p q)
               (equivalent (implies p q)
                           (implies (not q) (not p))))
             2)

(tautology-p (lambda (p q r)
               (implies (and (implies p q) (implies q r))
                        (implies p r)))
             3)

(defun fallacy (p q)
  (implies (and (implies p q) q)
           p))

(tautology-p #'fallacy 2)

(counterexample #'fallacy 2)

(counterexample #'de-morgan 2)
```

### What You Should See

```lisp
* (load "logic.lisp")
T

* (tautology-p (lambda (p) (or p (not p))) 1)
T

* (defun de-morgan (p q)
    (equivalent (not (and p q))
                (or (not p) (not q))))
DE-MORGAN

* (tautology-p #'de-morgan 2)
T

* (tautology-p (lambda (p q)
                 (equivalent (implies p q)
                             (implies (not q) (not p))))
               2)
T

* (tautology-p (lambda (p q r)
                 (implies (and (implies p q) (implies q r))
                          (implies p r)))
               3)
T

* (defun fallacy (p q)
    (implies (and (implies p q) q)
             p))
FALLACY

* (tautology-p #'fallacy 2)
NIL

* (counterexample #'fallacy 2)
(NIL T)
T

* (counterexample #'de-morgan 2)
NIL
NIL
```

The second statement is one of *De Morgan's laws*, and you have now proved it.  It's also useful in everyday programming, because it allows you to rewrite a condition such as `(not (and p q))` in whichever form is easier to read.  The third is the *contrapositive*, which says that "if the ship is docked, then the hatch is open" means the same as "if the hatch is closed, then the ship isn't docked".  The fourth allows you to connect a chain of implications into a single one.

`fallacy` looks just as reasonable as the others: if the ship is docked, then the hatch is open; the hatch is open; therefore, the ship is docked.  But `counterexample` returns `(NIL T)`, where the ship isn't docked, and the hatch is open for some other reason.  This mistake is so common that it has a name, *affirming the consequent*.

`counterexample` returns two values for the same reason that `gethash` does.  For a function with no arguments at all, the counterexample would be the empty list, which is the same object as `NIL`, and without the second value, you couldn't tell whether one had been found.

The proof only works because there is a limited number of combinations to test.  With twenty arguments, you would have over a million of them, and with a hundred, far more than any computer could ever test.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-02-truth-tables/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-04-for-all/">Next &raquo;</a><li>
</ul>
