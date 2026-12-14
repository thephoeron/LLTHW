<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-08-00-variables/">Variables, Parameters, and Constants</a></li>
  <li class="active">Parameters Share Objects</li>
</ol>

## Exercise 1.8.9

# Parameters Share Objects

There's a second half to the story of parameters.  A variable doesn't hold a copy of an object; it refers to the object.  So when a function's parameter is bound to the caller's argument, both refer to the same object.  If the function changes the object---an element of a vector, say, or a cons of a list---the caller sees the change, because there is only one object.  This is the sharing you saw with lists in Exercise 1.4.18 and with displaced arrays in Exercise 1.7.8.

### In the REPL

```lisp
(defparameter *tanks* (vector 10 10))

(defun fill-tank (tanks)
  (setf (aref tanks 0) 100)
  tanks)

(fill-tank *tanks*)

*tanks*

(defun swap-tanks (tanks)
  (setf tanks (vector 0 0))
  tanks)

(swap-tanks *tanks*)

*tanks*
```

### What You Should See

```lisp
* (defparameter *tanks* (vector 10 10))
*TANKS*

* (defun fill-tank (tanks)
    (setf (aref tanks 0) 100)
    tanks)
FILL-TANK

* (fill-tank *tanks*)
#(100 10)

* *tanks*
#(100 10)

* (defun swap-tanks (tanks)
    (setf tanks (vector 0 0))
    tanks)
SWAP-TANKS

* (swap-tanks *tanks*)
#(0 0)

* *tanks*
#(100 10)
```

`fill-tank` changes element 0 of the vector its parameter refers to, and since `*tanks*` refers to the same vector, `*tanks*` shows the change.  No copy was ever made.

`swap-tanks` looks similar, but it assigns its parameter a whole new vector.  That changes only the parameter's binding, as in the last exercise: the function returns the new vector, but `*tanks*` still refers to the old one.  So the rule is: changing the object a parameter refers to is visible to the caller, and changing the parameter itself is not.

This is why the introduction to this chapter said a variable simply refers to an object.  Binding a variable never copies a vector, a list or any other object you could change, so passing even a huge vector to a function costs nothing---but a function that changes its arguments should say so in its documentation.

<ul class="pager">
  <li class="previous"><a href="/book/1-08-08-parameters-bindings/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-08-10-rebinding-specials/">Next &raquo;</a><li>
</ul>
