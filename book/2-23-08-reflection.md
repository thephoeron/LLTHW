<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-23-00-reflective/">Reflective Programming</a></li>
  <li class="active">Reflection</li>
</ol>

## Exercise 2.23.8

# Reflection


A reflective procedure goes back to the program it came from by calling the continuation it was given, with a value; that's *reflection*, the inverse of reification.  The value can be anything: an operand left unevaluated, as quotation does, or an operand's value, worked out by evaluating it.

Evaluating an operand needs one more primitive, `eval`, which takes an expression and an environment, both as the little Lisp sees them, and evaluates the one in the other.  Given the environment a reflective procedure received, `eval` sees the variables of the call, local ones included, which is exactly what Common Lisp's `eval` couldn't do in Exercise 2.23.2.  It's a control primitive, continuing with the continuation of its own call, so its value comes back to the reflective procedure's body, which then decides what to give the program.

Add to the end of `tower.lisp`:

```lisp
(push (cons 'eval (make-control :function (lambda (args env k)
                                             (declare (ignore env))
                                             (evaluate (first args) (second args) k))))
      *primitives*)
```

### In the REPL

```lisp
(load "tower.lisp")

(run '(define quote-it (reflective (operands env k) (k (first operands)))))

(run '(list 'served (quote-it (+ 1 2))))

(run '(define value-of (reflective (operands env k) (k (eval (first operands) env)))))

(run '((lambda (drink) (list 'served (value-of drink))) 'gin))

(run '(define twice (reflective (operands env k) (k (+ (eval (first operands) env) (eval (first operands) env))))))

(run '(define rounds 0))

(run '(twice (begin (set! rounds (+ rounds 1)) rounds)))

(run 'rounds)

(run '(define in-the-other-bar (reflective (operands env k) (k (eval (first operands) (eval (second operands) env))))))

(run '(define bar ((lambda (drink) ((reflective (operands env k) (k env)))) 'bitters)))

(run '((lambda (drink) (list drink (in-the-other-bar drink bar))) 'gin))
```

### What You Should See

```lisp
* (load "tower.lisp")
T

* (run '(define quote-it (reflective (operands env k) (k (first operands)))))
QUOTE-IT

* (run '(list 'served (quote-it (+ 1 2))))
(SERVED (+ 1 2))

* (run '(define value-of (reflective (operands env k) (k (eval (first operands) env)))))
VALUE-OF

* (run '((lambda (drink) (list 'served (value-of drink))) 'gin))
(SERVED GIN)

* (run '(define twice (reflective (operands env k) (k (+ (eval (first operands) env) (eval (first operands) env))))))
TWICE

* (run '(define rounds 0))
ROUNDS

* (run '(twice (begin (set! rounds (+ rounds 1)) rounds)))
3

* (run 'rounds)
2

* (run '(define in-the-other-bar (reflective (operands env k) (k (eval (first operands) (eval (second operands) env))))))
IN-THE-OTHER-BAR

* (run '(define bar ((lambda (drink) ((reflective (operands env k) (k env)))) 'bitters)))
BAR

* (run '((lambda (drink) (list drink (in-the-other-bar drink bar))) 'gin))
(GIN BITTERS)
```

`quote-it` handed its operand back unevaluated, which is `quote` written in the little Lisp itself.  `value-of` evaluated its operand in the environment of the call, and found the local variable `drink`; Common Lisp's `eval`, given the same expression, would have failed.  `twice` evaluated its operand twice, side effects and all, so `rounds` went up by two and the sum was 1 plus 2.

The last three forms pass environments around as values.  `bar` holds an environment captured inside a procedure where `drink` was `bitters`, by a reflective procedure, written in place, that handed back its own `env`; `in-the-other-bar` evaluated an expression in that stored environment instead of its own, so the same name, in the same expression, meant `gin` in one place and `bitters` in the other.  An environment had outlived the call that made it, just as a continuation did in Exercise 2.23.6.

Reification and reflection, together, are what 3-Lisp called *procedural reflection*: a program can step outside itself, into the interpreter's point of view, examine its own expressions, environment and continuation as data, and step back in with whatever it decides.  The next exercise uses that to add special forms to the little Lisp, written in the little Lisp.

<ul class="pager">
  <li class="previous"><a href="/book/2-23-07-reification/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-23-09-special-forms/">Next &raquo;</a><li>
</ul>
