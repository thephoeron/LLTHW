<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-13-00-conditionals/">Conditionals</a></li>
  <li class="active">Switches: SWITCH, ESWITCH, and CSWITCH</li>
</ol>

## Extra Credit Exercise 1.13.19

# Switches: SWITCH, ESWITCH, and CSWITCH

`case` can't match strings, because it compares with `eql`, and it can't match anything but constants, because it never evaluates its keys.  Alexandria's `switch` fixes both.  It takes the value to test, an optional `:test` to compare with---`eql` unless you say otherwise---and clauses that look just like `case`'s, except that each key is a form that `switch` evaluates.  `eswitch` and `cswitch` signal an error when nothing matches, just as `ecase` and `ccase` do.

### In the REPL

```lisp
(ql:quickload "alexandria" :silent t)

(in-package :new-men)

(defun respond (verb)
  (alex:switch (verb :test #'string-equal)
    ("look" "You see a quiet street.")
    ("status" "All is well.")
    ("speedtalk" "Too fast for me.")
    (t "I don't understand.")))

(respond "LOOK")

(respond "dance")

(defparameter *gail* "Gail")

(alex:switch ("Gail" :test #'equal)
  (*gail* :found-gail)
  (t :someone-else))

(alex:eswitch ("Jerry" :test #'equal)
  ("Gilead" :agent)
  ("Gail" :agent))
```

### What You Should See

```lisp
* (ql:quickload "alexandria" :silent t)
("alexandria")

* (in-package :new-men)
#<PACKAGE "NEW-MEN">

* (defun respond (verb)
    (alex:switch (verb :test #'string-equal)
      ("look" "You see a quiet street.")
      ("status" "All is well.")
      ("speedtalk" "Too fast for me.")
      (t "I don't understand.")))
RESPOND

* (respond "LOOK")
"You see a quiet street."

* (respond "dance")
"I don't understand."

* (defparameter *gail* "Gail")
*GAIL*

* (alex:switch ("Gail" :test #'equal)
    (*gail* :found-gail)
    (t :someone-else))
:FOUND-GAIL

* (alex:eswitch ("Jerry" :test #'equal)
    ("Gilead" :agent)
    ("Gail" :agent))
;; Error (SIMPLE-ERROR): No keys match in SWITCH. Testing against "Jerry" with EQUAL.
```

`respond` is the `cond` from Exercise 1.13.13, written as a `switch` with `string-equal` as its test.  The verb appears once, at the top, instead of once in every clause, and the clauses read like a table of commands.

Since `switch` evaluates its keys, a key can be a variable: `*gail*` holds the string `"Gail"`, and the clause matches.  That's something `case` can't do at all.  `switch` also takes a `:key` function, which it applies to the value before comparing, just like the `:key` argument of `member` and `assoc`.

`eswitch` signals an error when no key matches, telling you the value it tested and the test it used.  `cswitch` signals the same error with `cerror`, which makes it *continuable*: in the debugger, the `continue` restart makes `cswitch` return `nil` and carry on.  That's a little different from `ccase`, which asks you for a new value instead.

<ul class="pager">
  <li class="previous"><a href="/book/1-13-18-xor/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-13-20-if-let/">Next &raquo;</a><li>
</ul>
