<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-probabilistic/">Probabilistic Programming</a></li>
  <li class="active">Checking Models</li>
</ol>

## Exercise 2.17.15

# Checking Models


A mistake in a model rarely signals an error when it runs: it gives a distribution, just the wrong one.  Mistakes in the form of a model can be caught before it runs, while the macro expands, which here means refusing:

* a binding that isn't `(name form)`, or binds something that can't be a variable, such as a keyword or `t`;
* a variable bound twice, since the second binding hides the first, and anything that meant the first can't get at it;
* a clause other than `(:observe test)`, `(:weigh weight)` or `(:return expression)`;
* a model with no `:return`, with more than one, or with one that isn't last;
* an observation or weight that mentions no variable, which can't depend on the model's choices, and so either always holds, and does nothing, or never does, and rejects every run.

A variable that nothing after it mentions isn't an error, since its choice still happens, but it has no effect on the answer, so it gets a warning.  The errors are of the language's own condition type, `model-error`, which names the part of the model at fault.

Add to the end of `model.lisp`:

```lisp
(define-condition model-error (error)
  ((part :initarg :part :reader model-error-part
         :documentation "The part of the model at fault.")
   (reason :initarg :reason :reader model-error-reason
           :documentation "What is wrong with it."))
  (:report (lambda (condition stream)
             (format stream "~A: ~S" (model-error-reason condition) (model-error-part condition))))
  (:documentation "Signalled at macroexpansion time when a MODEL form states its model wrongly."))

(defun model-error (part reason)
  "Signal a MODEL-ERROR about PART, for REASON."
  (error 'model-error :part part :reason reason))

(defun check-model (bindings clauses)
  "Signal a MODEL-ERROR if BINDINGS and CLAUSES don't make a model, and warn about any variable that
nothing after it mentions."
  (dolist (binding bindings)
    (unless (and (consp binding) (= (length binding) 2))
      (model-error binding "A binding is a list of a name and a form"))
    (let ((name (first binding)))
      (unless (and (symbolp name) name (not (constantp name)))
        (model-error binding "A binding's name must be a symbol that can be a variable"))))
  (loop for (name . rest) on (mapcar #'first bindings)
        when (member name rest)
          do (model-error name "The variable is bound twice"))
  (dolist (clause clauses)
    (unless (and (consp clause) (= (length clause) 2) (member (first clause) '(:observe :weigh :return)))
      (model-error clause "A clause is (:observe test), (:weigh weight) or (:return expression)")))
  (let ((returns (count :return clauses :key #'first)))
    (unless (= returns 1)
      (model-error clauses (format nil "A model has exactly one :return clause, not ~D" returns)))
    (unless (eq (first (car (last clauses))) :return)
      (model-error (car (last clauses)) "The :return clause must be last")))
  (let ((names (mapcar #'first bindings)))
    (dolist (clause (butlast clauses))
      (unless (last-mentioned (second clause) names)
        (model-error clause "The clause mentions none of the model's variables")))
    (loop for ((name) . later) on bindings
          unless (or (some (lambda (binding) (occurs-p name (second binding))) later)
                     (occurs-p name clauses))
            do (warn "Nothing after the binding of ~S mentions it." name))))
```

Replace `model` in `model.lisp` with:

```lisp
(defmacro model (bindings &body clauses)
  "Return a probabilistic program: a function of no arguments that binds BINDINGS in turn, as LET*
does, checks each (:OBSERVE TEST) and (:WEIGH WEIGHT) of CLAUSES as soon as the variables it
mentions have values, and returns the expression of the last clause, (:RETURN EXPRESSION); signal a
MODEL-ERROR if they don't make a model."
  (check-model bindings clauses)
  `(lambda ()
     ,(model-body bindings (butlast clauses) (second (car (last clauses))) (mapcar #'first bindings))))
```

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "prob.lisp")

(load "model.lisp")

(macroexpand-1 '(model ((a (flip)) (a (flip))) (:return a)))

(macroexpand-1 '(model ((:a (flip))) (:return :a)))

(macroexpand-1 '(model ((a (flip))) (:observe a)))

(macroexpand-1 '(model ((a (flip))) (:return a) (:observe a)))

(macroexpand-1 '(model ((a (flip))) (:obsrve a) (:return a)))

(macroexpand-1 '(model ((a (flip))) (:observe (> 2 1)) (:return a)))

(handler-case (macroexpand-1 '(model ((a (flip)) (b (flip))) (:return a)))
  (warning (condition)
    (princ-to-string condition)))

(handler-case (macroexpand-1 '(model ((a (flip)) (a (flip))) (:return a)))
  (model-error (condition)
    (list (type-of condition) (model-error-part condition))))

(query (model ((a (flip)) (b (flip)))
         (:observe (or a b))
         (:return a)))
```

### What You Should See

```lisp
* (ql:quickload "cl-isaac" :silent t)
("cl-isaac")

* (load "prob.lisp")
T

* (load "model.lisp")
T

* (macroexpand-1 '(model ((a (flip)) (a (flip))) (:return a)))
;; Error (ERROR): The variable is bound twice: A

* (macroexpand-1 '(model ((:a (flip))) (:return :a)))
;; Error (ERROR): A binding's name must be a symbol that can be a variable: (:A (FLIP))

* (macroexpand-1 '(model ((a (flip))) (:observe a)))
;; Error (ERROR): A model has exactly one :return clause, not 0: ((:OBSERVE A))

* (macroexpand-1 '(model ((a (flip))) (:return a) (:observe a)))
;; Error (ERROR): The :return clause must be last: (:OBSERVE A)

* (macroexpand-1 '(model ((a (flip))) (:obsrve a) (:return a)))
;; Error (ERROR): A clause is (:observe test), (:weigh weight) or (:return expression): (:OBSRVE A)

* (macroexpand-1 '(model ((a (flip))) (:observe (> 2 1)) (:return a)))
;; Error (ERROR): The clause mentions none of the model's variables: (:OBSERVE (> 2 1))

* (handler-case (macroexpand-1 '(model ((a (flip)) (b (flip))) (:return a)))
    (warning (condition)
      (princ-to-string condition)))
"Nothing after the binding of B mentions it."

* (handler-case (macroexpand-1 '(model ((a (flip)) (a (flip))) (:return a)))
    (model-error (condition)
      (list (type-of condition) (model-error-part condition))))
(MODEL-ERROR A)

* (query (model ((a (flip)) (b (flip)))
           (:observe (or a b))
           (:return a)))
((T . 2/3) (NIL . 1/3))
```

Each bad model was refused as its form expanded, with the part at fault: the second `a`, the keyword, the missing `:return`, the `:return` that isn't last, the misspelled `:obsrve`, and the observation of `(> 2 1)`, which mentions no variable.  The model whose `b` is never used expanded with a warning, caught here to show its text; at the REPL, it would be printed, and the model would work, with `b` making its choice for nothing, and enumeration exploring both of its values to no purpose.  The last model is a correct one, and gives the 2/3 of Exercise 2.17.6, exactly.

The checks look only at the model's form.  An observation that mentions a variable can still be one that always fails, such as `(:observe (and a (not a)))`, and a model can be well-formed and still describe the wrong process: no check can tell what the modeller meant.  What the checks can do is catch the mistakes of form early, at the place they were made, rather than leaving them to show up later as a wrong distribution.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-14-compiling/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-16-starship/">Next &raquo;</a><li>
</ul>
