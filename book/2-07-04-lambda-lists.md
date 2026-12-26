<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-07-00-metaprogramming/">Metaprogramming</a></li>
  <li class="active">Macro Lambda Lists</li>
</ol>

## Exercise 2.7.4

# Macro Lambda Lists


A macro's lambda list is a *destructuring* lambda list: wherever a function's lambda list would have a parameter, a macro's can have a whole lambda list, which takes apart the argument in that position.  That's why `dolist` can take `(variable list)` as its first argument, and `with-open-file` its `(stream path &rest options)`.  Three more keywords are allowed: `&body`, which is `&rest` but tells editors and the pretty printer that the rest is code; `&whole`, which binds the entire macro form; and `&environment`, which binds the lexical environment the macro is being expanded in, which Exercise 2.7.13 puts to use.

Here's `do-pairs`, a loop over the consecutive pairs of a list, whose first argument is destructured into two variables and a list.

### In the REPL

```lisp
(defmacro do-pairs (((first second) list &optional result) &body body)
  "Run BODY with FIRST and SECOND bound to each consecutive pair of LIST,
and return RESULT."
  (let ((tail (gensym "TAIL")))
    `(do ((,tail ,list (rest ,tail)))
         ((null (rest ,tail)) ,result)
       (let ((,first (first ,tail))
             (,second (second ,tail)))
         ,@body))))

(do-pairs ((from to) '("Earth" "Secundus" "Tertius" "Boondock"))
  (format t "~&~A to ~A~%" from to))

(let ((total 0))
  (do-pairs ((a b) '(1 4 9 16 25) total)
    (incf total (- b a))))

(defmacro show-form (&whole form &rest arguments)
  "Return the whole form that called this macro, and how many arguments it had."
  `'(,form has ,(length arguments) arguments))

(show-form 1 2 3)

(do-pairs (from to '(1 2))
  (print from))
```

### What You Should See

```lisp
* (defmacro do-pairs (((first second) list &optional result) &body body)
    "Run BODY with FIRST and SECOND bound to each consecutive pair of LIST,
and return RESULT."
    (let ((tail (gensym "TAIL")))
      `(do ((,tail ,list (rest ,tail)))
           ((null (rest ,tail)) ,result)
         (let ((,first (first ,tail))
               (,second (second ,tail)))
           ,@body))))
DO-PAIRS

* (do-pairs ((from to) '("Earth" "Secundus" "Tertius" "Boondock"))
    (format t "~&~A to ~A~%" from to))
Earth to Secundus
Secundus to Tertius
Tertius to Boondock
NIL

* (let ((total 0))
    (do-pairs ((a b) '(1 4 9 16 25) total)
      (incf total (- b a))))
24

* (defmacro show-form (&whole form &rest arguments)
    "Return the whole form that called this macro, and how many arguments it had."
    `'(,form has ,(length arguments) arguments))
SHOW-FORM

* (show-form 1 2 3)
((SHOW-FORM 1 2 3) HAS 3 ARGUMENTS)

* (do-pairs (from to '(1 2))
    (print from))
;; Error (PROGRAM-ERROR): Error while parsing arguments to DEFMACRO DO-PAIRS: invalid number of elements in FROM to satisfy lambda list (FIRST SECOND): exactly 2 expected, but got a non-list
```

`do-pairs` takes its first argument apart in one step: a list of two variables, then a list, then an optional result, the same shape as `dolist`'s, but with a pair where `dolist` has one variable.  The first use prints the journey between each pair of planets, and the second adds up the differences between consecutive squares, which are 3, 5, 7 and 9, and returns the total, 24.

`&whole` gives `show-form` the form exactly as written, including the macro's own name, which is useful for error messages that quote the call, and for compiler macros, as Exercise 2.7.9 shows.

The last form gets the shape wrong, with no parentheses around `(from to)` and the list, and the error comes from destructuring, at macroexpansion time, before any code runs: the macro's lambda list is a check on the shape of its call, for free.  The message names what it expected, which isn't always friendly, and Exercises 2.2.17, 2.3.17 and their kind are the way to give a language better ones.

<ul class="pager">
  <li class="previous"><a href="/book/2-07-03-hygiene/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-05-macros-writing-macros/">Next &raquo;</a><li>
</ul>
