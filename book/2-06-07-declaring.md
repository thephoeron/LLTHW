<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-06-00-extended-types/">Extended Types</a></li>
  <li class="active">Declaring Types</li>
</ol>

## Exercise 2.6.7

# Declaring Types


A *type declaration* tells the compiler what type a variable will hold, or what an expression will return.  `(declare (type integer n))`, or just `(declare (integer n))`, goes at the start of a body; `(the integer expression)` wraps one expression.  The Standard says the consequences are undefined if the value isn't of the declared type, which leaves the implementation free to decide what to do.

SBCL's decision depends on the `safety` optimization quality.  At its default, safety 1, it treats a declaration as an assertion and checks it, so a wrong value is an error.  At safety 0, it trusts the declaration and doesn't check, so a wrong value is undefined behaviour.  And when it can see at compile time that a declaration and the code disagree, it warns you before the code ever runs.

### In the REPL

```lisp
(defun average-mass (masses)
  "Return the average of MASSES, a list of integers."
  (declare (list masses))
  (let ((total 0))
    (declare (integer total))
    (dolist (mass masses)
      (incf total mass))
    (/ total (length masses))))

(average-mass '(400 120 3))

(average-mass '(400 120.5 3))

(average-mass "400")

(defun double-it (n)
  "Return twice N, which must be a fixnum."
  (declare (fixnum n))
  (* 2 n))

(double-it 21)

(double-it 2.5)

(defun first-letter (word)
  "Return the first letter of WORD."
  (char (the string word) 0))

(first-letter "Lazarus")

(first-letter 'lazarus)
```

### What You Should See

```lisp
* (defun average-mass (masses)
    "Return the average of MASSES, a list of integers."
    (declare (list masses))
    (let ((total 0))
      (declare (integer total))
      (dolist (mass masses)
        (incf total mass))
      (/ total (length masses))))
AVERAGE-MASS

* (average-mass '(400 120 3))
523/3

* (average-mass '(400 120.5 3))
;; Error (TYPE-ERROR): The value 520.5 is not of type INTEGER

* (average-mass "400")
;; Error (TYPE-ERROR): The value "400" is not of type LIST

* (defun double-it (n)
    "Return twice N, which must be a fixnum."
    (declare (fixnum n))
    (* 2 n))
DOUBLE-IT

* (double-it 21)
42

* (double-it 2.5)
;; Error (TYPE-ERROR): The value 2.5 is not of type FIXNUM

* (defun first-letter (word)
    "Return the first letter of WORD."
    (char (the string word) 0))
FIRST-LETTER

* (first-letter "Lazarus")
#\L

* (first-letter 'lazarus)
;; Error (TYPE-ERROR): The value LAZARUS is not of type STRING
```

`average-mass` declares `total` an integer, so when a float turns up in the list, adding it makes `total` a float, and SBCL checks the declaration and signals a type error, naming the value it found.  Passing a string where the list was declared fails at the call, before any work is done.  `double-it` and `first-letter` show the same check on an argument and on `the`.

At safety 1, these checks are what SBCL does with declarations, which makes them useful as cheap assertions as well as for speed.  At safety 0, the same mistakes would not be caught: the compiled code would add a float as if it were an integer, or read a symbol as if it were a string, and the result is anything from a wrong answer to a crash.  So declare types to document and check them, and lower safety only in small, well-tested functions where you've measured that the checks cost too much, as Exercise 2.6.19 does.

<ul class="pager">
  <li class="previous"><a href="/book/2-06-06-checking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-06-08-specialized-arrays/">Next &raquo;</a><li>
</ul>
