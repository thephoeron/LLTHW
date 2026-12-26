<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-07-00-metaprogramming/">Metaprogramming</a></li>
  <li class="active">Programs That Write Programs</li>
</ol>

## Exercise 2.7.1

# Programs That Write Programs


A Lisp program is a list.  `(defun twice (n) (* 2 n))` is a list of four elements, whose last element is a list of three, and a function that builds lists can build it.  Once you have a program as a list, `eval` runs it, as the REPL does with everything you type, and `compile` turns a `lambda` expression into compiled code.  That's metaprogramming at its most direct: code that makes code, and then runs it.

Here's a function that writes the definition of a unit conversion for Minerva, the computer that runs Lazarus Long's household, given the names of two units and a factor.

### In the REPL

```lisp
(defun conversion-definition (from to factor)
  "Return the definition of a function that converts FROM units to TO units."
  (let ((name (intern (format nil "~A-TO-~A" from to))))
    `(defun ,name (amount)
       ,(format nil "Convert AMOUNT from ~(~A~) to ~(~A~)." from to)
       (* amount ,factor))))

(conversion-definition 'tonnes 'kilograms 1000)

(eval (conversion-definition 'tonnes 'kilograms 1000))

(tonnes-to-kilograms 3)

(defparameter *doubler* (compile nil '(lambda (n) (* 2 n))))

(funcall *doubler* 21)

(let ((n 10))
  (eval '(* n 2)))
```

### What You Should See

```lisp
* (defun conversion-definition (from to factor)
    "Return the definition of a function that converts FROM units to TO units."
    (let ((name (intern (format nil "~A-TO-~A" from to))))
      `(defun ,name (amount)
         ,(format nil "Convert AMOUNT from ~(~A~) to ~(~A~)." from to)
         (* amount ,factor))))
CONVERSION-DEFINITION

* (conversion-definition 'tonnes 'kilograms 1000)
(DEFUN TONNES-TO-KILOGRAMS (AMOUNT)
  "Convert AMOUNT from tonnes to kilograms."
  (* AMOUNT 1000))

* (eval (conversion-definition 'tonnes 'kilograms 1000))
TONNES-TO-KILOGRAMS

* (tonnes-to-kilograms 3)
3000

* (defparameter *doubler* (compile nil '(lambda (n) (* 2 n))))
*DOUBLER*

* (funcall *doubler* 21)
42

* (let ((n 10))
    (eval '(* n 2)))
;; Error (UNBOUND-VARIABLE): The variable N is unbound.
```

`conversion-definition` returns an ordinary list, built with backquote from Exercise 1.11.15, that happens to be a `defun`.  Printed, it looks exactly like code you'd type; evaluated, it defines `tonnes-to-kilograms`, with a docstring, which works like any other function.  `compile` with `nil` as its first argument compiles a `lambda` expression into an anonymous function.

The last form shows why `eval` is rarely the right tool.  The list `(* n 2)` mentions `n`, but `eval` evaluates in the *null lexical environment*: it can't see the `let` around the call, so `n` is unbound, and it's an error.  `eval` runs code that was made at run time, cut off from the code around it, and it has to compile or interpret that code every time it's called.

Macros are the better tool for almost every job `eval` might do.  A macro builds code too, but it builds it at compile time, in place, where the code it writes can see the variables around it and is compiled with the rest of the program.  The rest of this chapter is about macros, and the other tools that run while your program is being compiled, rather than while it runs.

<ul class="pager">
  <li class="previous"><a href="/book/2-07-00-metaprogramming/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-02-expansion-time/">Next &raquo;</a><li>
</ul>
