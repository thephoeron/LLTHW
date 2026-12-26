<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Languages at the Reader</li>
</ol>

## Extra Credit Exercise 2.1.28

# Languages at the Reader


Racket's `#lang` line changes how a whole module is *read*, so a language can have syntax that's nothing like Lisp's.  Common Lisp can do that too, with reader macros like the ones you met in Extra Credit Exercise 1.21.19, but a readtable you change affects every file read after it, which is the kind of interference this chapter is about.  The `named-readtables` library fixes that: you give a readtable a name, and a file says which one it wants with `in-readtable`, the way it says which package it wants with `in-package`.

Here is a readtable for a frame that works with prices, in which `$3.50` reads as the exact ratio 7/2.  The reader macro reads the digits after the `$` as a token and parses it itself, so a price never passes through a floating-point number at all.

### In the REPL

```lisp
(ql:quickload "named-readtables" :silent t)

(defun read-price (stream character)
  "Read the price after CHARACTER, such as 3.50, as an exact ratio."
  (declare (ignore character))
  (let* ((token (with-output-to-string (out)
                  (loop for c = (peek-char nil stream nil nil)
                        while (and c (or (digit-char-p c) (char= c #\.)))
                        do (write-char (read-char stream) out))))
         (point (or (position #\. token) (length token)))
         (fraction (subseq token (min (length token) (1+ point)))))
    (+ (parse-integer token :end point)
       (if (string= fraction "")
           0
           (/ (parse-integer fraction) (expt 10 (length fraction)))))))

(named-readtables:defreadtable prices
  (:merge :standard)
  (:macro-char #\$ #'read-price))

(named-readtables:in-readtable prices)

'($3.50 $12 $0.25)

(+ $3.50 $1.25)

(named-readtables:in-readtable :standard)

(read-from-string "$3.50")
```

### What You Should See

```lisp
* (ql:quickload "named-readtables" :silent t)
("named-readtables")

* (defun read-price (stream character)
    "Read the price after CHARACTER, such as 3.50, as an exact ratio."
    (declare (ignore character))
    (let* ((token (with-output-to-string (out)
                    (loop for c = (peek-char nil stream nil nil)
                          while (and c (or (digit-char-p c) (char= c #\.)))
                          do (write-char (read-char stream) out))))
           (point (or (position #\. token) (length token)))
           (fraction (subseq token (min (length token) (1+ point)))))
      (+ (parse-integer token :end point)
         (if (string= fraction "")
             0
             (/ (parse-integer fraction) (expt 10 (length fraction)))))))
READ-PRICE

* (named-readtables:defreadtable prices
    (:merge :standard)
    (:macro-char #\$ #'read-price))
#<NAMED-READTABLE PRICES {1205D76A83}>

* (named-readtables:in-readtable prices)
#<NAMED-READTABLE PRICES {1205D76A83}>

* '($3.50 $12 $0.25)
(7/2 12 1/4)

* (+ $3.50 $1.25)
19/4

* (named-readtables:in-readtable :standard)
#<NAMED-READTABLE :CURRENT {120004A2E3}>

* (read-from-string "$3.50")
$3.50
5
```

With the `prices` readtable in force, `$3.50` reads as 7/2 and `$0.25` as 1/4, so adding prices is exact, and the sum of $3.50 and $1.25 is 19/4, exactly $4.75.  Back in the standard readtable, `$` is an ordinary constituent character, so the same text reads as a symbol named `$3.50`, which shows that the notation belonged to the readtable, and only the code that asked for it saw it.

`defreadtable` is the library's own definer, and `:merge :standard` starts the new readtable from the standard one, so everything else reads as usual.  In a source file, `(named-readtables:in-readtable prices)` at the top, after `in-package`, gives that file the notation and no other, which is as close as Common Lisp comes to `#lang`.  The difference that remains is the one from Exercise 2.1.8: a Racket language can change everything about a module, including its rules, while a Common Lisp readtable changes only how text becomes data, and the rest of the frame is up to your packages, macros and classes.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-27-paradigms-as-data/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-02-00-imperative/">Next &raquo;</a><li>
</ul>
