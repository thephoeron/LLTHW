<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-24-00-documentation-introspection/">Documentation and Introspection</a></li>
  <li class="active">A Manual from Your Docstrings</li>
</ol>

## Exercise 1.24.16

# A Manual from Your Docstrings

You've written a docstring for everything that `diary` exports, and you have a test to prove it.  Why would you write the reference manual by hand?  The program already knows what's in it.  Let it write its own.

### In the File

Add to the end of `explore.lisp`:

```lisp
(defun signature (symbol)
  "Return a string that shows how to use SYMBOL, in lower case."
  (if (fboundp symbol)
      (format nil "(~(~A~)~{ ~(~S~)~})"
              symbol (trivial-arguments:arglist symbol))
      (format nil "~(~A~)" symbol)))

(defun write-section (symbol stream)
  "Write the part of a manual that's about SYMBOL to STREAM."
  (format stream "## `~A`~%~%" (signature symbol))
  (dolist (kind '(function variable type))
    (let ((text (documentation symbol kind)))
      (when text
        (format stream "~A~%~%" text)))))

(defun manual (package &optional (stream *standard-output*))
  "Write a reference manual for PACKAGE to STREAM, in Markdown."
  (let ((*package* (find-package package)))
    (format stream "# ~:(~A~)~%~%~@[~A~%~%~]"
            (package-name package) (documentation *package* t))
    (dolist (entry (survey package))
      (write-section (first entry) stream))))
```

### In the REPL

```lisp
(ql:quickload "trivial-arguments" :silent t)

(load "diary.lisp")

(load "explore.lisp")

(explore:manual :diary)

(with-open-file (out "manual.md" :direction :output
                                 :if-exists :supersede)
  (explore:manual :diary out))
```

### What You Should See

```lisp
* (ql:quickload "trivial-arguments" :silent t)
("trivial-arguments")

* (load "diary.lisp")
T

* (load "explore.lisp")
T

* (explore:manual :diary)
# Diary

Keep a diary, and hide secret notes in it.

## `*entries*`

All of the entries, newest first, as lists of author, ink and text.

## `+longest-entry+`

The largest number of characters that one entry may have.

## `entry-too-long`

Signalled for an entry that's over +LONGEST-ENTRY+.

## `(entry-too-long-size condition)`

Return the number of characters in the entry that was too long.

## `ink`

The kinds of ink that an entry can be written in.

## `(read-diary &key secrets)`

Return the entries, oldest first, as lists of author and text.
Leave out the ones in invisible ink, unless SECRETS is true.

## `(with-invisible-ink &body body)`

Evaluate BODY, writing any new entries in invisible ink.

## `(write-entry author text)`

Add an entry by AUTHOR to the diary, and return the number of entries.
Signal an ENTRY-TOO-LONG error if TEXT has over +LONGEST-ENTRY+ characters.

NIL

* (with-open-file (out "manual.md" :direction :output
                                   :if-exists :supersede)
    (explore:manual :diary out))
NIL
```

The library `trivial-arguments` supplies the one thing that the Standard leaves out.  Its `arglist` returns the lambda list of a function or a macro, in any of the Lisps that it knows about.  The rest is all yours, and there's very little of it.  `survey` finds the names, `documentation` finds the words, and `format` puts them on the page, with the case directives from Chapter 1.18.

`manual` binds `*package*` before it starts.  Without that, every argument would be printed with its package in front, as in `diary::author`, because the printer thinks that you're somewhere else.

The most important thing about this manual is what will happen to it next year.  When you add an argument to `write-entry`, the manual will have it, too, the next time that you run `manual`.  Nobody has to remember.  A manual that's written by hand begins to go wrong on the day that it's finished.  This one can be out of date, but it can't be wrong for long.

It has the same limit as the test in Exercise 1.24.14, though.  It can only be as good as your docstrings.  Now that you've seen them all on one page, as a stranger will, go back, and see which of them you'd like to change.

<ul class="pager">
  <li class="previous"><a href="/book/1-24-15-readme/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-24-17-libraries/">Next &raquo;</a><li>
</ul>
