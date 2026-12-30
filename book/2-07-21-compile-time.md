<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-07-00-metaprogramming/">Metaprogramming</a></li>
  <li class="active">Computing at Compile Time</li>
</ol>

## Extra Credit Exercise 2.7.21

# Computing at Compile Time


Work done when a program is compiled is work it never does again.  Three tools move work earlier.  A macro can compute a value while it expands, as `metres-to-feet` did in Exercise 2.7.13, and put the result in the code it writes.  `load-time-value` evaluates a form once, when the compiled code is loaded, and uses the value every time the code runs.  And `#.`, a reader macro, evaluates a form when the code is *read*, and puts the value in the code as if you'd typed it.

Here are all three, building a table of the squares of the numbers below 16 that a function looks up instead of computing.

### In the REPL

```lisp
(defmacro squares-table (size)
  "Expand into a vector of the squares of the integers below SIZE, built at macroexpansion time."
  (let ((table (make-array size)))
    (dotimes (i size table)
      (setf (aref table i) (* i i)))))

(defun square-by-macro (n)
  "Return the square of N, below 16, from a table built at compile time."
  (aref (squares-table 16) n))

(defun square-by-load-time (n)
  "Return the square of N, below 16, from a table built when the code is loaded."
  (aref (load-time-value (let ((table (make-array 16)))
                           (dotimes (i 16 table)
                             (setf (aref table i) (* i i))))
                         t)
        n))

(defun square-by-read-time (n)
  "Return the square of N, below 16, from a table built when the code is read."
  (aref #.(let ((table (make-array 16)))
            (dotimes (i 16 table)
              (setf (aref table i) (* i i))))
        n))

(list (square-by-macro 7) (square-by-load-time 7) (square-by-read-time 7))

(macroexpand-1 '(squares-table 4))

*read-eval*

(let ((*read-eval* nil))
  (read-from-string "#.(+ 1 2)"))
```

### What You Should See

```lisp
* (defmacro squares-table (size)
    "Expand into a vector of the squares of the integers below SIZE, built at macroexpansion time."
    (let ((table (make-array size)))
      (dotimes (i size table)
        (setf (aref table i) (* i i)))))
SQUARES-TABLE

* (defun square-by-macro (n)
    "Return the square of N, below 16, from a table built at compile time."
    (aref (squares-table 16) n))
SQUARE-BY-MACRO

* (defun square-by-load-time (n)
    "Return the square of N, below 16, from a table built when the code is loaded."
    (aref (load-time-value (let ((table (make-array 16)))
                             (dotimes (i 16 table)
                               (setf (aref table i) (* i i))))
                           t)
          n))
SQUARE-BY-LOAD-TIME

* (defun square-by-read-time (n)
    "Return the square of N, below 16, from a table built when the code is read."
    (aref #.(let ((table (make-array 16)))
              (dotimes (i 16 table)
                (setf (aref table i) (* i i))))
          n))
SQUARE-BY-READ-TIME

* (list (square-by-macro 7) (square-by-load-time 7) (square-by-read-time 7))
(49 49 49)

* (macroexpand-1 '(squares-table 4))
#(0 1 4 9)
T

* *read-eval*
T

* (let ((*read-eval* nil))
    (read-from-string "#.(+ 1 2)"))
;; Error (READER-ERROR): can't read #. while *READ-EVAL* is NIL
```

All three tables give 49 for 7.  The macro's table appears in its expansion as a literal vector, which the compiler puts into the compiled function; `load-time-value` builds its table once, when the function is loaded, and its second argument, `t`, promises that the table won't be changed, so the compiler may share it; and `#.` builds the table before the `defun` is even evaluated, when the reader reads the form.

Choose by when the value can be known.  A value that depends only on the macro's arguments belongs in the macro.  A value that has to be made fresh in each Lisp image, like a hash table or an object with identity, belongs in `load-time-value`, because a compiled file can't always save such objects as constants.  `#.` is for values that even the reader needs, which is rare.

`#.` has a danger: reading a file runs code from it.  That's fine for your own source, but `read` on data from anywhere else, with `*read-eval*` true, which is the default, would run whatever `#.` form the data contains.  The last form binds `*read-eval*` to `nil`, and the reader refuses.  Do that, or use a reader of your own, whenever you read data that you didn't write, as Chapter 1.22 did for the web.

<ul class="pager">
  <li class="previous"><a href="/book/2-07-20-backquote/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-00-series/">Next &raquo;</a><li>
</ul>
