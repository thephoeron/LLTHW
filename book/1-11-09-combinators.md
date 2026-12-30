<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-11-00-functions/">Functions and Macros</a></li>
  <li class="active">Combinators</li>
</ol>

## Exercise 1.11.9

# Combinators

A *combinator* is a function that refers to nothing but its own arguments---no global variables, no other functions defined outside it---and builds its result by combining them.  The logician Haskell Curry named a handful of them with single letters, and two of his combinators are built into Common Lisp: I, the identity combinator, is `identity`, and K, which makes constant functions, is `constantly`, which you met in Exercise 1.10.5.  You can write others yourself as anonymous functions, and this exercise stores each one in a variable so that you can experiment with it.

### In the REPL

```lisp
(funcall #'identity "Gay Deceiver")

(funcall (constantly "Barsoom") 1 2 3)

(defparameter *b*
  (lambda (f g)
    (lambda (x)
      (funcall f (funcall g x)))))

(funcall (funcall *b* #'string-upcase #'reverse) "Gay Deceiver")

(defparameter *c*
  (lambda (f)
    (lambda (x y)
      (funcall f y x))))

(funcall (funcall *c* #'-) 1 10)

(funcall (funcall *c* #'cons) 'tail 'head)

(defparameter *w*
  (lambda (f)
    (lambda (x)
      (funcall f x x))))

(funcall (funcall *w* #'*) 12)
```

### What You Should See

```lisp
* (funcall #'identity "Gay Deceiver")
"Gay Deceiver"

* (funcall (constantly "Barsoom") 1 2 3)
"Barsoom"

* (defparameter *b*
    (lambda (f g)
      (lambda (x)
        (funcall f (funcall g x)))))
*B*

* (funcall (funcall *b* #'string-upcase #'reverse) "Gay Deceiver")
"AROD"

* (defparameter *c*
    (lambda (f)
      (lambda (x y)
        (funcall f y x))))
*C*

* (funcall (funcall *c* #'-) 1 10)
9

* (funcall (funcall *c* #'cons) 'tail 'head)
(HEAD . TAIL)

* (defparameter *w*
    (lambda (f)
      (lambda (x)
        (funcall f x x))))
*W*

* (funcall (funcall *w* #'*) 12)
144
```

`identity` returns its argument unchanged.  It's more useful than it looks: wherever a function expects a function, `#'identity` is the way to say "don't change anything".  `(constantly "Barsoom")` returns a function that ignores its arguments and returns `"Barsoom"`; Curry's K takes exactly one argument to ignore, but `constantly` will ignore any number.

`*b*`, Curry's B, *composes* two functions: it returns a function that applies `g` and then `f` to the result.  So `string-upcase` composed with `reverse` turns `"Gay Deceiver"` into `"AROD"`.  `*c*`, Curry's C, flips the order of a function's two arguments: `(- 1 10)` would be −9, but the flipped `-` computes `(- 10 1)`, and the flipped `cons` puts `head` in the car.  `*w*`, Curry's W, passes a single argument to a two-argument function twice, so the multiplication squares 12.

None of these combinators knows anything about strings or numbers; each only rearranges functions and arguments.  That's what makes them reusable.  You can treat them as small pieces of plumbing for your functions, and you'll find B in particular, usually under the name *compose*, in many libraries.  The next exercise shows how far these pieces can go: a couple of them are enough to build all the rest.

<ul class="pager">
  <li class="previous"><a href="/book/1-11-08-tail-calls/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-11-10-ski-combinators/">Next &raquo;</a><li>
</ul>
