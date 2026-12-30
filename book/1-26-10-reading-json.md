<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-26-00-essential-libraries/">Essential Lisp Libraries</a></li>
  <li class="active">Reading JSON</li>
</ol>

## Exercise 1.26.10

# Reading JSON

When you exchange data with a program written in another language, the most common format you will come across is *JSON*.  It comes from JavaScript, but it's only a small part of that language: objects in curly brackets, arrays in square brackets, strings, numbers, `true`, `false`, and `null`.

There are many libraries for working with JSON in Common Lisp.  The one we will be using is called Jzon, and both its system and its package are named `com.inuoe.jzon`, which makes it a good candidate for a package-local nickname, as introduced in Exercise 1.12.7.

### In the REPL

```lisp
(ql:quickload "com.inuoe.jzon" :silent t)

(defpackage :life-line
  (:use :cl)
  (:local-nicknames (:jzon :com.inuoe.jzon)))

(in-package :life-line)

(defparameter *text*
  "{\"name\": \"Pinero\", \"fee\": 10.5, \"married\": false,
    \"claims\": [], \"middleName\": null}")

(defparameter *doctor* (jzon:parse *text*))

*doctor*

(gethash "name" *doctor*)

(gethash "fee" *doctor*)

(gethash "married" *doctor*)

(gethash "claims" *doctor*)

(gethash "middleName" *doctor*)

(gethash "age" *doctor*)

(jzon:parse "{\"name\": \"Pinero\"")

(defun client-name (client)
  "Return the name in CLIENT, a parsed JSON object."
  (let ((name (and (hash-table-p client) (gethash "name" client))))
    (check-type name string)
    name))

(client-name (jzon:parse *text*))

(client-name (jzon:parse "{\"name\": null}"))

(client-name (jzon:parse "[1, 2, 3]"))

(in-package :cl-user)
```

### What You Should See

```lisp
* (ql:quickload "com.inuoe.jzon" :silent t)
("com.inuoe.jzon")

* (defpackage :life-line
    (:use :cl)
    (:local-nicknames (:jzon :com.inuoe.jzon)))
#<PACKAGE "LIFE-LINE">

* (in-package :life-line)
#<PACKAGE "LIFE-LINE">

* (defparameter *text*
    "{\"name\": \"Pinero\", \"fee\": 10.5, \"married\": false,
    \"claims\": [], \"middleName\": null}")
*TEXT*

* (defparameter *doctor* (jzon:parse *text*))
*DOCTOR*

* *doctor*
#<HASH-TABLE :TEST EQUAL :COUNT 5 {12022561D3}>

* (gethash "name" *doctor*)
"Pinero"
T

* (gethash "fee" *doctor*)
10.5d0
T

* (gethash "married" *doctor*)
NIL
T

* (gethash "claims" *doctor*)
#()
T

* (gethash "middleName" *doctor*)
NULL
T

* (gethash "age" *doctor*)
NIL
NIL

* (jzon:parse "{\"name\": \"Pinero\"")
;; Error (SIMPLE-ERROR): End of input when reading object. Expecting comma or object close, at line 1, column 17.

* (defun client-name (client)
    "Return the name in CLIENT, a parsed JSON object."
    (let ((name (and (hash-table-p client) (gethash "name" client))))
      (check-type name string)
      name))
CLIENT-NAME

* (client-name (jzon:parse *text*))
"Pinero"

* (client-name (jzon:parse "{\"name\": null}"))
;; Error (TYPE-ERROR): The value of NAME is NULL, which is not of type STRING.

* (client-name (jzon:parse "[1, 2, 3]"))
;; Error (TYPE-ERROR): The value of NAME is NIL, which is not of type STRING.

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">
```

When you parse a JSON object with Jzon, you get back a hash table with strings for its keys, and for an array, you get a vector.  Strings and numbers become their equivalents in Lisp, while `true` and `false` become `T` and `NIL`.

The remaining values take a little more care, because `NIL` in Common Lisp can mean false, nothing, or an empty list, and JSON treats those as three separate things.  To keep them apart, Jzon returns an empty vector for an empty array, and the symbol `NULL` for `null`.  This symbol is not the same as `NIL`, and counts as true when you test it with `if`.  You also get `NIL` from `gethash` when a key isn't there at all, but as you saw in Chapter 1.14, the second return value tells you whether it was found.

When the text isn't valid JSON, you get an error that includes the line and column where the parser gave up.  Valid JSON can still be different from what your program expects, however, with a missing name, or a list in place of an object, and Jzon has no way of knowing that.  By checking each value with `check-type` as you take it out of the hash table, as in `client-name`, you find out about the problem right away, and not from some unrelated function that was passed the wrong type of object much later.  This is the same approach you used with binary files in Exercise 1.25.14.

<ul class="pager">
  <li class="previous"><a href="/book/1-26-09-more-dates/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-26-11-writing-json/">Next &raquo;</a><li>
</ul>
