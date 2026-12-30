<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-29-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">The Surface Syntax</li>
</ol>

## Exercise 1.29.11

# The Surface Syntax

Your Datalog works, but a program written in it doesn't look like Datalog yet.  It looks like Lisp calling your functions: a `dolist` over quoted facts, a `defparameter` holding a quoted list of rules, and a query that has to be handed the result of `naive-eval`.  A user of your language shouldn't need to know that any of those functions exist.

The *surface syntax* of a language is what its users write.  For Datalog, three macros are enough: `deffact` to state a fact, `defrule` to state a rule, and `?-` to ask a question.  The name `?-` is borrowed from the prompt that Prolog systems show when they wait for a query.  The rules need a home of their own, `*rules*`, next to `*facts*`.

First, change the `defpackage` form at the top of `datalog.lisp`, so the package exports its surface syntax, as in Exercise 1.12.8.

### In the File

```lisp
(defpackage :datalog
  (:use :cl)
  (:export #:deffact #:defrule #:?- #:clear-database))
```

Then add these definitions to the end of the file.

### In the File

```lisp
(defvar *rules* '())

(defmacro deffact (fact)
  `(add-fact ',fact))

(defmacro defrule (head &body body)
  `(pushnew ',(cons head body) *rules* :test #'equal))

(defmacro ?- (pattern)
  `(query ',pattern (naive-eval (reverse *rules*) *facts*)))

(defun clear-database ()
  (setf *facts* '()
        *rules* '()))
```

Now replace everything in `circle.lisp` with the same program, written in Datalog.  It gets a package of its own, which uses `datalog` as well as `cl`.

### In the File

```lisp
(defpackage :circle
  (:use :cl :datalog))

(in-package :circle)

(deffact (met lummox john))
(deffact (met lummox betty))
(deffact (met lummox kiku))
(deffact (met kiku ftaeml))

(defrule (knows ?x ?y)
  (met ?x ?y))

(defrule (knows ?x ?y)
  (met ?y ?x))

(defrule (circle ?x ?y)
  (knows ?x ?y))

(defrule (circle ?x ?z)
  (circle ?x ?y)
  (knows ?y ?z))
```

### In the REPL

```lisp
(load "datalog.lisp")

(load "circle.lisp")

(in-package :circle)

(?- (circle ftaeml ?who))

(?- (knows john ?who))

(macroexpand-1 '(deffact (met lummox john)))

(macroexpand-1 '(defrule (circle ?x ?y) (knows ?x ?y)))

(macroexpand-1 '(?- (circle ftaeml ?who)))
```

### What You Should See

```lisp
* (load "datalog.lisp")
T

* (load "circle.lisp")
T

* (in-package :circle)
#<PACKAGE "CIRCLE">

* (?- (circle ftaeml ?who))
(((?WHO . KIKU)) ((?WHO . FTAEML)) ((?WHO . LUMMOX)) ((?WHO . BETTY))
 ((?WHO . JOHN)))

* (?- (knows john ?who))
(((?WHO . LUMMOX)))

* (macroexpand-1 '(deffact (met lummox john)))
(DATALOG::ADD-FACT '(MET LUMMOX JOHN))
T

* (macroexpand-1 '(defrule (circle ?x ?y) (knows ?x ?y)))
(PUSHNEW '((CIRCLE ?X ?Y) (KNOWS ?X ?Y)) DATALOG::*RULES* :TEST #'EQUAL)
T

* (macroexpand-1 '(?- (circle ftaeml ?who)))
(DATALOG::QUERY '(CIRCLE FTAEML ?WHO)
                (DATALOG::NAIVE-EVAL (REVERSE DATALOG::*RULES*)
                                     DATALOG::*FACTS*))
T
```

Compare `circle.lisp` with the version from Exercise 1.29.9.  It says exactly the same things, but now every line is a statement in the language: a fact, a rule, or a question.  There are no quotes, because the macros quote their arguments for you, and the head and body of a rule are laid out the way you'd read them, "this, if that".  The answers haven't changed, because the program hasn't.

Look at how little the macros do.  Each one expands into a single call to a function you'd already written and tested, as `person-test` did in Exercise 1.29.3.  That's the pattern to follow in your own DSLs: build and test the functions first, then add macros at the end to give them a syntax.  `defrule` keeps its rules in the order they're written by pushing them onto the front of `*rules*` and having `?-` reverse the list; the order doesn't change the answer, but it makes the evaluation easier to follow when you're tracing it.

The expansions also show something about packages.  You typed them in the `circle` package, but they refer to `DATALOG::ADD-FACT` and `DATALOG::*RULES*`, which `datalog` doesn't export.  The printer shows the package prefix because those symbols aren't accessible in `circle`, but the expansion doesn't need them to be: the symbols in a macro's expansion are the ones that were read when the macro was defined, in the `datalog` package.  Only the names a user types---`deffact`, `defrule`, `?-` and `clear-database`---need exporting.  The variables and constants in the program, like `?x` and `lummox`, are interned in `circle`, and Datalog doesn't mind: `variable-p` only looks at a symbol's name.

<ul class="pager">
  <li class="previous"><a href="/book/1-29-10-queries/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-29-12-safe-rules/">Next &raquo;</a><li>
</ul>
