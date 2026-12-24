<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-12-00-data-persistence/">Persistence and Databases</a></li>
  <li class="active">Reading Data Safely</li>
</ol>

## Exercise 2.12.3

# Reading Data Safely


The ledger file in Exercise 2.12.1 was written by `print` and read back by `read`, which is the easiest way to store Lisp data.  But `read` is a full Lisp reader, and two of its features are dangerous on text you didn't write.  The `#.` syntax, from Exercise 1.3.2, evaluates a form *while reading*, so a file that's read can run code, unless `*read-eval*` is false.  And the reader interns every symbol it reads, in the current package, so a file can fill a package with junk symbols, or name a symbol in a package it shouldn't.

`with-standard-io-syntax` binds all the reader and printer variables to their standard values, so the data is read the same way whatever the REPL's settings are, but it sets `*read-eval*` to true, so it has to be turned off inside.

### In the REPL

```lisp
(defparameter *trap* "((\"Wingate\" 85) #.(progn (format t \"~&Running code while reading!~%\") :gotcha))")

(with-standard-io-syntax
  (read-from-string *trap*))

(defun read-data (string)
  "Read one form from STRING, with standard syntax and without evaluating anything."
  (with-standard-io-syntax
    (let ((*read-eval* nil))
      (read-from-string string))))

(read-data *trap*)

(read-data "((\"Wingate\" 85) (\"Jones\" 120))")

(defun valid-ledger-p (data)
  "Return true if DATA is a list of (name debt) pairs, with string names and non-negative integer debts."
  (and (listp data)
       (every (lambda (entry)
                (and (listp entry) (= (length entry) 2)
                     (stringp (first entry))
                     (typep (second entry) '(integer 0))))
              data)))

(valid-ledger-p (read-data "((\"Wingate\" 85) (\"Jones\" 120))"))

(valid-ledger-p (read-data "((\"Wingate\" 85) (jones :lots))"))
```

### What You Should See

```lisp
* (defparameter *trap* "((\"Wingate\" 85) #.(progn (format t \"~&Running code while reading!~%\") :gotcha))")
*TRAP*

* (with-standard-io-syntax
    (read-from-string *trap*))
Running code while reading!
(("Wingate" 85) :GOTCHA)
79

* (defun read-data (string)
    "Read one form from STRING, with standard syntax and without evaluating anything."
    (with-standard-io-syntax
      (let ((*read-eval* nil))
        (read-from-string string))))
READ-DATA

* (read-data *trap*)
;; Error (READER-ERROR): can't read #. while *READ-EVAL* is NIL

* (read-data "((\"Wingate\" 85) (\"Jones\" 120))")
(("Wingate" 85) ("Jones" 120))
30

* (defun valid-ledger-p (data)
    "Return true if DATA is a list of (name debt) pairs, with string names and non-negative integer debts."
    (and (listp data)
         (every (lambda (entry)
                  (and (listp entry) (= (length entry) 2)
                       (stringp (first entry))
                       (typep (second entry) '(integer 0))))
                data)))
VALID-LEDGER-P

* (valid-ledger-p (read-data "((\"Wingate\" 85) (\"Jones\" 120))"))
T

* (valid-ledger-p (read-data "((\"Wingate\" 85) (jones :lots))"))
NIL
```

With the standard syntax alone, reading the trap ran its code, and returned the code's value inside the data.  With `*read-eval*` bound to `nil`, the reader refused the `#.` instead, with a `reader-error`, and nothing ran.  The ledger that's only data read back as before.  `read-from-string` also returns the position where it stopped reading, which is the second number after each result.

Even then, reading untrusted text with `read` gives you whatever Lisp objects it describes, so the result still has to be validated, as in the last exercise: `valid-ledger-p` checks that it's a list of the right kind of entries.  The second ledger read without complaint, but it isn't valid, because `jones` is a symbol and `:lots` isn't a number.  For data from sources you trust a little, such as your own program's files, `read` with these precautions is fine.  For data from the network, a stricter format with its own small parser, such as JSON, is safer, because it can describe only data, never Lisp objects of any kind.

<ul class="pager">
  <li class="previous"><a href="/book/2-12-02-validating/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-12-04-writing-readably/">Next &raquo;</a><li>
</ul>
