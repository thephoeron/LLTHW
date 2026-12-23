<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-conditions/">Conditions and Error Handling</a></li>
  <li class="active">Asking a Condition What Happened</li>
</ol>

## Exercise 1.19.7

# Asking a Condition What Happened

Once you've caught a condition, you'll often want to know more than its type.  Which file was missing?  What was the wrong value?  You could look for the answer in the message, but you don't have to.  The answer is stored inside the condition, and there are functions for getting it out.

### In the REPL

```lisp
(defun double (n)
  (* 2 n))

(handler-case (double "three")
  (type-error (condition)
    (list (type-error-datum condition)
          (type-error-expected-type condition))))

(handler-case (symbol-value 'stobor)
  (unbound-variable (condition)
    (cell-error-name condition)))

(handler-case (funcall 'stobor)
  (undefined-function (condition)
    (cell-error-name condition)))

(handler-case (open "no-such-map.txt")
  (file-error (condition)
    (file-namestring (file-error-pathname condition))))

(handler-case (error "Only ~D days of ~A left." 3 "water")
  (simple-error (condition)
    (simple-condition-format-arguments condition)))

(handler-case (double "three")
  (error (condition)
    (search "is not of type" (princ-to-string condition))))
```

### What You Should See

```lisp
* (defun double (n)
    (* 2 n))
DOUBLE

* (handler-case (double "three")
    (type-error (condition)
      (list (type-error-datum condition)
            (type-error-expected-type condition))))
("three" NUMBER)

* (handler-case (symbol-value 'stobor)
    (unbound-variable (condition)
      (cell-error-name condition)))
STOBOR

* (handler-case (funcall 'stobor)
    (undefined-function (condition)
      (cell-error-name condition)))
STOBOR

* (handler-case (open "no-such-map.txt")
    (file-error (condition)
      (file-namestring (file-error-pathname condition))))
"no-such-map.txt"

* (handler-case (error "Only ~D days of ~A left." 3 "water")
    (simple-error (condition)
      (simple-condition-format-arguments condition)))
(3 "water")

* (handler-case (double "three")
    (error (condition)
      (search "is not of type" (princ-to-string condition))))
20
```

Each function works on one family of conditions.  `type-error-datum` gives you the object that had the wrong type, and `type-error-expected-type` the type it should have had.  `cell-error-name` gives you the name of a variable with no value, or a function with no definition.  `file-error-pathname` tells you which file couldn't be opened, and `simple-condition-format-arguments` returns the arguments that were passed to `error` along with its string.  These are Lisp objects, not text, so your program can put them straight to use.

The last form gets its answer by searching the message, and it works, in SBCL, today.  The Standard says which conditions to signal, but it doesn't say how to word them, so every implementation has messages of its own, and may change them from one version to the next.  In another Lisp, that `search` may well return `NIL`.  A message is for people to read.  When your program needs to know something, ask the condition.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-06-what-to-catch/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-08-unwind-protect/">Next &raquo;</a><li>
</ul>
