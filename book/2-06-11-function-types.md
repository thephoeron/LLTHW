<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-06-00-extended-types/">Extended Types</a></li>
  <li class="active">Function Types</li>
</ol>

## Exercise 2.6.11

# Function Types


Functions have types too.  `(function (integer integer) integer)` is the type of a function that takes two integers and returns an integer; `&optional`, `&rest` and `&key` can appear in the argument list, as in a lambda list, and the result can be a `values` type, like `(values integer string &optional)`, for a function that returns two values and no more.  You can't use a function type with `typep`, because no test can find out what a function returns for every argument, but you can declare one.

`(declaim (ftype (function ...) name))` tells the compiler the type of a global function, so that it can check calls to it, and use the result type in the code that calls it.

### In the REPL

```lisp
(declaim (ftype (function (integer integer) (values integer &optional)) add-masses))

(defun add-masses (a b)
  "Return the sum of the masses A and B."
  (+ a b))

(add-masses 400 120)

(add-masses 400 120.5)

(declaim (ftype (function (string) (values character &optional)) initial))

(defun initial (name)
  "Return the first letter of NAME."
  (char name 0))

(initial "John Thomas")

(typep #'initial '(function (string) character))
```

### What You Should See

```lisp
* (declaim (ftype (function (integer integer) (values integer &optional)) add-masses))
(ADD-MASSES)

* (defun add-masses (a b)
    "Return the sum of the masses A and B."
    (+ a b))
ADD-MASSES

* (add-masses 400 120)
520

* (add-masses 400 120.5)
;; Error (TYPE-ERROR): The value 120.5 is not of type INTEGER

* (declaim (ftype (function (string) (values character &optional)) initial))
(INITIAL)

* (defun initial (name)
    "Return the first letter of NAME."
    (char name 0))
INITIAL

* (initial "John Thomas")
#\J

* (typep #'initial '(function (string) character))
;; Error (SIMPLE-ERROR): Function types are not a legal argument to TYPEP: (FUNCTION (STRING) (VALUES CHARACTER &REST T))
```

The declaration makes SBCL check the arguments of `add-masses` when it's called, so a float is rejected with a type error, as an argument declaration inside the function would be.  Now define a function that calls `add-masses` with a string:

```lisp
* (defun load-twice ()
    "Call ADD-MASSES with a string, which its declared type forbids."
    (add-masses "400" 120))
; in: DEFUN LOAD-TWICE
;     (ADD-MASSES "400" 120)
;
; caught WARNING:
;   Constant "400" conflicts with its asserted type INTEGER.
;   See also:
;     The SBCL Manual, Node "Handling of Types"
;
; compilation unit finished
;   caught 1 WARNING condition
LOAD-TWICE
```

SBCL sees the conflict when it compiles `load-twice`, before anyone calls it, and warns that the string can't be the integer the declaration asks for.  The function is still defined, so that you can fix it, but a call to it would fail.

`typep` refuses a function type, with an error that says it's not a valid type for that, because checking it would mean knowing everything a function can return.  Function types are for the compiler, not for run-time tests.

Declaring the type of a function is a contract with the compiler, and a check on everyone who calls it.  It's the closest Common Lisp comes, outside of Variorum, the chapter's own language, to the signatures that statically typed languages require: optional, but used by the compiler wherever you write one.

<ul class="pager">
  <li class="previous"><a href="/book/2-06-10-sets-bits/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-06-12-classes-as-types/">Next &raquo;</a><li>
</ul>
