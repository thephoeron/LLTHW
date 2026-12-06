<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-08-00-variables/">Variables, Parameters, and Constants</a></li>
  <li class="active">Parameters Are Bindings</li>
</ol>

## Exercise 1.8.8

# Parameters Are Bindings

When you call a function, Lisp binds each of its *parameters* to one of the arguments, just as `let` binds a variable to an initial value.  The parameters are lexical variables, visible only in the function's body, and each call gets fresh bindings of its own.  So assigning a parameter inside a function changes that call's binding and nothing else---in particular, not the variable the caller passed in.  You'll learn the full syntax of parameter lists in Chapter 1.9.

### In the REPL

```lisp
(defun refill (tank)
  (setf tank 100)
  tank)

(defparameter *oscar-air* 10)

(refill *oscar-air*)

*oscar-air*

(defun countdown (n)
  (if (= n 0)
      (list n)
      (cons n (countdown (- n 1)))))

(countdown 3)

n
```

### What You Should See

```lisp
* (defun refill (tank)
    (setf tank 100)
    tank)
REFILL

* (defparameter *oscar-air* 10)
*OSCAR-AIR*

* (refill *oscar-air*)
100

* *oscar-air*
10

* (defun countdown (n)
    (if (= n 0)
        (list n)
        (cons n (countdown (- n 1)))))
COUNTDOWN

* (countdown 3)
(3 2 1 0)

* n
;; Error (UNBOUND-VARIABLE): The variable N is unbound.
```

`refill` assigns its parameter `tank` the value 100 and returns it, but `*oscar-air*` is still 10 afterwards.  The call bound a new variable, `tank`, to the value of `*oscar-air*`, which was 10; assigning `tank` changed only that new binding.  The caller's variable and the parameter never were the same variable.

`countdown` shows that each call gets bindings of its own.  `(countdown 3)` binds `n` to 3, then calls `countdown` again, which binds a new `n` to 2, and so on.  When the inner calls return, each outer call's `n` still has its own value, which is why the list comes out as `(3 2 1 0)`.  And once all the calls have returned, every binding of `n` is gone, so `n` is unbound at the REPL.

<ul class="pager">
  <li class="previous"><a href="/book/1-08-07-let/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-08-09-parameters-objects/">Next &raquo;</a><li>
</ul>
