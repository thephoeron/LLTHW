<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-23-00-reflective/">Reflective Programming</a></li>
  <li class="active">Code as Data</li>
</ol>

## Exercise 2.23.2

# Code as Data


In Lisp, a program is a list, and a list can be built, examined and changed by a program, which is where reflection usually starts.  `eval` takes a form, built any way at all, and evaluates it; `compile` takes a lambda expression and returns a compiled function.  Between them, a program can write code and run it, which is how Chapter 1.11's macros, Chapter 2.11's patches and Chapter 2.19's compiler worked.

But `eval` has a limit, and it's the limit this chapter is about.  It evaluates its form in the *null lexical environment*: with the global definitions, but without the local variables around the call to `eval`.  The form it's given can't see the variables of the code that called it, because by the time `eval` runs, those variables are the compiler's business, and may not exist any more as names at all.

### In the REPL

```lisp
(defparameter *order* (list '+ 1 2))

(eval *order*)

(setf (first *order*) '*)

(eval *order*)

(defparameter *square* (compile nil '(lambda (x) (* x x))))

(funcall *square* 12)

(defun adder-source (n)
  "Return the source of a function that adds N to its argument."
  `(lambda (x) (+ x ,n)))

(adder-source 5)

(funcall (compile nil (adder-source 5)) 10)

(let ((drink "the usual"))
  (eval '(list :serving drink)))
```

### What You Should See

```lisp
* (defparameter *order* (list '+ 1 2))
*ORDER*

* (eval *order*)
3

* (setf (first *order*) '*)
*

* (eval *order*)
2

* (defparameter *square* (compile nil '(lambda (x) (* x x))))
*SQUARE*

* (funcall *square* 12)
144

* (defun adder-source (n)
    "Return the source of a function that adds N to its argument."
    `(lambda (x) (+ x ,n)))
ADDER-SOURCE

* (adder-source 5)
(LAMBDA (X) (+ X 5))

* (funcall (compile nil (adder-source 5)) 10)
15

* (let ((drink "the usual"))
    (eval '(list :serving drink)))
;; Error (UNBOUND-VARIABLE): The variable DRINK is unbound.
```

The order was a list, so changing its first element changed what it did, and `compile` turned a list built at run time into a function as fast as one written in a file.  The source of the adder is ordinary data, and printing it shows exactly what will be compiled.

The last form failed: `drink` is a local variable of the `let`, and the form given to `eval` couldn't see it.  The error names a variable that's plainly there, in the code.  That's the gap between Lisp's code as data and real reflection.  To give a program its own environment, as data it can pass to `eval`, the environment has to be something the program can hold, which means it has to be made by an interpreter the program can see into.  So the next exercise writes one.

<ul class="pager">
  <li class="previous"><a href="/book/2-23-01-introspection/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-23-03-small-lisp/">Next &raquo;</a><li>
</ul>
