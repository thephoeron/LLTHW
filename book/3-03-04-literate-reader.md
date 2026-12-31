<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-03-00-literate-programming/">Literate Programming</a></li>
  <li class="active">A Literate Reader of Your Own</li>
</ol>

## Extra Credit Project 3.3.4

# A Literate Reader of Your Own

<!-- Every transcript below was replayed on 2026-12-31, as in Project 3.3.2, against a snapshot of the project at the end of this Project. -->

Papyrus and literate-lisp both come down to a readtable, and the difference between them that you met in Project 3.3.2 comes down to one decision: Papyrus reads the whole document as a single form, and literate-lisp reads it one form at a time.  In this Project, you'll write a readtable of your own, called Grok, after the Martian word that Valentine Michael Smith teaches Jubal Harshaw's household, which reads the Lisp in a Markdown document one form at a time, so that a mistake is reported at the line where it is.

### Requirements

* A readtable that skips everything in a Markdown document outside its fenced Lisp code blocks, and reads what's inside them as Lisp, one form at a time, as if the prose weren't there
* Every other kind of fenced block, such as the essay's `example` blocks, is skipped too
* Backquotes in the code still work, nested ones included
* A missing parenthesis is reported at the line of the form it's missing from
* Reads documents with either kind of line ending
* The Fair Witness from Project 3.3.2 loads and passes its tests with Grok in place of Papyrus

### Tools

The same as Project 3.3.2's, with **trivial-garbage** (public domain), for a weak hash table.

### Building It

#### Skipping the Prose

A reader that reads one form at a time has to skip the prose before a block, and the fence after it, without ever reading ahead more than a character, since a file stream can only give back one character that's been read.  Two reader macros are enough.

The fence that closes a block always starts with three backquotes, and a backquote is already a macro character, so the reader macro for a backquote can look for two more: if it finds them, the line is a fence, and it skips the rest of the line and all the prose after it, up to the line that opens the next block, `` ```lisp ``, or the end of the file; if it doesn't, it hands the backquote to the standard reader macro, as if nothing had happened.

That leaves the prose before the first block, after the header that switches the readtable.  A newline is a macro character in this readtable too, and the first newline it reads, at the end of the header, skips the prose up to the first block, and remembers, in a table keyed by the stream, that this stream is in its code now; every newline after that is ordinary white space.  The table is *weak*: a key in it doesn't keep the stream alive, so that a stream that's closed and forgotten disappears from the table too.  Weak hash tables aren't in the standard, so you'll use trivial-garbage, which makes one on every implementation that has them.

Because every form is read on its own, straight from the file, the compiler knows where each one starts, and `in-package` and reader conditionals in a code block work as they do in a Lisp file.

##### In the File

In `~/quicklisp/local-projects/`, make a folder called `grok`, and in it, create `grok.asd`:

```lisp
;;; Grok, a readtable that reads the Lisp in a Markdown document.

(defsystem "grok"
  :description "A readtable that reads the Lisp code blocks of a Markdown document, one form at a time."
  :author "Your Name <you@example.org>"
  :version "0.1.0"
  :license "MIT"
  :depends-on ("named-readtables" "trivial-garbage")
  :components ((:file "grok")))
```

And `grok.lisp`:

```lisp
;;; Grok: a readtable that reads a Markdown document as Lisp source, by
;;; skipping everything outside its fenced Lisp code blocks.

(defpackage #:grok
  (:use #:cl)
  (:export #:markdown)
  (:documentation "A readtable, GROK:MARKDOWN, that reads the Lisp in a
Markdown document one form at a time, and skips the rest."))

(in-package #:grok)

(defparameter *opening-fence* "```lisp"
  "The line that opens a block of Lisp code.")

(defvar *streams-in-code* (trivial-garbage:make-weak-hash-table :weakness :key)
  "The streams that the reader has found a block of Lisp code in.  A
stream that isn't here is still in the prose before its first block.")

(defun opening-fence-p (line)
  "True if LINE, without a carriage return at its end, opens a block of
Lisp code: the fence, with nothing after it but spaces."
  (let ((line (string-right-trim '(#\Return #\Space #\Tab) line)))
    (string= line *opening-fence*)))

(defun skip-prose (stream)
  "Read lines from STREAM up to and including the next line that opens a
block of Lisp code, or to the end of STREAM, and remember that STREAM is
in code."
  (loop for line = (read-line stream nil nil)
        until (or (null line) (opening-fence-p line)))
  (setf (gethash stream *streams-in-code*) t))

(defun read-newline (stream char)
  "The reader macro for a newline: in the prose before the first block
of code, skip to it; anywhere else, a newline is only white space."
  (declare (ignore char))
  (unless (gethash stream *streams-in-code*)
    (skip-prose stream))
  (values))

(defparameter *standard-backquote*
  (get-macro-character #\` (copy-readtable nil))
  "The standard reader macro for a backquote.")

(defun read-backquote (stream char)
  "The reader macro for a backquote: three of them at once are a fence
that closes a block of code, so skip the rest of its line and the prose
after it, to the next block; anything else is an ordinary backquote."
  (let ((second (read-char stream nil nil)))
    (cond ((not (eql second #\`))
           (when second (unread-char second stream))
           (funcall *standard-backquote* stream char))
          ((eql (peek-char nil stream nil nil) #\`)
           (read-line stream nil nil)
           (skip-prose stream)
           (values))
          (t
           ;; Two backquotes, as in a nested backquote: give the
           ;; standard reader both of them back.
           (funcall *standard-backquote*
                    (make-concatenated-stream (make-string-input-stream "`") stream)
                    char)))))

(named-readtables:defreadtable markdown
  (:merge :standard)
  (:macro-char #\Newline #'read-newline)
  (:macro-char #\` #'read-backquote))
```

`read-backquote` reads the next character to see whether it's a second backquote, and puts it back with `unread-char` if it isn't, which is the one character a stream can always take back.  Two backquotes that aren't followed by a third are a nested backquote, such as `` ``(a ,,b) ``, and by then, the second has been read; so `read-backquote` gives the standard reader macro a stream that starts with that backquote again, and goes on with the file, with `make-concatenated-stream`.  `opening-fence-p` takes any carriage return off the end of the line before it compares it, so that a document saved with Windows's line endings reads the same as one saved with Linux's.

#### The Fair Witness, Read by Grok

##### In the File

In `~/quicklisp/local-projects/fair-witness/`, in `fair-witness.asd`, change the first comment to say that the library is loaded with Grok, change the `md` class's documentation to match, and change the library's `:depends-on` from `"papyrus"` to `"grok"`:

```lisp
(defclass md (cl-source-file)
  ((type :initform "md"))
  (:documentation "A Markdown document that Grok reads as Lisp source."))

(defsystem "fair-witness"
  :description "A record of observations that never says more than was seen."
  :author "Your Name <you@example.org>"
  :version "0.1.0"
  :license "MIT"
  :depends-on ("grok" "named-readtables")
  :components ((:md "fair-witness"))
  :in-order-to ((test-op (test-op "fair-witness/tests"))))
```

In both `fair-witness.md` and `tests.md`, change the last line of the header to switch to Grok's readtable:

```
    (named-readtables:in-readtable grok:markdown)
```

And in `tests.md`, where the first paragraph says why the tests are in a document of their own, change "Papyrus" to "Grok".

##### In the REPL

Start your Lisp in `~/quicklisp/local-projects/fair-witness/`:

```lisp
(ql:quickload "fair-witness")

(asdf:test-system "fair-witness")
```

##### What You Should See

```lisp
* (ql:quickload "fair-witness")
To load "fair-witness":
  Load 1 ASDF system:
    fair-witness
; Loading "fair-witness"
[package dref-ext]................................
[package dref]....................................
[package dref-ext]................................
[package dref]....................................
[package mgl-pax-pln].............................
[package mgl-pax].................................
[package mgl-pax].................................
[package editor-hints.named-readtables]...........
[package trivial-garbage].........................
[package grok]....................................
[package fair-witness]
("fair-witness")

* (asdf:test-system "fair-witness")

Running test suite FAIR-WITNESS
 Running test THE-RECORD-ONLY-GROWS ..
 Running test TESTIMONY-IS-ONLY-WHAT-WAS-SEEN ....
 Running test STATEMENTS-ARE-QUALIFIED .
 Running test UNOBSERVED-SIDES .
 Running test DISAGREEMENTS ..
 Running test EXAMPLES-RUN-AS-PRINTED .
 Did 11 checks.
    Pass: 11 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The library loaded with Grok, and every test passed, the example in the essay included, which Grok skipped because its fence isn't `` ```lisp ``.  Now check the backquotes, by reading a little Markdown with Grok's readtable from a string:

```lisp
(let ((*readtable* (named-readtables:find-readtable 'grok:markdown)))
  (with-input-from-string (stream (format nil "~%Some prose.~%~%```lisp~%`(a ,b ``(c ,,d))~%```~%~%More prose.~%"))
    (list (read stream) (read stream nil :end))))
```

##### What You Should See

```lisp
* (let ((*readtable* (named-readtables:find-readtable 'grok:markdown)))
    (with-input-from-string (stream (format nil "~%Some prose.~%~%```lisp~%`(a ,b ``(c ,,d))~%```~%~%More prose.~%"))
      (list (read stream) (read stream nil :end))))
(`(A ,B ``(C ,,D)) :END)
```

The prose before the block was skipped, the backquoted form was read as it would be in a Lisp file, nested backquote and all, and the fence and the prose after it were skipped too, up to the end of the string.

Last, the missing parenthesis from Stage 3 of Project 3.3.2.

##### On the Command Line

```
$ sed '0,/:fill-pointer 0))/s//:fill-pointer 0)/' fair-witness.md > broken.md
```

##### In the REPL

```lisp
(load "broken.md")
```

##### What You Should See

```lisp
* (load "broken.md")
;; Error (INPUT-ERROR-IN-LOAD): READ error during LOAD:  end of file on #<SB-INT:FORM-TRACKING-STREAM for "file /home/you/quicklisp/local-projects/fair-witness/broken.md" {12010A91B3}>  (in form starting at line: 85, column: 0, position: 3627)
```

##### On the Command Line

```
$ grep -n 'defun make-record' broken.md
85:(defun make-record ()
```

This time, the reader says that the form it couldn't finish starts at line 85, and line 85 is the `defun` with the missing parenthesis: the same mistake that Papyrus could only place at the end of the header.

There's still more you could do with Grok.  The tests could go in the same document as the library, in blocks marked `lisp test`, which Grok would read only when a feature such as `:test` is in `*features*`, as literate-lisp does with its headings.  And a document could say which package its blocks are read in from its first block, instead of from the indented header, so that nothing in it but its code blocks is Lisp.

<ul class="pager">
  <li class="previous"><a href="/book/3-03-03-fair-witness/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-04-00-gui/">Next &raquo;</a><li>
</ul>
