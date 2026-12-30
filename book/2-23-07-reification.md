<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-23-00-reflective/">Reflective Programming</a></li>
  <li class="active">Reification</li>
</ol>

## Exercise 2.23.7

# Reification


To *reify* something is to make it into a thing, an object a program can hold.  The interpreter already holds three things a program would need to reflect on its own evaluation: the expression being evaluated, the environment it's evaluated in, and the continuation waiting for its value.  A *reflective procedure* is one that, when it's called, receives those three, reified, instead of its arguments' values.

The little Lisp writes one with `reflective`, a special form like `lambda` but with exactly three parameters: the *operands*, the call's arguments as unevaluated expressions; the *environment* of the call, as an `env` structure; and the *continuation* of the call, wrapped as in Exercise 2.23.6.  When the interpreter evaluates an application and finds a reflective procedure as the operator, it doesn't evaluate the operands at all.  It runs the reflective procedure's body with the three bound, and the program the call was part of is suspended: it continues only if the body decides it should.

What happens if the body just returns a value, without calling the continuation?  In 3-Lisp, the body runs as part of the interpreter, one level up, so its value goes to the interpreter's own continuation, not the program's.  Here, for now, the level's continuation reports the value and ends the run; Exercise 2.23.11 moves the body up a level properly.  The body doesn't see the variables around the definition of the reflective procedure, only its three parameters and the globals: it belongs to the interpreter's side of things, not the program's.

Add to the end of `tower.lisp`:

```lisp
(defstruct (reflective (:print-function (lambda (reflective stream depth)
                                          (declare (ignore depth))
                                          (format stream "#<REFLECTIVE ~S>" (reflective-params reflective)))))
  "A reflective procedure: its three parameters, for the operands, the environment and the
continuation, and its body."
  params body)

(defun apply-reflective (operator operands env k)
  "Run the body of the reflective procedure OPERATOR with its parameters bound to OPERANDS, ENV and
K, reified; a value its body returns goes to the continuation of ENV's level."
  (let ((level (env-level env)))
    (evaluate-body (reflective-body operator)
                   (extend (make-env :level level) (reflective-params operator)
                           (list operands env (make-continuation :k k)))
                   (level-continuation level))))
```

Replace `evaluate` in `tower.lisp` with:

```lisp
(defun evaluate (expr env k)
  "Evaluate EXPR in ENV, and call K with its value."
  (tick)
  (cond ((self-evaluating-p expr) (funcall k expr))
        ((symbolp expr) (funcall k (lookup expr env)))
        (t (case (first expr)
             (quote (funcall k (second expr)))
             (if (evaluate (second expr) env
                           (lambda (test)
                             (evaluate (if test (third expr) (fourth expr)) env k))))
             (lambda (funcall k (make-procedure :params (second expr) :body (cddr expr) :env env)))
             (reflective (funcall k (make-reflective :params (second expr) :body (cddr expr))))
             (begin (evaluate-body (rest expr) env k))
             (define (evaluate (third expr) env
                               (lambda (value)
                                 (setf (gethash (second expr) (level-globals (env-level env))) value)
                                 (funcall k (second expr)))))
             (set! (evaluate (third expr) env
                             (lambda (value)
                               (funcall k (set-variable (second expr) value env)))))
             (t (evaluate (first expr) env
                          (lambda (operator)
                            (if (reflective-p operator)
                                (apply-reflective operator (rest expr) env k)
                                (evaluate-list (rest expr) env
                                               (lambda (args)
                                                 (apply-procedure operator args env k)))))))))))
```

### In the REPL

```lisp
(load "tower.lisp")

(run '(define look (reflective (operands env k) (list :operands operands :env env :k k))))

(run '(list 'before (look (+ 1 2) jane) 'after))

(run '((lambda (drink glass) (look drink)) 'gin 'tumbler))

(run '(define drinks 0))

(run '(look (set! drinks (+ drinks 1))))

(run 'drinks)
```

### What You Should See

```lisp
* (load "tower.lisp")
T

* (run '(define look (reflective (operands env k) (list :operands operands :env env :k k))))
LOOK

* (run '(list 'before (look (+ 1 2) jane) 'after))
;; level 0: (:OPERANDS ((+ 1 2) JANE) :ENV #<ENV, 0 frames, at level 0> :K #<CONTINUATION>)
(:OPERANDS ((+ 1 2) JANE) :ENV #<ENV, 0 frames, at level 0> :K #<CONTINUATION>)

* (run '((lambda (drink glass) (look drink)) 'gin 'tumbler))
;; level 0: (:OPERANDS (DRINK) :ENV #<ENV, 1 frame, at level 0> :K #<CONTINUATION>)
(:OPERANDS (DRINK) :ENV #<ENV, 1 frame, at level 0> :K #<CONTINUATION>)

* (run '(define drinks 0))
DRINKS

* (run '(look (set! drinks (+ drinks 1))))
;; level 0: (:OPERANDS ((SET! DRINKS (+ DRINKS 1))) :ENV #<ENV, 0 frames, at level 0> :K #<CONTINUATION>)
(:OPERANDS ((SET! DRINKS (+ DRINKS 1))) :ENV #<ENV, 0 frames, at level 0> :K
 #<CONTINUATION>)

* (run 'drinks)
0
```

`look` received its operands as expressions, `(+ 1 2)` and `jane`, and neither was evaluated, which is why `jane`, bound to nothing, caused no error.  It also received the environment of the call, with no frames at the top level and one inside the procedure, and the continuation that was waiting for its value.

Its body returned a list, and the list went to level 0's continuation, which reported it; the program around the call never continued, so `before` and `after` were never put in a list.  The `set!` given to `look` was never evaluated either, and `drinks` is still 0: a reflective procedure decides whether, when and where its operands are evaluated, which no ordinary procedure can.

That's reification without reflection: the program's state handed to code that can examine it, with no way back yet.  The next exercise adds the way back.

<ul class="pager">
  <li class="previous"><a href="/book/2-23-06-call-cc/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-23-08-reflection/">Next &raquo;</a><li>
</ul>
