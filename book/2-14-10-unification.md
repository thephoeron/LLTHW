<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-14-00-logic-programming/">Logic Programming</a></li>
  <li class="active">Unification</li>
</ol>

## Exercise 2.14.10

# Unification


Datalog's `match` compares a pattern with a fact, and only the pattern has variables.  Working backwards from a question means matching a question that has variables, such as `(append ?x ?y (cons a nil))`, against the head of a rule that has variables too, such as `(append nil ?l ?l)`.  *Unification* finds bindings for the variables on both sides that make the two terms equal, if any exist: here, `?x` is `nil`, and `?y` and `?l` are both `(cons a nil)`.

This unifier follows Peter Norvig's, in Chapter 11 of *Paradigms of Artificial Intelligence Programming*, with the same structure: `unify` walks the two terms together, and `unify-variable` handles a variable, following its existing binding if it has one.  Before binding a variable to a term, it checks that the variable doesn't occur inside the term, the *occurs check*, because `?x` can't equal `(succ ?x)`: no finite term does.  Bindings are an association list, as in the Datalog engine, and `:fail` means no unifier exists.

This is a new file, separate from the Datalog engine.

Create `prolog.lisp`:

```lisp
;;;; prolog.lisp --- Horn clauses: unification, resolution and backtracking, after PAIP

(defun variable-p (x)
  "Return true if X is a logic variable, a symbol whose name starts with ?."
  (and (symbolp x) (plusp (length (symbol-name x))) (char= (char (symbol-name x) 0) #\?)))

(defun binding-of (variable bindings)
  "Return the binding of VARIABLE in BINDINGS, or NIL."
  (assoc variable bindings))

(defun unify (x y &optional (bindings '()))
  "Return BINDINGS extended so that the terms X and Y are equal, or :FAIL if no extension does that."
  (cond ((eq bindings :fail) :fail)
        ((eql x y) bindings)
        ((variable-p x) (unify-variable x y bindings))
        ((variable-p y) (unify-variable y x bindings))
        ((and (consp x) (consp y))
         (unify (rest x) (rest y) (unify (first x) (first y) bindings)))
        (t :fail)))

(defun unify-variable (variable term bindings)
  "Unify VARIABLE with TERM, using and extending BINDINGS."
  (cond ((binding-of variable bindings)
         (unify (cdr (binding-of variable bindings)) term bindings))
        ((and (variable-p term) (binding-of term bindings))
         (unify variable (cdr (binding-of term bindings)) bindings))
        ((occurs-p variable term bindings) :fail)
        (t (acons variable term bindings))))

(defun occurs-p (variable term bindings)
  "Return true if VARIABLE occurs in TERM, following the bindings of variables in it."
  (cond ((eq variable term) t)
        ((and (variable-p term) (binding-of term bindings))
         (occurs-p variable (cdr (binding-of term bindings)) bindings))
        ((consp term) (or (occurs-p variable (first term) bindings)
                          (occurs-p variable (rest term) bindings)))
        (t nil)))

(defun substitute-bindings (bindings term)
  "Return TERM with every bound variable replaced by its value, all the way down."
  (cond ((eq bindings :fail) :fail)
        ((and (variable-p term) (binding-of term bindings))
         (substitute-bindings bindings (cdr (binding-of term bindings))))
        ((consp term) (cons (substitute-bindings bindings (first term))
                            (substitute-bindings bindings (rest term))))
        (t term)))
```

### In the REPL

```lisp
(load "prolog.lisp")

(unify '(married ?x deety) '(married zeb ?y))

(unify '(append ?x ?y (cons a nil)) '(append nil ?l ?l))

(substitute-bindings (unify '(append ?x ?y (cons a nil)) '(append nil ?l ?l)) '(?x ?y ?l))

(unify '(married ?x ?x) '(married zeb deety))

(unify '?x '(succ ?x))

(unify '(?x (succ ?y)) '((succ zero) ?x))

(substitute-bindings (unify '(?x (succ ?y)) '((succ zero) ?x)) '(?x ?y))
```

### What You Should See

```lisp
* (load "prolog.lisp")
T

* (unify '(married ?x deety) '(married zeb ?y))
((?Y . DEETY) (?X . ZEB))

* (unify '(append ?x ?y (cons a nil)) '(append nil ?l ?l))
((?L CONS A NIL) (?Y . ?L) (?X))

* (substitute-bindings (unify '(append ?x ?y (cons a nil)) '(append nil ?l ?l)) '(?x ?y ?l))
(NIL (CONS A NIL) (CONS A NIL))

* (unify '(married ?x ?x) '(married zeb deety))
:FAIL

* (unify '?x '(succ ?x))
:FAIL

* (unify '(?x (succ ?y)) '((succ zero) ?x))
((?Y . ZERO) (?X SUCC ZERO))

* (substitute-bindings (unify '(?x (succ ?y)) '((succ zero) ?x)) '(?x ?y))
((SUCC ZERO) ZERO)
```

The first unifier binds a variable on each side, which `match` couldn't do.  The second binds `?l` to `(cons a nil)` and `?y` to `?l`, a chain that `substitute-bindings` follows to give each variable its final value.  `(married ?x ?x)` can't unify with `(married zeb deety)`, because `?x` can't be both; and `?x` can't unify with `(succ ?x)`, which the occurs check refuses.  The last pair shows unification going both ways at once: `?x` is `(succ zero)` from the first position, and then `(succ ?y)` must equal `(succ zero)`, so `?y` is `zero`.

Unification is the one operation that the rest of a Prolog system is built on, and it's worth reading Norvig's chapter for its full story, including why many Prologs leave out the occurs check, which Extra Credit Exercise 2.14.20 looks at.

<ul class="pager">
  <li class="previous"><a href="/book/2-14-09-beyond-datalog/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-14-11-resolution/">Next &raquo;</a><li>
</ul>
