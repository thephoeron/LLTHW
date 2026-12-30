<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-23-00-reflective/">Reflective Programming</a></li>
  <li class="active">A Small Lisp</li>
</ol>

## Exercise 2.23.3

# A Small Lisp


An interpreter for a Lisp, written in Lisp, is called a *meta-circular* interpreter when it's written in the language it interprets, and the idea is as old as Lisp: John McCarthy's 1960 paper defined Lisp with an `eval` written in Lisp.  This chapter's interpreter is for a *little Lisp*, smaller than Common Lisp, with one namespace for functions and variables, like Scheme's, and it starts with only what's needed to write functions and call them: constants, variables, `quote`, `if`, `lambda` and application.

The interpreter is a function of two arguments, an expression and an *environment*, which records the variables in scope.  Here the environment is a list of *frames*, one for each `lambda` entered, each an alist of names and values, innermost first.  A `lambda` expression evaluates to a *procedure*, a structure holding its parameters, its body, and the environment it was made in, which is what makes procedures closures: applying one extends that environment, not the caller's, with a frame binding its parameters to the arguments.

Programs in the little Lisp are written with Common Lisp's reader, so they're lists of Common Lisp symbols, and `quote`, `if` and `lambda` are Common Lisp's own symbols, used here as the little Lisp's special forms.  `nil` is both the empty list and false, as in Common Lisp.

Create `small.lisp`:

```lisp
;;;; small.lisp --- an interpreter for a little Lisp, in direct style

(defstruct (procedure (:print-function (lambda (procedure stream depth)
                                         (declare (ignore depth))
                                         (format stream "#<PROCEDURE ~S>" (procedure-params procedure)))))
  "A procedure of the little Lisp: its parameters, its body, and the environment it was made in."
  params body env)

(defun self-evaluating-p (expr)
  "Return true if EXPR evaluates to itself: NIL, T, a keyword, or anything but a symbol or a list."
  (or (null expr) (eq expr t) (keywordp expr) (not (or (symbolp expr) (consp expr)))))

(defun lookup (name env)
  "Return the value of NAME in ENV, a list of frames, signalling an error if it isn't bound."
  (dolist (frame env (error "The variable ~S is unbound." name))
    (let ((binding (assoc name frame)))
      (when binding
        (return (cdr binding))))))

(defun extend (env params args)
  "Return ENV with a new frame binding PARAMS to ARGS."
  (unless (= (length params) (length args))
    (error "~D arguments for the parameters ~S." (length args) params))
  (cons (mapcar #'cons params args) env))

(defun evaluate (expr env)
  "Return the value of EXPR, of the little Lisp, in ENV."
  (cond ((self-evaluating-p expr) expr)
        ((symbolp expr) (lookup expr env))
        (t (case (first expr)
             (quote (second expr))
             (if (if (evaluate (second expr) env)
                     (evaluate (third expr) env)
                     (evaluate (fourth expr) env)))
             (lambda (make-procedure :params (second expr) :body (third expr) :env env))
             (t (apply-procedure (evaluate (first expr) env)
                                 (mapcar (lambda (operand) (evaluate operand env)) (rest expr))))))))

(defun apply-procedure (operator args)
  "Apply OPERATOR, a procedure of the little Lisp or a Common Lisp function, to ARGS."
  (typecase operator
    (procedure (evaluate (procedure-body operator)
                         (extend (procedure-env operator) (procedure-params operator) args)))
    (function (apply operator args))
    (t (error "~S isn't a procedure." operator))))
```

### In the REPL

```lisp
(load "small.lisp")

(evaluate 42 '())

(evaluate ''(gin and bitters) '())

(evaluate '((lambda (x) (if x 'served 'refused)) t) '())

(evaluate '(((lambda (x) (lambda (y) (list x y))) 'jane) 'bartender) (list (list (cons 'list #'list))))

(evaluate '(lambda (drink) drink) '())

(evaluate 'zombie '())
```

### What You Should See

```lisp
* (load "small.lisp")
T

* (evaluate 42 '())
42

* (evaluate ''(gin and bitters) '())
(GIN AND BITTERS)

* (evaluate '((lambda (x) (if x 'served 'refused)) t) '())
SERVED

* (evaluate '(((lambda (x) (lambda (y) (list x y))) 'jane) 'bartender) (list (list (cons 'list #'list))))
(JANE BARTENDER)

* (evaluate '(lambda (drink) drink) '())
#<PROCEDURE (DRINK)>

* (evaluate 'zombie '())
;; Error (SIMPLE-ERROR): The variable ZOMBIE is unbound.
```

Each special form did what it does in Common Lisp, and the procedure made by the outer `lambda` remembered `x` after the call that bound it had returned: the inner procedure's environment held the frame binding `x` to `jane`.  The fourth form passed an environment with `list` in it, bound to Common Lisp's own function, which `apply-procedure` calls directly; that's how the little Lisp will borrow its primitives.

A `lambda` here has exactly one expression in its body, and there's no way to define anything except by passing an environment in.  The next exercise adds a global environment, primitives, and `define`.

The interpreter is about thirty lines, and it's written in a style of Lisp the little Lisp could almost run itself.  That's the point of the meta-circular interpreter: the language is defined by a program in the language, and the definition is short enough to read, and to change, which is what reflection will need.

<ul class="pager">
  <li class="previous"><a href="/book/2-23-02-code-as-data/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-23-04-primitives/">Next &raquo;</a><li>
</ul>
