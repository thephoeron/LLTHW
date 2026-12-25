<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-14-00-logic-programming/">Logic Programming</a></li>
  <li class="active">Negation as Failure</li>
</ol>

## Exercise 2.14.14

# Negation as Failure


Resolution can prove that something is true, but nothing in it proves that something is false.  So Prolog's "not" means something weaker: `(not goal)` succeeds if the goal *can't be proved*, which is called *negation as failure*.  It's the closed-world assumption of Exercise 2.14.6 again, but now applied to proofs, and it has a trap of its own: it only makes sense when the goal has no unbound variables, because "there's no proof of `(hostile ?u)`" means "nothing is hostile", not "?u isn't hostile".

`prove-each` gains a case for `not`: it searches for one proof of the negated goal, with a `catch` to stop at the first, and carries on with the remaining goals only if there's none.

Replace `prove-each` in `prolog.lisp` with:

```lisp
(defun prove-each (goals bindings depth continuation)
  "Call CONTINUATION with each extension of BINDINGS that proves all of GOALS, one at a time, depth first.
A goal (NOT goal) is proved if its goal can't be."
  (cond ((null goals)
         (funcall continuation bindings))
        ((> depth *depth-limit*)
         (error "Gave up proving ~S after ~D levels of rules." (first goals) depth))
        ((eq (first (first goals)) 'not)
         (unless (catch 'proved
                   (prove-each (list (second (first goals))) bindings (1+ depth)
                               (lambda (proof) (declare (ignore proof)) (throw 'proved t)))
                   nil)
           (prove-each (rest goals) bindings depth continuation)))
        (t
         (dolist (clause (gethash (first (first goals)) *clauses*))
           (let* ((renamed (rename-variables clause))
                  (unified (unify (first goals) (first renamed) bindings)))
             (unless (eq unified :fail)
               (prove-each (append (rest renamed) (rest goals)) unified (1+ depth) continuation)))))))
```

### In the REPL

```lisp
(load "prolog.lisp")

(dolist (clause '(((universe home)) ((universe oz)) ((universe barsoom))
                  ((hostile barsoom))
                  ((safe ?u) (universe ?u) (not (hostile ?u)))
                  ((careless ?u) (not (hostile ?u)) (universe ?u))))
  (add-clause clause))

(ask-some '(safe ?u) 10)

(ask-some '(careless ?u) 10)

(ask-some '(careless oz) 10)
```

### What You Should See

```lisp
* (load "prolog.lisp")
T

* (dolist (clause '(((universe home)) ((universe oz)) ((universe barsoom))
                    ((hostile barsoom))
                    ((safe ?u) (universe ?u) (not (hostile ?u)))
                    ((careless ?u) (not (hostile ?u)) (universe ?u))))
    (add-clause clause))
NIL

* (ask-some '(safe ?u) 10)
((SAFE HOME) (SAFE OZ))

* (ask-some '(careless ?u) 10)
NIL

* (ask-some '(careless oz) 10)
((CARELESS OZ))
```

`safe` finds Home and Oz, as Datalog's negation did, because `(universe ?u)` binds `?u` before the negation is tried.  `careless` has the same two goals in the other order, and finds nothing: `(not (hostile ?u))`, tried with `?u` unbound, asks whether anything at all is hostile, finds Barsoom, and fails, for every universe.  Asked about Oz specifically, with nothing unbound, it gets the right answer.

That's the safety rule of Exercise 2.14.6 again, and here it depends on the order of goals, which is why Prolog programmers learn to put negations after the goals that bind their variables.  Datalog's checks, applied to the whole rule before it runs, avoid the trap entirely, and Sorites, the chapter's language, which compiles to Datalog, makes them part of the language.

<ul class="pager">
  <li class="previous"><a href="/book/2-14-13-lists/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-14-15-rules-language/">Next &raquo;</a><li>
</ul>
