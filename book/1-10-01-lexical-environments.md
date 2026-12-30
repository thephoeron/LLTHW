<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-10-00-closures/">Closures</a></li>
  <li class="active">Lexical Environments</li>
</ol>

## Exercise 1.10.1

# Lexical Environments

At any point in a program, the lexical bindings visible there make up its *lexical environment*.  Every `let`, and every function call, adds bindings to the environment for the code written inside it, and they disappear from view when that code ends; you've seen this since Exercise 1.8.7.  What's new in this chapter is what happens to an environment when a function is created inside it.

### In the REPL

```lisp
(let ((club "Survivors Club"))
  (let ((member "Felix"))
    (format nil "~A joins the ~A." member club)))

(defparameter *where-is-the-club*
  (let ((club "Survivors Club"))
    (lambda () club)))

(funcall *where-is-the-club*)

club
```

### What You Should See

```lisp
* (let ((club "Survivors Club"))
    (let ((member "Felix"))
      (format nil "~A joins the ~A." member club)))
"Felix joins the Survivors Club."

* (defparameter *where-is-the-club*
    (let ((club "Survivors Club"))
      (lambda () club)))
*WHERE-IS-THE-CLUB*

* (funcall *where-is-the-club*)
"Survivors Club"

* club
;; Error (UNBOUND-VARIABLE): The variable CLUB is unbound.
```

Inside the inner `let`, the environment holds both `member` and `club`, so `format` can use both: the inner `let` adds to the environment of the outer one rather than replacing it.

The second form is the one to look at closely.  The `let` binds `club`, creates an anonymous function inside that environment, and returns the function---and then the `let` is over.  Yet calling the function still gives `"Survivors Club"`.  When the function was created, it captured the environment it was created in, including the binding of `ship`, and it carries that environment with it wherever it goes.  At the REPL, outside the `let`, there's no `ship` at all.  A function that has captured its environment like this is a *closure*, and the rest of this chapter is about what you can do with one.

<ul class="pager">
  <li class="previous"><a href="/book/1-10-00-closures/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-10-02-let-star/">Next &raquo;</a><li>
</ul>
