<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-constraint/">Constraint Programming</a></li>
  <li class="active">Constraints and Logic</li>
</ol>

## Exercise 2.17.11

# Constraints and Logic


Constraint programming and the logic programming of Chapter 2.14 are close relatives.  Both state what must be true and leave the search to the system, and a Prolog program that picks values with `member` and then tests them is a generate-and-test solver.  The family resemblance is close enough that most Prolog systems now include constraint solvers, as *constraint logic programming*, where a goal can post a constraint instead of testing a value, and the constraint narrows the domains as other goals add more.

The difference lies in what each is good at.  Logic programming reasons over symbolic structures, terms and relations, by unification, and is at its best when the answer is a derivation.  Constraint programming reasons over finite domains, numbers and sets, by propagation, and is at its best when the answer is a set of values that fit together.

The closest thing in a constraint solver to Datalog's facts is a constraint given as a table: the list of combinations of values that are allowed, rather than a function.  Such a constraint is *extensional*, where a function is *intensional*, and it's how relations from data, which nobody wrote a function for, get into a problem.

Add to the end of `solver.lisp`:

```lisp
(defun add-table-constraint (problem variables allowed)
  "Add to PROBLEM the constraint that the values of VARIABLES, as a list, are one of the lists in
ALLOWED; return PROBLEM."
  (add-constraint problem variables
                  (lambda (&rest values) (member values allowed :test #'equal))))
```

### In the REPL

```lisp
(load "solver.lisp")

(defparameter *parent*
  '((reisfeld iunio) (mother-thing ace) (iunio kip) (iunio peewee))
  "Pairs of a parent and child, as Datalog facts would give them.")

(defparameter *family* (make-instance 'problem))

(add-variable *family* 'grandparent '(reisfeld iunio mother-thing))

(add-variable *family* 'parent '(iunio mother-thing ace))

(add-variable *family* 'grandchild '(kip peewee ace mother-thing))

(add-table-constraint *family* '(grandparent parent) *parent*)

(add-table-constraint *family* '(parent grandchild) *parent*)

(backtrack *family* :all t)

(propagate *family*)

(mapcar (lambda (variable) (list variable (domain *family* variable))) (variables *family*))
```

### What You Should See

```lisp
* (load "solver.lisp")
T

* (defparameter *parent*
    '((reisfeld iunio) (mother-thing ace) (iunio kip) (iunio peewee))
    "Pairs of a parent and child, as Datalog facts would give them.")
*PARENT*

* (defparameter *family* (make-instance 'problem))
*FAMILY*

* (add-variable *family* 'grandparent '(reisfeld iunio mother-thing))
GRANDPARENT

* (add-variable *family* 'parent '(iunio mother-thing ace))
PARENT

* (add-variable *family* 'grandchild '(kip peewee ace mother-thing))
GRANDCHILD

* (add-table-constraint *family* '(grandparent parent) *parent*)
#<PROBLEM {12061BC213}>

* (add-table-constraint *family* '(parent grandchild) *parent*)
#<PROBLEM {12061BC213}>

* (backtrack *family* :all t)
(((GRANDPARENT . REISFELD) (PARENT . IUNIO) (GRANDCHILD . KIP))
 ((GRANDPARENT . REISFELD) (PARENT . IUNIO) (GRANDCHILD . PEEWEE)))

* (propagate *family*)
T

* (mapcar (lambda (variable) (list variable (domain *family* variable))) (variables *family*))
((GRANDPARENT (REISFELD)) (PARENT (IUNIO)) (GRANDCHILD (KIP PEEWEE)))
```

This is the grandparent rule from Chapter 2.14, as a constraint problem: two table constraints sharing the variable `parent` do what two goals sharing a logic variable did there.  The search found the two grandchildren in the facts, both Professor Reisfeld's, as the facts make him Iunio's parent, and propagation alone narrowed every domain to the values that take part in some answer, which is close to what a Datalog engine computes, bottom up, for the same rule.

The parallel runs only so far.  The constraint problem needs its domains listed in advance, where a logic program finds its values by following the facts, and it has no way to say "an ancestor, any number of generations back", which is a recursive rule; on the other hand, Chapter 2.14's engine had no way to say "these four values are all different" short of writing out every pair, which a constraint solver handles as one constraint, as Exercise 2.17.19 shows.  Each paradigm is the natural one for its own kind of problem.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-10-optimization/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-12-screamer/">Next &raquo;</a><li>
</ul>
