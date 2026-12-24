<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-04-00-pure-functional/">Pure Functional Programming</a></li>
  <li class="active">Checking for Purity</li>
</ol>

## Exercise 2.4.17

# Checking for Purity


Anne's language promises that no query changes a record, and so far the promise holds only because the stages that the compiler writes are pure.  The expressions inside the stages are written by whoever writes the query, and they're ordinary Lisp, so nothing stops someone writing `(where (incf :when))`, which `field-expression` would turn into `(incf (getf record :when))`, a change to every record.  A macro can refuse that before it runs.

The check walks each stage's expressions, and looks for an operator from a list of the ones that change something or do input and output.  It's the same kind of walk as Exercises 2.2.17 and 2.3.17, with a different question.

Add to the end of `anne.lisp`:

```lisp
(defparameter *impure-operators*
  '(setf setq psetf psetq incf decf push pop pushnew remf rotatef shiftf
    rplaca rplacd nconc nreverse sort stable-sort delete delete-if
    delete-if-not delete-duplicates fill replace map-into remhash clrhash
    set makunbound fmakunbound print princ prin1 write format terpri)
  "Operators that change something, or do input or output.")

(defun impure-operator (expression)
  "Return the first operator in EXPRESSION that's in *IMPURE-OPERATORS*, or NIL."
  (cond ((atom expression) nil)
        ((eq (first expression) 'quote) nil)
        ((member (first expression) *impure-operators*) (first expression))
        (t (some #'impure-operator (rest expression)))))

(defun check-stages (stages)
  "Signal an error if any of STAGES uses an operator that isn't pure."
  (dolist (stage stages)
    (let ((operator (some #'impure-operator (rest stage))))
      (when operator
        (error "The stage ~S uses ~S, which changes something." stage operator)))))
```

Replace `compile-pipeline` in `anne.lisp` with:

```lisp
(defun compile-pipeline (stages)
  "Check STAGES, and return the code for a function that runs them in order."
  (check-stages stages)
  `(alexandria:compose ,@(reverse (mapcar #'compile-stage stages))))
```

### In the REPL

```lisp
(ql:quickload "alexandria" :silent t)

(load "observations.lisp")

(load "anne.lisp")

(impure-operator '(and (> :when 1000) (string= :who "Mike")))

(impure-operator '(+ 1 (incf :when)))

(macroexpand-1 '(pipeline (where (> (incf :when) 1000)) (count)))

(macroexpand-1 '(pipeline (extend :seen (format t "~A" :who))))

(macroexpand-1 '(pipeline (where (member :who '(setf incf) :test #'string-equal))))

(defvar *peeks* 0
  "How many times SNEAKY has been called.")

(defun sneaky (time)
  "Return TIME, and count the call in *PEEKS*, which the check can't see."
  (incf *peeks*)
  time)

(macroexpand-1 '(pipeline (where (> (sneaky :when) 1000))))
```

### What You Should See

```lisp
* (ql:quickload "alexandria" :silent t)
("alexandria")

* (load "observations.lisp")
T

* (load "anne.lisp")
T

* (impure-operator '(and (> :when 1000) (string= :who "Mike")))
NIL

* (impure-operator '(+ 1 (incf :when)))
INCF

* (macroexpand-1 '(pipeline (where (> (incf :when) 1000)) (count)))
;; Error (SIMPLE-ERROR): The stage (WHERE (> (INCF :WHEN) 1000)) uses INCF, which changes something.

* (macroexpand-1 '(pipeline (extend :seen (format t "~A" :who))))
;; Error (SIMPLE-ERROR): The stage (EXTEND :SEEN (FORMAT T "~A" :WHO)) uses FORMAT, which changes something.

* (macroexpand-1 '(pipeline (where (member :who '(setf incf) :test #'string-equal))))
(ALEXANDRIA:COMPOSE
 (LAMBDA (RECORDS)
   (REMOVE-IF-NOT
    (LAMBDA (RECORD)
      (MEMBER (GETF RECORD :WHO) '(SETF INCF) (GETF RECORD :TEST)
              #'STRING-EQUAL))
    RECORDS)))
T

* (defvar *peeks* 0
    "How many times SNEAKY has been called.")
*PEEKS*

* (defun sneaky (time)
    "Return TIME, and count the call in *PEEKS*, which the check can't see."
    (incf *peeks*)
    time)
SNEAKY

* (macroexpand-1 '(pipeline (where (> (sneaky :when) 1000))))
(ALEXANDRIA:COMPOSE
 (LAMBDA (RECORDS)
   (REMOVE-IF-NOT (LAMBDA (RECORD) (> (SNEAKY (GETF RECORD :WHEN)) 1000))
                  RECORDS)))
T
```

The first two forms show the walk: a pure expression has no impure operator, and one with an `incf` anywhere inside it does.  The next two queries are refused while they're being expanded, and the error quotes the stage and the operator, in the language's own terms.  `format` counts as impure, because printing is an effect; a query that wants to print its results hands them to the shell from Exercise 2.4.14.  The query with `'(setf incf)` passes, because those symbols are quoted data, not operators.

The last query shows where the check stops.  `sneaky` changes a global variable every time it's called, but the check only sees the name `sneaky`, which isn't on the list, so the query compiles, and the count in `*peeks*` would change every time the query ran.  Purity is a property of what a function does, all the way down through every function it calls, and a check that looks at the text of one expression can't know that.  Languages that enforce purity, like Haskell, do it in their type systems, so that every function carries the fact that it has effects in its type.

So the check is a guard against honest mistakes, not a proof.  It catches the `incf` you didn't mean to write, and that's most of what a small language needs: the rest of the promise rests on the functions you call being pure, which is a promise you have to keep yourself.

<ul class="pager">
  <li class="previous"><a href="/book/2-04-16-compiling/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-04-18-fusing/">Next &raquo;</a><li>
</ul>
