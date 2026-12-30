<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-11-00-functions/">Functions and Macros</a></li>
  <li class="active">Splicing</li>
</ol>

## Exercise 1.11.17

# Splicing

An unquote puts one value into a backquoted template.  When the value is a list and you want its *elements* in the template instead, use `,@` instead of a comma.  This is called *splicing*, and it works much like `append`, which you met in Chapter 1.4.  It's how a macro puts a `&body`---a list of forms---into its expansion.

### In the REPL

```lisp
(defparameter *crew* '(zeb deety hilda))

`(aboard ,*crew* today)

`(aboard ,@*crew* today)

`(aboard ,@*crew*)

`(aboard ,@'() today)

(defmacro my-when (test &body body)
  `(if ,test (progn ,@body) nil))

(macroexpand-1 '(my-when (> fuel 0) (print fuel) (burn fuel)))

(my-when t
  (format t "Hello, ~A.~%" "Gay Deceiver")
  :done)

(defmacro my-when-wrong (test &body body)
  `(if ,test (progn ,body) nil))

(macroexpand-1 '(my-when-wrong (> fuel 0) (print fuel) (burn fuel)))
```

### What You Should See

```lisp
* (defparameter *crew* '(zeb deety hilda))
*CREW*

* `(aboard ,*crew* today)
(ABOARD (ZEB DEETY HILDA) TODAY)

* `(aboard ,@*crew* today)
(ABOARD ZEB DEETY HILDA TODAY)

* `(aboard ,@*crew*)
(ABOARD ZEB DEETY HILDA)

* `(aboard ,@'() today)
(ABOARD TODAY)

* (defmacro my-when (test &body body)
    `(if ,test (progn ,@body) nil))
MY-WHEN

* (macroexpand-1 '(my-when (> fuel 0) (print fuel) (burn fuel)))
(IF (> FUEL 0)
    (PROGN (PRINT FUEL) (BURN FUEL))
    NIL)
T

* (my-when t
    (format t "Hello, ~A.~%" "Gay Deceiver")
    :done)
Hello, Gay Deceiver.
:DONE

* (defmacro my-when-wrong (test &body body)
    `(if ,test (progn ,body) nil))
MY-WHEN-WRONG

* (macroexpand-1 '(my-when-wrong (> fuel 0) (print fuel) (burn fuel)))
(IF (> FUEL 0)
    (PROGN ((PRINT FUEL) (BURN FUEL)))
    NIL)
T
```

`,*crew*` puts the whole list into the template as a single element; `,@*crew*` splices its three elements in, as if the parentheses around them weren't there.  Splicing in an empty list adds nothing at all.  Spliced at the end of a template, a list may share structure with the result, so don't splice a list you're going to modify; you saw shared structure in Exercise 1.4.18.

`my-when` works like the standard `when`: if the test is true, it runs every form of its body, and returns the value of the last.  The body is a list of forms, so `,@body` splices them into the `progn`.  `my-when-wrong` uses a comma where it needs `,@`, and its expansion puts the whole list of forms inside the `progn` as a single form, `((print fuel) (burn fuel))`, which isn't valid code: its first element is a list, not the name of a function.  `macroexpand-1` makes mistakes like this easy to spot, which is why it's worth checking every new macro with it before you use it.

<ul class="pager">
  <li class="previous"><a href="/book/1-11-16-unquoting/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-11-18-variable-capture/">Next &raquo;</a><li>
</ul>
