<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-18-00-probabilistic/">Probabilistic Programming</a></li>
  <li class="active">Church and Memoization</li>
</ol>

## Exercise 2.18.9

# Church and Memoization


Church, introduced by Noah Goodman, Vikash Mansinghka, Daniel Roy, Keith Bonawitz and Joshua Tenenbaum in 2008, was the language that made probabilistic programming a paradigm.  Its core was a pure subset of Scheme, a Lisp, with random choices added as functions, conditioning written as a query over a program, and inference done by general algorithms that worked on any program in the language.  Choosing Lisp was no accident: a language whose programs are data is the natural home for algorithms that run programs over and over, rewrite them, and reason about the choices they make.  Its successors, WebPPL, written in a subset of JavaScript, and Anglican, in Clojure, a Lisp again, carried the same ideas on.

One of Church's most useful ideas was `mem`.  A random function, such as one that gives a person's eye colour, makes a fresh choice each time it's called, so asking twice about the same person could give two different answers.  `mem` wraps a function so that it makes its choice once for each argument, and remembers it: the eye colour becomes a fixed property of each person, decided at random the first time anyone asks.  It's *memoization*, from Chapter 2.3, used for a new purpose: not to save work, but to make random properties persistent within one run of a model.

Add to the end of `prob.lisp`:

```lisp
(defun mem (function)
  "Return a function that calls FUNCTION once for each list of arguments, and returns that value for
them every time after."
  (let ((table (make-hash-table :test 'equal)))
    (lambda (&rest arguments)
      (multiple-value-bind (value found) (gethash arguments table)
        (if found
            value
            (setf (gethash arguments table) (apply function arguments)))))))
```

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "prob.lisp")

(defun genome (person)
  "Return whose genome PERSON has: the twins are clones of Lazarus, and everyone else has their own."
  (if (member person '(lapis lorelei)) 'lazarus person))

(defun eyes ()
  "Decide eye colours at random, by genome, observe that Lapis has green eyes, and return the colours
of Lazarus's and Galahad's eyes."
  (let ((eye-colour (mem (lambda (genome) (uniform-draw '(blue green brown))))))
    (flet ((eyes-of (person) (funcall eye-colour (genome person))))
      (observe (eq (eyes-of 'lapis) 'green))
      (list (eyes-of 'lazarus) (eyes-of 'galahad)))))

(enumerate #'eyes)

(let ((eye-colour (lambda (genome)
                    (declare (ignore genome))
                    (uniform-draw '(blue green brown)))))
  (enumerate (lambda ()
               (list (funcall eye-colour 'lazarus) (funcall eye-colour 'lazarus)))))

(let ((eye-colour (mem (lambda (genome)
                         (declare (ignore genome))
                         (uniform-draw '(blue green brown))))))
  (enumerate (lambda () (funcall eye-colour 'lazarus))))
```

### What You Should See

```lisp
* (ql:quickload "cl-isaac" :silent t)
("cl-isaac")

* (load "prob.lisp")
T

* (defun genome (person)
    "Return whose genome PERSON has: the twins are clones of Lazarus, and everyone else has their own."
    (if (member person '(lapis lorelei)) 'lazarus person))
GENOME

* (defun eyes ()
    "Decide eye colours at random, by genome, observe that Lapis has green eyes, and return the colours
of Lazarus's and Galahad's eyes."
    (let ((eye-colour (mem (lambda (genome) (uniform-draw '(blue green brown))))))
      (flet ((eyes-of (person) (funcall eye-colour (genome person))))
        (observe (eq (eyes-of 'lapis) 'green))
        (list (eyes-of 'lazarus) (eyes-of 'galahad)))))
EYES

* (enumerate #'eyes)
(((GREEN BROWN) . 1/3) ((GREEN GREEN) . 1/3) ((GREEN BLUE) . 1/3))

* (let ((eye-colour (lambda (genome)
                      (declare (ignore genome))
                      (uniform-draw '(blue green brown)))))
    (enumerate (lambda ()
                 (list (funcall eye-colour 'lazarus) (funcall eye-colour 'lazarus)))))
(((BROWN BROWN) . 1/9) ((BROWN GREEN) . 1/9) ((BROWN BLUE) . 1/9)
 ((GREEN BROWN) . 1/9) ((GREEN GREEN) . 1/9) ((GREEN BLUE) . 1/9)
 ((BLUE BROWN) . 1/9) ((BLUE GREEN) . 1/9) ((BLUE BLUE) . 1/9))

* (let ((eye-colour (mem (lambda (genome)
                           (declare (ignore genome))
                           (uniform-draw '(blue green brown))))))
    (enumerate (lambda () (funcall eye-colour 'lazarus))))
((BLUE . 1))
```

Observing Lapis's eyes tells the model about Lazarus's, since she has his genome, and nothing about Galahad's: every posterior possibility has Lazarus's eyes green, and Galahad's equally likely to be any colour.  Without `mem`, the second form asks the same question twice and gets nine combinations, three of which agree, which is a function of chance, not a property of a person.

The last form shows where `mem` has to go.  It was made outside the program, so its table outlived the first run: that run chose blue, and every later run found blue in the table, so enumeration reported a certainty that isn't there.  A memoized random function must be made inside the program, as in `eyes`, so that each run starts with an empty table, and decides afresh.

<ul class="pager">
  <li class="previous"><a href="/book/2-18-08-exact/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-18-10-generative/">Next &raquo;</a><li>
</ul>
