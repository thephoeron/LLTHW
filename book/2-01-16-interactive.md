<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Interactive Programming</li>
</ol>

## Exercise 2.1.16

# Interactive Programming


You've been using this paradigm since Chapter 1.1 without giving it a name.  In *interactive programming*, a program grows inside a running image: you define a function, try it, redefine it, and try it again, and everything else in the image keeps working with the new definition, with no restart and no rebuild.  Chapter 1.30's second Challenge was built on it.

The property that makes it work is that a call to a global function by name looks the function up when the call happens, not when the caller was compiled.  So code that's already running, or already stored in a variable, uses whatever the definition is *now*.  Here is a price list, and a report that a shop keeps as a closure, which keeps working while the pricing rule changes underneath it.

### In the REPL

```lisp
(defun price-of (item)
  "Return the price of ITEM."
  (case item (flour 3) (eggs 1/2) (milk 2) (t 1)))

(defparameter *report*
  (lambda (items)
    (loop for item in items
          collect (list item (price-of item)))))

(funcall *report* '(flour eggs milk))

(defun price-of (item)
  "Return the price of ITEM, with a winter surcharge on milk."
  (case item (flour 3) (eggs 1/2) (milk 5/2) (t 1)))

(funcall *report* '(flour eggs milk))

(defparameter *old-report*
  (let ((price #'price-of))
    (lambda (items)
      (loop for item in items
            collect (list item (funcall price item))))))

(defun price-of (item)
  "Return the price of ITEM, after the winter."
  (case item (flour 3) (eggs 1/2) (milk 2) (t 1)))

(list (funcall *report* '(milk)) (funcall *old-report* '(milk)))
```

### What You Should See

```lisp
* (defun price-of (item)
    "Return the price of ITEM."
    (case item (flour 3) (eggs 1/2) (milk 2) (t 1)))
PRICE-OF

* (defparameter *report*
    (lambda (items)
      (loop for item in items
            collect (list item (price-of item)))))
*REPORT*

* (funcall *report* '(flour eggs milk))
((FLOUR 3) (EGGS 1/2) (MILK 2))

* (defun price-of (item)
    "Return the price of ITEM, with a winter surcharge on milk."
    (case item (flour 3) (eggs 1/2) (milk 5/2) (t 1)))
PRICE-OF

* (funcall *report* '(flour eggs milk))
((FLOUR 3) (EGGS 1/2) (MILK 5/2))

* (defparameter *old-report*
    (let ((price #'price-of))
      (lambda (items)
        (loop for item in items
              collect (list item (funcall price item))))))
*OLD-REPORT*

* (defun price-of (item)
    "Return the price of ITEM, after the winter."
    (case item (flour 3) (eggs 1/2) (milk 2) (t 1)))
PRICE-OF

* (list (funcall *report* '(milk)) (funcall *old-report* '(milk)))
(((MILK 2)) ((MILK 5/2)))
```

`*report*` was made once, and never changed, but the second time you call it, milk costs 5/2, because its call to `price-of` found the new definition.  In a running program, that's what lets you fix a bug, change a rule or add a feature while the program keeps serving its users, as you did with the pantry in Chapter 1.30.

`*old-report*` shows the other side.  It captured the *function object* from `#'price-of` when it was made, during the winter, and keeps calling that object, so after the third redefinition, it still charges the winter price, while `*report*` has moved on.  Calling a function by its name is how you opt in to redefinition; holding on to the object is how you opt out.  Chapter 2.11 covers interactive programming in full: what you can and can't redefine in a running image, updating instances when their class changes, and keeping a long-running image healthy.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-15-concurrency/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-17-reactive/">Next &raquo;</a><li>
</ul>
