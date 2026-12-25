<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-19-00-data-parallel-lisps/">Data-Parallel Lisps</a></li>
  <li class="active">Checking Parallel Expressions</li>
</ol>

## Exercise 2.19.16

# Checking Parallel Expressions


`parallel` compiles an expression into code that runs in every processor at once, so the expression has to be something every processor can do on its own: built from elementwise operators, on its own values, constants and its address.  The macro can check that at expansion time, and refuse:

* a list of pvars that isn't a list of distinct symbols;
* an operator that isn't one of the machine's elementwise operators, such as `print`, which has side effects, or `reduce`, which isn't elementwise, or a user's function, whose definition the macro can't see;
* a `lambda`, `function` or `quote` form, which isn't an elementwise value;
* a symbol that's neither one of the named pvars, nor `address`, nor a constant, which is usually a pvar the list forgot to name, and would otherwise be read as the same global value in every processor, silently.

The operators allowed are a table of their own: the arithmetic and comparisons of Exercise 2.19.4, written as Common Lisp's own operators, with `if`, `and`, `or`, `not`, `floor` and `sqrt`.  A pvar named in the list but not used gets a warning, as in the earlier chapters' languages.  The errors are of a condition type of their own, `parallel-error`.

Add to the end of `parallel.lisp`:

```lisp
(defparameter *parallel-operators*
  '(+ - * / mod rem floor ceiling round truncate max min abs sqrt expt
    = /= < > <= >= evenp oddp zerop plusp minusp eql not and or if)
  "The operators a PARALLEL expression may use: the ones every processor can apply to its own values.")

(define-condition parallel-error (error)
  ((part :initarg :part :reader parallel-error-part :documentation "The part of the expression at fault.")
   (reason :initarg :reason :reader parallel-error-reason :documentation "What is wrong with it."))
  (:report (lambda (condition stream)
             (format stream "~A: ~S" (parallel-error-reason condition) (parallel-error-part condition))))
  (:documentation "Signalled at macroexpansion time when a PARALLEL form isn't a parallel expression."))

(defun parallel-error (part reason)
  "Signal a PARALLEL-ERROR about PART, for REASON."
  (error 'parallel-error :part part :reason reason))

(defun check-parallel (expression pvars)
  "Signal a PARALLEL-ERROR unless EXPRESSION is a parallel expression over PVARS."
  (cond ((member expression pvars))
        ((eq expression 'address))
        ((symbolp expression)
         (unless (constantp expression)
           (parallel-error expression "The symbol is neither a named pvar, nor ADDRESS, nor a constant")))
        ((atom expression))
        ((member (first expression) '(lambda function quote))
         (parallel-error expression "The form isn't an elementwise value"))
        ((not (member (first expression) *parallel-operators*))
         (parallel-error expression "The operator isn't one every processor can apply on its own"))
        (t (dolist (argument (rest expression))
             (check-parallel argument pvars)))))
```

Replace `parallel` in `parallel.lisp` with:

```lisp
(defmacro parallel (pvars expression)
  "Return a pvar of EXPRESSION, evaluated in every active processor in one step, with each of PVARS,
the names of variables holding pvars, standing for the processor's own value, and ADDRESS for its
address; signal a PARALLEL-ERROR if EXPRESSION isn't a parallel expression over PVARS."
  (unless (and (listp pvars) (every #'symbolp pvars) (= (length pvars) (length (remove-duplicates pvars))))
    (parallel-error pvars "The pvars must be a list of distinct symbols"))
  (check-parallel expression pvars)
  (dolist (pvar pvars)
    (unless (occurs-in-p pvar expression)
      (warn "The pvar ~S isn't used in the expression." pvar)))
  (let* ((variables (mapcar (lambda (pvar) (cons pvar (gensym (symbol-name pvar)))) pvars))
         (index (gensym "PROCESSOR"))
         (result (gensym "RESULT")))
    `(let (,@(mapcar (lambda (pair) `(,(cdr pair) (pvar-values ,(car pair)))) variables)
           (,result (make-pvar)))
       (incf *steps*)
       (dotimes (,index *processors* ,result)
         (when (active-p ,index)
           (setf (svref (pvar-values ,result) ,index)
                 ,(compile-parallel expression variables index)))))))
```

Add to the end of `parallel.lisp`:

```lisp
(defun occurs-in-p (symbol form)
  "Return true if SYMBOL occurs anywhere in FORM."
  (or (eq symbol form)
      (and (consp form) (or (occurs-in-p symbol (car form)) (occurs-in-p symbol (cdr form))))))
```

### In the REPL

```lisp
(load "para.lisp")

(load "parallel.lisp")

(boot 8)

(defparameter *x* (self-address!!))

(defparameter *y* (!! 10))

(macroexpand-1 '(parallel (*x*) (+ *x* *y*)))

(macroexpand-1 '(parallel (*x*) (print *x*)))

(macroexpand-1 '(parallel (*x*) (reduce #'+ *x*)))

(macroexpand-1 '(parallel (*x* *x*) (+ *x* 1)))

(handler-case (macroexpand-1 '(parallel (*x* *y*) (* *x* 2)))
  (warning (condition) (princ-to-string condition)))

(handler-case (macroexpand-1 '(parallel (*x*) (+ *x* *y*)))
  (parallel-error (condition) (list (type-of condition) (parallel-error-part condition))))

(ppp (parallel (*x* *y*) (+ *x* *y* pi)))
```

### What You Should See

```lisp
* (load "para.lisp")
T

* (load "parallel.lisp")
T

* (boot 8)
8

* (defparameter *x* (self-address!!))
*X*

* (defparameter *y* (!! 10))
*Y*

* (macroexpand-1 '(parallel (*x*) (+ *x* *y*)))
;; Error (ERROR): The symbol is neither a named pvar, nor ADDRESS, nor a constant: *Y*

* (macroexpand-1 '(parallel (*x*) (print *x*)))
;; Error (ERROR): The operator isn't one every processor can apply on its own: (PRINT *X*)

* (macroexpand-1 '(parallel (*x*) (reduce #'+ *x*)))
;; Error (ERROR): The operator isn't one every processor can apply on its own: (REDUCE #'+ *X*)

* (macroexpand-1 '(parallel (*x* *x*) (+ *x* 1)))
;; Error (ERROR): The pvars must be a list of distinct symbols: (*X* *X*)

* (handler-case (macroexpand-1 '(parallel (*x* *y*) (* *x* 2)))
    (warning (condition) (princ-to-string condition)))
"The pvar *Y* isn't used in the expression."

* (handler-case (macroexpand-1 '(parallel (*x*) (+ *x* *y*)))
    (parallel-error (condition) (list (type-of condition) (parallel-error-part condition))))
(PARALLEL-ERROR *Y*)

* (ppp (parallel (*x* *y*) (+ *x* *y* pi)))
13.141592653589793d0 14.141592653589793d0 15.141592653589793d0 16.141592653589793d0 17.141592653589793d0 18.141592653589793d0 19.141592653589793d0 20.141592653589793d0
```

Each expression that isn't a parallel one was refused as the form expanded: `*y*` because the list didn't name it, though it holds a pvar, `print` because it isn't an elementwise operator, `reduce` likewise, and the list with `*x*` twice.  The unused `*y*` drew a warning, and the error object says which part was at fault.  The last expression names both pvars and uses `pi`, a constant, which every processor can use as it is.

The `#'+` in the `reduce` example was never looked at: the check stopped at `reduce`, the operator, which is enough.  `occurs-in-p` is added after the macro that uses it, which is fine for a function, since the macro calls it only when it expands a form, by which time the whole file is loaded; a variable used that way would have had to come first.

<ul class="pager">
  <li class="previous"><a href="/book/2-19-15-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-19-17-sorting/">Next &raquo;</a><li>
</ul>
