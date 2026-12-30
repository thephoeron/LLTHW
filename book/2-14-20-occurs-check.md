<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-14-00-logic-programming/">Logic Programming</a></li>
  <li class="active">The Occurs Check</li>
</ol>

## Extra Credit Exercise 2.14.20

# The Occurs Check


The occurs check in Exercise 2.14.10's `unify-variable` costs time: before binding a variable, it walks the whole term looking for the variable.  Most Prolog systems leave it out, for speed, because it's rarely needed, and when it is needed, its absence produces something strange: a *circular term*, a variable bound to a term that contains itself, such as `?x` bound to `(succ ?x)`, which stands for an infinitely deep `(succ (succ (succ ...)))`.

This exercise defines a unifier without the check, in the REPL, by redefining `occurs-p` to return false, and shows the result with `*print-circle*`, which prints shared and circular structure with labels instead of for ever.

### In the REPL

```lisp
(load "prolog.lisp")

(unify '?x '(succ ?x))

(defun occurs-p (variable term bindings)
  "Return false: this unifier skips the occurs check."
  (declare (ignore variable term bindings))
  nil)

(defparameter *bindings* (unify '?x '(succ ?x)))

*bindings*

(defun resolve-once (term bindings)
  "Replace each bound variable in TERM by its binding, once, without following the result."
  (cond ((and (variable-p term) (binding-of term bindings)) (cdr (binding-of term bindings)))
        ((consp term) (cons (resolve-once (car term) bindings) (resolve-once (cdr term) bindings)))
        (t term)))

(resolve-once (resolve-once '?x *bindings*) *bindings*)

(defparameter *circular* (list 'succ nil))

(progn (setf (second *circular*) *circular*)
       (eq (second *circular*) *circular*))

(let ((*print-circle* t))
  (prin1-to-string *circular*))
```

### What You Should See

```lisp
* (load "prolog.lisp")
T

* (unify '?x '(succ ?x))
:FAIL

* (defun occurs-p (variable term bindings)
    "Return false: this unifier skips the occurs check."
    (declare (ignore variable term bindings))
    nil)
OCCURS-P

* (defparameter *bindings* (unify '?x '(succ ?x)))
*BINDINGS*

* *bindings*
((?X SUCC ?X))

* (defun resolve-once (term bindings)
    "Replace each bound variable in TERM by its binding, once, without following the result."
    (cond ((and (variable-p term) (binding-of term bindings)) (cdr (binding-of term bindings)))
          ((consp term) (cons (resolve-once (car term) bindings) (resolve-once (cdr term) bindings)))
          (t term)))
RESOLVE-ONCE

* (resolve-once (resolve-once '?x *bindings*) *bindings*)
(SUCC (SUCC ?X))

* (defparameter *circular* (list 'succ nil))
*CIRCULAR*

* (progn (setf (second *circular*) *circular*)
         (eq (second *circular*) *circular*))
T

* (let ((*print-circle* t))
    (prin1-to-string *circular*))
"#1=(SUCC #1#)"
```

With the occurs check, `?x` couldn't unify with `(succ ?x)`.  Without it, the unification succeeded, binding `?x` to a term that mentions `?x`, and each step of resolving the binding only wraps another `succ` around it, without end; `substitute-bindings`, which follows bindings all the way, would never finish on it, which is why the REPL uses a function that goes one step at a time.  Built directly as a list, the same structure is a list whose second element is itself, which the REPL couldn't print as its value without `*print-circle*`, so the `progn` returns a test instead; which `*print-circle*` prints as `#1=(SUCC #1#)`: label `#1=` on the list, and `#1#` where it refers to itself.

Some Prologs treat circular terms as legitimate, *rational trees*, with unification that handles them; most simply leave the check out, and trust programs not to need it.  The rule of thumb: keep the check when correctness matters more than speed, as it does in a theorem prover or a type checker, and know what you're giving up when you leave it out.

<ul class="pager">
  <li class="previous"><a href="/book/2-14-19-costs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-14-21-explaining/">Next &raquo;</a><li>
</ul>
