<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-04-00-pure-functional/">Pure Functional Programming</a></li>
  <li class="active">Laziness</li>
</ol>

## Exercise 2.4.12

# Laziness


"Waiting is," as Mike says in the epigraph's novel.  A pure expression has the same value whenever it's computed, so there's no reason to compute it before somebody needs it, and if nobody ever does, there's no reason to compute it at all.  That strategy is called *lazy evaluation*.  Haskell evaluates everything lazily; Common Lisp evaluates the arguments of a function before calling it, but you can get laziness wherever you want it with a closure.

A *promise* is the tool.  `delay` wraps an expression in a closure without evaluating it, and `force` evaluates it the first time it's asked, and remembers the value for every time after.  Scheme has both built in; here they are as a macro and a function.

### In the REPL

```lisp
(defmacro delay (expression)
  "Return a promise to evaluate EXPRESSION when it's first forced."
  (let ((done (gensym "DONE")) (value (gensym "VALUE")))
    `(let ((,done nil) (,value nil))
       (lambda ()
         (unless ,done
           (setf ,value ,expression
                 ,done t))
         ,value))))

(defun force (promise)
  "Return the value of PROMISE, evaluating it the first time."
  (funcall promise))

(defparameter *report*
  (delay (progn (format t "~&Anne is writing her report.~%")
                "Jubal was at the pool at 1400.")))

(force *report*)

(force *report*)

(defun first-useful (a b)
  "Return the value of promise A if it's true, or else the value of promise B."
  (or (force a) (force b)))

(first-useful (delay 42) (delay (error "Never needed.")))
```

### What You Should See

```lisp
* (defmacro delay (expression)
    "Return a promise to evaluate EXPRESSION when it's first forced."
    (let ((done (gensym "DONE")) (value (gensym "VALUE")))
      `(let ((,done nil) (,value nil))
         (lambda ()
           (unless ,done
             (setf ,value ,expression
                   ,done t))
           ,value))))
DELAY

* (defun force (promise)
    "Return the value of PROMISE, evaluating it the first time."
    (funcall promise))
FORCE

* (defparameter *report*
    (delay (progn (format t "~&Anne is writing her report.~%")
                  "Jubal was at the pool at 1400.")))
*REPORT*

* (force *report*)
Anne is writing her report.
"Jubal was at the pool at 1400."

* (force *report*)
"Jubal was at the pool at 1400."

* (defun first-useful (a b)
    "Return the value of promise A if it's true, or else the value of promise B."
    (or (force a) (force b)))
FIRST-USEFUL

* (first-useful (delay 42) (delay (error "Never needed.")))
42
```

Making `*report*` printed nothing: the `format` waited inside the closure.  The first `force` ran it, and the second returned the remembered string without running it again.  `first-useful` takes two promises and only forces the second when the first is false, so the error in the second is never evaluated.  That's how `or` and `if` already treat their arguments; promises give the same power to ordinary functions.

`delay` uses `setf`, inside a closure, to remember the value.  That's a private change, like the copy in Exercise 2.4.4: nothing outside the closure can see the variables, and forcing the promise once or a hundred times gives the same value, so the promise is pure from the outside.  It's only safe because the expression is pure.  Delay an expression with a side effect, like the `format` here, and the effect happens once, at whatever moment someone first forces it, which is exactly what you don't want from a side effect.  So laziness belongs to the pure frame: the less an expression does besides return a value, the less it matters when it runs.

<ul class="pager">
  <li class="previous"><a href="/book/2-04-11-recursion/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-04-13-streams/">Next &raquo;</a><li>
</ul>
