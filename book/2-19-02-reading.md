<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-19-00-vector-lisps/">Vector Lisps</a></li>
  <li class="active">Reading Code as Vectors</li>
</ol>

## Exercise 2.19.2

# Reading Code as Vectors


The reader decides what code is made of, because it's the reader that turns text into objects.  Common Lisp's reader is programmable through a *readtable*, from Chapter 2.7, which maps characters to the functions that read what follows them.  Vel's reader is the standard reader with two changes: an open parenthesis reads the forms up to the matching close parenthesis, as `read-delimited-list` does, and returns them as a simple vector instead of a list; and a quote reads the next form and returns a vector of the symbol `quote` and that form, the vector version of `(quote form)`.  Everything else, symbols, numbers and strings, reads as usual.

The changes go into a copy of the standard readtable, made with `copy-readtable`, and are used by binding `*readtable*` around a call to `read`, so nothing outside Vel's reader is affected.  Changing the standard readtable itself would have undefined consequences.

Make a folder called `vel`, and start your Lisp there.

Create `vel.lisp`:

```lisp
;;;; vel.lisp --- Vel, a Lisp whose code and data are vectors

(defvar *vel-readtable*
  (let ((readtable (copy-readtable nil)))
    (set-macro-character #\( (lambda (stream char)
                               (declare (ignore char))
                               (coerce (read-delimited-list #\) stream t) 'simple-vector))
                         nil readtable)
    (set-macro-character #\' (lambda (stream char)
                               (declare (ignore char))
                               (vector 'quote (read stream t nil t)))
                         nil readtable)
    readtable)
  "A copy of the standard readtable in which parentheses read as simple vectors, and a quote as a vector of QUOTE and a form.")

(defun vel-read (&optional (stream *standard-input*) (eof-error-p t) eof-value)
  "Read one Vel form from STREAM, as READ does."
  (let ((*readtable* *vel-readtable*))
    (read stream eof-error-p eof-value)))

(defun vel-read-from-string (string)
  "Read one Vel form from STRING."
  (with-input-from-string (stream string)
    (vel-read stream)))
```

### In the REPL

```lisp
(load "vel.lisp")

(vel-read-from-string "(+ 1 (* 2 3))")

(vel-read-from-string "(define (square x) (* x x))")

(vel-read-from-string "'(lapis lorelei)")

(vel-read-from-string "()")

(vel-read-from-string "\"Minerva\"")

(let ((form (vel-read-from-string "(a (b c) d)")))
  (list (type-of form) (length form) (aref (aref form 1) 0)))

(read-from-string "(a (b c) d)")
```

### What You Should See

```lisp
* (load "vel.lisp")
T

* (vel-read-from-string "(+ 1 (* 2 3))")
#(+ 1 #(* 2 3))

* (vel-read-from-string "(define (square x) (* x x))")
#(DEFINE #(SQUARE X) #(* X X))

* (vel-read-from-string "'(lapis lorelei)")
#(QUOTE #(LAPIS LORELEI))

* (vel-read-from-string "()")
#()

* (vel-read-from-string "\"Minerva\"")
"Minerva"

* (let ((form (vel-read-from-string "(a (b c) d)")))
    (list (type-of form) (length form) (aref (aref form 1) 0)))
((SIMPLE-VECTOR 3) 3 B)

* (read-from-string "(a (b c) d)")
(A (B C) D)
11
```

Every parenthesized form came back as a simple vector, nested where the parentheses nest, and the quote became a vector starting with `quote`.  The empty parentheses read as the empty vector, which Vel will treat as its empty list, and the string read as a string, unchanged.  The standard reader, called afterwards, still reads lists, because Vel's readtable was only in force inside `vel-read`.

Common Lisp prints the vectors in its own `#(...)` notation, which is accurate, but not Vel's.  The next exercise adds a printer that writes them as Vel would.  The symbols are interned in the current package, as the standard reader would intern them, and the special forms Vel recognizes, such as `quote` and `if`, are the same symbols that `vel.lisp` mentions, because both are read in the same package.

<ul class="pager">
  <li class="previous"><a href="/book/2-19-01-vector-lisps/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-19-03-printing/">Next &raquo;</a><li>
</ul>
