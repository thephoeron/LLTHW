<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-probabilistic/">Probabilistic Programming</a></li>
  <li class="active">Probabilistic Programming</li>
</ol>

## Exercise 2.17.1

# Probabilistic Programming


Here's a program that flips two coins and counts the heads.  Run it, and it returns 0, 1 or 2.  Run it a thousand times, and the results settle into a pattern: about a quarter 0, half 1, a quarter 2.  That pattern, the *distribution* of the program's value, is a property of the program itself, not of any one run, and it's what probabilistic programming is about.  A *probabilistic program* is one whose meaning is a distribution: what it could return, and how likely each value is.

Seen that way, any program that makes random choices is a *model*: a description, in code, of how some outcome comes about by chance.  The two-coin program is a model of two coin tosses.  The paradigm's real power comes later in the chapter, when the program is told what happened, and asked what that says about the choices it made.  For now, the point is the change of view: the program is the distribution, and running it is one way of looking at it.

### In the REPL

```lisp
(defun heads ()
  "Flip two fair coins, and return how many came up heads."
  (+ (random 2) (random 2)))

(loop repeat 10 collect (heads))

(defun frequencies (program n)
  "Run PROGRAM, a function of no arguments, N times, and return an alist of each value it returned
and the fraction of runs that returned it, in order of value."
  (let ((counts '()))
    (dotimes (i n)
      (let* ((value (funcall program))
             (entry (assoc value counts)))
        (if entry
            (incf (cdr entry))
            (push (cons value 1) counts))))
    (sort (mapcar (lambda (entry) (cons (car entry) (float (/ (cdr entry) n)))) counts)
          #'< :key #'car)))

(frequencies #'heads 1000)

(frequencies #'heads 100000)
```

### What You Should See

```lisp
* (defun heads ()
    "Flip two fair coins, and return how many came up heads."
    (+ (random 2) (random 2)))
HEADS

* (loop repeat 10 collect (heads))
(1 1 2 2 2 1 1 0 0 1)

* (defun frequencies (program n)
    "Run PROGRAM, a function of no arguments, N times, and return an alist of each value it returned
and the fraction of runs that returned it, in order of value."
    (let ((counts '()))
      (dotimes (i n)
        (let* ((value (funcall program))
               (entry (assoc value counts)))
          (if entry
              (incf (cdr entry))
              (push (cons value 1) counts))))
      (sort (mapcar (lambda (entry) (cons (car entry) (float (/ (cdr entry) n)))) counts)
            #'< :key #'car)))
FREQUENCIES

* (frequencies #'heads 1000)
((0 . 0.248) (1 . 0.488) (2 . 0.264))

* (frequencies #'heads 100000)
((0 . 0.24948) (1 . 0.49933) (2 . 0.25119))
```

Ten runs give ten values, with no obvious pattern.  A thousand give fractions near a quarter, a half and a quarter, and a hundred thousand give fractions nearer still, which is the *law of large numbers*: the fraction of runs that return a value tends, as the runs go on, to the value's probability.  The exact distribution, 1/4, 1/2, 1/4, follows from the program by reasoning, since there are four equally likely ways the two coins can land, and two of them give one head.

Running a program many times and counting is *sampling*, and it's the simplest way to learn a program's distribution.  It's always approximate, and the next exercise deals with a more immediate problem: run this exercise again, and every number in it will be different, since `random` draws on a random state that changes with every call.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-00-probabilistic/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-02-reproducible/">Next &raquo;</a><li>
</ul>
