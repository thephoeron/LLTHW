<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-07-00-metaprogramming/">Metaprogramming</a></li>
  <li class="active">Matching Patterns</li>
</ol>

## Exercise 2.7.16

# Matching Patterns


A pattern matcher takes a pattern and a form, and returns the *bindings* of the pattern variables, the form each one matched, or says that the form doesn't match.  It's a recursive function on two trees at once.  A pattern variable matches anything, unless it was already bound, in which case it has to match the same thing again; any other atom matches only itself; and a cons matches a cons whose `car` and `cdr` match.  A template is filled by the reverse: every pattern variable in it is replaced by what it was bound to.

Both functions go in the file for the language, with `pattern-variable-p` from the last exercise.

Create `rewrite.lisp`:

```lisp
;;;; rewrite.lisp -- rewrite rules for Lisp code

(defun pattern-variable-p (thing)
  "Return true if THING is a pattern variable, a symbol whose name starts with ?."
  (and (symbolp thing)
       (> (length (symbol-name thing)) 1)
       (char= (char (symbol-name thing) 0) #\?)))

(defun match-pattern (pattern form &optional (bindings '()))
  "Match PATTERN against FORM, extending BINDINGS, an alist.  Return the
bindings and T on success, or NIL and NIL on failure."
  (cond ((pattern-variable-p pattern)
         (let ((bound (assoc pattern bindings)))
           (cond ((null bound) (values (acons pattern form bindings) t))
                 ((equal (cdr bound) form) (values bindings t))
                 (t (values nil nil)))))
        ((atom pattern)
         (if (eql pattern form) (values bindings t) (values nil nil)))
        ((atom form) (values nil nil))
        (t (multiple-value-bind (bindings ok)
               (match-pattern (car pattern) (car form) bindings)
             (if ok
                 (match-pattern (cdr pattern) (cdr form) bindings)
                 (values nil nil))))))

(defun fill-template (template bindings)
  "Return TEMPLATE with each pattern variable replaced by its value in BINDINGS."
  (cond ((pattern-variable-p template) (cdr (assoc template bindings)))
        ((atom template) template)
        (t (cons (fill-template (car template) bindings)
                 (fill-template (cdr template) bindings)))))
```

### In the REPL

```lisp
(load "rewrite.lisp")

(match-pattern '(+ ?x 0) '(+ (* volume 1) 0))

(match-pattern '(+ ?x 0) '(+ volume 1))

(match-pattern '(- ?x ?x) '(- (sin angle) (sin angle)))

(match-pattern '(- ?x ?x) '(- (sin angle) (cos angle)))

(match-pattern '(f ?x ?y) '(f 1))

(fill-template '(* ?y ?x) '((?x . volume) (?y . 2)))

(multiple-value-bind (bindings ok) (match-pattern '(* ?x (+ ?y ?z)) '(* a (+ b c)))
  (when ok
    (fill-template '(+ (* ?x ?y) (* ?x ?z)) bindings)))
```

### What You Should See

```lisp
* (load "rewrite.lisp")
T

* (match-pattern '(+ ?x 0) '(+ (* volume 1) 0))
((?X * VOLUME 1))
T

* (match-pattern '(+ ?x 0) '(+ volume 1))
NIL
NIL

* (match-pattern '(- ?x ?x) '(- (sin angle) (sin angle)))
((?X SIN ANGLE))
T

* (match-pattern '(- ?x ?x) '(- (sin angle) (cos angle)))
NIL
NIL

* (match-pattern '(f ?x ?y) '(f 1))
NIL
NIL

* (fill-template '(* ?y ?x) '((?x . volume) (?y . 2)))
(* 2 VOLUME)

* (multiple-value-bind (bindings ok) (match-pattern '(* ?x (+ ?y ?z)) '(* a (+ b c)))
    (when ok
      (fill-template '(+ (* ?x ?y) (* ?x ?z)) bindings)))
(+ (* A B) (* A C))
```

The first match binds `?x` to the whole form `(* volume 1)`, and returns `T` as its second value.  The binding prints as `(?X * VOLUME 1)`, which is the dotted pair of `?x` and `(* volume 1)`, since a cons whose `cdr` is a list prints as one list.  The second match fails, because `1` isn't `0`, and returns `NIL` twice, so that failure can't be confused with a match that bound nothing.  `(- ?x ?x)` only matches when both arguments are `equal`, which is why the same `?x` matched two copies of `(sin angle)`, but not a `sin` and a `cos`.  `(f ?x ?y)` doesn't match `(f 1)`, because the pattern's list is longer than the form's, and the matcher meets `nil` in the form where the pattern still has a cons.

`fill-template` puts the bindings back into a template, and the last form uses both functions as a rule would: it matches a product over a sum, and fills a template that distributes the product, `(+ (* a b) (* a c))`.

That's all a pattern matcher needs to be: two short recursive functions.  Real matchers, like the one in the trivia library, add more kinds of pattern, such as patterns that match any number of elements, or test a predicate; this one is enough for the language, and the next exercise puts it to work on code.

<ul class="pager">
  <li class="previous"><a href="/book/2-07-15-rewrite-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-17-rewriting/">Next &raquo;</a><li>
</ul>
