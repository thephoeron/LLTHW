<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-08-00-variables/">Variables, Parameters, and Constants</a></li>
  <li class="active">Rebinding Special Variables</li>
</ol>

## Exercise 1.8.10

# Rebinding Special Variables

A special variable can be bound with `let` too, and then something very different happens.  The new binding is *dynamic*: it lasts while the `let` runs, and every function called from inside the `let` sees it, even a function defined somewhere else entirely.  When the `let` returns, the old binding comes back.  A lexical variable works the opposite way: only the code written inside its `let` can see it, no matter who calls what.

### In the REPL

```lisp
(defparameter *location* "Centerville")

(defun where-is-kip ()
  *location*)

(where-is-kip)

(let ((*location* "Tombaugh Station"))
  (where-is-kip))

(where-is-kip)

(let ((place "Pluto"))
  (defun where-is-peewee ()
    place))

(where-is-peewee)

(let ((place "Lanador"))
  (list place (where-is-peewee)))
```

### What You Should See

```lisp
* (defparameter *location* "Centerville")
*LOCATION*

* (defun where-is-kip ()
    *location*)
WHERE-IS-KIP

* (where-is-kip)
"Centerville"

* (let ((*location* "Tombaugh Station"))
    (where-is-kip))
"Tombaugh Station"

* (where-is-kip)
"Centerville"

* (let ((place "Pluto"))
    (defun where-is-peewee ()
      place))
WHERE-IS-PEEWEE

* (where-is-peewee)
"Pluto"

* (let ((place "Lanador"))
    (list place (where-is-peewee)))
("Lanador" "Pluto")
```

`where-is-kip` refers to the special variable `*location*`.  Called normally, it sees the global value, `"Centerville"`.  Called from inside a `let` that binds `*location*`, it sees `"Tombaugh Station"`, even though the `let` is nowhere near the function's definition.  After the `let`, the global value is back.

`where-is-peewee` is defined inside a `let` that binds the lexical variable `place`, so its body can see that binding, and it keeps seeing it after the `let` has returned---a function that holds on to a lexical binding like this is called a *closure*, and Chapter 1.10 is all about them.  But the `let` that binds `place` to `"Lanador"` has no effect on it.  Inside that `let`, `place` is `"Lanador"`, but the binding is lexical, so only the code written inside the `let` can see it; `where-is-peewee` was written elsewhere, and it still returns `"Pluto"`.

This is what makes special variables so useful, and so dangerous.  You can change how a function behaves without passing it an argument---but only if you know which variables it uses.

<ul class="pager">
  <li class="previous"><a href="/book/1-08-09-parameters-objects/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-08-11-special-parameters/">Next &raquo;</a><li>
</ul>
