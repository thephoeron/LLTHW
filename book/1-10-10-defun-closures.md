<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-10-00-closures/">Closures</a></li>
  <li class="active">DEFUN and Closures</li>
</ol>

## Exercise 1.10.10

# DEFUN and Closures

`defun` doesn't have to appear at top level.  A `defun` inside a `let` defines a global function whose body was written inside that environment, so the function is a closure over the `let`'s bindings.  It's a way to give a global function a private variable that no other function can touch---and you've done it once already, with `where-is-peewee` in Exercise 1.8.10.

### In the REPL

```lisp
(let ((count 0))
  (defun next-ticket ()
    (incf count)))

(next-ticket)

(next-ticket)

count

(macroexpand-1 '(defun next-ticket () (incf count)))
```

### What You Should See

```lisp
* (let ((count 0))
    (defun next-ticket ()
      (incf count)))
NEXT-TICKET

* (next-ticket)
1

* (next-ticket)
2

* count
;; Error (UNBOUND-VARIABLE): The variable COUNT is unbound.

* (macroexpand-1 '(defun next-ticket () (incf count)))
(PROGN
 (EVAL-WHEN (:COMPILE-TOPLEVEL) (SB-C:%COMPILER-DEFUN 'NEXT-TICKET T NIL NIL))
 (SB-IMPL::%DEFUN 'NEXT-TICKET
                  (SB-INT:NAMED-LAMBDA NEXT-TICKET
                      NIL
                    (BLOCK NEXT-TICKET (INCF COUNT)))))
T
```

`next-ticket` is a global function, and you call it like any other, but its body was written inside the `let` that binds `count`, so it closes over that binding.  Each call increments the same `count`, and nothing else can reach it: at the REPL, `count` is unbound.

`macroexpand-1` shows what `defun` turns into.  The expansion is SBCL's own, and the Standard leaves it to each implementation, so yours may look quite different---but somewhere in it, you'll find a lambda expression, here a `named-lambda` from one of SBCL's internal packages, with the body wrapped in a `block` named after the function.  So defining a function takes two steps: making a function object from a lambda expression, which captures the environment where the `defun` appears, and storing that object under the function's name.  You'll learn about `block` in Chapter 1.11.

<ul class="pager">
  <li class="previous"><a href="/book/1-10-09-special-variables/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-10-11-closures-objects/">Next &raquo;</a><li>
</ul>
