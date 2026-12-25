<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-18-00-probabilistic/">Probabilistic Programming</a></li>
  <li class="active">Hindsight: A Language of Models</li>
</ol>

## Exercise 2.18.13

# Hindsight: A Language of Models


Every model so far has been a function of no arguments, written out with `lambda`, `let*`, `observe` and `factor`.  Hindsight, the chapter's language, gives models a form of their own, which says what a model is made of: random variables, bound in turn, each of which can depend on those before it; observations and weights over them; and the value the model returns.

```lisp
(model ((condition-p (flip 1/100))
        (positive (if condition-p (flip 9/10) (flip 1/20))))
  (:observe positive)
  (:return condition-p))
```

`query` runs inference on a model, by any of the three methods, chosen with a keyword, so that switching method is a matter of changing one argument.  The first version of `model` compiles to the obvious `lambda`, with every observation and weight after all the bindings, in the order they were written.

Create `model.lisp`:

```lisp
;;;; model.lisp --- Hindsight: a language of probabilistic models, compiled for prob.lisp

(defun clause-form (clause)
  "Return the Lisp form for CLAUSE, (:OBSERVE TEST) or (:WEIGH WEIGHT)."
  (ecase (first clause)
    (:observe `(observe ,(second clause)))
    (:weigh `(factor ,(second clause)))))

(defmacro model (bindings &body clauses)
  "Return a probabilistic program: a function of no arguments that binds BINDINGS in turn, as LET*
does, then checks each (:OBSERVE TEST) and (:WEIGH WEIGHT) of CLAUSES, and returns the expression
of the last clause, (:RETURN EXPRESSION)."
  `(lambda ()
     (let* ,bindings
       ,@(mapcar #'clause-form (butlast clauses))
       ,(second (car (last clauses))))))

(defun query (program &key (method :enumerate) (samples 1000))
  "Return the distribution of PROGRAM's value, inferred by METHOD: :ENUMERATE, :REJECTION or
:WEIGHTING, the last two from SAMPLES runs."
  (ecase method
    (:enumerate (enumerate program))
    (:rejection (rejection-query program samples))
    (:weighting (likelihood-weighting program samples))))
```

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "prob.lisp")

(load "model.lisp")

(defparameter *screening*
  (model ((condition-p (flip 1/100))
          (positive (if condition-p (flip 9/10) (flip 1/20))))
    (:observe positive)
    (:return condition-p)))

(query *screening*)

(rounded (query *screening* :method :rejection :samples 2000))

(rounded (query *screening* :method :weighting :samples 20000))

(macroexpand-1 '(model ((a (flip)) (b (flip)))
                  (:observe (or a b))
                  (:return a)))

(defparameter *ten-flips*
  (model ((a (flip 1/10)) (b (flip)) (c (flip)) (d (flip)) (e (flip))
          (f (flip)) (g (flip)) (h (flip)) (i (flip)) (j (flip)))
    (:observe (and a b))
    (:return (count t (list a b c d e f g h i j)))))

(rounded (query *ten-flips*))

*runs*
```

### What You Should See

```lisp
* (ql:quickload "cl-isaac" :silent t)
("cl-isaac")

* (load "prob.lisp")
T

* (load "model.lisp")
T

* (defparameter *screening*
    (model ((condition-p (flip 1/100))
            (positive (if condition-p (flip 9/10) (flip 1/20))))
      (:observe positive)
      (:return condition-p)))
*SCREENING*

* (query *screening*)
((NIL . 11/13) (T . 2/13))

* (rounded (query *screening* :method :rejection :samples 2000))
((NIL . 0.854) (T . 0.146))

* (rounded (query *screening* :method :weighting :samples 20000))
((NIL . 0.854) (T . 0.146))

* (macroexpand-1 '(model ((a (flip)) (b (flip)))
                    (:observe (or a b))
                    (:return a)))
(LAMBDA ()
  (LET* ((A (FLIP)) (B (FLIP)))
    (OBSERVE (OR A B))
    A))
T

* (defparameter *ten-flips*
    (model ((a (flip 1/10)) (b (flip)) (c (flip)) (d (flip)) (e (flip))
            (f (flip)) (g (flip)) (h (flip)) (i (flip)) (j (flip)))
      (:observe (and a b))
      (:return (count t (list a b c d e f g h i j)))))
*TEN-FLIPS*

* (rounded (query *ten-flips*))
((6 . 0.273) (5 . 0.219) (7 . 0.219) (4 . 0.109) (8 . 0.109) (3 . 0.031)
 (9 . 0.031) (2 . 0.004) (10 . 0.004))

* *runs*
2047
```

The same model gives the exact 2/13 by enumeration, and approximations of it by rejection and by likelihood weighting.  Weighting, without any factors, is plain sampling with every run weighted 1, except for the runs the observation rejects, so it needs many runs to see the rare positives; with a `:weigh` clause instead of an `:observe`, it would use every run.  The expansion is just the `lambda` this chapter has been writing by hand.

The ten-flip model observes that its first two flips are true, and enumeration ran it more than a thousand times, exploring every combination of all ten flips, though the observation fails for three quarters of them as soon as the first two are known.  The observation can't be checked earlier, because the expansion puts it after every binding.  The next exercise moves it.

<ul class="pager">
  <li class="previous"><a href="/book/2-18-12-weighting/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-18-14-compiling/">Next &raquo;</a><li>
</ul>
