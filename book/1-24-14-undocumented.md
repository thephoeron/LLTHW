<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-24-00-documentation-introspection/">Documentation and Introspection</a></li>
  <li class="active">Finding What Isn't Documented</li>
</ol>

## Exercise 1.24.14

# Finding What Isn't Documented

In Exercise 1.1.7, you were told that missing documentation is a bug, just like code that doesn't work.  In Chapter 1.20, you learned what to do about bugs: write a test that fails, and then make it pass.

You have everything that you need for that.  `survey` can find every name that a package exports, and `documentation` can say whether it has a docstring.

### In the File

Add to the end of `explore.lisp`:

```lisp
(defun documented-p (symbol)
  "Return true if SYMBOL has a docstring, as anything that it names."
  (some (lambda (kind) (documentation symbol kind))
        '(function variable type)))

(defun undocumented (package)
  "Return a list of the external symbols of PACKAGE without a docstring."
  (remove-if #'documented-p (mapcar #'first (survey package))))
```

### In the REPL

```lisp
(ql:quickload "fiveam" :silent t)

(load "diary.lisp")

(load "explore.lisp")

(explore:undocumented :explore)

(explore:undocumented :diary)

(5am:test everything-is-documented
  (5am:is (null (explore:undocumented :diary))))

(5am:run! 'everything-is-documented)

(setf (documentation 'diary:read-diary 'function)
      "Return the entries, oldest first, as lists of author and text.
Leave out the ones in invisible ink, unless SECRETS is true.")

(setf (documentation 'diary:entry-too-long-size 'function)
      "Return the number of characters in the entry that was too long.")

(5am:run! 'everything-is-documented)
```

### What You Should See

```lisp
* (ql:quickload "fiveam" :silent t)
("fiveam")

* (load "diary.lisp")
T

* (load "explore.lisp")
T

* (explore:undocumented :explore)
(EXPLORE:MANUAL)

* (explore:undocumented :diary)
(DIARY:ENTRY-TOO-LONG-SIZE DIARY:READ-DIARY)

* (5am:test everything-is-documented
    (5am:is (null (explore:undocumented :diary))))
EVERYTHING-IS-DOCUMENTED

* (5am:run! 'everything-is-documented)

Running test EVERYTHING-IS-DOCUMENTED f
 Did 1 check.
    Pass: 0 ( 0%)
    Skip: 0 ( 0%)
    Fail: 1 (100%)

 Failure Details:
 --------------------------------
 EVERYTHING-IS-DOCUMENTED []:

(EXPLORE:UNDOCUMENTED :DIARY)

 evaluated to

(DIARY:ENTRY-TOO-LONG-SIZE DIARY:READ-DIARY)

 which does not satisfy

NULL


 --------------------------------

NIL
(#<IT.BESE.FIVEAM::TEST-FAILURE {1201ADC313}>)
NIL

* (setf (documentation 'diary:read-diary 'function)
        "Return the entries, oldest first, as lists of author and text.
Leave out the ones in invisible ink, unless SECRETS is true.")
"Return the entries, oldest first, as lists of author and text.
Leave out the ones in invisible ink, unless SECRETS is true."

* (setf (documentation 'diary:entry-too-long-size 'function)
        "Return the number of characters in the entry that was too long.")
"Return the number of characters in the entry that was too long."

* (5am:run! 'everything-is-documented)

Running test EVERYTHING-IS-DOCUMENTED .
 Did 1 check.
    Pass: 1 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
NIL
NIL
```

There they are: the two that you may have spotted in Exercise 1.24.3.  `explore` has one of its own, `manual`, because you haven't written it yet.

`read-diary` is a function that somebody forgot, and it's an easy one to forget, since everyone who worked on it knew what it did.  `entry-too-long-size` is more subtle.  You never wrote a `defun` for it.  `define-condition` made it, from the `:reader` in the slot, and there's no place there for its docstring.  That's what `(setf documentation)` is really for.

Now put both of them where they belong.

### In the File

In `diary.lisp`, replace `read-diary`, and add the docstring for `entry-too-long-size` after it:

```lisp
(defun read-diary (&key secrets)
  "Return the entries, oldest first, as lists of author and text.
Leave out the ones in invisible ink, unless SECRETS is true."
  (loop for (author ink text) in (reverse *entries*)
        when (or secrets (eq ink :visible))
          collect (list author text)))

(setf (documentation 'entry-too-long-size 'function)
      "Return the number of characters in the entry that was too long.")
```

In a real project, put the test with the others, as you did in Exercise 1.20.16.  From then on, nobody can add to your library's exports without a word of explanation, and that includes you.

What the test can't tell you is whether the docstrings are any good.  "Reads the diary" would have passed.  A program can check that you've said something.  Only a person can check that it was worth saying.

<ul class="pager">
  <li class="previous"><a href="/book/1-24-13-for-the-reader/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-24-15-readme/">Next &raquo;</a><li>
</ul>
