<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Metaprogramming</li>
</ol>

## Exercise 2.1.13

# Metaprogramming


*Metaprogramming* is writing programs that write programs.  In most languages it's an advanced topic, with its own tools, but in Lisp it's ordinary, because code is made of lists, and a program that builds lists can build code.  You've been doing it since Chapter 1.29, every time you wrote a macro: a macro is a function that runs when the code is compiled, takes code as its argument, and returns the code to run instead.

Here is a macro that writes a whole family of functions from one short description.  Given a prefix and a list of fields, `readers-for` writes one reader for each field of a property list, the kind of boilerplate you'd otherwise type by hand and get wrong.  It's a local macro, written with `macrolet`, because it's only needed here.

### In the REPL

```lisp
(defun reader-form (prefix field)
  "Return a DEFUN form for a reader called PREFIX-FIELD, which reads FIELD
from a property list."
  (let ((name (intern (format nil "~A-~A" prefix field))))
    `(defun ,name (record)
       ,(format nil "Return the ~(~A~) of RECORD." field)
       (getf record ,(intern (symbol-name field) :keyword)))))

(reader-form 'order 'price)

(macrolet ((readers-for (prefix &rest fields)
             `(progn ,@(mapcar (lambda (field) (reader-form prefix field))
                               fields))))
  (readers-for order item quantity price))

(defparameter *order* '(:item flour :quantity 2 :price 3))

(list (order-item *order*) (order-quantity *order*) (order-price *order*))

(documentation 'order-price 'function)
```

### What You Should See

```lisp
* (defun reader-form (prefix field)
    "Return a DEFUN form for a reader called PREFIX-FIELD, which reads FIELD
from a property list."
    (let ((name (intern (format nil "~A-~A" prefix field))))
      `(defun ,name (record)
         ,(format nil "Return the ~(~A~) of RECORD." field)
         (getf record ,(intern (symbol-name field) :keyword)))))
READER-FORM

* (reader-form 'order 'price)
(DEFUN ORDER-PRICE (RECORD) "Return the price of RECORD." (GETF RECORD :PRICE))

* (macrolet ((readers-for (prefix &rest fields)
               `(progn ,@(mapcar (lambda (field) (reader-form prefix field))
                                 fields))))
    (readers-for order item quantity price))
ORDER-PRICE

* (defparameter *order* '(:item flour :quantity 2 :price 3))
*ORDER*

* (list (order-item *order*) (order-quantity *order*) (order-price *order*))
(FLOUR 2 3)

* (documentation 'order-price 'function)
"Return the price of RECORD."
```

`reader-form` is an ordinary function, but what it returns is code: a `defun` form, complete with a documentation string, built with backquote from a symbol it made with `intern`.  You can call it at the REPL and read the code it writes before anything runs it.  The `macrolet` gives that function a place to work at compile time: `readers-for` calls it once for each field, and splices the three `defun` forms into a `progn`, which defines all three readers at once.

Metaprogramming in Lisp comes in two kinds, and this example uses both.  `reader-form` works at run time, building code as data, which you could also pass to `eval` or `compile`.  The macro works at compile time, so the readers are as fast as if you'd written them yourself.  Chapter 2.7 covers metaprogramming in full: macros that write macros, compiler macros, code walkers, which you needed in Exercise 2.1.6, and how to keep code that writes code readable.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-12-clos/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-14-series/">Next &raquo;</a><li>
</ul>
