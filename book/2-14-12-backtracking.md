<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-14-00-logic-programming/">Logic Programming</a></li>
  <li class="active">Backtracking</li>
</ol>

## Exercise 2.14.12

# Backtracking


`prove` finds every proof before it returns any, which is a problem when there are infinitely many: `(ask '(number ?x))` would never return, since every number is an answer.  Prolog instead finds answers one at a time, and goes back for the next only when it's asked, which is *backtracking*: when a goal has been proved, the proof carries on with the goals after it, and only when that path is finished, or fails, does it return to the last choice it made, and try the next clause there.

The natural way to write this in Lisp is with a *continuation*: instead of returning its proofs, `prove-each` calls a function with each one as it's found, and the function decides what to do, perhaps print it, perhaps stop.  Returning from a call means "that path is done; try the next".  `ask-some` uses `catch` and `throw`, from Chapter 1.19, to stop once it has as many answers as it wants.

Add to the end of `prolog.lisp`:

```lisp
(defun prove-each (goals bindings depth continuation)
  "Call CONTINUATION with each extension of BINDINGS that proves all of GOALS, one at a time, depth first."
  (if (null goals)
      (funcall continuation bindings)
      (progn
        (when (> depth *depth-limit*)
          (error "Gave up proving ~S after ~D levels of rules." (first goals) depth))
        (dolist (clause (gethash (first (first goals)) *clauses*))
          (let* ((renamed (rename-variables clause))
                 (unified (unify (first goals) (first renamed) bindings)))
            (unless (eq unified :fail)
              (prove-each (append (rest renamed) (rest goals)) unified (1+ depth) continuation)))))))

(defun ask-some (goal count)
  "Return GOAL filled in by its first COUNT proofs, or by all of them if there are fewer."
  (let ((answers '()))
    (catch 'enough
      (prove-each (list goal) '() 0
                  (lambda (bindings)
                    (push (substitute-bindings bindings goal) answers)
                    (when (= (length answers) count)
                      (throw 'enough nil)))))
    (nreverse answers)))
```

### In the REPL

```lisp
(load "prolog.lisp")

(add-clause '((number zero)))

(add-clause '((number (succ ?n)) (number ?n)))

(ask-some '(number ?x) 4)

(add-clause '((door home oz)))

(add-clause '((door oz lilliput)))

(add-clause '((door home barsoom)))

(add-clause '((trip ?a ?b) (door ?a ?b)))

(add-clause '((trip ?a ?c) (door ?a ?b) (trip ?b ?c)))

(ask-some '(trip home ?where) 10)

(ask-some '(trip home ?where) 1)
```

### What You Should See

```lisp
* (load "prolog.lisp")
T

* (add-clause '((number zero)))
NUMBER

* (add-clause '((number (succ ?n)) (number ?n)))
NUMBER

* (ask-some '(number ?x) 4)
((NUMBER ZERO) (NUMBER (SUCC ZERO)) (NUMBER (SUCC (SUCC ZERO)))
 (NUMBER (SUCC (SUCC (SUCC ZERO)))))

* (add-clause '((door home oz)))
DOOR

* (add-clause '((door oz lilliput)))
DOOR

* (add-clause '((door home barsoom)))
DOOR

* (add-clause '((trip ?a ?b) (door ?a ?b)))
TRIP

* (add-clause '((trip ?a ?c) (door ?a ?b) (trip ?b ?c)))
TRIP

* (ask-some '(trip home ?where) 10)
((TRIP HOME OZ) (TRIP HOME BARSOOM) (TRIP HOME LILLIPUT))

* (ask-some '(trip home ?where) 1)
((TRIP HOME OZ))
```

There are infinitely many numbers, and `ask-some` took the first four and stopped.  For the trips from home, it found all three answers, in the order the search reached them: first the direct doors, in the order the door facts were added, then the trip through Oz, found by backtracking into the second `trip` clause.  Asked for one, it stopped after the first.

`prove-each` keeps the remaining goals in a list, the clause's body followed by the goals that were waiting, and proves them from the left, which is exactly Prolog's order.  The order matters, as it never did in Datalog: the answers come out in the order of the clauses, and, as Exercise 2.14.19 shows, a badly ordered clause can send the search down an infinite path before it finds anything.

<ul class="pager">
  <li class="previous"><a href="/book/2-14-11-resolution/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-14-13-lists/">Next &raquo;</a><li>
</ul>
