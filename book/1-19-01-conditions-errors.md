<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-conditions/">Conditions and Error Handling</a></li>
  <li class="active">Conditions and Errors</li>
</ol>

## Exercise 1.19.1

# Conditions and Errors

When something goes wrong, Lisp makes an object to describe it.  You've already met several of them by name: `DIVISION-BY-ZERO`, `UNBOUND-VARIABLE` and `PARSE-ERROR`.  Each one is a *condition*, an object that says what happened, and like every other object in Lisp, it has a type.

The types form a hierarchy.  This is only part of it, but it has most of the ones you'll meet in this chapter:

```mermaid
flowchart TD
    condition --> serious["serious-condition"]
    condition --> warning
    serious --> error
    error --> arith["arithmetic-error"] --> div["division-by-zero"]
    error --> type["type-error"]
    error --> parse["parse-error"]
    error --> cell["cell-error"]
    cell --> unbound["unbound-variable"]
    cell --> undef["undefined-function"]
```

### In the REPL

```lisp
(subtypep 'division-by-zero 'error)

(subtypep 'error 'condition)

(subtypep 'warning 'condition)

(subtypep 'warning 'error)

(defparameter *trouble*
  (make-condition 'simple-error
                  :format-control "Out of ~A."
                  :format-arguments '("water")))

(typep *trouble* 'error)

(typep *trouble* 'warning)

(format nil "~A" *trouble*)

(typep "Out of water." 'condition)
```

### What You Should See

```lisp
* (subtypep 'division-by-zero 'error)
T
T

* (subtypep 'error 'condition)
T
T

* (subtypep 'warning 'condition)
T
T

* (subtypep 'warning 'error)
NIL
T

* (defparameter *trouble*
    (make-condition 'simple-error
                    :format-control "Out of ~A."
                    :format-arguments '("water")))
*TROUBLE*

* (typep *trouble* 'error)
T

* (typep *trouble* 'warning)
NIL

* (format nil "~A" *trouble*)
"Out of water."

* (typep "Out of water." 'condition)
NIL
```

`subtypep` asks whether every object of the first type is also of the second, and its second value is true when it's sure of its answer.  Every error is a condition, and so is every warning, but a warning isn't an error.  A condition doesn't even have to be bad news: it only has to be worth telling someone about.

`make-condition` makes a condition without doing anything else with it.  You give it a type, and *initargs*, keyword arguments that fill in the details.  `simple-error` is the type you get when you call `error` with a string, and its two initargs are the control string and arguments for `format`.  Notice that nothing went wrong when you made it.  An error object just sits there, like any other object, until somebody signals it.

Printing a condition with `~A` gives you its *report*, the message that you'd see in the debugger.  The last form is the counterexample: a string that says the same thing is only a string.  It has no type to tell a program what kind of trouble it's in, and that's exactly what the rest of this chapter depends on.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-00-conditions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-02-signalling/">Next &raquo;</a><li>
</ul>
