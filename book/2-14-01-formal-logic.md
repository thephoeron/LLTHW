<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-14-00-logic-programming/">Logic Programming</a></li>
  <li class="active">Formal Logic</li>
</ol>

## Exercise 2.14.1

# Formal Logic


*Propositional logic* is about statements that are either true or false, called *propositions*, and the ways of combining them.  "Gay Deceiver is fuelled" is a proposition; so is "the doors are sealed".  The *connectives* make new propositions from old: *not*, *and*, *or*, *implies*, where "p implies q" is false only when p is true and q is false, and *if and only if*, true when both sides agree.  A *truth table* lists a proposition's value for every combination of values of its parts, which settles whether it's always true, a *tautology*, never true, a *contradiction*, or sometimes true.

Lisp's `not`, `and` and `or` are the first three connectives, for the values `t` and `nil`.  The other two are short functions.

### In the REPL

```lisp
(defun implies (p q)
  "Return true unless P is true and Q is false."
  (or (not p) q))

(defun iff (p q)
  "Return true if P and Q are both true or both false."
  (eq (not p) (not q)))

(defun truth-table (function arity)
  "Return a list of every combination of ARITY truth values, each followed by FUNCTION's value for it."
  (if (zerop arity)
      (list (list (and (funcall function) t)))
      (loop for value in '(t nil)
            nconc (mapcar (lambda (row) (cons value row))
                          (truth-table (lambda (&rest values) (apply function value values))
                                       (1- arity))))))

(truth-table #'implies 2)

(defun tautology-p (function arity)
  "Return true if FUNCTION, of ARITY truth values, is true for every combination of them."
  (every (lambda (row) (first (last row))) (truth-table function arity)))

(tautology-p (lambda (p q) (iff (implies p q) (implies (not q) (not p)))) 2)

(tautology-p (lambda (p q) (iff (implies p q) (implies q p))) 2)

(tautology-p (lambda (p q r) (implies (and (implies p q) (implies q r)) (implies p r))) 3)
```

### What You Should See

```lisp
* (defun implies (p q)
    "Return true unless P is true and Q is false."
    (or (not p) q))
IMPLIES

* (defun iff (p q)
    "Return true if P and Q are both true or both false."
    (eq (not p) (not q)))
IFF

* (defun truth-table (function arity)
    "Return a list of every combination of ARITY truth values, each followed by FUNCTION's value for it."
    (if (zerop arity)
        (list (list (and (funcall function) t)))
        (loop for value in '(t nil)
              nconc (mapcar (lambda (row) (cons value row))
                            (truth-table (lambda (&rest values) (apply function value values))
                                         (1- arity))))))
TRUTH-TABLE

* (truth-table #'implies 2)
((T T T) (T NIL NIL) (NIL T T) (NIL NIL T))

* (defun tautology-p (function arity)
    "Return true if FUNCTION, of ARITY truth values, is true for every combination of them."
    (every (lambda (row) (first (last row))) (truth-table function arity)))
TAUTOLOGY-P

* (tautology-p (lambda (p q) (iff (implies p q) (implies (not q) (not p)))) 2)
T

* (tautology-p (lambda (p q) (iff (implies p q) (implies q p))) 2)
NIL

* (tautology-p (lambda (p q r) (implies (and (implies p q) (implies q r)) (implies p r))) 3)
T
```

The truth table for *implies* has one false row, where p is true and q is false.  The three tests check three famous laws.  A conditional is equivalent to its *contrapositive*, "if not q, then not p", which is a tautology.  It isn't equivalent to its *converse*, "if q, then p": confusing the two is a classic mistake, and the truth table finds a row where they differ.  And implication is *transitive*: if p implies q and q implies r, then p implies r, for every value of the three.

`truth-table` builds its rows by fixing the first argument to each value in turn and recursing on a function of one fewer argument, so it works for any number of propositions, though the table doubles in size with each one.  Checking every row is the brute-force way to decide a question in propositional logic, and it's always possible, because there are finitely many rows.  The logic in the rest of this chapter has variables that range over things, not just over true and false, which is where checking every case stops being possible, and deduction takes over.

<ul class="pager">
  <li class="previous"><a href="/book/2-14-00-logic-programming/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-14-02-quantifiers/">Next &raquo;</a><li>
</ul>
