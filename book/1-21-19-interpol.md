<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-regex/">Regular Expressions and Pattern Matching</a></li>
  <li class="active">Regex Literals with CL-INTERPOL</li>
</ol>

## Extra Credit Exercise 1.21.19

# Regex Literals with CL-INTERPOL

All those doubled backslashes come from the Lisp reader, and the reader is a program that you can change.  `cl-interpol` adds a new kind of string to it, which starts with `#?`, and one of its forms was made for regexes.

It would be rude to change how Lisp reads for everybody who shares your image.  So `cl-interpol` puts its changes into a *readtable*, which is the table that the reader uses to decide what each character means, and gives that a name.  With the library `named-readtables`, which it loads for you, a file can ask for a readtable by name, and only that file is affected.

### In the File

Create `dates.lisp`:

```lisp
(defpackage :dates
  (:use :cl)
  (:export #:find-date #:announce))

(in-package :dates)

(named-readtables:in-readtable :interpol-syntax)

(defun find-date (text)
  (ppcre:scan-to-strings #?/\b\d{4}-\d{2}-\d{2}\b/ text))

(defun announce (text)
  (let ((date (find-date text)))
    #?"Found: ${(or date "nothing")}\n"))
```

### In the REPL

```lisp
(ql:quickload '("cl-ppcre" "cl-interpol") :silent t)

(load "dates.lisp")

(dates:find-date "Signed on 1970-12-03.")

(dates:announce "Signed on 1970-12-03.")

(dates:announce "Signed on a Thursday.")

(read-from-string "#?/\\d+/")
```

### What You Should See

```lisp
* (ql:quickload '("cl-ppcre" "cl-interpol") :silent t)
("cl-ppcre" "cl-interpol")

* (load "dates.lisp")
T

* (dates:find-date "Signed on 1970-12-03.")
"1970-12-03"
#()

* (dates:announce "Signed on 1970-12-03.")
"Found: 1970-12-03
"

* (dates:announce "Signed on a Thursday.")
"Found: nothing
"

* (read-from-string "#?/\\d+/")
;; Error (READER-ERROR): no dispatch function defined for #\?
```

Between `#?/` and `/`, a backslash is just a backslash, so you can write a regex as it was meant to look.  The result is an ordinary string, and `cl-ppcre` can't tell the difference.

A string that starts with `#?"` does something else.  It understands `\n`, for a newline, and it has *interpolation*: whatever is between `${` and `}` is evaluated, and the result goes into the string.  If you've used Perl or Ruby, you'll know it well.  For anything complicated, `format` is still the better tool.

The last form is the counterexample, and shows that the change stayed where it belongs.  `load` puts the readtable back as it was when it's done, so at the REPL, `#?` still means nothing at all.  If you want it there as well, type the `in-readtable` form at the REPL.

Is it worth it?  That depends on who'll read your code.  A program with one regex in it can live with a few extra backslashes, and anyone who knows Lisp can read it.  A program with fifty is another matter.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-18-own-matcher/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-20-lispworks/">Next &raquo;</a><li>
</ul>
