<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-probabilistic/">Probabilistic Programming</a></li>
  <li class="active">Generative Models</li>
</ol>

## Exercise 2.17.10

# Generative Models


Lapis Lazuli and Lorelei Lee are identical twins, and nobody can tell them apart by looking.  Their family can, by what they do: Lorelei teases more, and Lapis sings more.  A *generative model* says how observations come about: first, which twin this is, and then, given the twin, how likely each thing she might do is.  Run forwards, it generates behaviour.  Observed, and run backwards by inference, it says which twin is more likely, given what she did.

The model is a function that takes the observations and returns a program, so the same model answers for any list of them.  Each observation is a behaviour and whether it happened; the model flips a coin with the twin's chance of that behaviour, and observes that the coin agreed with what happened.  The observations are assumed independent, given the twin, which is the assumption that makes this a *naive Bayes* model, and makes the evidence from each one multiply.

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "prob.lisp")

(defparameter *habits*
  '((lapis (teases 1/5) (sings 3/5) (late 1/2))
    (lorelei (teases 7/10) (sings 3/10) (late 1/2)))
  "For each twin, how likely she is to do each thing, on any one occasion.")

(defun chance (twin behaviour)
  "Return how likely TWIN is to show BEHAVIOUR on any one occasion."
  (second (assoc behaviour (rest (assoc twin *habits*)))))

(defun which-twin (observations)
  "Return a program that picks a twin, observes each of OBSERVATIONS, a list of a behaviour and
whether it happened, and returns the twin."
  (lambda ()
    (let ((twin (uniform-draw '(lapis lorelei))))
      (loop for (behaviour happened) in observations
            do (observe (eq (flip (chance twin behaviour)) happened)))
      twin)))

(enumerate (which-twin '()))

(enumerate (which-twin '((teases t))))

(enumerate (which-twin '((teases t) (sings nil))))

(enumerate (which-twin '((teases t) (sings nil) (late t))))

(rounded (enumerate (which-twin '((teases t) (sings nil) (teases t) (sings t)))))
```

### What You Should See

```lisp
* (ql:quickload "cl-isaac" :silent t)
("cl-isaac")

* (load "prob.lisp")
T

* (defparameter *habits*
    '((lapis (teases 1/5) (sings 3/5) (late 1/2))
      (lorelei (teases 7/10) (sings 3/10) (late 1/2)))
    "For each twin, how likely she is to do each thing, on any one occasion.")
*HABITS*

* (defun chance (twin behaviour)
    "Return how likely TWIN is to show BEHAVIOUR on any one occasion."
    (second (assoc behaviour (rest (assoc twin *habits*)))))
CHANCE

* (defun which-twin (observations)
    "Return a program that picks a twin, observes each of OBSERVATIONS, a list of a behaviour and
whether it happened, and returns the twin."
    (lambda ()
      (let ((twin (uniform-draw '(lapis lorelei))))
        (loop for (behaviour happened) in observations
              do (observe (eq (flip (chance twin behaviour)) happened)))
        twin)))
WHICH-TWIN

* (enumerate (which-twin '()))
((LORELEI . 1/2) (LAPIS . 1/2))

* (enumerate (which-twin '((teases t))))
((LORELEI . 7/9) (LAPIS . 2/9))

* (enumerate (which-twin '((teases t) (sings nil))))
((LORELEI . 49/57) (LAPIS . 8/57))

* (enumerate (which-twin '((teases t) (sings nil) (late t))))
((LORELEI . 49/57) (LAPIS . 8/57))

* (rounded (enumerate (which-twin '((teases t) (sings nil) (teases t) (sings t)))))
((LORELEI . 0.915) (LAPIS . 0.085))
```

With nothing observed, it's even.  One tease makes Lorelei more likely, 7 to 2; a tease and no song, more likely still, 7/10 times 7/10 against 1/5 times 2/5.  Being late doesn't change anything, because both twins are late half the time, so it's as likely whichever twin this is, and the likelihood ratio is 1.  The last list mixes the evidence: two teases point to Lorelei, the songs one each way, and the balance is about eleven to one for her.

Writing the model this way round, from cause to observation, is easier than writing the inference directly.  The model only says what's known: how each twin behaves.  The question it answers, which twin, given what happened, comes from the inference, which is the same for every model, which is the promise of the paradigm.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-09-church/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-11-continuous/">Next &raquo;</a><li>
</ul>
