<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-11-00-functions/">Functions and Macros</a></li>
  <li class="active">Backquote Syntax</li>
</ol>

## Exercise 1.11.15

# Backquote Syntax

Writing a macro's expansion with `list` and `cons` means describing the code you want instead of writing it.  *Backquote*, the backtick character, lets you write a template of the form instead: it works like a quote, except that inside it, a comma marks a part to evaluate and fill in.  If you worked through Extra Credit Exercise 1.4.20, you've used backquote to build lists; the next three exercises cover it fully, with macros in mind.

### In the REPL

```lisp
'(lazarus ira hamadryad)

`(lazarus ira hamadryad)

`(lazarus ira and hamadryad make ,(+ 1 1 1))

(defmacro unless-zero (n &body body)
  `(if (zerop ,n) nil (progn ,@body)))

(macroexpand-1 '(unless-zero fuel (print fuel) :go))

(unless-zero 3 (print "fuel left") :go)
```

### What You Should See

```lisp
* '(lazarus ira hamadryad)
(LAZARUS IRA HAMADRYAD)

* `(lazarus ira hamadryad)
(LAZARUS IRA HAMADRYAD)

* `(lazarus ira and hamadryad make ,(+ 1 1 1))
(LAZARUS IRA AND HAMADRYAD MAKE 3)

* (defmacro unless-zero (n &body body)
    `(if (zerop ,n) nil (progn ,@body)))
UNLESS-ZERO

* (macroexpand-1 '(unless-zero fuel (print fuel) :go))
(IF (ZEROP FUEL)
    NIL
    (PROGN (PRINT FUEL) :GO))
T

* (unless-zero 3 (print "fuel left") :go)

"fuel left" 
:GO
```

The quoted list and the backquoted list are the same: with no commas inside, a backquote is just a quote.  In the third form, the comma before `(+ 1 1 1)` makes an exception: that one form is evaluated, and its value takes its place in the list.

Now look at `unless-zero` again.  The backquoted template looks almost exactly like the expansion that `macroexpand-1` shows: `,n` fills in the number form, and `,@body`, which the exercise after next explains, fills in the forms of the body.  Compare it to the version in Exercise 1.11.13, built with `list` and `cons`: you can read this one at a glance.

Backquote is a feature of the Lisp reader, from Chapter 1.3, and it works anywhere, not only in macros.  But macros are where you'll use it most, because a macro's job is to build code, and backquote lets you write the code you want with holes in it.

<ul class="pager">
  <li class="previous"><a href="/book/1-11-14-macro-expansion/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-11-16-unquoting/">Next &raquo;</a><li>
</ul>
