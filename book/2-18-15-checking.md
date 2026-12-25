<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-18-00-vector-lisps/">Vector Lisps</a></li>
  <li class="active">Checking Vel</li>
</ol>

## Exercise 2.18.15

# Checking Vel


The interpreter finds a malformed form only when it runs it, if it ever does: an `if` with no branches in a function nobody calls goes unnoticed, and a misspelled variable in the second branch of an `if` turns up only when that branch is taken.  The compiler sees every form when the macro expands, so it can check them all then.  The checks refuse:

* a `quote` without exactly one form, an `if` without a test and one or two branches, a `begin` with no forms, and a `lambda` or a `define` without a body;
* parameters that aren't a list of symbols that can be variables, or that name the same variable twice;
* a variable that's neither bound by an enclosing `lambda`, nor already defined in Vel's global frame, nor defined by a `define` in the same `vel` form.

The last check is the useful one.  A global variable must exist when the code runs, and the only ones that can are the ones already defined and the ones this `vel` form will define, so a name that's neither is almost always a misspelling.  Definitions earlier in a session count, since they're in the global frame when the next `vel` form expands.  The errors are of a condition type of Vel's own, `vel-error`.

Add to the end of `compile.lisp`:

```lisp
(define-condition vel-error (error)
  ((form :initarg :form :reader vel-error-form :documentation "The Vel form at fault.")
   (reason :initarg :reason :reader vel-error-reason :documentation "What is wrong with it."))
  (:report (lambda (condition stream)
             (format stream "~A: ~A" (vel-error-reason condition) (vel-print-to-string (vel-error-form condition)))))
  (:documentation "Signalled at macroexpansion time when a VEL form contains malformed Vel."))

(defun vel-error (form reason)
  "Signal a VEL-ERROR about FORM, for REASON."
  (error 'vel-error :form form :reason reason))

(defun variable-name-p (object)
  "Return true if OBJECT can be the name of a Vel variable."
  (and (symbolp object) object (not (constantp object))))

(defun check-parameters (form parameters)
  "Signal a VEL-ERROR about FORM unless PARAMETERS is a Vel list of distinct symbols that can be variables."
  (unless (and (vel-list-p parameters) (every #'variable-name-p parameters))
    (vel-error form "Parameters must be a list of symbols that can be variables"))
  (unless (= (length parameters) (length (remove-duplicates parameters)))
    (vel-error form "A parameter is named twice")))

(defun check-special-form (form)
  "Signal a VEL-ERROR unless FORM, if it's a special form, has the right shape."
  (let ((size (vel-length form)))
    (case (vel-car form)
      (quote (unless (= size 2) (vel-error form "QUOTE takes exactly one form")))
      (if (unless (<= 3 size 4) (vel-error form "IF takes a test and one or two branches")))
      (begin (unless (>= size 2) (vel-error form "BEGIN needs at least one form")))
      (lambda (unless (>= size 3) (vel-error form "LAMBDA needs parameters and a body"))
        (check-parameters form (vel-nth 1 form)))
      (define (unless (>= size 3) (vel-error form "DEFINE needs a name and a value or a body"))
        (let ((target (vel-nth 1 form)))
          (cond ((vel-list-p target)
                 (when (vel-null target) (vel-error form "DEFINE needs a name"))
                 (unless (variable-name-p (vel-car target)) (vel-error form "DEFINE's name must be a symbol"))
                 (check-parameters form (vel-cdr target)))
                ((not (variable-name-p target)) (vel-error form "DEFINE's name must be a symbol"))
                ((/= size 3) (vel-error form "DEFINE of a variable takes exactly one value"))))))))

(defun defined-names (forms)
  "Return the names that the top-level DEFINE forms among FORMS define."
  (loop for form in forms
        when (and (vel-list-p form) (not (vel-null form)) (eq (vel-car form) 'define))
          collect (let ((target (vel-nth 1 form)))
                    (if (vel-list-p target) (vel-car target) target))))
```

Replace `compile-variable` in `compile.lisp` with:

```lisp
(defun compile-variable (symbol lexicals)
  "Return the Lisp form for the Vel variable SYMBOL, where LEXICALS are the variables bound by
enclosing LAMBDAs; signal a VEL-ERROR if it's neither lexical, nor global, nor being defined."
  (cond ((or (null symbol) (eq symbol t)) symbol)
        ((member symbol lexicals) symbol)
        ((or (member symbol *defining*) (find symbol (aref *global* 0)))
         `(lookup ',symbol *global*))
        (t (vel-error symbol "The variable is neither bound nor defined"))))
```

Replace `compile-vel` in `compile.lisp` with:

```lisp
(defun compile-vel (form lexicals)
  "Return a Lisp form that does what the Vel FORM does, where LEXICALS are the variables bound by
enclosing LAMBDAs; signal a VEL-ERROR if FORM is malformed."
  (cond ((symbolp form) (compile-variable form lexicals))
        ((or (numberp form) (stringp form) (characterp form)) form)
        ((or (not (vel-list-p form)) (vel-null form)) `',form)
        (t (let ((head (vel-car form)))
             (check-special-form form)
             (case head
               (quote `',(vel-nth 1 form))
               (if `(if (vel-false-p ,(compile-vel (vel-nth 1 form) lexicals))
                        ,(if (> (vel-length form) 3) (compile-vel (vel-nth 3 form) lexicals) nil)
                        ,(compile-vel (vel-nth 2 form) lexicals)))
               (begin `(progn ,@(map 'list (lambda (each) (compile-vel each lexicals)) (vel-cdr form))))
               (lambda (compile-lambda (vel-nth 1 form) (vel-slice form 2) lexicals))
               (define (let ((target (vel-nth 1 form)))
                         (if (vel-list-p target)
                             `(define-global ',(vel-car target)
                                             ,(compile-lambda (vel-cdr target) (vel-slice form 2) lexicals))
                             `(define-global ',target ,(compile-vel (vel-nth 2 form) lexicals)))))
               (t `(vel-apply ,(compile-vel head lexicals)
                              (vector ,@(map 'list (lambda (each) (compile-vel each lexicals))
                                             (vel-cdr form))))))))))
```

Replace `vel` in `compile.lisp` with:

```lisp
(defmacro vel (&rest sources)
  "Read each of SOURCES, strings of Vel source, at macroexpansion time, check it, and expand into
Lisp code that does what they do, in turn; the value is the last one's.  Signal a VEL-ERROR if any
is malformed, or uses a variable that's neither bound, nor defined, nor defined by one of SOURCES."
  (let* ((forms (mapcar #'vel-read-from-string sources))
         (*defining* (defined-names forms)))
    `(progn ,@(loop for form in forms collect (compile-vel form '())))))
```

### In the REPL

```lisp
(load "vel.lisp")

(load "compile.lisp")

(reset-vel)

(macroexpand-1 '(vel "(if)"))

(macroexpand-1 '(vel "(lambda (x x) x)"))

(macroexpand-1 '(vel "(lambda (x 2) x)"))

(macroexpand-1 '(vel "(define (half x))"))

(macroexpand-1 '(vel "(define (area r) (* pi r r))"))

(macroexpand-1 '(vel "(define (twice x) (* 2 x))" "(define (quadruple x) (twice (twice y)))"))

(handler-case (macroexpand-1 '(vel "(quote)"))
  (vel-error (condition)
    (list (type-of condition) (vel-print-to-string (vel-error-form condition)))))

(vel "(define (twice x) (* 2 x))" "(define (quadruple x) (twice (twice x)))" "(quadruple 5)")

(vel "(quadruple 6)")
```

### What You Should See

```lisp
* (load "vel.lisp")
T

* (load "compile.lisp")
T

* (reset-vel)
24

* (macroexpand-1 '(vel "(if)"))
;; Error (ERROR): IF takes a test and one or two branches: (IF)

* (macroexpand-1 '(vel "(lambda (x x) x)"))
;; Error (ERROR): A parameter is named twice: (LAMBDA (X X) X)

* (macroexpand-1 '(vel "(lambda (x 2) x)"))
;; Error (ERROR): Parameters must be a list of symbols that can be variables: (LAMBDA (X 2) X)

* (macroexpand-1 '(vel "(define (half x))"))
;; Error (ERROR): DEFINE needs a name and a value or a body: (DEFINE (HALF X))

* (macroexpand-1 '(vel "(define (area r) (* pi r r))"))
;; Error (ERROR): The variable is neither bound nor defined: PI

* (macroexpand-1 '(vel "(define (twice x) (* 2 x))" "(define (quadruple x) (twice (twice y)))"))
;; Error (ERROR): The variable is neither bound nor defined: Y

* (handler-case (macroexpand-1 '(vel "(quote)"))
    (vel-error (condition)
      (list (type-of condition) (vel-print-to-string (vel-error-form condition)))))
(VEL-ERROR "(QUOTE)")

* (vel "(define (twice x) (* 2 x))" "(define (quadruple x) (twice (twice x)))" "(quadruple 5)")
20

* (vel "(quadruple 6)")
24
```

Each malformed form was refused as its `vel` form expanded, with the form at fault printed as Vel: the empty `if`, the repeated parameter, the parameter that's a number, the function with no body, `pi`, which isn't a Vel variable, though it's a Common Lisp constant, and the misspelled `y`.  `twice` is used by `quadruple` before either is defined, which the check allows, because both are defined in the same `vel` form.  The last `vel` form uses `quadruple` alone, which is allowed because it's in the global frame by then.

The check of global names is only as good as the global frame at expansion time.  In a file that's compiled before it's loaded, a `vel` form that uses a name defined by an earlier `vel` form in the same file would be refused, because the earlier form hasn't run yet when the later one expands; putting all the definitions in one `vel` form, or loading the source instead of compiling it, avoids that, and the next exercise does the first.

<ul class="pager">
  <li class="previous"><a href="/book/2-18-14-compiling/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-18-16-program/">Next &raquo;</a><li>
</ul>
