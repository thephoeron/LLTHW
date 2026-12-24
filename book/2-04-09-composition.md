<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-04-00-pure-functional/">Pure Functional Programming</a></li>
  <li class="active">Composition</li>
</ol>

## Exercise 2.4.9

# Composition


In the pure frame, functions are the parts you build with, and the commonest way to join two parts is to *compose* them: `(compose f g)` is the function that applies `g` and then `f` to the result.  Alexandria, from Chapter 1.26, has `compose`, and two ways to fix some of a function's arguments: `curry` fixes the first ones, and `rcurry` fixes the last ones.  With them you can define a function without ever naming its argument, a style called *point-free*.

### In the REPL

```lisp
(ql:quickload "alexandria" :silent t)

(defparameter *names* '("jubal" "anne" "jill" "mike" "duke"))

(funcall (alexandria:compose #'length #'string-trim) " " "  pool  ")

(defparameter *initial* (alexandria:compose #'char-upcase (alexandria:rcurry #'char 0))
  "A function that returns the capitalized first letter of a name.")

(mapcar *initial* *names*)

(defparameter *add-tax* (alexandria:curry #'* 11/10))

(mapcar *add-tax* '(10 20 30))

(defun capitalized-names (names)
  "Return NAMES with their first letters capitalized, longest first."
  (stable-sort (mapcar #'string-capitalize names) #'> :key #'length))

(capitalized-names *names*)

(mapcar (lambda (name) (char-upcase (char name 0))) *names*)
```

### What You Should See

```lisp
* (ql:quickload "alexandria" :silent t)
("alexandria")

* (defparameter *names* '("jubal" "anne" "jill" "mike" "duke"))
*NAMES*

* (funcall (alexandria:compose #'length #'string-trim) " " "  pool  ")
4

* (defparameter *initial* (alexandria:compose #'char-upcase (alexandria:rcurry #'char 0))
    "A function that returns the capitalized first letter of a name.")
*INITIAL*

* (mapcar *initial* *names*)
(#\J #\A #\J #\M #\D)

* (defparameter *add-tax* (alexandria:curry #'* 11/10))
*ADD-TAX*

* (mapcar *add-tax* '(10 20 30))
(11 22 33)

* (defun capitalized-names (names)
    "Return NAMES with their first letters capitalized, longest first."
    (stable-sort (mapcar #'string-capitalize names) #'> :key #'length))
CAPITALIZED-NAMES

* (capitalized-names *names*)
("Jubal" "Anne" "Jill" "Mike" "Duke")

* (mapcar (lambda (name) (char-upcase (char name 0))) *names*)
(#\J #\A #\J #\M #\D)
```

`compose` takes its functions in the order you'd write them in nested calls, last applied first, so `(compose #'length #'string-trim)` trims and then measures.  Arguments go to the rightmost function, which is why the first example passes both of `string-trim`'s arguments, and gets 4.

`*initial*` is defined point-free: `(rcurry #'char 0)` is a function that takes a string and returns its first character, and composing it with `char-upcase` gives the capitalized initial.  `*add-tax*` fixes the first argument of `*`.  Both are values, made by functions from other functions, and both are pure, because the functions they're made from are.

The last two forms are the honest comparison.  `capitalized-names` is ordinary code, and the `lambda` at the end does the same job as `*initial*` in one readable line.  Composition is at its best for short chains of well-named functions, and in code that builds functions at run time, as Anne's pipelines will; when it needs a `curry` inside a `compose` inside another `compose`, a `lambda` with a named argument is usually clearer.  `capitalized-names` also shows a safe use of `stable-sort`, which is destructive, on the fresh list that `mapcar` made.

<ul class="pager">
  <li class="previous"><a href="/book/2-04-08-fset/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-04-10-folds/">Next &raquo;</a><li>
</ul>
