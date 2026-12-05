<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-05-00-lookups-trees/">Look-up Lists and Trees</a></li>
  <li class="active">Trees as Code</li>
</ol>

## Exercise 1.5.13

# Trees as Code

You learned in Chapter 1.4 that Lisp code is made of lists---and since code is full of nested lists, every piece of Lisp code is a tree.  That means everything you have learned about trees in this chapter works on code too.  You can build a piece of code as data, rewrite it with `subst` or `sublis`, and then run it with `eval`, which you met in Exercise 1.3.2.

Here is the formula used in this exercise, drawn as a tree:

```mermaid
flowchart TD
    plus["+"] --> times1["*"]
    plus --> times2["*"]
    plus --> one["1"]
    times1 --> x1["x"]
    times1 --> x2["x"]
    times2 --> two["2"]
    times2 --> x3["x"]
```

### In the REPL

```lisp
(defparameter *formula* '(+ (* x x) (* 2 x) 1))

(subst 3 'x *formula*)

(eval (subst 3 'x *formula*))

(eval (subst 10 'x *formula*))

(sublis '((x . 2) (+ . *)) *formula*)

(eval (sublis '((x . 2) (+ . *)) *formula*))

(eval *formula*)
```

### What You Should See

```lisp
* (defparameter *formula* '(+ (* x x) (* 2 x) 1))
*FORMULA*

* (subst 3 'x *formula*)
(+ (* 3 3) (* 2 3) 1)

* (eval (subst 3 'x *formula*))
16

* (eval (subst 10 'x *formula*))
121

* (sublis '((x . 2) (+ . *)) *formula*)
(* (* 2 2) (* 2 2) 1)

* (eval (sublis '((x . 2) (+ . *)) *formula*))
16

* (eval *formula*)
;; Error (UNBOUND-VARIABLE): The variable X is unbound.
```

`*formula*` is quoted, so it's just data: a tree of symbols and numbers that happens to look like code.  `subst` replaces every `x` in the tree with `3`, producing `(+ (* 3 3) (* 2 3) 1)`, and `eval` runs it as code, giving `16`.  Substituting `10` instead gives `121`.

`sublis` rewrites more than just values.  Replacing the symbol `+` with `*` changes the *operation*, turning a sum into a product, and `eval` happily runs the result.

The last form is a counterexample.  Evaluating `*formula*` without substituting anything means evaluating the symbol `x`, which has no value, so you get an `UNBOUND-VARIABLE` error.  The formula only makes sense as code once every `x` has been replaced.

Writing code that writes code is one of the things Lisp does best, and you will do much more of it when you learn about macros later in the book.  But remember the warning from Exercise 1.3.2: never `eval` code built from input you don't trust.

<ul class="pager">
  <li class="previous"><a href="/book/1-05-12-more-binary-trees/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-05-14-graphs/">Next &raquo;</a><li>
</ul>
