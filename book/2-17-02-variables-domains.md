<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-constraint/">Constraint Programming</a></li>
  <li class="active">Variables and Domains</li>
</ol>

## Exercise 2.17.2

# Variables and Domains


A problem has several variables, each with its own domain, so a solver needs a place to keep them: a class, `problem`, with the list of its variables, in the order they were added, and a hash table from each variable to its domain, a list of values.  Variables are symbols, and values can be anything: numbers, symbols, strings.

A list is the simplest domain, and the one this chapter uses throughout.  It's finite, which matters: the solvers here work only on *finite domain* problems, which covers puzzles, timetables and seating plans, but not a variable that may take any real number, which needs different methods.

Make a folder called `constraints`, and start your Lisp there.

Create `solver.lisp`:

```lisp
;;;; solver.lisp --- a constraint solver: variables, domains, constraints and search

(defclass problem ()
  ((variables :initform '() :accessor variables
              :documentation "The problem's variables, in the order they were added.")
   (domains :initform (make-hash-table) :accessor domains
            :documentation "A hash table from each variable to the list of values it may still take.")
   (constraints :initform '() :accessor constraints
                :documentation "Each constraint, a list of the variables it's about and a function of their values."))
  (:documentation "A constraint satisfaction problem: variables, their domains, and constraints on them."))

(defun add-variable (problem variable domain)
  "Add VARIABLE, which may take the values in the list DOMAIN, to PROBLEM, and return VARIABLE."
  (setf (variables problem) (append (variables problem) (list variable))
        (gethash variable (domains problem)) (copy-list domain))
  variable)

(defun domain (problem variable)
  "Return the list of values VARIABLE may still take in PROBLEM."
  (gethash variable (domains problem)))

(defun search-space (problem)
  "Return the number of ways of giving every variable of PROBLEM a value from its domain."
  (reduce #'* (variables problem) :key (lambda (variable) (length (domain problem variable)))))
```

### In the REPL

```lisp
(load "solver.lisp")

(defparameter *ages* (make-instance 'problem))

(add-variable *ages* 'iunio (loop for age from 2000 to 2500 collect age))

(add-variable *ages* 'mother-thing (loop for age from 100 to 300 collect age))

(add-variable *ages* 'ace (loop for age from 1 to 100 collect age))

(variables *ages*)

(length (domain *ages* 'mother-thing))

(search-space *ages*)
```

### What You Should See

```lisp
* (load "solver.lisp")
T

* (defparameter *ages* (make-instance 'problem))
*AGES*

* (add-variable *ages* 'iunio (loop for age from 2000 to 2500 collect age))
IUNIO

* (add-variable *ages* 'mother-thing (loop for age from 100 to 300 collect age))
MOTHER-THING

* (add-variable *ages* 'ace (loop for age from 1 to 100 collect age))
ACE

* (variables *ages*)
(IUNIO MOTHER-THING ACE)

* (length (domain *ages* 'mother-thing))
201

* (search-space *ages*)
10070100
```

Three variables, with 501, 201 and 100 values, give more than ten million ways of assigning them all, which is the *search space*: the number of combinations a solver that tried them all would have to try.  It's the product of the domains' sizes, so each new variable multiplies it, and that multiplication is the whole difficulty of constraint programming.  `add-variable` copies the domain it's given, because the solvers later in this chapter shrink domains as they work, and shouldn't change a list that belongs to someone else.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-01-constraint/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-03-constraints/">Next &raquo;</a><li>
</ul>
