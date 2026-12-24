<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-12-00-data-persistence/">Persistence and Databases</a></li>
  <li class="active">Writing Data Readably</li>
</ol>

## Exercise 2.12.4

# Writing Data Readably


To store data with `print` and get it back with `read`, every value has to print in a form that reads back as an equal value.  Numbers, strings, symbols, lists and vectors do, under `with-standard-io-syntax`, which also sets `*print-readably*` to true, so that printing anything that wouldn't read back is an error instead of a quiet loss.  Other values, such as hash tables and instances of your own classes, don't print readably, and have to be converted to something that does on the way out, and converted back on the way in.

Dates are the usual example.  A universal time, from Exercise 1.26.8, is an integer, so it prints readably, but it isn't much use to a person reading the file; a date written as text is readable to both, if the program converts it both ways.

### In the REPL

```lisp
(defun date-string (universal-time)
  "Return UNIVERSAL-TIME's date, in Greenwich, as \"YYYY-MM-DD\"."
  (multiple-value-bind (second minute hour day month year) (decode-universal-time universal-time 0)
    (declare (ignore second minute hour))
    (with-output-to-string (out)
      (format out "~4,'0D-~2,'0D-~2,'0D" year month day))))

(defun string-date (string)
  "Return the universal time of midnight, in Greenwich, at the start of STRING's date, \"YYYY-MM-DD\"."
  (encode-universal-time 0 0 0
                         (parse-integer string :start 8 :end 10)
                         (parse-integer string :start 5 :end 7)
                         (parse-integer string :start 0 :end 4)
                         0))

(defparameter *signed* (encode-universal-time 0 0 0 1 3 2105 0))

(date-string *signed*)

(= (string-date (date-string *signed*)) *signed*)

(defparameter *debts* (make-hash-table :test 'equal))

(setf (gethash "Humphrey Wingate" *debts*) 85)

(with-standard-io-syntax
  (prin1-to-string *debts*))

(defun debts-to-list (table)
  "Return TABLE's names and debts as a list of lists, sorted by name."
  (sort (loop for name being the hash-keys of table using (hash-value debt)
              collect (list name debt))
        #'string< :key #'first))

(defun list-to-debts (list)
  "Return a hash table of names and debts made from LIST, as DEBTS-TO-LIST returns it."
  (let ((table (make-hash-table :test 'equal)))
    (loop for (name debt) in list
          do (setf (gethash name table) debt))
    table))

(with-standard-io-syntax
  (prin1-to-string (list (date-string *signed*) (debts-to-list *debts*))))

(gethash "Humphrey Wingate" (list-to-debts (debts-to-list *debts*)))
```

### What You Should See

```lisp
* (defun date-string (universal-time)
    "Return UNIVERSAL-TIME's date, in Greenwich, as \"YYYY-MM-DD\"."
    (multiple-value-bind (second minute hour day month year) (decode-universal-time universal-time 0)
      (declare (ignore second minute hour))
      (with-output-to-string (out)
        (format out "~4,'0D-~2,'0D-~2,'0D" year month day))))
DATE-STRING

* (defun string-date (string)
    "Return the universal time of midnight, in Greenwich, at the start of STRING's date, \"YYYY-MM-DD\"."
    (encode-universal-time 0 0 0
                           (parse-integer string :start 8 :end 10)
                           (parse-integer string :start 5 :end 7)
                           (parse-integer string :start 0 :end 4)
                           0))
STRING-DATE

* (defparameter *signed* (encode-universal-time 0 0 0 1 3 2105 0))
*SIGNED*

* (date-string *signed*)
"2105-03-01"

* (= (string-date (date-string *signed*)) *signed*)
T

* (defparameter *debts* (make-hash-table :test 'equal))
*DEBTS*

* (setf (gethash "Humphrey Wingate" *debts*) 85)
85

* (with-standard-io-syntax
    (prin1-to-string *debts*))
"#.(SB-IMPL::%STUFF-HASH-TABLE (MAKE-HASH-TABLE :TEST (QUOTE EQUAL)) (QUOTE ((\"Humphrey Wingate\" . 85))))"

* (defun debts-to-list (table)
    "Return TABLE's names and debts as a list of lists, sorted by name."
    (sort (loop for name being the hash-keys of table using (hash-value debt)
                collect (list name debt))
          #'string< :key #'first))
DEBTS-TO-LIST

* (defun list-to-debts (list)
    "Return a hash table of names and debts made from LIST, as DEBTS-TO-LIST returns it."
    (let ((table (make-hash-table :test 'equal)))
      (loop for (name debt) in list
            do (setf (gethash name table) debt))
      table))
LIST-TO-DEBTS

* (with-standard-io-syntax
    (prin1-to-string (list (date-string *signed*) (debts-to-list *debts*))))
"(\"2105-03-01\" ((\"Humphrey Wingate\" 85)))"

* (gethash "Humphrey Wingate" (list-to-debts (debts-to-list *debts*)))
85
T
```

The date went out as text and came back as the same universal time.  The hash table did print readably, but look at how: with `#.`, and a call to an internal SBCL function, so reading it back needs `*read-eval*` on, which Exercise 2.12.3 turned off for safety, and an SBCL to read it.  The Standard lets an implementation choose how to print a hash table readably, or to signal a `print-not-readable` error instead, so neither is something to store.  Converted to a sorted list of lists, it printed as plain data, and the list converted back to a hash table with the same contents.

`date-string` writes its result with `with-output-to-string` rather than `format` with `nil`, because SBCL's `format` can return a *base string*, a string restricted to a smaller set of characters, which prints readably as `#A((10) BASE-CHAR . "2105-03-01")`.  It reads back correctly, but no person wants to read it.

Every converter on the way out needs its partner on the way in, and the pair should be tested together, as the `=` and the last lookup do here: a value that goes out and comes back should be equal to the one that went out.  The list is sorted so that the file's contents don't depend on the hash table's order, which helps when files are compared, or kept in version control.  The next exercises turn to a library that does the converting for you, for almost every kind of object, at the cost of a format only Lisp can read.

<ul class="pager">
  <li class="previous"><a href="/book/2-12-03-reading-safely/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-12-05-memoization/">Next &raquo;</a><li>
</ul>
