<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-probabilistic/">Probabilistic Programming</a></li>
  <li class="active">Compiling Models</li>
</ol>

## Exercise 2.17.14

# Compiling Models


An observation can be checked as soon as every variable it mentions has a value.  Checking it then, instead of at the end, means that a run that's going to be rejected stops early, and for enumeration that means every path below that point is never explored.  The macro can do this, because it knows the order of the bindings and can see which variables each clause mentions.

The compiled form nests one `let` for each binding, in order, and puts each clause just after the binding of the last variable it mentions, keeping the clauses that land in the same place in the order they were written.  As in Chapter 2.16, a variable is mentioned if its symbol occurs anywhere in the clause, which can only make a clause wait longer than it needs to, never check it too soon.

Add to the end of `model.lisp`:

```lisp
(defun occurs-p (symbol form)
  "Return true if SYMBOL occurs anywhere in FORM."
  (cond ((eq symbol form) t)
        ((consp form) (or (occurs-p symbol (car form)) (occurs-p symbol (cdr form))))
        (t nil)))

(defun last-mentioned (form names)
  "Return the last of NAMES that FORM mentions, or NIL if it mentions none of them."
  (find-if (lambda (name) (occurs-p name form)) names :from-end t))

(defun model-body (bindings clauses result names)
  "Return a form that binds BINDINGS in turn, with each of CLAUSES just after the binding of the last
of NAMES it mentions, and then returns RESULT."
  (if (null bindings)
      result
      (let* ((name (first (first bindings)))
             (here (remove-if-not (lambda (clause)
                                    (eq (last-mentioned (second clause) names) name))
                                  clauses)))
        `(let (,(first bindings))
           ,@(mapcar #'clause-form here)
           ,(model-body (rest bindings) clauses result names)))))
```

Replace `model` in `model.lisp` with:

```lisp
(defmacro model (bindings &body clauses)
  "Return a probabilistic program: a function of no arguments that binds BINDINGS in turn, as LET*
does, checks each (:OBSERVE TEST) and (:WEIGH WEIGHT) of CLAUSES as soon as the variables it
mentions have values, and returns the expression of the last clause, (:RETURN EXPRESSION)."
  `(lambda ()
     ,(model-body bindings (butlast clauses) (second (car (last clauses))) (mapcar #'first bindings))))
```

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "prob.lisp")

(load "model.lisp")

(macroexpand-1 '(model ((a (flip)) (b (flip)) (c (flip)))
                  (:observe (or a b))
                  (:weigh (if c 2 1))
                  (:observe a)
                  (:return (list a b c))))

(defparameter *ten-flips*
  (model ((a (flip 1/10)) (b (flip)) (c (flip)) (d (flip)) (e (flip))
          (f (flip)) (g (flip)) (h (flip)) (i (flip)) (j (flip)))
    (:observe (and a b))
    (:return (count t (list a b c d e f g h i j)))))

(rounded (query *ten-flips*))

*runs*

(progn (query *ten-flips* :method :rejection :samples 1000) *runs*)
```

### What You Should See

```lisp
* (ql:quickload "cl-isaac" :silent t)
("cl-isaac")

* (load "prob.lisp")
T

* (load "model.lisp")
T

* (macroexpand-1 '(model ((a (flip)) (b (flip)) (c (flip)))
                    (:observe (or a b))
                    (:weigh (if c 2 1))
                    (:observe a)
                    (:return (list a b c))))
(LAMBDA ()
  (LET ((A (FLIP)))
    (OBSERVE A)
    (LET ((B (FLIP)))
      (OBSERVE (OR A B))
      (LET ((C (FLIP)))
        (FACTOR
         (IF C
             2
             1))
        (LIST A B C)))))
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
517

* (progn (query *ten-flips* :method :rejection :samples 1000) *runs*)
19921
```

The expansion checks `(:observe a)` right after `a` is bound, before `b` is even chosen, and `(:observe (or a b))` after `b`; the weight on `c` comes after `c`.  The order of clauses that land in the same place is kept, but clauses in different places run in binding order, not written order, which doesn't change the answer, since observations and weights commute: rejecting a run, and multiplying its weight, give the same result in any order.

The ten-flip model gives the same distribution as before, in far fewer runs: the paths where `a` or `b` is false now stop after one or two choices, and only the quarter of paths where both are true go on to explore the other eight flips.  Rejection sampling gains nothing from the move, because it samples every choice anyway and throws a rejected run away whole, though each rejected run now stops sooner, and costs less.  This is the kind of optimization only a language can make: a library function receives a finished `lambda`, and can't see inside it.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-13-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-15-checking/">Next &raquo;</a><li>
</ul>
