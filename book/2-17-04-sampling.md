<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-probabilistic/">Probabilistic Programming</a></li>
  <li class="active">Sampling</li>
</ol>

## Exercise 2.17.4

# Sampling


Sampling a program means running it many times and tallying the values.  The result is a *distribution*, kept here as an alist of values and probabilities, most probable first, so that the most likely answers come at the top.  The function that builds it, `tally`, takes pairs of values and *weights*, and gives each value its share of the total weight; for plain sampling every run has a weight of 1, but later inference methods give runs different weights, and the same `tally` serves them all.

Values are compared with `equal`, so a program can return lists, and two runs that return equal lists count as the same value.  `rounded` rounds a distribution's probabilities, for reading, since a few thousand samples don't deserve more than three decimal places.

Add to the end of `prob.lisp`:

```lisp
(defun tally (pairs)
  "Return the distribution of PAIRS, of values and weights, as an alist of each value and its share
of the total weight, most probable first."
  (let ((table (make-hash-table :test 'equal))
        (total 0))
    (loop for (value . weight) in pairs
          do (incf (gethash value table 0) weight)
             (incf total weight))
    (stable-sort (loop for value being the hash-keys of table using (hash-value weight)
                       collect (cons value (/ weight total)))
                 #'> :key #'cdr)))

(defun samples (program n)
  "Return the distribution of the values of N runs of PROGRAM, a function of no arguments."
  (tally (loop repeat n collect (cons (funcall program) 1.0))))

(defun rounded (distribution &optional (places 3))
  "Return DISTRIBUTION with each probability rounded to PLACES decimal places."
  (let ((scale (expt 10 places)))
    (mapcar (lambda (pair) (cons (car pair) (float (/ (round (* (cdr pair) scale)) scale))))
            distribution)))
```

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "prob.lisp")

(defun two-dice ()
  "Roll two six-sided dice, and return their total."
  (+ (uniform-draw '(1 2 3 4 5 6)) (uniform-draw '(1 2 3 4 5 6))))

(rounded (samples #'two-dice 10000))

(defun seat-pair ()
  "Seat two of the family at random, and return them, as a list, in seat order."
  (let ((first (uniform-draw '(lazarus lapis lorelei))))
    (list first (uniform-draw (remove first '(lazarus lapis lorelei))))))

(rounded (samples #'seat-pair 6000))

(tally '((heads . 1) (tails . 3) (heads . 1)))
```

### What You Should See

```lisp
* (ql:quickload "cl-isaac" :silent t)
("cl-isaac")

* (load "prob.lisp")
T

* (defun two-dice ()
    "Roll two six-sided dice, and return their total."
    (+ (uniform-draw '(1 2 3 4 5 6)) (uniform-draw '(1 2 3 4 5 6))))
TWO-DICE

* (rounded (samples #'two-dice 10000))
((7 . 0.16) (6 . 0.138) (8 . 0.138) (9 . 0.117) (5 . 0.112) (4 . 0.084)
 (10 . 0.084) (3 . 0.057) (11 . 0.055) (12 . 0.028) (2 . 0.026))

* (defun seat-pair ()
    "Seat two of the family at random, and return them, as a list, in seat order."
    (let ((first (uniform-draw '(lazarus lapis lorelei))))
      (list first (uniform-draw (remove first '(lazarus lapis lorelei))))))
SEAT-PAIR

* (rounded (samples #'seat-pair 6000))
(((LORELEI LAZARUS) . 0.176) ((LAZARUS LAPIS) . 0.172)
 ((LAPIS LAZARUS) . 0.169) ((LAPIS LORELEI) . 0.167) ((LAZARUS LORELEI) . 0.16)
 ((LORELEI LAPIS) . 0.155))

* (tally '((heads . 1) (tails . 3) (heads . 1)))
((TAILS . 3/5) (HEADS . 2/5))
```

Seven is the most likely total of two dice, with probability 1/6, or about 0.167, and two and twelve are the least, at 1/36 each, about 0.028; the sample gets within a hundredth or so of each.  The seating program returns lists, and each of its six orderings turns up about a sixth of the time.  `tally` given explicit weights gives heads 2 out of 5, as rationals, because the weights were integers: it keeps whatever kind of number it's given, which the exact inference of Exercise 2.17.8 relies on.

A sampled distribution only ever contains values that turned up.  A value with probability one in a million will usually be missing from ten thousand samples, which is fine for most purposes, and wrong for the purposes where rare values matter most.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-03-primitives/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-05-expectations/">Next &raquo;</a><li>
</ul>
