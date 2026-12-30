<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-constraint/">Constraint Programming</a></li>
  <li class="active">Constraint Programming</li>
</ol>

## Exercise 2.17.1

# Constraint Programming


Here's a problem.  Iunio, the Roman centurion, is somewhere between twenty and three thousand years old, which narrows it down very little, so add what's known: his age is a multiple of seven, and of eleven, and dividing it by thirteen leaves a remainder of five, and he's older than two thousand.  Any Lisp programmer can find the answer with a loop that tries every age and tests the conditions.  That loop is a solver, of the crudest kind, for a problem made of three parts: an unknown, the *variable*; the values it may take, its *domain*; and the conditions an answer must meet, the *constraints*.

The paradigm of *constraint programming* keeps those three parts apart.  The program states the variables, domains and constraints, and nothing else; a general solver, written once, does the searching, and does it as cleverly as it can, which is where all the work of this chapter goes.  Stating a problem this way changes what you write: not how to find the answer, but what the answer must be.

### In the REPL

```lisp
(loop for age from 20 to 3000
      when (and (zerop (mod age 7))
                (zerop (mod age 11))
                (= (mod age 13) 5)
                (> age 2000))
        collect age)

(defun search-integers (from to &rest constraints)
  "Return the integers from FROM to TO that satisfy every one of CONSTRAINTS, functions of one integer."
  (loop for n from from to to
        when (every (lambda (constraint) (funcall constraint n)) constraints)
          collect n))

(search-integers 20 3000
                 (lambda (age) (zerop (mod age 7)))
                 (lambda (age) (zerop (mod age 11)))
                 (lambda (age) (= (mod age 13) 5))
                 (lambda (age) (> age 2000)))

(search-integers 20 3000
                 (lambda (age) (zerop (mod age 7)))
                 (lambda (age) (zerop (mod age 11)))
                 (lambda (age) (= (mod age 13) 5)))
```

### What You Should See

```lisp
* (loop for age from 20 to 3000
        when (and (zerop (mod age 7))
                  (zerop (mod age 11))
                  (= (mod age 13) 5)
                  (> age 2000))
          collect age)
(2618)

* (defun search-integers (from to &rest constraints)
    "Return the integers from FROM to TO that satisfy every one of CONSTRAINTS, functions of one integer."
    (loop for n from from to to
          when (every (lambda (constraint) (funcall constraint n)) constraints)
            collect n))
SEARCH-INTEGERS

* (search-integers 20 3000
                   (lambda (age) (zerop (mod age 7)))
                   (lambda (age) (zerop (mod age 11)))
                   (lambda (age) (= (mod age 13) 5))
                   (lambda (age) (> age 2000)))
(2618)

* (search-integers 20 3000
                   (lambda (age) (zerop (mod age 7)))
                   (lambda (age) (zerop (mod age 11)))
                   (lambda (age) (= (mod age 13) 5)))
(616 1617 2618)
```

The first loop mixes the problem and its solution together: the domain is the loop's range, and the constraints are the test inside it.  `search-integers` pulls them apart.  It knows nothing about ages, and takes the domain as two numbers and each constraint as a function, so the second form is only a statement of the problem, and a third form can state a different problem, here by dropping one constraint, without touching the solver.

With one variable, trying every value is fine.  The rest of the chapter is about problems with many variables, where the number of combinations multiplies with each one, and trying them all stops being possible: the solvers built here avoid it by abandoning a combination as soon as any constraint fails, and by reasoning from the constraints to remove values before they're tried.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-00-constraint/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-02-variables-domains/">Next &raquo;</a><li>
</ul>
