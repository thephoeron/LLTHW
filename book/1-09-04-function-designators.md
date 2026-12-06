<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-09-00-lambda-lists/">Lambda Lists</a></li>
  <li class="active">Function Designators</li>
</ol>

## Exercise 1.9.4

# Function Designators

Functions like `funcall` don't insist on a function object.  They accept a *function designator*: either a function, which designates itself, or a symbol, which designates the function it names *in the global environment*.  So `(funcall #'deal)` and `(funcall 'deal)` usually do the same thing---but not always, and the difference lies in those last few words.  This exercise uses `flet`, which defines a *local* function, visible only inside its body, the way `let` binds a local variable; you'll learn it properly in Chapter 1.11.

### In the REPL

```lisp
(defun deal ()
  "the global DEAL")

(funcall #'deal)

(funcall 'deal)

(flet ((deal () "the local DEAL"))
  (list (funcall #'deal) (funcall 'deal)))

(funcall 'shuffle)

(funcall "Hugh")
```

### What You Should See

```lisp
* (defun deal ()
    "the global DEAL")
DEAL

* (funcall #'deal)
"the global DEAL"

* (funcall 'deal)
"the global DEAL"

* (flet ((deal () "the local DEAL"))
    (list (funcall #'deal) (funcall 'deal)))
("the local DEAL" "the global DEAL")

* (funcall 'shuffle)
;; Error (UNDEFINED-FUNCTION): The function COMMON-LISP-USER::SHUFFLE is undefined.

* (funcall "Hugh")
;; Error (TYPE-ERROR): The value "Hugh" is not of type (OR FUNCTION SYMBOL)
```

With only the global `deal` around, `#'deal` and `'deal` both designate it.  Inside the `flet`, though, things change.  `#'deal` is a `function` form, so it finds the innermost definition of `deal` in the code around it, the local one.  But the symbol `deal` designates the *global* function, whatever local definitions surround the call, so `(funcall 'deal)` still calls the global `deal`.  Use `#'` when you mean the function you can see where you write it; use a quoted symbol when you want whatever the global definition is when the call happens.

A symbol only designates a function if it names one.  `shuffle` doesn't, so `funcall` signals an `undefined-function` error, just as the Standard says it should.  And a string isn't a function designator at all, so SBCL signals a type error.

<ul class="pager">
  <li class="previous"><a href="/book/1-09-03-function/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-09-05-funcall/">Next &raquo;</a><li>
</ul>
