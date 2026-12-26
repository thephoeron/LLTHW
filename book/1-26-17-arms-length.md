<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-26-00-essential-libraries/">Essential Lisp Libraries</a></li>
  <li class="active">Keeping a Library at Arm's Length</li>
</ol>

## Exercise 1.26.17

# Keeping a Library at Arm's Length

Libraries change over time.  The one you are using today might be replaced by something better, stop being maintained, or behave differently in its next release, and if you call it directly from hundreds of places in your program, you will have hundreds of places to update.  By writing a few functions of your own to go in between, in terms of what your program needs, you can limit any change like this to a single file.

### In the File

In your `essentials` folder, create `store.lisp`:

```lisp
(defpackage :store
  (:use :cl)
  (:local-nicknames (:jzon :com.inuoe.jzon))
  (:export #:to-json #:from-json)
  (:documentation "Turn plists into JSON, and back.  Only this package
knows which JSON library we use."))

(in-package :store)

(defun to-json (plist)
  "Return PLIST as the text of a JSON object."
  (let ((table (make-hash-table :test 'equal)))
    (loop for (key value) on plist by #'cddr
          do (setf (gethash (string-downcase key) table) value))
    (jzon:stringify table)))

(defun from-json (text keys)
  "Return a plist with the values for KEYS in TEXT, a JSON object.
Ignore anything else in it.  Signal an error if one of KEYS is missing."
  (let ((table (jzon:parse text)))
    (check-type table hash-table)
    (loop for key in keys
          for name = (string-downcase key)
          collect key
          collect (multiple-value-bind (value found) (gethash name table)
                    (if found
                        value
                        (error "There's no ~S in this JSON." name))))))
```

### In the REPL

```lisp
(ql:quickload '("com.inuoe.jzon" "fiveam") :silent t)

(load "store.lisp")

(store:to-json '(:name "Baird" :year 1939))

(store:from-json "{\"year\": 1939, \"name\": \"Baird\", \"x\": 1}"
                 '(:name :year))

(store:from-json "{\"year\": 1939}" '(:name :year))

(5am:test what-we-rely-on
  (let ((client '(:name "Baird" :year 1939 :insured nil)))
    (5am:is (equal client (store:from-json (store:to-json client)
                                           '(:name :year :insured)))))
  (5am:is (equal '(:x null) (store:from-json "{\"x\": null}" '(:x))))
  (5am:signals error (store:from-json "{\"x\": " '(:x))))

(5am:run! 'what-we-rely-on)

(asdf:component-version (asdf:find-system "com.inuoe.jzon"))

(ql:dist-version "quicklisp")
```

### What You Should See

```lisp
* (ql:quickload '("com.inuoe.jzon" "fiveam") :silent t)
("com.inuoe.jzon" "fiveam")

* (load "store.lisp")
T

* (store:to-json '(:name "Baird" :year 1939))
"{\"name\":\"Baird\",\"year\":1939}"

* (store:from-json "{\"year\": 1939, \"name\": \"Baird\", \"x\": 1}"
                   '(:name :year))
(:NAME "Baird" :YEAR 1939)

* (store:from-json "{\"year\": 1939}" '(:name :year))
;; Error (SIMPLE-ERROR): There's no "name" in this JSON.

* (5am:test what-we-rely-on
    (let ((client '(:name "Baird" :year 1939 :insured nil)))
      (5am:is (equal client (store:from-json (store:to-json client)
                                             '(:name :year :insured)))))
    (5am:is (equal '(:x null) (store:from-json "{\"x\": null}" '(:x))))
    (5am:signals error (store:from-json "{\"x\": " '(:x))))
WHAT-WE-RELY-ON

* (5am:run! 'what-we-rely-on)

Running test WHAT-WE-RELY-ON ...
 Did 3 checks.
    Pass: 3 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
NIL
NIL

* (asdf:component-version (asdf:find-system "com.inuoe.jzon"))
"1.1.4"

* (ql:dist-version "quicklisp")
"2026-11-29"
```

When you use this package in the rest of a program, you are only ever working with property lists, and there is no sign that Jzon, or even a hash table, is involved.  To switch to another JSON library, you would only have to rewrite these two functions.

You also have to tell `from-json` which keys to look for.  It would have been easier to convert every key in the text to a keyword, but an interned symbol normally stays in memory for as long as your program is running, and whoever wrote the text would be able to create as many of them as they liked.

The test `what-we-rely-on` isn't there to test Jzon itself, but to record the specific behaviour that you are depending on, such as the way it represents `null`.  Whenever you install a new release, you can run the test again, and find out right away if any of that behaviour has changed.

When you install a library with Quicklisp, you get the version from its current release, so the same program can end up with a different version of a library on another computer.  The last two examples show you which version of Jzon you have, and which release of Quicklisp it came from.  In your system definition, you can ask for a minimum version by writing `(:version "com.inuoe.jzon" "1.1.4")` in the `:depends-on` list in place of the name.  For exact versions, you can go back to an earlier release of Quicklisp, or use `ocicl`, which keeps a record of every version it installs, as you saw in Exercise 1.12.17.

Not every library is worth keeping at arm's length.  The functions in Alexandria are small, stable, and likely to appear all through your code, which leaves you with little to gain from wrapping them.  The best candidates are the libraries that do one large job for you, and could be replaced by another library that does the same.

<ul class="pager">
  <li class="previous"><a href="/book/1-26-16-passwords/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-26-18-manifest/">Next &raquo;</a><li>
</ul>
