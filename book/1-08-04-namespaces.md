<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-08-00-variables/">Variables, Parameters, and Constants</a></li>
  <li class="active">Variable and Function Namespaces</li>
</ol>

## Exercise 1.8.4

# Variable and Function Namespaces

Common Lisp is a *Lisp-2*: a symbol can name a variable and a function at the same time, because variables and functions live in separate *namespaces*.  Which one you get depends on where the symbol appears.  As the first element of a form that is evaluated, it names a function; anywhere else, it names a variable.  `fboundp` asks whether a symbol names a function, and `boundp` whether it names a global variable with a value; `symbol-function` and `function` return the function a symbol names.

### In the REPL

```lisp
(defun oscar ()
  "Oscar the Mechanical Man")

(let ((oscar "a used space suit"))
  (list oscar (oscar)))

(fboundp 'oscar)

(boundp 'oscar)

(symbol-function 'oscar)

(function oscar)

(funcall (function oscar))
```

### What You Should See

```lisp
* (defun oscar ()
    "Oscar the Mechanical Man")
OSCAR

* (let ((oscar "a used space suit"))
    (list oscar (oscar)))
("a used space suit" "Oscar the Mechanical Man")

* (fboundp 'oscar)
#<FUNCTION OSCAR>

* (boundp 'oscar)
NIL

* (symbol-function 'oscar)
#<FUNCTION OSCAR>

* (function oscar)
#<FUNCTION OSCAR>

* (funcall (function oscar))
"Oscar the Mechanical Man"
```

Inside the `let`, `oscar` names a variable and a function at once.  In `(list oscar (oscar))`, the first `oscar` is an argument, so it means the variable; the second is the first element of a form, so it means the function.  Neither gets in the other's way.

`fboundp` returns a true value---in SBCL, the function itself---because `oscar` names a function.  `boundp` returns `NIL`, because the variable `oscar` was a lexical variable of the `let`, and it is gone; lexical variables don't live in the symbol at all.  `symbol-function` and `function` both return the function object, and `funcall` calls it.  You'll learn much more about `function` and `funcall` in Chapter 1.9.

In a *Lisp-1*, such as Scheme, the variable `oscar` would have hidden the function inside the `let`, and `(oscar)` would have tried to call a string.  Exercise 1.13.3 comes back to this, using `inspect` to show both namespaces in the same symbol.

<ul class="pager">
  <li class="previous"><a href="/book/1-08-03-binding-assignment/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-08-05-defvar/">Next &raquo;</a><li>
</ul>
