<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-24-00-documentation-introspection/">Documentation and Introspection</a></li>
  <li class="active">Asking a Function about Itself</li>
</ol>

## Exercise 1.24.7

# Asking a Function about Itself

So far, you've been asking the questions, and reading the answers yourself.  Your program can ask, too.  When a program looks at its own parts while it's running, it's called *introspection*, and in this exercise and the next three, you'll meet the functions that make it possible.

### In the REPL

```lisp
(load "diary.lisp")

(fboundp 'diary:write-entry)

(fboundp 'diary:erase-everything)

(fboundp 'diary::erase-everything)

(if (macro-function 'diary:with-invisible-ink) :macro :not-a-macro)

(if (macro-function 'diary:write-entry) :macro :not-a-macro)

(special-operator-p 'if)

(special-operator-p 'when)

(compiled-function-p #'diary:write-entry)

(defun greet (name)
  (list :hello name))

(function-lambda-expression #'greet)

(function-lambda-expression #'car)

(function-lambda-expression
 (let ((ink :invisible))
   (lambda () ink)))
```

### What You Should See

```lisp
* (load "diary.lisp")
T

* (fboundp 'diary:write-entry)
#<FUNCTION DIARY:WRITE-ENTRY>

* (fboundp 'diary:erase-everything)
;; Error (READER-ERROR): Symbol "ERASE-EVERYTHING" not found in the DIARY package.

* (fboundp 'diary::erase-everything)
NIL

* (if (macro-function 'diary:with-invisible-ink) :macro :not-a-macro)
:MACRO

* (if (macro-function 'diary:write-entry) :macro :not-a-macro)
:NOT-A-MACRO

* (special-operator-p 'if)
T

* (special-operator-p 'when)
NIL

* (compiled-function-p #'diary:write-entry)
T

* (defun greet (name)
    (list :hello name))
GREET

* (function-lambda-expression #'greet)
(LAMBDA (NAME) (BLOCK GREET (LIST :HELLO NAME)))
T
GREET

* (function-lambda-expression #'car)
NIL
T
CAR

* (function-lambda-expression
   (let ((ink :invisible))
     (lambda () ink)))
(LAMBDA () INK)
T
(LAMBDA ())
```

`fboundp` asks if a symbol names a function, a macro or a special operator.  SBCL gives you the function itself, which is as good as `T`.  If you need to know which of the three it is, ask `macro-function` and `special-operator-p`.  They answer about the symbol, and not about a function object, because macros and special operators aren't functions that you can pass around.

The second form is a counterexample.  With a single colon, the reader looks for the symbol among the package's exports, and it signals an error before `fboundp` ever gets the question.  With two colons, it makes the symbol, and then the answer is `NIL`.  When you ask about names that may not exist, use `find-symbol`, from Chapter 1.12, which makes nothing.

`function-lambda-expression` is the bold one: it asks a function for its own source code.  It returns three values.  The first is the lambda expression, if your Lisp still has it.  The second is `NIL` if the function certainly isn't a closure.  The third is its name.

You can't rely on it.  The Standard allows an implementation to answer `NIL`, true and `NIL` for every function that you ever ask about.  SBCL has no source to show you for `car`, and it says `T` for the second value about all three, which only means "perhaps".  You could never depend on it in a program.  At the REPL, it's a pleasant surprise when it works.

You may have noticed that there's no function here that returns a lambda list.  The Standard hasn't got one.  Every implementation has its own, though, or `describe` couldn't show it to you, and in Exercise 1.24.16, you'll use a library that knows them all.

<ul class="pager">
  <li class="previous"><a href="/book/1-24-06-inspect/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-24-08-objects/">Next &raquo;</a><li>
</ul>
