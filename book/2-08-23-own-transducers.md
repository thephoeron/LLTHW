<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">Writing Your Own Transducers</li>
</ol>

## Extra Credit Exercise 2.8.23

# Writing Your Own Transducers


A transducer protocol takes very little code.  A *reducing function* has three arities: called with no arguments, it returns an initial value; with two, a result so far and an input, it returns the new result; and with one, the final result, it finishes up and returns it.  A *transducer* takes a reducing function and returns another.  `map` and `filter` call the reducing function they wrap, with the input changed or skipped; `take` counts, and when it's had enough, wraps its result in a *reduced* value, which tells the driver to stop.  Optional parameters from Chapter 1.9 give a function the three arities.

### In the REPL

```lisp
(ql:quickload "transducers" :silent t)

(defstruct reduced
  "A result wrapped to say that a reduction should stop."
  value)

(defun my-map (function)
  "Return a transducer that applies FUNCTION to each input."
  (lambda (reducer)
    (lambda (&optional (result nil result-p) (input nil input-p))
      (cond (input-p (funcall reducer result (funcall function input)))
            (result-p (funcall reducer result))
            (t (funcall reducer))))))

(defun my-filter (test)
  "Return a transducer that passes on only the inputs that pass TEST."
  (lambda (reducer)
    (lambda (&optional (result nil result-p) (input nil input-p))
      (cond (input-p (if (funcall test input) (funcall reducer result input) result))
            (result-p (funcall reducer result))
            (t (funcall reducer))))))

(defun my-take (n)
  "Return a transducer that stops after N inputs."
  (lambda (reducer)
    (let ((left n))
      (lambda (&optional (result nil result-p) (input nil input-p))
        (cond (input-p (let ((result (funcall reducer result input)))
                         (if (<= (decf left) 0) (make-reduced :value result) result)))
              (result-p (funcall reducer result))
              (t (funcall reducer)))))))

(defun my-transduce (transducer reducer list)
  "Reduce LIST with REDUCER transformed by TRANSDUCER, stopping early if told to."
  (let ((step (funcall transducer reducer)))
    (let ((result (funcall step)))
      (dolist (input list)
        (setf result (funcall step result input))
        (when (reduced-p result)
          (return-from my-transduce (funcall step (reduced-value result)))))
      (funcall step result))))

(defun my-comp (&rest transducers)
  "Compose TRANSDUCERS, the first applied to the inputs first."
  (lambda (reducer) (reduce #'funcall transducers :from-end t :initial-value reducer)))

(defun list-reducer (&optional (result nil result-p) (input nil input-p))
  "Build a list: start empty, push each input, and reverse at the end."
  (cond (input-p (cons input result))
        (result-p (nreverse result))
        (t '())))

(my-transduce (my-comp (my-map #'1+) (my-filter #'oddp) (my-take 2)) #'list-reducer '(1 2 3 4 5 6))

(transducers:transduce (transducers:comp (transducers:map #'1+) (transducers:filter #'oddp)
                                         (transducers:take 2))
                       #'transducers:cons '(1 2 3 4 5 6))

(my-transduce (my-map #'1+) #'+ '(1 2 3))
```

### What You Should See

```lisp
* (ql:quickload "transducers" :silent t)
("transducers")

* (defstruct reduced
    "A result wrapped to say that a reduction should stop."
    value)
REDUCED

* (defun my-map (function)
    "Return a transducer that applies FUNCTION to each input."
    (lambda (reducer)
      (lambda (&optional (result nil result-p) (input nil input-p))
        (cond (input-p (funcall reducer result (funcall function input)))
              (result-p (funcall reducer result))
              (t (funcall reducer))))))
MY-MAP

* (defun my-filter (test)
    "Return a transducer that passes on only the inputs that pass TEST."
    (lambda (reducer)
      (lambda (&optional (result nil result-p) (input nil input-p))
        (cond (input-p (if (funcall test input) (funcall reducer result input) result))
              (result-p (funcall reducer result))
              (t (funcall reducer))))))
MY-FILTER

* (defun my-take (n)
    "Return a transducer that stops after N inputs."
    (lambda (reducer)
      (let ((left n))
        (lambda (&optional (result nil result-p) (input nil input-p))
          (cond (input-p (let ((result (funcall reducer result input)))
                           (if (<= (decf left) 0) (make-reduced :value result) result)))
                (result-p (funcall reducer result))
                (t (funcall reducer)))))))
MY-TAKE

* (defun my-transduce (transducer reducer list)
    "Reduce LIST with REDUCER transformed by TRANSDUCER, stopping early if told to."
    (let ((step (funcall transducer reducer)))
      (let ((result (funcall step)))
        (dolist (input list)
          (setf result (funcall step result input))
          (when (reduced-p result)
            (return-from my-transduce (funcall step (reduced-value result)))))
        (funcall step result))))
MY-TRANSDUCE

* (defun my-comp (&rest transducers)
    "Compose TRANSDUCERS, the first applied to the inputs first."
    (lambda (reducer) (reduce #'funcall transducers :from-end t :initial-value reducer)))
MY-COMP

* (defun list-reducer (&optional (result nil result-p) (input nil input-p))
    "Build a list: start empty, push each input, and reverse at the end."
    (cond (input-p (cons input result))
          (result-p (nreverse result))
          (t '())))
LIST-REDUCER

* (my-transduce (my-comp (my-map #'1+) (my-filter #'oddp) (my-take 2)) #'list-reducer '(1 2 3 4 5 6))
(3 5)

* (transducers:transduce (transducers:comp (transducers:map #'1+) (transducers:filter #'oddp)
                                           (transducers:take 2))
                         #'transducers:cons '(1 2 3 4 5 6))
(3 5)

* (my-transduce (my-map #'1+) #'+ '(1 2 3))
9
```

The home-made transducers give the same answer as cl-transducers, `(3 5)`, and stop after two results without reading the rest of the list.  `my-comp` composes from the right, so the first transducer listed is the outermost wrapper, and sees each input first, which is why the order reads like a pipeline.  `+` works as a reducer here too, because it accepts zero, one and two arguments.

Each transducer is three cases, one for each arity, and only the two-argument case does anything interesting; the others pass the call through, so that a reducer at the end of the chain can start and finish.  `my-take` keeps a counter, which is state, but each call to the transducer makes a fresh counter, so a transducer value can be reused, as `*odd-successors*` was in Exercise 2.8.19.

What's missing from this version is everything that makes a library: sources other than lists, more transducers, early stopping from inside nested transducers, and the care with the completion arity that a transducer with buffered state, like a sliding window, needs.  The protocol, though, is all here, in about fifty lines.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-22-three-ways/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-09-00-concurrency/">Next &raquo;</a><li>
</ul>
