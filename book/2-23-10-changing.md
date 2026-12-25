<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-23-00-reflective/">Reflective Programming</a></li>
  <li class="active">Changing the Interpreter from Inside</li>
</ol>

## Exercise 2.23.10

# Changing the Interpreter from Inside


Special forms add to the language; reflection can also change how the language already works.  A level of the tower records how it looks variables up, in its `lookup` slot, and so far that's always been `standard-lookup`.  The primitive `set-lookup!` takes an environment, as a reflective procedure receives it, and a procedure of the little Lisp, and makes the environment's level look variables up by calling that procedure, with the name, the value it found, and whether it found one.  Given `nil`, it puts the standard lookup back.

There's a catch, and it's the reason 3-Lisp has a tower.  The new lookup procedure is a procedure of the little Lisp, and running it looks up its own variables, `name`, `value` and `found`, which calls the new lookup procedure, which looks up its variables, and so on without end.  `set-lookup` breaks the regress with a flag, `*in-lookup*`: while the program's lookup procedure is running, its own variables are looked up the standard way.  In effect, the lookup procedure is run by a different interpreter from the one it changes, an interpreter one level up, and the flag is a level of the tower in all but name.

Add to the end of `tower.lisp`:

```lisp
(defvar *in-lookup* nil
  "True while a lookup procedure written in the little Lisp is running.")

(defun set-lookup (level procedure)
  "Make LEVEL look variables up by calling PROCEDURE, of the little Lisp, with the name, the value
and whether it was found; if PROCEDURE is NIL, look them up the standard way again."
  (setf (level-lookup level)
        (if (null procedure)
            'standard-lookup
            (lambda (name env)
              (if *in-lookup*
                  (standard-lookup name env)
                  (multiple-value-bind (value found) (find-variable name env)
                    (let ((*in-lookup* t))
                      (apply-procedure procedure (list name value found) env #'identity))))))))

(push (cons 'set-lookup! (make-control :function (lambda (args env k)
                                                    (declare (ignore env))
                                                    (set-lookup (env-level (first args)) (second args))
                                                    (funcall k (second args)))))
      *primitives*)
```

### In the REPL

```lisp
(load "tower.lisp")

(run '(list 'jane 'bartender))

(run '(list jane bartender))

(run '(define zombies
        (reflective (operands env k)
          (set-lookup! env (lambda (name value found) (if found value name)))
          (k 'ok))))

(run '(zombies))

(run '(list jane bartender (+ 1 2)))

(run '(define sober (reflective (operands env k) (set-lookup! env nil) (k 'ok))))

(run '(sober))

(run '(list jane bartender))
```

### What You Should See

```lisp
* (load "tower.lisp")
T

* (run '(list 'jane 'bartender))
(JANE BARTENDER)

* (run '(list jane bartender))
;; Error (SIMPLE-ERROR): The variable JANE is unbound at level 0.

* (run '(define zombies
          (reflective (operands env k)
            (set-lookup! env (lambda (name value found) (if found value name)))
            (k 'ok))))
ZOMBIES

* (run '(zombies))
OK

* (run '(list jane bartender (+ 1 2)))
(JANE BARTENDER 3)

* (run '(define sober (reflective (operands env k) (set-lookup! env nil) (k 'ok))))
SOBER

* (run '(sober))
OK

* (run '(list jane bartender))
;; Error (SIMPLE-ERROR): The variable JANE is unbound at level 0.
```

Before `zombies`, an unbound name was an error; after it, every unbound name evaluated to itself, so `jane` and `bartender` came back as symbols, without quotes, while bound names, `list` and `+` among them, kept their values.  The program had changed one of the rules its interpreter runs by, from inside, and then changed it back with `sober`.

The change applied to the whole level, not just to the procedure that made it, because the rule belongs to the level.  A reflective program can change its interpreter for everything running at that level, which is powerful, and is also how a program breaks every other program sharing its level: a reflective procedure is part of the interpreter, with the interpreter's responsibilities.  The flag that kept the lookup procedure from looking itself up was the first sign that the interpreter's side of things needs a level of its own.  The next exercise gives it one.

<ul class="pager">
  <li class="previous"><a href="/book/2-23-09-special-forms/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-23-11-tower/">Next &raquo;</a><li>
</ul>
