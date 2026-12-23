<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-24-00-documentation-introspection/">Documentation and Introspection</a></li>
  <li class="active">Documenting Everything Else</li>
</ol>

## Exercise 1.24.3

# Documenting Everything Else

Functions aren't the only things that can have a docstring.  In this exercise, you'll write a small library that has nearly all of the other kinds, and use it for the rest of the chapter.  It keeps a diary, and lets a little brother add notes to it in invisible ink.

Create a folder named `diary`, and start Lisp there.

### In the File

Create `diary.lisp`:

```lisp
(defpackage :diary
  (:use :cl)
  (:export #:*entries* #:+longest-entry+ #:ink
           #:entry-too-long #:entry-too-long-size
           #:write-entry #:with-invisible-ink #:read-diary)
  (:documentation "Keep a diary, and hide secret notes in it."))

(in-package :diary)

(defconstant +longest-entry+ 200
  "The largest number of characters that one entry may have.")

(defvar *entries* '()
  "All of the entries, newest first, as lists of author, ink and text.")

(deftype ink ()
  "The kinds of ink that an entry can be written in."
  '(member :visible :invisible))

(defvar *ink* :visible
  "The INK that WRITE-ENTRY uses.")

(define-condition entry-too-long (error)
  ((size :initarg :size :reader entry-too-long-size))
  (:documentation "Signalled for an entry that's over +LONGEST-ENTRY+.")
  (:report (lambda (condition stream)
             (format stream "~D characters is too long for an entry."
                     (entry-too-long-size condition)))))

(defun write-entry (author text)
  "Add an entry by AUTHOR to the diary, and return the number of entries.
Signal an ENTRY-TOO-LONG error if TEXT has over +LONGEST-ENTRY+ characters."
  (when (> (length text) +longest-entry+)
    (error 'entry-too-long :size (length text)))
  (push (list author *ink* text) *entries*)
  (length *entries*))

(defmacro with-invisible-ink (&body body)
  "Evaluate BODY, writing any new entries in invisible ink."
  `(let ((*ink* :invisible))
     ,@body))

(defun read-diary (&key secrets)
  (loop for (author ink text) in (reverse *entries*)
        when (or secrets (eq ink :visible))
          collect (list author text)))
```

### In the REPL

```lisp
(load "diary.lisp")

(diary:write-entry "Poddy" "Nobody ever reads my diary.")

(diary:with-invisible-ink
  (diary:write-entry "Clark" "That's what she thinks."))

(diary:read-diary)

(diary:read-diary :secrets t)

(documentation 'diary:*entries* 'variable)

(documentation 'diary:+longest-entry+ 'variable)

(documentation 'diary:with-invisible-ink 'function)

(documentation 'diary:ink 'type)

(documentation 'diary:entry-too-long 'type)

(documentation (find-package :diary) t)

(documentation 'diary:write-entry 'variable)

(setf (documentation 'diary:*entries* 'variable)
      "All of the entries, even the secret ones.")

(documentation 'diary:*entries* 'variable)
```

### What You Should See

```lisp
* (load "diary.lisp")
T

* (diary:write-entry "Poddy" "Nobody ever reads my diary.")
1

* (diary:with-invisible-ink
    (diary:write-entry "Clark" "That's what she thinks."))
2

* (diary:read-diary)
(("Poddy" "Nobody ever reads my diary."))

* (diary:read-diary :secrets t)
(("Poddy" "Nobody ever reads my diary.") ("Clark" "That's what she thinks."))

* (documentation 'diary:*entries* 'variable)
"All of the entries, newest first, as lists of author, ink and text."

* (documentation 'diary:+longest-entry+ 'variable)
"The largest number of characters that one entry may have."

* (documentation 'diary:with-invisible-ink 'function)
"Evaluate BODY, writing any new entries in invisible ink."

* (documentation 'diary:ink 'type)
"The kinds of ink that an entry can be written in."

* (documentation 'diary:entry-too-long 'type)
"Signalled for an entry that's over +LONGEST-ENTRY+."

* (documentation (find-package :diary) t)
"Keep a diary, and hide secret notes in it."

* (documentation 'diary:write-entry 'variable)
NIL

* (setf (documentation 'diary:*entries* 'variable)
        "All of the entries, even the secret ones.")
"All of the entries, even the secret ones."

* (documentation 'diary:*entries* 'variable)
"All of the entries, even the secret ones."
```

One symbol can name several things at once, so `documentation` needs a second argument, to say which of them you're asking about.  There are fewer kinds than you'd think.  Constants count as `variable`, macros count as `function`, and conditions, which are types, count as `type`.  If you ask for the wrong kind, as in the form about `write-entry`, you don't get an error.  You get `NIL`, exactly as if nobody had written a docstring.

A package isn't named by a symbol in the same way, so you pass the package itself, and `t` for the kind.

The docstring goes in a different place in each form.  In `defvar`, `defparameter` and `defconstant`, it comes last, after the value.  In `deftype`, it follows the lambda list, as in `defun` and `defmacro`.  In `defpackage` and `define-condition`, it's an option of its own, `:documentation`.

`(setf documentation)` changes a docstring, or adds one to something that was defined without it.  The change lasts only until you load the file again, so put the real one in the file.

There are two names here that have no docstring at all.  Did you spot them?  You'll write a program to find them in Exercise 1.24.14.

<ul class="pager">
  <li class="previous"><a href="/book/1-24-02-docstrings/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-24-04-apropos/">Next &raquo;</a><li>
</ul>
