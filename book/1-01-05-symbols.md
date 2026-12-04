<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-01-00-lisp-bootcamp/">Common Lisp Bootcamp</a></li>
  <li class="active">Symbols and Namespaces</li>
</ol>

## Exercise 1.1.5

# Symbols and Namespaces

Common Lisp is often referred to as a *Lisp-2*---that is, it has separate namespaces for functions and variables in any given environment.  In principle, this means that you can bind and assign both a function and a variable to the symbol `foo`, evaluate `(foo foo)`, and Lisp can distinguish between them automatically by their position in a form.  You can also explicitly refer to the function definition in an argument position with the reader macro `#'`, such as in `(apply #'foo foo)`.  In practice, however, this is considered bad form.  Consider the example:

### In the REPL

```lisp
(defvar foo 1)

(defun foo (foo)
  (+ foo foo))

(foo foo)
```

### What You Should See

```lisp
* (defvar foo 1)
FOO

* (defun foo (foo)
    (+ foo foo))
FOO

* (foo foo)
2
```

There are actually three separate bindings of the symbol `foo` in the above example.  First, there is the global variable `foo` bound and assigned with `defvar` to the value of `1`.  There is the function definition of `foo`, and it has a parameter named `foo` as well.  In the body of `foo` the function, it is its parameter being added to itself; so when the function `foo` is applied to the global variable `foo`, you get `(+ 1 1)`, which is `2`.

This is because in addition to having separate namespaces for functions and variables, Common Lisp is also both *dynamically* and *lexically* scoped.  Dynamic scoping is special and explicit in Common Lisp; lexical scoping is more intuitive and implicit---in other words, you have to specifically declare a symbol to be special to use its dynamic binding from within a lexical scope where the symbol could be lexically bound and assigned as a different variable, while many forms introduce an implicit lexical scope.  `defvar` makes exactly such a declaration: it proclaims `foo` special everywhere, so the parameter `foo` in the example above is not a new lexical variable at all, but a temporary dynamic binding of the global one.  That surprise is why there is a naming convention for top-level, dynamic variables, called "earmuffs".

### In the REPL

```lisp
(defvar *my-dynamic-var* "I'm special!")

(defparameter *my-extra-special-dynamic-var* "I'm special, too!")

(let ((one 1)
      (two 2)
      (three 3))
  (+ one two three))

(defvar *one* 1)

(let ((one 1.0))
  (+ one *one*))
```

### What You Should See

```lisp
* (defvar *my-dynamic-var* "I'm special!")
*MY-DYNAMIC-VAR*

* (defparameter *my-extra-special-dynamic-var* "I'm special, too!")
*MY-EXTRA-SPECIAL-DYNAMIC-VAR*

* (let ((one 1)
        (two 2)
        (three 3))
    (+ one two three))
6

* (defvar *one* 1)
*ONE*

* (let ((one 1.0))
    (+ one *one*))
2.0
```

Top-level, dynamic variables can be declared with `defvar` or `defparameter`.  Notice that their names are wrapped in a pair of asterisks; these are the earmuffs.  One obvious way to introduce a lexical scope is with a `let` form, which binds and assigns lexical variables, as the first `let` above does.  The second `let` puts both kinds together: a lexical variable `one`, and a special variable `*one*`, and you can tell at a glance which is which.

The earmuffs distinguish *special* variables from lexical.  Even though this is "just a convention", it's one you should be certain to follow.  The combination of separate namespaces for functions and variables, with both dynamic and lexical scoping of symbols, is extremely powerful---but it can easily get out of hand.  Distinguishing your special dynamic variables with the earmuffs will make a big difference.

Another excellent feature for taming the raw power of Common Lisp is its *package* system, which gives each program or library its own namespace for symbols.  Packages are not read-tables---a read-table controls how the Lisp reader turns text into objects, and is a separate mechanism.  When you define a package, you can make all of another package's exported symbols available in it at once with the `:use` keyword expression in the body of your package definition.  Always list the packages you want to use, even the COMMON-LISP package itself: if you leave `:use` out, the ANSI Standard leaves the default up to the implementation.

### In the File

To explore the package system, create a file called `ex1-1-5.lisp`, and enter the following code:

```lisp
(in-package :cl-user)

(defpackage #:my-new-package
  (:nicknames #:newpack)
  (:use :cl)
  (:export #:mad-adder))

(in-package :my-new-package)

(defvar *my-private-var* "I'm not exported from the package")

(defun mad-adder (n &rest rest)
  "An addition function for MY-NEW-PACKAGE."
  (apply #'+ n rest))
```

You could then continue defining your functions, variables, classes, methods, and other code in your new package, and specifically list the symbols you want to export as the package's public interface in the package definition's `:export` keyword expression.  Notice that in this package definition, we've also given the package a nickname, `newpack`, and told it to `use` all the exported symbols from the COMMON-LISP package.  You might be tempted to use COMMON-LISP-USER as well, but which symbols it exports is implementation-dependent, and in most implementations it exports none.

### In the REPL

Start Lisp from the folder where you saved the file, and load it.  Loading a file reads and evaluates every form in it, in order, as if you had typed them at the REPL; Exercise 1.1.8 covers loading files in more detail.  Then try out the symbols the file defined:

```lisp
(load "ex1-1-5.lisp")

*package*

(newpack:mad-adder 1)

(my-new-package:mad-adder 1 2 3)

newpack::*my-private-var*

(mad-adder 1)

newpack:*my-private-var*
```

### What You Should See

```lisp
* (load "ex1-1-5.lisp")
T

* *package*
#<PACKAGE "COMMON-LISP-USER">

* (newpack:mad-adder 1)
1

* (my-new-package:mad-adder 1 2 3)
6

* newpack::*my-private-var*
"I'm not exported from the package"

* (mad-adder 1)
;; Error (UNDEFINED-FUNCTION): The function COMMON-LISP-USER::MAD-ADDER is undefined.

* newpack:*my-private-var*
;; Error (SB-INT:SIMPLE-READER-PACKAGE-ERROR): The symbol "*MY-PRIVATE-VAR*" is not external in the MY-NEW-PACKAGE package.
```

Even though the file switched to `my-new-package` with `in-package`, you are still in the `COMMON-LISP-USER` package when it finishes loading: `load` puts `*package*` back the way it found it.  If you ever need to check what package you're in, you can evaluate `*package*`.

You can refer to any symbol in the current Lisp image by using its full name---normally, when you type in a symbol name, you don't have to type the package it's in as well.  Lisp assumes that a symbol you enter exists in the current package, unless you specifically tell it otherwise.  So when you call `mad-adder` without a package prefix, Lisp looks for `common-lisp-user::mad-adder`, which doesn't exist, and signals an error; SBCL also prints a short warning about the undefined function first.  The *full name* of the function you defined is `my-new-package:mad-adder`, and the package nickname works just as well, which is a convenient way to save typing and still be explicit.

If a symbol isn't exported, you have to use two colons between the package and the symbol, as with `newpack::*my-private-var*`; with only one colon, the Lisp reader refuses to read it at all, which is why the last error is a reader error.  SBCL names its own subclass of the standard `reader-error` condition in that line.  You *can* access any symbol in a package this way, even if it's not exported, but generally speaking you should obey the implicit agreement you make with the developers of a library to use their package's exported interface instead of meddling with the internals.

There are some symbol names you can't use, however---at least not without trickery.  As a general rule, you must not define any of the 978 external symbols in the COMMON-LISP package as a function or a global variable, or change their bindings, even if that binding does not exist in the Common Lisp standard; the consequences are undefined.  The Standard does allow a few lexical exceptions: for example, you can bind `list` as a lexical variable with `let`, because `list` is not a standard variable.  But all the names of symbols exported by the COMMON-LISP package are, in effect, *reserved*, so choose other names for your own definitions.

<ul class="pager">
  <li class="previous"><a href="/book/1-01-04-lists-cons-cells/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-01-06-prefix-notation/">Next &raquo;</a><li>
</ul>
