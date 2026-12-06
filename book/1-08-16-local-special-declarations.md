<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-08-00-variables/">Variables, Parameters, and Constants</a></li>
  <li class="active">Extra Credit: Local Special Declarations</li>
</ol>

## Extra Credit Exercise 1.8.16

# Local Special Declarations

`defvar` and `defparameter` make a variable special everywhere, and for good.  But you can also make a single binding or a single reference special, with a *declaration*: a `(declare ...)` form at the start of a body, which tells Lisp something about the variables there without being evaluated itself.  `(declare (special call-sign))` at the start of a `let` makes that `let`'s binding of `call-sign` dynamic.  At the start of a function body, where it binds nothing, it makes the function's references to `call-sign` refer to the current dynamic binding.  And `locally` lets you put a declaration in front of any forms you like.  The names in this exercise have no earmuffs, so that you can see that the declarations, not the names, are doing the work.

### In the REPL

```lisp
(defun radio-check ()
  (declare (special call-sign))
  call-sign)

(let ((call-sign "Junebug"))
  (declare (special call-sign))
  (radio-check))

(boundp 'call-sign)

(let ((call-sign "Junebug"))
  (radio-check))

(let ((call-sign "Peewee"))
  (declare (special call-sign))
  (let ((call-sign "Kip"))
    (list call-sign
          (locally (declare (special call-sign))
            call-sign))))
```

### What You Should See

```lisp
* (defun radio-check ()
    (declare (special call-sign))
    call-sign)
RADIO-CHECK

* (let ((call-sign "Junebug"))
    (declare (special call-sign))
    (radio-check))
"Junebug"

* (boundp 'call-sign)
NIL

* (let ((call-sign "Junebug"))
    (radio-check))
;; Error (UNBOUND-VARIABLE): The variable CALL-SIGN is unbound.

* (let ((call-sign "Peewee"))
    (declare (special call-sign))
    (let ((call-sign "Kip"))
      (list call-sign
            (locally (declare (special call-sign))
              call-sign))))
("Kip" "Peewee")
```

`radio-check` doesn't bind `call-sign`; its declaration only says that its reference to `call-sign` means the dynamic variable.  The first `let` declares its binding special, so the binding is dynamic, and `radio-check` sees `"Junebug"`.  But nothing proclaimed `call-sign` special globally, so outside that `let` the symbol has no value, as `boundp` shows.  The second `let` has no declaration, so its binding is an ordinary lexical one, invisible to `radio-check`, which finds no dynamic binding at all.  SBCL even warns, when it compiles that `let`, that its `call-sign` is defined but never used---nothing written inside the `let` refers to it, and `radio-check` can't see it.

In the last form, the outer `let` makes a dynamic binding of `call-sign` to `"Peewee"`.  The inner `let` binds `call-sign` again, and the Standard says a new binding like this shadows the special declaration: unless it is declared special itself, it is lexical.  So the plain reference sees the lexical `"Kip"`, while the reference inside `locally` is declared special and sees the dynamic `"Peewee"`---two different variables with the same name, in the same expression.

You'll rarely need local special declarations in your own code, and earmuffs on a `defvar` are clearer whenever a variable is meant to be special everywhere.  But they explain how `defvar` works: it is a global *proclamation* of the same `special` declaration.  The Standard has no matching way to make a global variable lexical, though; Common Lisp has no global lexical variables.  Lispers who want one use a *symbol macro*, which you'll be able to write once you've learned about macros in Chapter 1.11.

<ul class="pager">
  <li class="previous"><a href="/book/1-08-15-constant-parameters/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-08-17-parallel-assignment/">Next &raquo;</a><li>
</ul>
