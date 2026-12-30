<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-format/">Format Strings</a></li>
  <li class="active">Function Calls</li>
</ol>

## Exercise 1.18.24

# Function Calls

When none of the built-in directives does what you need, `~/name/` calls a function of your own.  The function is called with at least four arguments: the stream to print to, the argument from `format` that this directive consumes, whether the colon modifier was given, and whether the at-sign modifier was given.  Any prefix parameters of the directive are passed after those, as more arguments.  The function should print to the stream; whatever it returns is ignored.

That's a lambda list you already know how to write, from Chapter 1.9: four required parameters, then `&rest` for the prefix parameters, however many there are.

### In the REPL

```lisp
(defun show-args (stream arg colon-p at-sign-p &rest params)
  (format stream "<~S ~S ~S ~S>" arg colon-p at-sign-p params))

(format nil "~/show-args/" 'dak)

(format nil "~:@/show-args/" 'dak)

(format nil "~3,'x/show-args/" 'dak)

(defun stand-in (stream name colon-p at-sign-p &rest params)
  (declare (ignore params))
  (format stream "~:[~;the double of ~]~A~:[~; Bonforte~]" colon-p name at-sign-p))

(format nil "~/stand-in/, ~:/stand-in/, ~@/stand-in/, ~:@/stand-in/" "Lorenzo" "John" "John" "John")
```

### What You Should See

```lisp
* (defun show-args (stream arg colon-p at-sign-p &rest params)
    (format stream "<~S ~S ~S ~S>" arg colon-p at-sign-p params))
SHOW-ARGS

* (format nil "~/show-args/" 'dak)
"<DAK NIL NIL NIL>"

* (format nil "~:@/show-args/" 'dak)
"<DAK T T NIL>"

* (format nil "~3,'x/show-args/" 'dak)
"<DAK NIL NIL (3 #\\x)>"

* (defun stand-in (stream name colon-p at-sign-p &rest params)
    (declare (ignore params))
    (format stream "~:[~;the double of ~]~A~:[~; Bonforte~]" colon-p name at-sign-p))
STAND-IN

* (format nil "~/stand-in/, ~:/stand-in/, ~@/stand-in/, ~:@/stand-in/" "Lorenzo" "John" "John" "John")
"Lorenzo, the double of John, John Bonforte, the double of John Bonforte"
```

`show-args` just prints what it was given, so you can see exactly how the directive's parts arrive: the argument, then `T` or `NIL` for each modifier, then the list of prefix parameters, with the quoted character as a character object.  Note that the parameters come before the modifiers, as they always do.

`stand-in` is a more realistic directive function.  It uses the colon to mean "describe" and the at-sign to mean "add the surname", and ignores any prefix parameters.  Inside, it calls `format` again on the stream it was given, which is the right way to print from a directive function: the text ends up wherever the outer `format` is sending its output.

The name between the slashes is read as if it were in upper case, and it can name a package: `~/my-package:my-function/` calls `my-function` in `my-package`.  If there's no package in the name, the Standard says the symbol is looked up in the `COMMON-LISP-USER` package---not in whatever package is current when `format` runs.  That's why these examples work at the REPL in `cl-user`.  In your own programs, which will usually live in packages of their own, as you learned in Chapter 1.12, always write the package name in the directive.

Directive functions are a way to give `format` new directives.  You'll meet some that come with Common Lisp, for pretty-printing lists, in Extra Credit Exercise 1.18.28.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-23-tilde-newline/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-25-pretty-printing/">Next &raquo;</a><li>
</ul>
