<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-08-00-variables/">Variables, Parameters, and Constants</a></li>
  <li class="active">DEFCONSTANT</li>
</ol>

## Exercise 1.8.14

# DEFCONSTANT

Some values never change: the gravity of the Moon, say, or the number of days in a week.  `defconstant` defines a *constant variable*, a global variable whose value can't be changed.  By convention, constants are named with plus signs, as you saw in Exercise 1.1.7, so you can tell them apart from special variables.  Because a constant never changes, the compiler may put its value straight into the code that uses it, so the Standard leaves it up to the implementation whether `defconstant` evaluates its value when your code is compiled, when it's loaded, or both.

### In the REPL

```lisp
(defconstant +moon-gravity+ 1/6)

+moon-gravity+

(* 180 +moon-gravity+)

(defconstant +moon-gravity+ 1/6)

(setf +moon-gravity+ 1/3)

(defconstant +suit-name+ "Oscar")

(defconstant +suit-name+ "Oscar")
```

### What You Should See

```lisp
* (defconstant +moon-gravity+ 1/6)
+MOON-GRAVITY+

* +moon-gravity+
1/6

* (* 180 +moon-gravity+)
30

* (defconstant +moon-gravity+ 1/6)
+MOON-GRAVITY+

* (setf +moon-gravity+ 1/3)
;; Error (PROGRAM-ERROR): +MOON-GRAVITY+ is a constant and thus can't be set.

* (defconstant +suit-name+ "Oscar")
+SUIT-NAME+

* (defconstant +suit-name+ "Oscar")
;; Error (ERROR): The constant +SUIT-NAME+ is being redefined (from "Oscar" to "Oscar")
```

`+moon-gravity+` holds the ratio 1/6, so a 180-pound Kip weighs 30 pounds on the Moon.  Evaluating the same `defconstant` again is fine, because the value is `eql` to the old one: two ratios of the same value are `eql`.

Assigning a constant is not allowed.  The Standard leaves the consequences undefined, and SBCL refuses the `setf` when it compiles it, printing a compiler note before the error.

The last form is the classic trap.  Evaluating `(defconstant +suit-name+ "Oscar")` a second time makes a new string, and two strings with the same characters aren't `eql`, as you learned in Exercise 1.4.14.  So as far as the Standard is concerned, you are trying to give the constant a different value, and the consequences are undefined.  SBCL signals an error, and look at what it says: redefined from `"Oscar"` to `"Oscar"`.  That's why you should only use `defconstant` for numbers, characters and symbols, whose values are `eql` whenever they're the same.

<ul class="pager">
  <li class="previous"><a href="/book/1-08-13-incf-decf/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-08-15-constant-parameters/">Next &raquo;</a><li>
</ul>
