<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-23-00-reflective/">Reflective Programming</a></li>
  <li class="active">Checking at Macroexpansion Time</li>
</ol>

## Exercise 2.23.14

# Checking at Macroexpansion Time


A program in the little Lisp is data until the tower runs it, and `tower` sees it as data first, at macroexpansion time, before any level exists.  That's when to catch the mistakes that don't depend on running: a special form with the wrong number of parts, a `lambda` whose parameters aren't a list of names, a reflective procedure without its three parameters, a name that's bound nowhere, and a call to one of the program's own procedures with the wrong number of arguments.

The check walks the program the way the interpreter would, keeping track of the names bound around each expression: parameters, the names the program defines at top level, which may be used before their definitions, as `fact` uses itself, and the primitives.  A reflective procedure's body is checked against its own three parameters and the primitives alone, since it runs at the level above, where the program's definitions don't exist, which is the mistake Exercise 2.23.11 showed with `drink`.  An operand of a reflective procedure is checked as an ordinary expression, though the procedure may never evaluate it: a check this simple can't know what a reflective procedure will do with its operands, which is the first sign of a theme the chapter ends on.

Every problem signals a `tower-error`, which records the offending form.

Add to the end of `language.lisp`:

```lisp
(define-condition tower-error (error)
  ((form :initarg :form :reader tower-error-form
         :documentation "The part of the program that's wrong.")
   (problem :initarg :problem :reader tower-error-problem
            :documentation "What's wrong with it."))
  (:report (lambda (condition stream)
             (format stream "~A: ~S" (tower-error-problem condition) (tower-error-form condition)))))

(defun complain (form problem &rest arguments)
  "Signal a TOWER-ERROR about FORM, with PROBLEM, a format control, and its ARGUMENTS."
  (error 'tower-error :form form :problem (apply #'format nil problem arguments)))

(defun name-p (x)
  "Return true if X can be a variable of the little Lisp: a symbol that doesn't evaluate to itself."
  (and (symbolp x) (not (self-evaluating-p x))))

(defun check-parameters (form params)
  "Check that PARAMS, from FORM, is a proper list of distinct names."
  (unless (and (listp params) (every #'name-p params)
               (= (length params) (length (remove-duplicates params))))
    (complain form "The parameters must be a list of distinct names")))

(defun check-forms (forms bound globals arities)
  "Check each of FORMS, with BOUND the names bound around them."
  (dolist (form forms)
    (check-form form bound globals arities)))

(defun check-form (form bound globals arities)
  "Check FORM, of the little Lisp, with BOUND the names bound around it, GLOBALS the global names,
and ARITIES an alist of the program's procedures and their numbers of parameters."
  (cond ((self-evaluating-p form))
        ((symbolp form)
         (unless (or (member form bound) (member form globals))
           (complain form "The name isn't bound anywhere")))
        ((not (listp (cdr (last form))))
         (complain form "An expression can't be a dotted list"))
        (t (case (first form)
             (quote (unless (= (length form) 2)
                      (complain form "QUOTE takes one operand")))
             (if (unless (<= 3 (length form) 4)
                   (complain form "IF takes a test, a consequent and an optional alternative"))
                 (check-forms (rest form) bound globals arities))
             (lambda (unless (and (consp (rest form)) (consp (cddr form)))
                       (complain form "LAMBDA takes parameters and a body"))
                     (check-parameters form (second form))
                     (check-forms (cddr form) (append (second form) bound) globals arities))
             (reflective (unless (and (consp (rest form)) (consp (cddr form)))
                           (complain form "REFLECTIVE takes parameters and a body"))
                         (check-parameters form (second form))
                         (unless (= (length (second form)) 3)
                           (complain form "A reflective procedure takes three parameters: the operands, the environment and the continuation"))
                         (check-forms (cddr form) (second form) (mapcar #'car *primitives*) '()))
             (begin (check-forms (rest form) bound globals arities))
             ((define set!) (unless (and (= (length form) 3) (name-p (second form)))
                              (complain form "~A takes a name and an expression" (first form)))
                            (unless (or (eq (first form) 'define) (member (second form) bound)
                                        (member (second form) globals))
                              (complain form "The name isn't bound anywhere"))
                            (check-form (third form) bound globals arities))
             (t (let ((arity (and (symbolp (first form)) (not (member (first form) bound))
                                  (cdr (assoc (first form) arities)))))
                  (when (and arity (/= arity (length (rest form))))
                    (complain form "~A takes ~D argument~:P" (first form) arity arity)))
                (check-forms form bound globals arities))))))

(defun check-program (forms options)
  "Check FORMS, a program in the little Lisp, and OPTIONS, the options given to TOWER."
  (loop for (option value) on options by #'cddr
        do (unless (and (eq option :fuel) (typep value '(integer 1)))
             (complain options "The only option is :FUEL, with a positive number of steps")))
  (let* ((definitions (remove-if-not (lambda (form) (and (consp form) (eq (first form) 'define))) forms))
         (globals (append (mapcar #'second definitions) (mapcar #'car *primitives*)))
         (arities (loop for (nil name value) in definitions
                        when (and (consp value) (eq (first value) 'lambda) (listp (second value)))
                          collect (cons name (length (second value))))))
    (check-forms forms '() globals arities)))
```

Replace `tower` in `language.lisp` with:

```lisp
(defmacro tower (&body body)
  "Run BODY, a program in the little Lisp, in a tower of its own, returning the value of its last
form and the number of steps it took.  BODY may start with a list of options: (:FUEL steps).  The
program is checked at macroexpansion time, signalling a TOWER-ERROR if it's malformed."
  (let* ((options (if (and (consp (first body)) (keywordp (first (first body))))
                      (first body)
                      '()))
         (forms (if options (rest body) body)))
    (check-program forms options)
    `(run-tower ',forms ,@options)))
```

### In the REPL

```lisp
(load "tower.lisp")

(load "language.lisp")

(macroexpand-1 '(tower fact))

(macroexpand-1 '(tower (if)))

(macroexpand-1 '(tower (lambda x x)))

(macroexpand-1 '(tower (reflective (operands env) (k 1))))

(macroexpand-1 '(tower (define drink 'gin) ((reflective (operands env k) (k drink)))))

(macroexpand-1 '(tower (define fact (lambda (n) (if (= n 0) 1 (* n (fact (- n 1)))))) (fact 10 20)))

(macroexpand-1 '(tower (set! tab 0)))

(macroexpand-1 '(tower (:fuel -5) 1))

(handler-case (macroexpand-1 '(tower (list jane (quote))))
  (tower-error (condition) (list :form (tower-error-form condition))))

(tower
  (define fact (lambda (n) (if (= n 0) 1 (* n (fact (- n 1))))))
  ((lambda (fact) (fact 1 2)) +))
```

### What You Should See

```lisp
* (load "tower.lisp")
T

* (load "language.lisp")
T

* (macroexpand-1 '(tower fact))
;; Error (ERROR): The name isn't bound anywhere: FACT

* (macroexpand-1 '(tower (if)))
;; Error (ERROR): IF takes a test, a consequent and an optional alternative: (IF)

* (macroexpand-1 '(tower (lambda x x)))
;; Error (ERROR): The parameters must be a list of distinct names: (LAMBDA X X)

* (macroexpand-1 '(tower (reflective (operands env) (k 1))))
;; Error (ERROR): A reflective procedure takes three parameters: the operands, the environment and the continuation: (REFLECTIVE (OPERANDS ENV) (K 1))

* (macroexpand-1 '(tower (define drink 'gin) ((reflective (operands env k) (k drink)))))
;; Error (ERROR): The name isn't bound anywhere: DRINK

* (macroexpand-1 '(tower (define fact (lambda (n) (if (= n 0) 1 (* n (fact (- n 1)))))) (fact 10 20)))
;; Error (ERROR): FACT takes 1 argument: (FACT 10 20)

* (macroexpand-1 '(tower (set! tab 0)))
;; Error (ERROR): The name isn't bound anywhere: (SET! TAB 0)

* (macroexpand-1 '(tower (:fuel -5) 1))
;; Error (ERROR): The only option is :FUEL, with a positive number of steps: (:FUEL -5)

* (handler-case (macroexpand-1 '(tower (list jane (quote))))
    (tower-error (condition) (list :form (tower-error-form condition))))
(:FORM JANE)

* (tower
    (define fact (lambda (n) (if (= n 0) 1 (* n (fact (- n 1))))))
    ((lambda (fact) (fact 1 2)) +))
3
9
```

Each mistake was reported before any tower was built, naming the part of the program at fault.  The reflective procedure that used `drink` was refused, because `drink` is defined at level 0 and the body runs at level 1, where it isn't; at run time, that would have been an error in the middle of the program, at the level above, which is a hard place to find it.  `jane` was reported before the malformed `quote` beside it, since the check goes left to right and stops at the first problem.

The last program passed: `fact`, called with two arguments, was a parameter there, bound to `+`, and the check knows a parameter shadows the global, so it didn't apply `fact`'s arity.

What the check can't catch is anything that depends on values: a reflective procedure that evaluates its operands in the wrong environment, a lookup procedure that breaks its level, a program that never stops.  The last of those is the subject of Exercise 2.23.17, which shows that no check, at any time, can catch it in general.

<ul class="pager">
  <li class="previous"><a href="/book/2-23-13-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-23-15-meta/">Next &raquo;</a><li>
</ul>
