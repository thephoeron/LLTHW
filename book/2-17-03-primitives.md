<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-probabilistic/">Probabilistic Programming</a></li>
  <li class="active">Primitive Distributions</li>
</ol>

## Exercise 2.17.3

# Primitive Distributions


Every random choice a program makes goes through one function, `choose`, which takes a list of values and their probabilities and returns one of them.  It doesn't choose by itself: it calls whatever function is in the special variable `*chooser*`, which normally samples from the random source.  That indirection is what the rest of the chapter is built on, because inference works by binding `*chooser*` to something else: a function that tries every value, or reuses an earlier choice.  Programs written with `choose` don't need to know.

The *primitive distributions* are small functions over `choose`.  `flip` returns true with a given probability, half by default; `uniform-draw` picks one of a list, each equally likely; `categorical` picks one of a list, with given probabilities.  The *normal*, or *Gaussian*, distribution, the bell curve, has a mean, where it's centred, and a *standard deviation*, how widely it spreads; its values are real numbers, not one of a list, so it can't go through `choose`, and draws directly on the source, as does `uniform-real`, a real number from a range.

Add to the end of `prob.lisp`:

```lisp
(defun sample-from (values weights)
  "Return one of VALUES, chosen at random with probability proportional to its weight in WEIGHTS."
  (let ((r (* (uniform) (reduce #'+ weights))))
    (loop for value in values
          for weight in weights
          do (decf r weight)
          when (minusp r)
            return value
          finally (return (car (last values))))))

(defvar *chooser* #'sample-from
  "The function every discrete choice calls with its values and their probabilities.")

(defun choose (values probabilities)
  "Return one of VALUES, which have the PROBABILITIES given, by calling *CHOOSER*."
  (funcall *chooser* values probabilities))

(defun flip (&optional (p 1/2))
  "Return true with probability P, and false otherwise."
  (choose '(t nil) (list p (- 1 p))))

(defun uniform-draw (values)
  "Return one of VALUES, each equally likely."
  (choose values (make-list (length values) :initial-element (/ 1 (length values)))))

(defun categorical (values probabilities)
  "Return one of VALUES, with the matching PROBABILITIES."
  (choose values probabilities))

(defun uniform-real (low high)
  "Return a real number drawn uniformly from LOW, inclusive, to HIGH, exclusive."
  (+ low (* (- high low) (uniform))))

(defun gaussian (mean deviation)
  "Return a number drawn from the normal distribution with MEAN and standard DEVIATION, by the Box-Muller method."
  (+ mean (* deviation (sqrt (* -2 (log (- 1 (uniform))))) (cos (* 2 pi (uniform))))))
```

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "prob.lisp")

(loop repeat 10 collect (flip))

(loop repeat 10 collect (flip 1/10))

(loop repeat 6 collect (uniform-draw '(lazarus lapis lorelei)))

(loop repeat 6 collect (categorical '(tea coffee water) '(1/2 3/10 1/5)))

(loop repeat 3 collect (gaussian 100 15))

(let ((*chooser* (lambda (values probabilities)
                   (declare (ignore probabilities))
                   (first values))))
  (list (flip) (flip 1/10) (uniform-draw '(lazarus lapis lorelei))))
```

### What You Should See

```lisp
* (ql:quickload "cl-isaac" :silent t)
("cl-isaac")

* (load "prob.lisp")
T

* (loop repeat 10 collect (flip))
(T T T NIL T NIL NIL T T T)

* (loop repeat 10 collect (flip 1/10))
(NIL NIL NIL NIL NIL NIL NIL NIL NIL NIL)

* (loop repeat 6 collect (uniform-draw '(lazarus lapis lorelei)))
(LORELEI LAPIS LORELEI LAZARUS LAZARUS LORELEI)

* (loop repeat 6 collect (categorical '(tea coffee water) '(1/2 3/10 1/5)))
(TEA TEA TEA COFFEE TEA COFFEE)

* (loop repeat 3 collect (gaussian 100 15))
(100.09906358566455d0 120.70376410914207d0 101.89782753501714d0)

* (let ((*chooser* (lambda (values probabilities)
                     (declare (ignore probabilities))
                     (first values))))
    (list (flip) (flip 1/10) (uniform-draw '(lazarus lapis lorelei))))
(T T LAZARUS)
```

The fair coin comes up heads about half the time, the biased one rarely, and the draws and categorical choices vary as their probabilities say.  The normal values cluster round 100, mostly within 15 of it.  The last form binds `*chooser*` to a function that always takes the first value, and every choice obeys it: the same programs, with a different way of choosing, which is all inference will need.

`sample-from` takes a uniform number, scales it to the total weight, and subtracts each value's weight in turn until it goes below zero; a value with twice the weight covers twice the range, so it's chosen twice as often.  The weights don't need to add up to 1, which `sample-from` takes advantage of later.  `gaussian` uses the *Box-Muller transform*, which turns two uniform numbers into a normal one; it subtracts the first from 1 so that `log` never sees 0, which `uniform` can return, but never 1.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-02-reproducible/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-04-sampling/">Next &raquo;</a><li>
</ul>
