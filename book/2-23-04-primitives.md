<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-23-00-reflective/">Reflective Programming</a></li>
  <li class="active">Primitives and Definitions</li>
</ol>

## Exercise 2.23.4

# Primitives and Definitions


A real program needs arithmetic, lists and comparisons, and it needs to name its procedures so they can call themselves.  The little Lisp gets the first by borrowing: a *global environment*, a hash table of names and values, starts with *primitives*, names bound to Common Lisp's own functions, which `apply-procedure` already knows how to call.  It gets the second with `define`, a special form that evaluates an expression and binds a global name to its value.

Recursion comes free once names are global.  A procedure defined as `fact` refers to `fact` in its body, and by the time the body runs, the name is bound, because `define` bound it before anything called it.  Local variables are still looked up first, in the frames, so a parameter can shadow a global.

Add to the end of `small.lisp`:

```lisp
(defparameter *globals*
  (let ((globals (make-hash-table)))
    (loop for name in '(+ - * / = < > eq cons first second third rest list null not)
          do (setf (gethash name globals) (fdefinition name)))
    globals)
  "The global environment of the little Lisp: names and their values, starting with the primitives.")

(defun run (expr)
  "Evaluate EXPR, of the little Lisp, in the global environment."
  (evaluate expr '()))
```

Replace `lookup` in `small.lisp` with:

```lisp
(defun lookup (name env)
  "Return the value of NAME in ENV, a list of frames, or in the global environment, signalling an
error if it's bound in neither."
  (dolist (frame env)
    (let ((binding (assoc name frame)))
      (when binding
        (return-from lookup (cdr binding)))))
  (multiple-value-bind (value found) (gethash name *globals*)
    (if found
        value
        (error "The variable ~S is unbound." name))))
```

Replace `evaluate` in `small.lisp` with:

```lisp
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
             (define (setf (gethash (second expr) *globals*) (evaluate (third expr) env))
                     (second expr))
             (t (apply-procedure (evaluate (first expr) env)
                                 (mapcar (lambda (operand) (evaluate operand env)) (rest expr))))))))
```

### In the REPL

```lisp
(load "small.lisp")

(run '(define fact (lambda (n) (if (= n 0) 1 (* n (fact (- n 1)))))))

(run '(fact 10))

(run '(define tab (lambda (drinks) (if (null drinks) 0 (+ (first drinks) (tab (rest drinks)))))))

(run '(tab (list 3 4 5)))

(run '((lambda (list) (first list)) '(shadowed by a parameter)))

(run '(fact 'ten))
```

### What You Should See

```lisp
* (load "small.lisp")
T

* (run '(define fact (lambda (n) (if (= n 0) 1 (* n (fact (- n 1)))))))
FACT

* (run '(fact 10))
3628800

* (run '(define tab (lambda (drinks) (if (null drinks) 0 (+ (first drinks) (tab (rest drinks)))))))
TAB

* (run '(tab (list 3 4 5)))
12

* (run '((lambda (list) (first list)) '(shadowed by a parameter)))
SHADOWED

* (run '(fact 'ten))
;; Error (TYPE-ERROR): The value TEN is not of type NUMBER
```

`define` returned the name it bound, and `fact` called itself through the global environment.  The parameter named `list` shadowed the primitive inside its procedure, since frames are searched before the globals.

The last form failed inside Common Lisp's own `=`, given a symbol, and the error is Common Lisp's, not the little Lisp's: a primitive is a borrowed function, and it reports errors the way Common Lisp does.  The little Lisp is only as careful as the functions it borrows, and every interpreter in this chapter shares that.

This interpreter is complete enough to write real programs in, and there's nothing in it a program could reflect on: the environment is a Common Lisp list passed between Common Lisp functions, and what happens to a value after `evaluate` returns it is decided by the Common Lisp stack.  To hand that over, the interpreter first has to make it explicit, which is the next exercise.

<ul class="pager">
  <li class="previous"><a href="/book/2-23-03-small-lisp/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-23-05-cps/">Next &raquo;</a><li>
</ul>
