<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-07-00-metaprogramming/">Metaprogramming</a></li>
  <li class="active">Reader Macros</li>
</ol>

## Exercise 2.7.11

# Reader Macros


Ordinary macros rewrite forms after the reader has made them.  *Reader macros* change the reader itself: they're functions attached to characters in the current *readtable*, which the reader calls when it meets that character, to read whatever comes next however they like.  The quote, the parentheses, `#'` and `#(` are all reader macros in the standard readtable.

`set-macro-character` attaches a function to a character; `set-dispatch-macro-character` attaches one to a two-character sequence starting with a dispatching character like `#`, which leaves the rest of the syntax alone.  The style guide in Exercise 1.1.7 has two rules for them: never change the standard readtable, which is undefined (CLHS 2.1.1.2), and prefer a sub-character of `#` to taking over a character of your own.  So this exercise works on a copy of the readtable, and the next puts the copy somewhere safe.

Here's `#[1 5]`, which reads as the list of integers from 1 to 5, for Minerva's inventories.

### In the REPL

```lisp
(defun read-range (stream sub-character argument)
  "Read [start end] from STREAM after #, and return the list of integers from START to END."
  (declare (ignore sub-character argument))
  (destructuring-bind (start end) (read-delimited-list #\] stream t)
    (loop for i from start to end collect i)))

(defparameter *range-readtable* (copy-readtable nil)
  "A copy of the standard readtable, with #[ added.")

(set-dispatch-macro-character #\# #\[ #'read-range *range-readtable*)

(set-macro-character #\] (get-macro-character #\) nil) nil *range-readtable*)

(let ((*readtable* *range-readtable*))
  (read-from-string "#[1 5]"))

(let ((*readtable* *range-readtable*))
  (eval (read-from-string "(reduce #'+ '#[1 100])")))

(read-from-string "#[1 5]")
```

### What You Should See

```lisp
* (defun read-range (stream sub-character argument)
    "Read [start end] from STREAM after #, and return the list of integers from START to END."
    (declare (ignore sub-character argument))
    (destructuring-bind (start end) (read-delimited-list #\] stream t)
      (loop for i from start to end collect i)))
READ-RANGE

* (defparameter *range-readtable* (copy-readtable nil)
    "A copy of the standard readtable, with #[ added.")
*RANGE-READTABLE*

* (set-dispatch-macro-character #\# #\[ #'read-range *range-readtable*)
T

* (set-macro-character #\] (get-macro-character #\) nil) nil *range-readtable*)
T

* (let ((*readtable* *range-readtable*))
    (read-from-string "#[1 5]"))
(1 2 3 4 5)
6

* (let ((*readtable* *range-readtable*))
    (eval (read-from-string "(reduce #'+ '#[1 100])")))
5050

* (read-from-string "#[1 5]")
;; Error (READER-ERROR): no dispatch function defined for #\[
```

`read-range` is called by the reader after `#[`, with the stream positioned after the bracket.  It reads the rest of the bracketed list with `read-delimited-list`, which needs `]` to act as a closing delimiter, which is why the second `set-macro-character` gives `]` the same reader function as `)`.  The result, a list of integers, is what the reader returns: by the time anything evaluates it, the syntax is gone, and only data is left, which is why the sum of `#[1 100]` is computed from a list the reader built.  The range is quoted, `'#[1 100]`, because the reader returns a list, and an unquoted list would be evaluated as a call to the function `1`.

The last form reads with the standard readtable, which knows nothing about `#[`, so it's an error.  `copy-readtable` with `nil` made a fresh copy of the standard syntax, and binding `*readtable*` to it around a `read` is the safe way to use it: nothing else in the image sees the change.

Binding `*readtable*` around a call to `read` works for strings and streams you read yourself, but not for source files, which the compiler reads with whatever readtable is current.  Changing `*readtable*` globally, to make a file use the new syntax, would change it for every file loaded after, too.  The next exercise uses a library that gives readtables names, so that each file can say which one it's written in.

<ul class="pager">
  <li class="previous"><a href="/book/2-07-10-choosing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-12-named-readtables/">Next &raquo;</a><li>
</ul>
