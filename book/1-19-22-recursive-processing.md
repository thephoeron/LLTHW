<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-format/">Format Strings</a></li>
  <li class="active">Recursive Processing</li>
</ol>

## Exercise 1.19.22

# Recursive Processing

`~?` processes a control string that you pass as an argument, rather than one written into the control string itself.  It consumes two arguments: a control string, and a list of arguments for it.  `format` processes that string with those arguments, then carries on with the rest of the outer control string where it left off.  With the at-sign modifier, `~@?` consumes only the control string, and its directives take their arguments directly from the outer argument list, as if the string had been written in place of the `~@?`.

### In the REPL

```lisp
(format nil "~? ~D" "<~A ~D>" '("Tom" 16) 7)

(format nil "~? ~D" "<~A ~D>" '("Tom" 16 17) 7)

(format nil "~@? ~D" "<~A ~D>" "Tom" 16 7)

(defparameter *report* "~A reports from ~A: ~?.")

(format nil *report* "Tom" "the Lewis and Clark" "all ~D crew are well" '(12))

(format nil *report* "Pat" "Earth" "~D message~:P sent" '(2))
```

### What You Should See

```lisp
* (format nil "~? ~D" "<~A ~D>" '("Tom" 16) 7)
"<Tom 16> 7"

* (format nil "~? ~D" "<~A ~D>" '("Tom" 16 17) 7)
"<Tom 16> 7"

* (format nil "~@? ~D" "<~A ~D>" "Tom" 16 7)
"<Tom 16> 7"

* (defparameter *report* "~A reports from ~A: ~?.")
*REPORT*

* (format nil *report* "Tom" "the Lewis and Clark" "all ~D crew are well" '(12))
"Tom reports from the Lewis and Clark: all 12 crew are well."

* (format nil *report* "Pat" "Earth" "~D message~:P sent" '(2))
"Pat reports from Earth: 2 messages sent."
```

The first form is the Standard's example: the inner string prints two of its arguments, and the outer `~D` prints 7.  The second shows that the inner string's argument list is separate: it consumes only two of its three arguments, the extra one is ignored, as you learned in Exercise 1.19.5, and the outer `~D` still gets 7.  The third does the same job with `~@?`, so the inner string's arguments are written straight into the call to `format`.

Why would you want this?  Because the control string can be chosen at run time.  The last two forms use one report format, but each report fills in its own message with its own control string and arguments.  It's like the `V` parameter from Exercise 1.19.3, but for whole pieces of a control string: the outer string decides where the message goes, and the caller decides what it says.

There's one more thing `~?` makes possible.  You can write a function that takes a control string and arguments of its own, and passes them on to `format` inside a larger message, the same way `error` and `warn` take a control string and arguments for their messages:

### In the REPL

```lisp
(defun log-message (who control &rest args)
  (format nil "[~A] ~?" who control args))

(log-message "Pat" "~D message~:P received" 3)
```

### What You Should See

```lisp
* (defun log-message (who control &rest args)
    (format nil "[~A] ~?" who control args))
LOG-MESSAGE

* (log-message "Pat" "~D message~:P received" 3)
"[Pat] 3 messages received"
```

`~?` passes the caller's control string and arguments along together, without your function having to know anything about them.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-21-escaping-early/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-23-tilde-newline/">Next &raquo;</a><li>
</ul>
