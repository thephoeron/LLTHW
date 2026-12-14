<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-11-00-functions/">Functions and Macros</a></li>
  <li class="active">Variable Capture and GENSYM</li>
</ol>

## Exercise 1.11.18

# Variable Capture and GENSYM

A macro that introduces a variable of its own in its expansion can clash with the code it's given.  If the caller's code uses a variable with the same name, the macro's binding *captures* it, and the code quietly does the wrong thing.  The cure is `gensym`, which makes a new symbol every time it's called---one that's guaranteed not to clash with any symbol you could type.

### In the REPL

```lisp
(defmacro swap (a b)
  `(let ((tmp ,a))
     (setf ,a ,b)
     (setf ,b tmp)))

(let ((x 1) (y 2))
  (swap x y)
  (list x y))

(let ((tmp 1) (y 2))
  (swap tmp y)
  (list tmp y))

(gensym)

(gensym "TMP")

(eq (gensym "TMP") (gensym "TMP"))

(defmacro swap (a b)
  (let ((tmp (gensym "TMP")))
    `(let ((,tmp ,a))
       (setf ,a ,b)
       (setf ,b ,tmp))))

(macroexpand-1 '(swap tmp y))

(let ((tmp 1) (y 2))
  (swap tmp y)
  (list tmp y))

(defmacro square-of (x)
  (let ((value (gensym "VALUE")))
    `(let ((,value ,x))
       (* ,value ,value))))

(defparameter *counter* 3)

(square-of (incf *counter*))

*counter*
```

### What You Should See

```lisp
* (defmacro swap (a b)
    `(let ((tmp ,a))
       (setf ,a ,b)
       (setf ,b tmp)))
SWAP

* (let ((x 1) (y 2))
    (swap x y)
    (list x y))
(2 1)

* (let ((tmp 1) (y 2))
    (swap tmp y)
    (list tmp y))
(1 2)

* (gensym)
#:G357

* (gensym "TMP")
#:TMP358

* (eq (gensym "TMP") (gensym "TMP"))
NIL

* (defmacro swap (a b)
    (let ((tmp (gensym "TMP")))
      `(let ((,tmp ,a))
         (setf ,a ,b)
         (setf ,b ,tmp))))
SWAP

* (macroexpand-1 '(swap tmp y))
(LET ((#:TMP361 TMP))
  (SETF TMP Y)
  (SETF Y #:TMP361))
T

* (let ((tmp 1) (y 2))
    (swap tmp y)
    (list tmp y))
(2 1)

* (defmacro square-of (x)
    (let ((value (gensym "VALUE")))
      `(let ((,value ,x))
         (* ,value ,value))))
SQUARE-OF

* (defparameter *counter* 3)
*COUNTER*

* (square-of (incf *counter*))
16

* *counter*
4
```

`swap` exchanges the values of two variables, using a temporary variable named `tmp`.  It works on `x` and `y`.  But when one of the variables you give it is also named `tmp`, the expansion binds its own `tmp` around your code, so `(setf tmp y)` sets the macro's variable instead of yours, and the values don't change at all.  No error, no warning: just the wrong answer.

`gensym` returns a fresh symbol each time, which belongs to no package, so it prints with a `#:` prefix.  You can give it a prefix of your own to make expansions easier to read, but the number after it is counted by the implementation, and yours will be different.  Two gensyms are never the same symbol, even with the same name, so nobody else's code can refer to one.

The fixed `swap` calls `gensym` when the macro runs, before it builds the expansion, and unquotes the result wherever it needs its temporary variable.  `macroexpand-1` shows the uninterned `#:TMP` symbol next to the caller's `TMP`, and now the swap works.  The same technique fixes `square-of` from Exercise 1.11.16: binding the argument's value to a gensym makes sure the form is evaluated only once, so `*counter*` goes up by one, and the result is the square of 4.  Common Lisp has `rotatef`, which you saw in Exercise 1.8.17, for exchanging values, so you'll never need `swap`---but whenever a macro you write binds a variable, give it a gensym.

<ul class="pager">
  <li class="previous"><a href="/book/1-11-17-splicing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-11-19-symbol-macros/">Next &raquo;</a><li>
</ul>
