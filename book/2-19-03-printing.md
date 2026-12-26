<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-19-00-vector-lisps/">Vector Lisps</a></li>
  <li class="active">Printing Vectors as Code</li>
</ol>

## Exercise 2.19.3

# Printing Vectors as Code


Vel's printer writes a vector the way Vel's reader reads one: its elements, printed in turn, between parentheses.  Anything else prints as Common Lisp would print it, with `prin1`, so symbols, numbers and strings come out readably.  A vector of `quote` and a form prints as a quote mark and the form, so that what the reader turns `'x` into prints as `'x` again.

Strings are vectors too, in Common Lisp, so the printer has to check for them first, or it would print `"Lapis"` as a parenthesized list of characters.  The same check runs through the rest of the chapter: in Vel, a vector is a list unless it's a string.

Add to the end of `vel.lisp`:

```lisp
(defun vel-list-p (object)
  "Return true if OBJECT is a Vel list: a vector that isn't a string."
  (and (vectorp object) (not (stringp object))))

(defun vel-print-to-string (object)
  "Return OBJECT printed as Vel: lists in parentheses, quoted forms with a quote mark, anything else as PRIN1 prints it."
  (cond ((and (vel-list-p object) (= (length object) 2) (eq (aref object 0) 'quote))
         (format nil "'~A" (vel-print-to-string (aref object 1))))
        ((vel-list-p object)
         (format nil "(~{~A~^ ~})" (map 'list #'vel-print-to-string object)))
        (t (prin1-to-string object))))

(defun vel-print (object &optional (stream *standard-output*))
  "Print OBJECT to STREAM as Vel, and return OBJECT."
  (write-string (vel-print-to-string object) stream)
  object)
```

### In the REPL

```lisp
(load "vel.lisp")

(vel-print-to-string (vel-read-from-string "(define (square x) (* x x))"))

(vel-print-to-string (vel-read-from-string "(list 'lapis \"Lorelei\" 2.5 ())"))

(vel-print-to-string #(1 #(2 #(3)) "four"))

(vel-print-to-string (vel-read-from-string (vel-print-to-string (vel-read-from-string "(a 'b (c))"))))

(vel-print (vel-read-from-string "(minerva (is a computer))"))
```

### What You Should See

```lisp
* (load "vel.lisp")
T

* (vel-print-to-string (vel-read-from-string "(define (square x) (* x x))"))
"(DEFINE (SQUARE X) (* X X))"

* (vel-print-to-string (vel-read-from-string "(list 'lapis \"Lorelei\" 2.5 ())"))
"(LIST 'LAPIS \"Lorelei\" 2.5 ())"

* (vel-print-to-string #(1 #(2 #(3)) "four"))
"(1 (2 (3)) \"four\")"

* (vel-print-to-string (vel-read-from-string (vel-print-to-string (vel-read-from-string "(a 'b (c))"))))
"(A 'B (C))"

* (vel-print (vel-read-from-string "(minerva (is a computer))"))
(MINERVA (IS A COMPUTER))
#(MINERVA #(IS A COMPUTER))
```

What the reader reads, the printer writes back the same, down to the quote mark, the string in double quotes and the empty list, so printing and reading again gives an equal form: the fourth example goes through the reader twice and the printer twice, and comes out as it went in.  Symbols print in upper case, because the standard reader upcased them, as Common Lisp's reader does by default.

`vel-print` writes to a stream and returns its argument, like `print`, so the REPL shows the printed form followed by its value, the vector, in Common Lisp's notation.  A printer whose output the reader can read back is the same promise `*print-readably*` makes for Common Lisp, from Chapter 1.24, kept here by construction.

<ul class="pager">
  <li class="previous"><a href="/book/2-19-02-reading/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-19-04-car-cdr/">Next &raquo;</a><li>
</ul>
