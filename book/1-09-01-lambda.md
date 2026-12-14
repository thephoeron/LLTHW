<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-09-00-lambda-lists/">Lambda Lists</a></li>
  <li class="active">LAMBDA: Anonymous Functions</li>
</ol>

## Exercise 1.9.1

# LAMBDA: Anonymous Functions

Every function you've written so far has had a name, given to it by `defun`.  But a function doesn't need a name.  A *lambda expression*---a list beginning with the symbol `lambda`, followed by a lambda list and a body---describes a function all by itself, and evaluating it gives you a *function object* that you can store, pass around and call, just like a number or a string.  Since the function has no name, it's called an *anonymous function*.

### In the REPL

```lisp
(lambda (player) (format nil "~A deals." player))

(functionp (lambda (player) (format nil "~A deals." player)))

(defparameter *dealer* (lambda (player) (format nil "~A deals." player)))

(funcall *dealer* "Hugh")

(funcall *dealer* "Barbara")
```

### What You Should See

```lisp
* (lambda (player) (format nil "~A deals." player))
#<FUNCTION (LAMBDA (PLAYER)) {B800CD910B}>

* (functionp (lambda (player) (format nil "~A deals." player)))
T

* (defparameter *dealer* (lambda (player) (format nil "~A deals." player)))
*DEALER*

* (funcall *dealer* "Hugh")
"Hugh deals."

* (funcall *dealer* "Barbara")
"Barbara deals."
```

Evaluating the lambda expression returns a function object, which the printer shows between `#<` and `>`, since there's no way to type a function back in.  SBCL shows the lambda list, and a number in braces, which is the object's address in memory; your number will be different, and other implementations print functions in their own way.  `functionp` confirms that it's a function.

Storing the function in `*dealer*` gives you a way to refer to it, and `funcall`, which you'll look at properly in Exercise 1.9.5, calls it with the arguments you give.  Each call binds the parameter `player` afresh, exactly as you learned in Exercise 1.8.8, and the value of the body is the value of the call.  `*dealer*` isn't the function's name, though: the function is still anonymous, and `*dealer*` simply refers to it.

<ul class="pager">
  <li class="previous"><a href="/book/1-09-00-lambda-lists/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-09-02-lambda-forms/">Next &raquo;</a><li>
</ul>
