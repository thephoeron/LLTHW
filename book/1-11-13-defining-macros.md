<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-11-00-functions/">Functions and Macros</a></li>
  <li class="active">Defining Macros</li>
</ol>

## Exercise 1.11.13

# Defining Macros

A *macro* is a function that writes code.  When the evaluator or the compiler meets a call to a macro, it doesn't evaluate the arguments: it passes them to the macro as they are, unevaluated forms, and the macro returns a new form, its *expansion*, which is evaluated in place of the original call.  You define a macro with `defmacro`, which looks just like `defun`, and in Exercise 1.9.15 you wrote one, `unless-passed`, that built its expansion with `list` and `cons`.  This exercise builds another the same way.

### In the REPL

```lisp
(defmacro unless-zero (n &body body)
  (list 'if (list 'zerop n) nil (cons 'progn body)))

(unless-zero 3 (print "fuel left") :go)

(unless-zero 0 (print "fuel left") :go)

(defun refuel (tank)
  (unless-zero tank
    (format t "Topping up ~D litres.~%" tank)
    (* tank 2)))

(refuel 40)

(refuel 0)

(defmacro show-form (form)
  (list 'quote form))

(show-form (+ 1 2))

(show-form (this is not lisp code))
```

### What You Should See

```lisp
* (defmacro unless-zero (n &body body)
    (list 'if (list 'zerop n) nil (cons 'progn body)))
UNLESS-ZERO

* (unless-zero 3 (print "fuel left") :go)

"fuel left" 
:GO

* (unless-zero 0 (print "fuel left") :go)
NIL

* (defun refuel (tank)
    (unless-zero tank
      (format t "Topping up ~D litres.~%" tank)
      (* tank 2)))
REFUEL

* (refuel 40)
Topping up 40 litres.
80

* (refuel 0)
NIL

* (defmacro show-form (form)
    (list 'quote form))
SHOW-FORM

* (show-form (+ 1 2))
(+ 1 2)

* (show-form (this is not lisp code))
(THIS IS NOT LISP CODE)
```

`unless-zero` takes a number form and a body, and expands into an `if` that runs the body, wrapped in a `progn`, only when the number isn't zero.  You call it like a function, but the body is never evaluated when the number is zero---no function can do that, since a function's arguments are all evaluated before it's called.  `print` writes a newline before its output and a space after it, as you saw in Chapter 1.2, which is why the output looks the way it does.

`refuel` uses `unless-zero` inside a function, where `tank` is a variable: the macro receives the symbol `tank`, not its value, and puts it into the `zerop` form it builds.  The expansion is code, and code can refer to variables.

`show-form` makes the point plainly.  It returns its argument quoted, so you get back exactly the form you wrote, unevaluated---even when it isn't valid code at all.  A macro's arguments are data, and its result is code: that's all a macro is.  Building the code with `list` and `cons` gets tiresome quickly, though, and the next few exercises introduce a much easier way.

<ul class="pager">
  <li class="previous"><a href="/book/1-11-12-more-y-combinator/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-11-14-macro-expansion/">Next &raquo;</a><li>
</ul>
