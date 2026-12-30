<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-23-00-reflective/">Reflective Programming</a></li>
  <li class="active">Collapsing the Tower</li>
</ol>

## Exercise 2.23.16

# Collapsing the Tower


An interpreter does two kinds of work every time it evaluates an expression: working out what kind of expression it is and where its variables are, which depends only on the program, and doing what the expression says, which depends on the data.  A *compiler* does the first kind once, before the program runs, and leaves only the second.  Compiling a level of the tower *collapses* it: the program no longer pays for being interpreted, because the interpretation has been done in advance.

This compiler turns an expression of the little Lisp into a Common Lisp closure, a function of the run-time frames, which are vectors here, since the compiler knows each variable's position.  A variable reference becomes a closure that fetches from a known frame and index, or from level 0's globals; an `if` becomes a closure that calls one of two closures already made; a `lambda` becomes a Common Lisp function, which the interpreter can call like any primitive.  Yoshihiko Futamura observed in 1971 that specializing an interpreter to a fixed program is compiling it, and this compiler is that specialization done by hand, the first of the *Futamura projections*.

Reflection limits what can be collapsed.  A reflective procedure needs the operands as expressions, the environment as an object it can pass to `eval`, and the continuation as a value, and a compiled program has none of those at run time: compiling them away is exactly what makes it fast.  So the compiler refuses `reflective`, `call/cc` and `eval`, and a level a program might reflect on has to stay interpreted.  Nada Amin and Tiark Rompf's 2018 paper, "Collapsing Towers of Interpreters", made the trade-off precise, collapsing every level that isn't reflected on into one compiled program.

Create `collapse.lisp`:

```lisp
;;;; collapse.lisp --- compiling the little Lisp to Common Lisp closures

(defun compile-variable (name scope)
  "Return a function of the frames that fetches NAME, using SCOPE, a list of parameter lists,
to find it at compile time; a name in no parameter list is a global of level 0."
  (loop for params in scope
        for depth from 0
        for index = (position name params)
        when index
          do (return-from compile-variable
               (lambda (frames) (svref (nth depth frames) index))))
  (let ((globals (level-globals (tower-level 0))))
    (lambda (frames)
      (declare (ignore frames))
      (multiple-value-bind (value found) (gethash name globals)
        (if found value (error "The variable ~S is unbound at level 0." name))))))

(defun compile-body (exprs scope)
  "Return a function of the frames that runs the compiled EXPRS in turn, returning the last value."
  (let ((compiled (mapcar (lambda (expr) (compile-expr expr scope)) exprs)))
    (lambda (frames)
      (let ((value nil))
        (dolist (code compiled value)
          (setf value (funcall code frames)))))))

(defun compile-expr (expr scope)
  "Compile EXPR, of the little Lisp, to a Common Lisp function of the frames, with SCOPE the
parameter lists around it; signal an error for what can't be compiled."
  (cond ((self-evaluating-p expr) (lambda (frames) (declare (ignore frames)) expr))
        ((symbolp expr) (compile-variable expr scope))
        (t (case (first expr)
             (quote (let ((datum (second expr)))
                      (lambda (frames) (declare (ignore frames)) datum)))
             (if (let ((test (compile-expr (second expr) scope))
                       (then (compile-expr (third expr) scope))
                       (else (compile-expr (fourth expr) scope)))
                   (lambda (frames)
                     (if (funcall test frames) (funcall then frames) (funcall else frames)))))
             (lambda (let ((body (compile-body (cddr expr) (cons (second expr) scope)))
                           (arity (length (second expr))))
                       (lambda (frames)
                         (lambda (&rest args)
                           (unless (= (length args) arity)
                             (error "~D arguments for ~D parameters." (length args) arity))
                           (funcall body (cons (coerce args 'simple-vector) frames))))))
             (begin (compile-body (rest expr) scope))
             (define (let ((name (second expr))
                           (value (compile-expr (third expr) scope))
                           (globals (level-globals (tower-level 0))))
                       (lambda (frames)
                         (setf (gethash name globals) (funcall value frames))
                         name)))
             ((reflective call/cc eval set-lookup! current-level)
              (error "~S can't be compiled: it needs the interpreter, or the level above, at run time."
                     (first expr)))
             (t (let ((operator (compile-expr (first expr) scope))
                      (operands (mapcar (lambda (operand) (compile-expr operand scope)) (rest expr))))
                  (lambda (frames)
                    (let ((function (funcall operator frames))
                          (args (mapcar (lambda (operand) (funcall operand frames)) operands)))
                      (if (functionp function)
                          (apply function args)
                          (apply-procedure function args (make-env :level (tower-level 0)) #'identity))))))))))

(defun collapse (expr)
  "Compile EXPR and run it at level 0, returning its value."
  (funcall (compile-expr expr '()) '()))
```

### In the REPL

```lisp
(load "tower.lisp")

(load "meta.lisp")

(load "collapse.lisp")

(defun seconds (thunk)
  "Call THUNK, and return how many seconds it took."
  (let ((start (get-internal-real-time)))
    (funcall thunk)
    (/ (- (get-internal-real-time) start) (float internal-time-units-per-second))))

(defparameter *fib* '(define fib (lambda (n) (if (< n 2) n (+ (fib (- n 1)) (fib (- n 2)))))))

(reset-tower)

(run *fib*)

(defparameter *interpreted* (seconds (lambda () (run '(fib 24)))))

(collapse *fib*)

(collapse '(fib 24))

(defparameter *collapsed* (seconds (lambda () (collapse '(fib 24)))))

(values (round *interpreted* *collapsed*))

(reset-tower)

(length (mapcar #'run *meta*))

(run '(mc-eval (quote (define fib (lambda (n) (if (< n 2) n (+ (fib (- n 1)) (fib (- n 2))))))) nil))

(defparameter *meta-interpreted* (seconds (lambda () (run '(mc-eval '(fib 18) nil)))))

(reset-tower)

(length (mapcar #'collapse *meta*))

(collapse '(mc-eval (quote (define fib (lambda (n) (if (< n 2) n (+ (fib (- n 1)) (fib (- n 2))))))) nil))

(collapse '(mc-eval '(fib 18) nil))

(defparameter *meta-collapsed* (seconds (lambda () (collapse '(mc-eval '(fib 18) nil)))))

(values (round *meta-interpreted* *meta-collapsed*))

(collapse '((reflective (operands env k) (k 1))))
```

### What You Should See

```lisp
* (load "tower.lisp")
T

* (load "meta.lisp")
T

* (load "collapse.lisp")
T

* (defun seconds (thunk)
    "Call THUNK, and return how many seconds it took."
    (let ((start (get-internal-real-time)))
      (funcall thunk)
      (/ (- (get-internal-real-time) start) (float internal-time-units-per-second))))
SECONDS

* (defparameter *fib* '(define fib (lambda (n) (if (< n 2) n (+ (fib (- n 1)) (fib (- n 2)))))))
*FIB*

* (reset-tower)
#()

* (run *fib*)
FIB

* (defparameter *interpreted* (seconds (lambda () (run '(fib 24)))))
*INTERPRETED*

* (collapse *fib*)
FIB

* (collapse '(fib 24))
46368

* (defparameter *collapsed* (seconds (lambda () (collapse '(fib 24)))))
*COLLAPSED*

* (values (round *interpreted* *collapsed*))
4

* (reset-tower)
#()

* (length (mapcar #'run *meta*))
9

* (run '(mc-eval (quote (define fib (lambda (n) (if (< n 2) n (+ (fib (- n 1)) (fib (- n 2))))))) nil))
FIB

* (defparameter *meta-interpreted* (seconds (lambda () (run '(mc-eval '(fib 18) nil)))))
*META-INTERPRETED*

* (reset-tower)
#()

* (length (mapcar #'collapse *meta*))
9

* (collapse '(mc-eval (quote (define fib (lambda (n) (if (< n 2) n (+ (fib (- n 1)) (fib (- n 2))))))) nil))
FIB

* (collapse '(mc-eval '(fib 18) nil))
2584

* (defparameter *meta-collapsed* (seconds (lambda () (collapse '(mc-eval '(fib 18) nil)))))
*META-COLLAPSED*

* (values (round *meta-interpreted* *meta-collapsed*))
4

* (collapse '((reflective (operands env k) (k 1))))
;; Error (SIMPLE-ERROR): REFLECTIVE can't be compiled: it needs the interpreter, or the level above, at run time.
```

Compiled, `fib` computed the same number a few times as fast as `evaluate` interpreting it; the ratio depends on the machine, and on how long each run took, which is short enough that a second run can give a different ratio.  It's smaller than the step counts of the last exercise might suggest, because this compiler is simple: every call still makes a list of arguments and applies a Common Lisp function to it, so what's gone is the interpreter's dispatching on expressions, searching alists and making continuations, not the cost of calling.

The second comparison collapsed a level of the tower in the middle.  The meta-circular interpreter, compiled, ran `fib` several times as fast as the meta-circular interpreter run by `evaluate`: one level of interpretation was gone, while `fib` itself was still interpreted, by `mc-eval`, now compiled.  Compiling `mc-eval` couldn't go further than that, since the program it runs is data to it, given at run time.  Going further is the second Futamura projection: specializing a specializer to the interpreter, which yields a compiler for the language the interpreter runs.

The reflective procedure couldn't be compiled at all.  That's the price, and also the design choice reflective languages make: Black, a reflective Lisp from 1996, ran each level's interpreter directly, as compiled code, until a program changed it, and only then interpreted that level.  Common Lisp makes the opposite choice, compiling everything and giving programs no reflective access to evaluation, which is why Exercise 2.23.2's `eval` couldn't see local variables.

<ul class="pager">
  <li class="previous"><a href="/book/2-23-15-meta/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-23-17-halting/">Next &raquo;</a><li>
</ul>
