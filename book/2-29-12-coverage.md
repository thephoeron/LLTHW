<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-29-00-packaging-libs/">Packaging Lisp Libraries</a></li>
  <li class="active">Code Coverage</li>
</ol>

## Exercise 2.29.12

# Code Coverage


Tests that pass tell you that the code they ran works; they don't tell you how much of the code they ran.  *Code coverage* measures that: it instruments the code, so that each expression, and each branch of each conditional, records whether it was ever evaluated, runs the tests, and reports what was never reached.  Code no test reaches is code no test checks, and a coverage report is the quickest way to find it.

The standard says nothing about coverage, and SBCL provides it as a contrib, `sb-cover`.  Code compiled while the optimization quality `sb-cover:store-coverage-data` is in effect records its coverage; `sb-cover:report` writes an HTML report, a page for each file, with code that ran in green and code that didn't in red, and an index with each file's totals.  The library is recompiled with coverage, with `:force t`, which recompiles a system's own files whether or not they've changed, the tests are run, the report is written, and the library is recompiled without it, since instrumented code is slower and bigger.  The REPL reads the totals back out of the index page's table, with a regular expression.

### In the REPL

```lisp
(require :sb-cover)

(declaim (optimize sb-cover:store-coverage-data))

(asdf:load-system "durations" :force t)

(declaim (optimize (sb-cover:store-coverage-data 0)))

(asdf:test-system "durations")

(defparameter *report* (asdf:system-relative-pathname "durations" "coverage/"))

(sb-cover:report *report*)

(defun coverage-totals (report)
  "Return each file's expression and branch coverage from the index page of REPORT, a directory."
  (let ((text (cl-ppcre:regex-replace-all "<[^>]+>" (uiop:read-file-string (merge-pathnames "cover-index.html" report)) " ")))
    (cl-ppcre:all-matches-as-strings "\\S+\\.lisp(?:\\s+[0-9.-]+)+" text)))

(coverage-totals *report*)

(asdf:load-system "durations" :force t)
```

### What You Should See

```lisp
* (require :sb-cover)
("SB-MD5" "SB-COVER")

* (declaim (optimize sb-cover:store-coverage-data))
NIL

* (asdf:load-system "durations" :force t)
T

* (declaim (optimize (sb-cover:store-coverage-data 0)))
NIL

* (asdf:test-system "durations")
Running test suite DURATIONS
 Running test PARSE-DURATION ....
 Running test FORMAT-DURATION ....
 Running test ROUND-TRIP ......
 Running test PARSE-ERRORS ......
 Running test PARSE-ISO-DURATION ....
 Did 24 checks.
    Pass: 24 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (defparameter *report* (asdf:system-relative-pathname "durations" "coverage/"))
*REPORT*

* (sb-cover:report *report*)
#P"/home/you/common-lisp/durations/coverage/cover-index.html"

* (defun coverage-totals (report)
    "Return each file's expression and branch coverage from the index page of REPORT, a directory."
    (let ((text (cl-ppcre:regex-replace-all "<[^>]+>" (uiop:read-file-string (merge-pathnames "cover-index.html" report)) " ")))
      (cl-ppcre:all-matches-as-strings "\\S+\\.lisp(?:\\s+[0-9.-]+)+" text)))
COVERAGE-TOTALS

* (coverage-totals *report*)
("durations.lisp   99  110   90.0  15  16   93.8"
 "iso.lisp   43  43  100.0  3  4   75.0" "package.lisp   1  1  100.0  0  0  -")

* (asdf:load-system "durations" :force t)
T
```

Each line is a file, with the number of expressions covered, the total, and the percentage, then the same three for branches.  The tests reach most of the library, but not all of it: 90% of `durations.lisp`'s expressions, and every expression in `iso.lisp`, but only three of its four branches.  The report's pages for each file show what they missed, in red.  In `durations.lisp`, it's the `duration-error`'s report function, since the tests check that errors are signalled and never print one, and the error for a string with no number where one should be, like `h`, which no test gives it.  In `iso.lisp`, it's the other branch of the choice between error messages, for a string that isn't an ISO duration at all, since the tests only gave it a year and an empty `PT`.  Each is a test worth adding, and finding them took a report, not a reading of the code.

Coverage is a measure of what tests reach, not of what they check: a test that calls a function and ignores its result covers it completely.  Treat a high number as necessary, not sufficient, and a low number as a list of things to test next.  The `coverage/` directory is generated, so it's not part of the library, and belongs in your version control's list of files to ignore.

<ul class="pager">
  <li class="previous"><a href="/book/2-29-11-ci/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-29-13-docs/">Next &raquo;</a><li>
</ul>
