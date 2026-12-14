<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-09-00-lambda-lists/">Lambda Lists</a></li>
  <li class="active">Lambda Expressions in the Operator Position</li>
</ol>

## Exercise 1.9.2

# Lambda Expressions in the Operator Position

The first element of a form that Lisp evaluates is normally a symbol naming a function, a macro or a special operator.  Exactly one other thing is allowed there: a lambda expression.  A form like `((lambda (x) ...) 2)` is called a *lambda form*, and it calls the anonymous function on the arguments that follow, right where it stands.

### In the REPL

```lisp
((lambda (player) (format nil "~A deals." player)) "Karen")

((lambda (tricks bid) (- tricks bid)) 9 7)

(let ((tricks 9) (bid 7))
  (- tricks bid))

("Karen" 2)
```

### What You Should See

```lisp
* ((lambda (player) (format nil "~A deals." player)) "Karen")
"Karen deals."

* ((lambda (tricks bid) (- tricks bid)) 9 7)
2

* (let ((tricks 9) (bid 7))
    (- tricks bid))
2

* ("Karen" 2)
;; Error (PROGRAM-ERROR): illegal function call
```

The first lambda form calls its function on `"Karen"`, and the second binds `tricks` to 9 and `bid` to 7 and subtracts.  Now look at the `let` that follows: it binds the same variables to the same values and evaluates the same body, and it gets the same answer.  That's no coincidence.  A `let` behaves exactly like a lambda form whose parameters are the `let`'s variables and whose arguments are their initial values---which is also why `let` evaluates all its initial values before it binds any of them, as you saw in Exercise 1.8.7.

Nothing else may come first in a form.  A string isn't a function name or a lambda expression, so `("Karen" 2)` is an illegal function call; so would be a form starting with a number, with a list that isn't a lambda expression, or even with `#'(lambda ...)`, which you'll meet in the next exercise.  SBCL refuses the form when it compiles it, printing a compiler note before the error.  To call a function object you've got hold of in any other way, you need `funcall`.

<ul class="pager">
  <li class="previous"><a href="/book/1-09-01-lambda/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-09-03-function/">Next &raquo;</a><li>
</ul>
