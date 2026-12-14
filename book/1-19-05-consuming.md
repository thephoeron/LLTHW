<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-format/">Format Strings</a></li>
  <li class="active">Consuming and Non-Consuming Directives</li>
</ol>

## Exercise 1.19.5

# Consuming and Non-Consuming Directives

In Exercise 1.2.12 you learned that some directives *consume* an argument and some don't.  `format` keeps track of its place in the argument list as it reads the control string from left to right: each directive that consumes an argument takes the next one, and the place moves on by one.  Directives like `~%` and `~~` produce output without consuming anything.  A `V` parameter consumes an argument too, before its directive takes its own.

### In the REPL

```lisp
(format nil "~A~%~A" "Tom" "Pat")

(format nil "~A~~~A" "Tom" "Pat")

(format nil "~VA|~A" 6 "Tom" "Pat")

(format nil "~A and ~A" "Tom" "Pat" "Lewis" "Clark")
```

### What You Should See

```lisp
* (format nil "~A~%~A" "Tom" "Pat")
"Tom
Pat"

* (format nil "~A~~~A" "Tom" "Pat")
"Tom~Pat"

* (format nil "~VA|~A" 6 "Tom" "Pat")
"Tom   |Pat"

* (format nil "~A and ~A" "Tom" "Pat" "Lewis" "Clark")
"Tom and Pat"
```

The first two forms each consume two arguments, one for each `~A`; the newline and the tilde between them consume nothing.  In the third form, the `V` takes 6, then its `~A` takes `"Tom"` and pads it to six columns, and the second `~A` takes `"Pat"`.  If you count your directives and get the wrong number, look for a `V`.

The last form passes more arguments than the control string uses.  That's allowed: the Standard says that arguments left over when the control string ends are simply ignored, so `"Lewis"` and `"Clark"` never appear.

The opposite mistake isn't safe.  If a directive needs an argument and there are none left, the Standard says the consequences are undefined.  Many implementations, SBCL among them, signal an error that points at the directive that ran out; but since the Standard doesn't require that, don't write code that depends on it.  Instead, make sure every call to `format` passes at least as many arguments as its control string consumes.

Keeping track of the arguments is the most important habit you can form for reading control strings.  In later exercises you'll meet directives that skip arguments, go back to earlier ones, take several at once, or check how many are left; all of them are easy to follow as long as you always know where `format`'s place in the arguments is.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-04-modifiers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-06-characters/">Next &raquo;</a><li>
</ul>
