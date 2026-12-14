<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-08-00-variables/">Variables, Parameters, and Constants</a></li>
  <li class="active">Constants Can't Be Parameters</li>
</ol>

## Exercise 1.8.15

# Constants Can't Be Parameters

A constant variable can't be bound any more than it can be assigned: not with `let`, and not as a function's parameter.  The Standard's own constants, like `pi`, `t` and `nil`, follow the same rule as the ones you define.  This matters most when you pick parameter names, because a name that's already a constant can't be used.

### In the REPL

```lisp
(defconstant +moon-gravity+ 1/6)

(defun weigh (pounds)
  (* pounds +moon-gravity+))

(weigh 180)

(defun weigh-on (pounds +moon-gravity+)
  (* pounds +moon-gravity+))

(let ((pi 3))
  pi)

(defun pick (t)
  t)
```

### What You Should See

```lisp
* (defconstant +moon-gravity+ 1/6)
+MOON-GRAVITY+

* (defun weigh (pounds)
    (* pounds +moon-gravity+))
WEIGH

* (weigh 180)
30

* (defun weigh-on (pounds +moon-gravity+)
    (* pounds +moon-gravity+))
;; Error (PROGRAM-ERROR): COMMON-LISP-USER::+MOON-GRAVITY+ names a defined constant, and cannot be used in an ordinary lambda list.

* (let ((pi 3))
    pi)
;; Error (PROGRAM-ERROR): COMMON-LISP:PI names a defined constant, and cannot be used in LET.

* (defun pick (t)
    t)
;; Error (PROGRAM-ERROR): COMMON-LISP:T names a defined constant, and cannot be used in an ordinary lambda list.
```

`weigh` uses `+moon-gravity+` in its body, which is fine.  But `weigh-on` tries to use `+moon-gravity+` as a parameter name, which would bind it on every call, and SBCL refuses to compile the definition.  The same goes for binding `pi` with `let`, and for using `t` as a parameter---a mistake that's easy to make when `t` seems like a good short name for a time or a temperature.

The Standard says the consequences of binding a constant are undefined; SBCL catches each case when it compiles the form, and prints a compiler note before the error.  Either way, the fix is to choose another name.  This is one more reason for the plus-sign convention: a constant named `+moon-gravity+` won't collide with a parameter name you'd ever choose by accident.

<ul class="pager">
  <li class="previous"><a href="/book/1-08-14-defconstant/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-08-16-local-special-declarations/">Next &raquo;</a><li>
</ul>
