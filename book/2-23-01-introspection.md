<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-23-00-reflective/">Reflective Programming</a></li>
  <li class="active">Introspection and Reflection</li>
</ol>

## Exercise 2.23.1

# Introspection and Reflection


A program that can look at itself is *introspective*.  Common Lisp is introspective almost everywhere: Chapter 1.24 asked it for a function's documentation and arguments, `fboundp` asks whether a name has a function, and Chapter 2.21 asked a class for its slots, its superclasses and its methods.  None of that changes anything; it's the program reading its own records.

A program that can also change what it looks at, so that the change takes effect in the program that's running, is *reflective*.  Common Lisp is reflective in places.  A function's definition can be replaced while the program runs, by setting `fdefinition`, and every call through the name sees the new one.  A class can be redefined, and its existing instances are updated, as Chapter 2.5 showed.  Chapter 2.21 changed how the object system itself works, by specializing the protocol it runs on.

What a Common Lisp program can't do is lay hands on the evaluation it's part of: the expression being evaluated, the variables in scope where it's evaluated, and what will happen to its value.  Those belong to the compiler and the run-time system, and the language doesn't hand them over.  This chapter writes a Lisp that does.

### In the REPL

```lisp
(defun greet (name)
  "Return a greeting for NAME, as the Bartender gives it."
  (format nil "Hello, ~A.  What'll it be?" name))

(documentation 'greet 'function)

(fboundp 'greet)

(function-lambda-expression #'greet)

(greet "Jane")

(let ((old #'greet))
  (setf (fdefinition 'greet)
        (lambda (name) (string-upcase (funcall old name)))))

(greet "Jane")

(defun serve (name)
  "Greet NAME, through whatever GREET is now."
  (greet name))

(serve "the Unmarried Mother")
```

### What You Should See

```lisp
* (defun greet (name)
    "Return a greeting for NAME, as the Bartender gives it."
    (format nil "Hello, ~A.  What'll it be?" name))
GREET

* (documentation 'greet 'function)
"Return a greeting for NAME, as the Bartender gives it."

* (fboundp 'greet)
#<FUNCTION GREET>

* (function-lambda-expression #'greet)
(LAMBDA (NAME)
  "Return a greeting for NAME, as the Bartender gives it."
  (BLOCK GREET (FORMAT NIL "Hello, ~A.  What'll it be?" NAME)))
T
GREET

* (greet "Jane")
"Hello, Jane.  What'll it be?"

* (let ((old #'greet))
    (setf (fdefinition 'greet)
          (lambda (name) (string-upcase (funcall old name)))))
#<FUNCTION (LAMBDA (NAME)) {120BFB1F2B}>

* (greet "Jane")
"HELLO, JANE.  WHAT'LL IT BE?"

* (defun serve (name)
    "Greet NAME, through whatever GREET is now."
    (greet name))
SERVE

* (serve "the Unmarried Mother")
"HELLO, THE UNMARRIED MOTHER.  WHAT'LL IT BE?"
```

`documentation` and `fboundp` are introspection: they report, and change nothing.  `function-lambda-expression` went further, and returned `greet`'s source, with the `block` that `defun` wraps around a body, but it's introspection the standard doesn't promise: an implementation may keep a function's source or not, and may return `nil` instead.  SBCL kept it here because the function was defined at the REPL; a function compiled from a file usually comes back without one.

Setting `fdefinition` is reflection: the program changed a definition it was running, and `serve`, written afterwards but calling through the name, got the new behaviour.  The old function is still there, held in the closure, which is how the new definition can call it, and how Chapter 2.22's advice worked.  But the change was to a definition, from outside any call to it; no call to `greet` could ask what expression it was part of, or decide for itself what to do with its own value.

<ul class="pager">
  <li class="previous"><a href="/book/2-23-00-reflective/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-23-02-code-as-data/">Next &raquo;</a><li>
</ul>
