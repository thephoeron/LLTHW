<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-23-00-reflective/">Reflective Programming</a></li>
  <li class="active">Ouroboros: A Language for the Tower</li>
</ol>

## Exercise 2.23.13

# Ouroboros: A Language for the Tower


Each run so far has shared one tower, kept in `*levels*`, so a definition made in one call to `run` was there in the next, and so was any change a reflective procedure made to a level.  That's how a REPL behaves, and it's not how a program wants to be run: a program wants a tower of its own, made fresh, so that what it finds there is what it put there.

Ouroboros, the chapter's language, is a form, `tower`, which takes a program in the little Lisp, written directly in its body, and runs it, form by form, at level 0 of a new tower, by binding `*levels*`, `*steps*` and `*deadline*` around the run.  It returns the value of the last form, and the number of steps the whole program took.  The body can start with a list of options, written as a list beginning with a keyword, which no form of the little Lisp can be: `(:fuel 1000)` stops the program after a thousand steps, and returns `:out-of-fuel` instead of a value.

`tower` is a macro so that the program is written as code, not as a quoted list, and so that it can be checked before it runs, which the next exercise adds.  The work is done by a function, `run-tower`, which other code can call with a list of forms built at run time.

Create `language.lisp`:

```lisp
;;;; language.lisp --- Ouroboros: TOWER, a form that runs a program in the little Lisp in a tower of its own

(defun run-tower (forms &key fuel)
  "Run FORMS, of the little Lisp, in turn at level 0 of a new tower, and return the value of the
last and the number of steps taken; if FUEL is given and the program takes more steps than that,
return :OUT-OF-FUEL instead of a value."
  (let ((*levels* (make-array 0 :adjustable t :fill-pointer t))
        (*steps* 0)
        (*deadline* fuel))
    (handler-case (let ((value nil))
                    (dolist (form forms (values value *steps*))
                      (setf value (run form))))
      (out-of-fuel ()
        (values :out-of-fuel *steps*)))))

(defmacro tower (&body body)
  "Run BODY, a program in the little Lisp, in a tower of its own, returning the value of its last
form and the number of steps it took.  BODY may start with a list of options: (:FUEL steps)."
  (let* ((options (if (and (consp (first body)) (keywordp (first (first body))))
                      (first body)
                      '()))
         (forms (if options (rest body) body)))
    `(run-tower ',forms ,@options)))
```

### In the REPL

```lisp
(load "tower.lisp")

(load "language.lisp")

(tower
  (define fact (lambda (n) (if (= n 0) 1 (* n (fact (- n 1))))))
  (fact 10))

(macroexpand-1 '(tower (:fuel 1000) (define forever (lambda () (forever))) (forever)))

(tower (:fuel 1000)
  (define forever (lambda () (forever)))
  (forever))

(tower
  (define where (reflective (operands env k) (k (current-level))))
  (list (where) (current-level)))

(tower ((reflective (operands env k) ((reflective (operands env k) (current-level))))))

(fill-pointer *levels*)

(tower fact)
```

### What You Should See

```lisp
* (load "tower.lisp")
T

* (load "language.lisp")
T

* (tower
    (define fact (lambda (n) (if (= n 0) 1 (* n (fact (- n 1))))))
    (fact 10))
3628800
151

* (macroexpand-1 '(tower (:fuel 1000) (define forever (lambda () (forever))) (forever)))
(RUN-TOWER '((DEFINE FOREVER (LAMBDA () (FOREVER))) (FOREVER)) :FUEL 1000)
T

* (tower (:fuel 1000)
    (define forever (lambda () (forever)))
    (forever))
:OUT-OF-FUEL
1001

* (tower
    (define where (reflective (operands env k) (k (current-level))))
    (list (where) (current-level)))
(1 0)
12

* (tower ((reflective (operands env k) ((reflective (operands env k) (current-level))))))
;; level 2: 2
2
6

* (fill-pointer *levels*)
0

* (tower fact)
;; Error (SIMPLE-ERROR): The variable FACT is unbound at level 0.
```

The expansion is a call to `run-tower` with the program quoted and the options spliced in as keyword arguments.  `fact` ran in its own tower, and `forever` ran out of fuel just past a thousand steps, which is the only way an infinite loop in the little Lisp can come back.

The towers were made fresh and thrown away: the climb to level 2 made levels in its own tower, and the shared `*levels*` still has none, since this exercise never called `run` directly.  The last form failed because `fact` was defined in an earlier tower, not this one, and each tower starts with only the primitives.  It failed at run time, though, after the tower had been built and the program started, when the name could have been found missing as soon as the form was written.  The next exercise checks that, and more, at macroexpansion time.

<ul class="pager">
  <li class="previous"><a href="/book/2-23-12-lazily/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-23-14-checking/">Next &raquo;</a><li>
</ul>
