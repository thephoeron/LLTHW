<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-08-00-variables/">Variables, Parameters, and Constants</a></li>
  <li class="active">Binding and Assignment</li>
</ol>

## Exercise 1.8.3

# Binding and Assignment

Two words come up again and again when Lispers talk about variables.  *Binding* a variable creates it: it associates a name with a place to hold a value, for some part of the program.  *Assigning* a variable changes the value in a binding that already exists.  `defparameter` and `let` make bindings; `setf`, which you used on list places in Chapter 1.4 and on array elements in Chapter 1.7, assigns.

### In the REPL

```lisp
(defparameter *air* 10)

(setf *air* 6)

*air*

(let ((tank 7))
  (setf tank 6)
  tank)

tank
```

### What You Should See

```lisp
* (defparameter *air* 10)
*AIR*

* (setf *air* 6)
6

* *air*
6

* (let ((tank 7))
    (setf tank 6)
    tank)
6

* tank
;; Error (UNBOUND-VARIABLE): The variable TANK is unbound.
```

`defparameter` binds `*air*` and gives it the value 10, and `setf` assigns it a new value, 6.  There is still only one variable; only its value has changed.

`let` binds a new variable, `tank`, that exists only inside the `let` form.  Inside, `setf` assigns it, and the last form returns its new value.  Outside the `let`, the binding is gone, so asking for `tank` signals an `unbound-variable` error---there was never a global variable by that name.  You'll look at `let` closely in Exercise 1.8.7; for now, notice that binding and assignment are different operations.  A binding has a beginning and an end; an assignment just changes what a binding holds while it lasts.

<ul class="pager">
  <li class="previous"><a href="/book/1-08-02-inspecting/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-08-04-namespaces/">Next &raquo;</a><li>
</ul>
