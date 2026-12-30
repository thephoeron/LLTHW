<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-11-00-functions/">Functions and Macros</a></li>
  <li class="active">Unquoting</li>
</ol>

## Exercise 1.11.16

# Unquoting

A comma inside a backquote is called an *unquote*: it turns evaluation back on for the form that follows it, as you saw in the last exercise.  Any form can follow a comma, and commas can appear at any depth inside the backquoted structure.  This exercise also shows a trap that's easy to fall into when a macro uses an unquoted argument more than once.

### In the REPL

```lisp
(defparameter *ship* "Gay Deceiver")

`(the ship is ,*ship*)

`(the ship is *ship*)

`(the ship is ,'*ship*)

`(crew (,(string-upcase "zeb") ,(string-upcase "deety")) captain ,(string-capitalize "zebadiah"))

(defmacro square-of (x)
  `(* ,x ,x))

(square-of 12)

(macroexpand-1 '(square-of (incf counter)))

(defparameter *counter* 3)

(square-of (incf *counter*))

*counter*
```

### What You Should See

```lisp
* (defparameter *ship* "Gay Deceiver")
*SHIP*

* `(the ship is ,*ship*)
(THE SHIP IS "Gay Deceiver")

* `(the ship is *ship*)
(THE SHIP IS *SHIP*)

* `(the ship is ,'*ship*)
(THE SHIP IS *SHIP*)

* `(crew (,(string-upcase "zeb") ,(string-upcase "deety")) captain ,(string-capitalize "zebadiah"))
(CREW ("ZEB" "DEETY") CAPTAIN "Zebadiah")

* (defmacro square-of (x)
    `(* ,x ,x))
SQUARE-OF

* (square-of 12)
144

* (macroexpand-1 '(square-of (incf counter)))
(* (INCF COUNTER) (INCF COUNTER))
T

* (defparameter *counter* 3)
*COUNTER*

* (square-of (incf *counter*))
20

* *counter*
5
```

With a comma, `*ship*` is evaluated and its value, the string `"Gay Deceiver"`, goes into the list; without one, the symbol itself stays.  `,'*ship*` evaluates `'*ship*`, which is the symbol, so the result is the same as having no comma at all---a roundabout way of writing it, but you'll sometimes see `,'` in macros.  In the fifth form, commas inside a nested list are filled in too, wherever they appear.

`square-of` multiplies its argument by itself, and `(square-of 12)` is 144.  But the macro puts its argument form into the expansion twice, as `macroexpand-1` shows, so the form is evaluated twice.  With `(incf *counter*)` as the argument, `*counter*` goes from 3 to 4 to 5, and the result is 4 × 5, 20, not the square of anything.  The person calling `square-of` can't tell that from the call, which looks like a function call.  A macro should evaluate each of its arguments exactly once, in the order they appear, unless it has a good reason not to and says so.  Exercise 1.11.18 shows how to fix `square-of`.

<ul class="pager">
  <li class="previous"><a href="/book/1-11-15-backquote/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-11-17-splicing/">Next &raquo;</a><li>
</ul>
