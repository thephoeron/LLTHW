<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-26-00-essential-libraries/">Essential Lisp Libraries</a></li>
  <li class="active">Writing JSON</li>
</ol>

## Exercise 1.26.11

# Writing JSON

To write JSON with Jzon, you pass a Lisp object to `stringify`.  Most objects are written the way you would expect, but there are a few that need more attention, starting with property lists.

### In the REPL

```lisp
(ql:quickload '("alexandria" "com.inuoe.jzon") :silent t)

(defpackage :life-line-2
  (:use :cl)
  (:local-nicknames (:jzon :com.inuoe.jzon) (:a :alexandria)))

(in-package :life-line-2)

(jzon:stringify #(1 2.5 "three" t nil null))

(jzon:stringify '(:name "Baird" :year 1939))

(jzon:stringify (a:plist-hash-table '(:name "Baird" :year 1939)))

(defun json-object (&rest plist)
  "Return a hash table that Jzon will write as an object with these keys."
  (let ((table (make-hash-table :test 'equal)))
    (loop for (key value) on plist by #'cddr
          do (setf (gethash (string-downcase key) table) value))
    table))

(defparameter *client*
  (json-object :name "Baird" :year 1939 :insured nil :children #()))

(write-line (jzon:stringify *client* :pretty t))

(equalp *client* (jzon:parse (jzon:stringify *client*)))

(jzon:parse (jzon:stringify 1/3))

(jzon:parse (jzon:stringify '(:sealed :opened)))

(jzon:parse (jzon:stringify '()))

(in-package :cl-user)
```

### What You Should See

```lisp
* (ql:quickload '("alexandria" "com.inuoe.jzon") :silent t)
("alexandria" "com.inuoe.jzon")

* (defpackage :life-line-2
    (:use :cl)
    (:local-nicknames (:jzon :com.inuoe.jzon) (:a :alexandria)))
#<PACKAGE "LIFE-LINE-2">

* (in-package :life-line-2)
#<PACKAGE "LIFE-LINE-2">

* (jzon:stringify #(1 2.5 "three" t nil null))
"[1,2.5,\"three\",true,false,null]"

* (jzon:stringify '(:name "Baird" :year 1939))
"[\"NAME\",\"Baird\",\"YEAR\",1939]"

* (jzon:stringify (a:plist-hash-table '(:name "Baird" :year 1939)))
"{\"name\":\"Baird\",\"year\":1939}"

* (defun json-object (&rest plist)
    "Return a hash table that Jzon will write as an object with these keys."
    (let ((table (make-hash-table :test 'equal)))
      (loop for (key value) on plist by #'cddr
            do (setf (gethash (string-downcase key) table) value))
      table))
JSON-OBJECT

* (defparameter *client*
    (json-object :name "Baird" :year 1939 :insured nil :children #()))
*CLIENT*

* (write-line (jzon:stringify *client* :pretty t))
{
  "name": "Baird",
  "year": 1939,
  "insured": false,
  "children": []
}
"{
  \"name\": \"Baird\",
  \"year\": 1939,
  \"insured\": false,
  \"children\": []
}"

* (equalp *client* (jzon:parse (jzon:stringify *client*)))
T

* (jzon:parse (jzon:stringify 1/3))
0.3333333333333333d0

* (jzon:parse (jzon:stringify '(:sealed :opened)))
#("SEALED" "OPENED")

* (jzon:parse (jzon:stringify '()))
NIL

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">
```

The property list in the second example is written as an array, with its keys and values one after another, because there is nothing to distinguish it from any other list.  To get an object, you have to pass `stringify` a hash table, which you can make from a property list with `plist-hash-table` from Alexandria.

Jzon converts the keywords in that hash table to lower-case strings for you, but they are still strings when you parse the result, and no longer match the keywords you started with.  The `json-object` function gets around this by using strings for the keys from the beginning.  As the `equalp` example shows, you can write `*client*` as JSON and read it back again without any difference between the two.

This isn't the case for every Lisp object.  A ratio such as `1/3` is written as a decimal number, and loses some of its precision.  Keywords come back as strings, since JSON has no symbols, and an empty list comes back as `NIL`, the same as false, which means that you have to use an empty vector to represent an empty array.  JSON is at its best for exchanging data with programs written in other languages---when only Lisp will be reading the data, you can preserve a lot more of it with `prin1` and `read`, as you did in Exercise 1.24.13.

<ul class="pager">
  <li class="previous"><a href="/book/1-26-10-reading-json/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-26-12-babel/">Next &raquo;</a><li>
</ul>
