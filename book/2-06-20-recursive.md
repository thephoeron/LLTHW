<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-06-00-extended-types/">Extended Types</a></li>
  <li class="active">Recursive Data Types</li>
</ol>

## Extra Credit Exercise 2.6.20

# Recursive Data Types


A data type's variants can hold values of the same type, which makes it *recursive*.  An arithmetic expression is a number, or the sum of two expressions, or their product; a list is empty, or an element followed by a list.  Recursive data types are where `match` earns its keep, because the functions on them are recursive too, with one clause for each variant, and the check guarantees that no clause is forgotten at any level.

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "data.lisp")

(define-data expr
  "An arithmetic expression."
  (num value)
  (add left right)
  (mul left right))

(defun evaluate (expr)
  "Return the value of EXPR."
  (match expr
    ((num value) value)
    ((add left right) (+ (evaluate left) (evaluate right)))
    ((mul left right) (* (evaluate left) (evaluate right)))))

(defun show (expr)
  "Return EXPR as a string in ordinary notation."
  (match expr
    ((num value) (princ-to-string value))
    ((add left right) (format nil "(~A + ~A)" (show left) (show right)))
    ((mul left right) (format nil "~A * ~A" (show left) (show right)))))

(defparameter *expression* (add (num 1) (mul (num 2) (add (num 3) (num 4)))))

*expression*

(list (evaluate *expression*) (show *expression*))

(define-data expr
  "An arithmetic expression, now with negation."
  (num value)
  (add left right)
  (mul left right)
  (neg operand))

(macroexpand-1 '(match expr
                  ((num value) value)
                  ((add left right) (+ (evaluate left) (evaluate right)))
                  ((mul left right) (* (evaluate left) (evaluate right)))))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "data.lisp")
T

* (define-data expr
    "An arithmetic expression."
    (num value)
    (add left right)
    (mul left right))
EXPR

* (defun evaluate (expr)
    "Return the value of EXPR."
    (match expr
      ((num value) value)
      ((add left right) (+ (evaluate left) (evaluate right)))
      ((mul left right) (* (evaluate left) (evaluate right)))))
EVALUATE

* (defun show (expr)
    "Return EXPR as a string in ordinary notation."
    (match expr
      ((num value) (princ-to-string value))
      ((add left right) (format nil "(~A + ~A)" (show left) (show right)))
      ((mul left right) (format nil "~A * ~A" (show left) (show right)))))
SHOW

* (defparameter *expression* (add (num 1) (mul (num 2) (add (num 3) (num 4)))))
*EXPRESSION*

* *expression*
(ADD (NUM 1) (MUL (NUM 2) (ADD (NUM 3) (NUM 4))))

* (list (evaluate *expression*) (show *expression*))
(15 "(1 + 2 * (3 + 4))")

* (define-data expr
    "An arithmetic expression, now with negation."
    (num value)
    (add left right)
    (mul left right)
    (neg operand))
EXPR

* (macroexpand-1 '(match expr
                    ((num value) value)
                    ((add left right) (+ (evaluate left) (evaluate right)))
                    ((mul left right) (* (evaluate left) (evaluate right)))))
;; Error (SIMPLE-ERROR): This match on EXPR doesn't handle NEG.
```

`*expression*` prints as the calls that built it, which is the tree of the expression, and `evaluate` and `show` walk the tree with one clause per variant, calling themselves on the parts.  The expression is 1 + 2 × (3 + 4), which is 15.

Redefining `expr` with a fourth variant, `neg`, is the moment the check pays off.  The `match` from `evaluate`, expanded again, is refused because it doesn't handle `neg`, and the same would happen to `show`, and to any other function on expressions, the next time it's compiled.  Recompile the file, and the errors list every function that needs a new clause.

Redefining a class at the REPL updates its instances, as Exercise 2.5.16 showed, so the old expressions are still valid, but the functions compiled before the redefinition still have their old `etypecase` in them, and would signal an error on a `neg` at run time.  Compiled code is a snapshot of what the macro saw, which is why the check is only as good as your habit of recompiling everything that uses a type you've changed.

<ul class="pager">
  <li class="previous"><a href="/book/2-06-19-costs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-06-21-inference/">Next &raquo;</a><li>
</ul>
