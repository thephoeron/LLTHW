<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Logical Operators</li>
</ol>

## Exercise 1.27.1

# Logical Operators

In Exercise 1.13.10, you used `and`, `or`, and `not` to combine conditions.  Logic has a few more operators that the Standard leaves for you to write, and the most important of them is *implication*, the "if... then..." of everyday reasoning.  "If the ship is docked, then the hatch is open" is only false in one situation, when the ship is docked and the hatch is closed.  When the ship isn't docked, the statement makes no claim about the hatch at all, so it's considered to be true either way.

### In the File

Create a folder named `math` for this chapter, and start Lisp from there.  Then, create `logic.lisp`:

```lisp
(defun implies (p q)
  "Return true unless P is true and Q is false."
  (or (not p) q))

(defun equivalent (p q)
  "Return true if P and Q are both true, or both false."
  (eq (not p) (not q)))

(defun exclusive-or (p q)
  "Return true if exactly one of P and Q is true."
  (not (equivalent p q)))
```

### In the REPL

```lisp
(load "logic.lisp")

(implies t nil)

(implies nil nil)

(implies nil t)

(implies :docked :open)

(equivalent :docked 42)

(eq :docked 42)

(exclusive-or t nil)

(exclusive-or t t)

(or t (print :evaluated))

(implies nil (print :evaluated))
```

### What You Should See

```lisp
* (load "logic.lisp")
T

* (implies t nil)
NIL

* (implies nil nil)
T

* (implies nil t)
T

* (implies :docked :open)
:OPEN

* (equivalent :docked 42)
T

* (eq :docked 42)
NIL

* (exclusive-or t nil)
T

* (exclusive-or t t)
NIL

* (or t (print :evaluated))
T

* (implies nil (print :evaluated))

:EVALUATED
T
```

Since every object other than `NIL` counts as true in Common Lisp, two values can both be true without being the same object, and you can't compare them with `eq` alone.  By applying `not` to each of them first, `equivalent` reduces them to `T` or `NIL`, where `eq` gives you the right answer.  `exclusive-or` is then just the opposite of `equivalent`.

Like `or`, `implies` returns whichever value made it true, which is why you get `:OPEN` back in the fourth example.  This is as useful here as it is with `or`, as long as you only test the result for being true or false.

The last two examples show the one thing that `implies` can't do.  `or` is a macro, and stops as soon as it finds a true value, without evaluating the rest of its arguments.  `implies` is a function, and the arguments to a function are always evaluated before it's called, even when the first one has already settled the matter.  In exchange, you can pass `implies` to other functions with `#'implies`, which isn't possible with `and` or `or`, and we will be depending on that in the next two exercises.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-00-logic-and-more-math/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-02-truth-tables/">Next &raquo;</a><li>
</ul>
