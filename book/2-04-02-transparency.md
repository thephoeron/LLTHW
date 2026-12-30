<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-04-00-pure-functional/">Pure Functional Programming</a></li>
  <li class="active">Referential Transparency</li>
</ol>

## Exercise 2.4.2

# Referential Transparency


Because a pure function's result depends only on its arguments, you can always replace a call to it by its value, and the program means the same thing.  That property is called *referential transparency*: an expression refers to its value, transparently, with nothing hidden behind it.  It's what lets you read pure code the way you read algebra, by substituting equals for equals.

The REPL is the place to see it.  Take an expression, replace part of it by that part's value, and check that the whole is unchanged.  Then try the same with an impure function, and watch it break.

### In the REPL

```lisp
(defun area (width height)
  "Return the area of a rectangle.  Pure."
  (* width height))

(+ (area 3 4) (area 3 4))

(+ 12 12)

(let ((a (area 3 4)))
  (+ a a))

(defvar *visits* 0
  "How many times VISIT has been called.")

(defun visit ()
  "Count a visit, and return the count.  Impure."
  (incf *visits*))

(+ (visit) (visit))

(let ((v (visit)))
  (+ v v))
```

### What You Should See

```lisp
* (defun area (width height)
    "Return the area of a rectangle.  Pure."
    (* width height))
AREA

* (+ (area 3 4) (area 3 4))
24

* (+ 12 12)
24

* (let ((a (area 3 4)))
    (+ a a))
24

* (defvar *visits* 0
    "How many times VISIT has been called.")
*VISITS*

* (defun visit ()
    "Count a visit, and return the count.  Impure."
    (incf *visits*))
VISIT

* (+ (visit) (visit))
3

* (let ((v (visit)))
    (+ v v))
6
```

The three expressions with `area` all give 24, because `(area 3 4)` is 12 wherever it appears.  You can compute it once and use the value twice, as the `let` does, or compute it twice; the program can't tell the difference.

`visit` breaks the rule.  `(+ (visit) (visit))` gives 3, the first visit plus the second, and the `let` that looks like the same program gives 6, the third visit twice.  Replacing two calls by one call's value changed the answer, because each call did something besides return a value.

That's why referential transparency matters in practice.  A compiler may compute a pure expression once and reuse it, move it out of a loop, compute it in parallel, or not compute it at all if its value is never used, and you can do the same when you refactor.  With an impure function, each of those changes is a change in meaning, and you have to know what the function does to know whether it's safe.  In the pure frame, the value of every expression is the whole story.

<ul class="pager">
  <li class="previous"><a href="/book/2-04-01-purity/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-04-03-equational/">Next &raquo;</a><li>
</ul>
