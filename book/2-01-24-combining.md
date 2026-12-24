<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Combining Paradigms</li>
</ol>

## Exercise 2.1.24

# Combining Paradigms


Every real program uses more than one frame, as you found in Exercise 2.1.2.  The question isn't whether to combine paradigms, but where the boundaries go, and how to keep one frame from interfering with another, as `delete` did in Exercise 2.1.4.  One well-known answer is the *functional core and imperative shell*: put every decision in pure functions, at the core, and keep everything that changes the world, such as printing, reading, and updating shared state, in a thin shell around it that calls the core and acts on what it returns.

In Common Lisp, the boundary can be a package's export list.  Here, the `till` package is the core: it computes a bill and its change, and exports only pure functions.  The shell is in `cl-user`, and it's the only code that keeps a running total and prints.

### In the REPL

```lisp
(defpackage :till
  (:use :cl)
  (:export #:bill #:change)
  (:documentation "The pure core of a till: what things cost, and the change."))

(in-package :till)

(defun bill (orders)
  "Return the total of ORDERS, a list of (item quantity price) lists."
  (reduce #'+ orders :key (lambda (order) (* (second order) (third order)))))

(defun change (paid total)
  "Return the coins for the change from PAID when TOTAL is due, largest first."
  (let ((owed (- paid total)))
    (loop for coin in '(5 2 1 1/2 1/4)
          for count = (floor owed coin)
          when (plusp count)
            collect (list count coin)
            and do (decf owed (* count coin)))))

(in-package :cl-user)

(defparameter *takings* 0)

(defun serve (orders paid)
  "Serve a customer: add the bill to the day's takings, and print the change."
  (let ((total (till:bill orders)))
    (incf *takings* total)
    (format t "~&Total ~$, paid ~$, change: ~{~{~D x ~$~}~^, ~}~%"
            total paid (till:change paid total))))

(serve '((flour 2 3) (eggs 12 1/2)) 15)

(serve '((milk 1 2)) 5)

*takings*

(till:change 20 33/4)
```

### What You Should See

```lisp
* (defpackage :till
    (:use :cl)
    (:export #:bill #:change)
    (:documentation "The pure core of a till: what things cost, and the change."))
#<PACKAGE "TILL">

* (in-package :till)
#<PACKAGE "TILL">

* (defun bill (orders)
    "Return the total of ORDERS, a list of (item quantity price) lists."
    (reduce #'+ orders :key (lambda (order) (* (second order) (third order)))))
BILL

* (defun change (paid total)
    "Return the coins for the change from PAID when TOTAL is due, largest first."
    (let ((owed (- paid total)))
      (loop for coin in '(5 2 1 1/2 1/4)
            for count = (floor owed coin)
            when (plusp count)
              collect (list count coin)
              and do (decf owed (* count coin)))))
CHANGE

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">

* (defparameter *takings* 0)
*TAKINGS*

* (defun serve (orders paid)
    "Serve a customer: add the bill to the day's takings, and print the change."
    (let ((total (till:bill orders)))
      (incf *takings* total)
      (format t "~&Total ~$, paid ~$, change: ~{~{~D x ~$~}~^, ~}~%"
              total paid (till:change paid total))))
SERVE

* (serve '((flour 2 3) (eggs 12 1/2)) 15)
Total 12.00, paid 15.00, change: 1 x 2.00, 1 x 1.00
NIL

* (serve '((milk 1 2)) 5)
Total 2.00, paid 5.00, change: 1 x 2.00, 1 x 1.00
NIL

* *takings*
14

* (till:change 20 33/4)
((2 5) (1 1) (1 1/2) (1 1/4))
```

The core decides everything: what the bill is, and which coins make up the change.  It never prints and never remembers anything, so you can call `till:change` on its own, at the end, and get the same answer the shell got, with nothing to set up first.  That `decf` inside `change` is on a local variable that no one else can see, so the function as a whole is still pure, which is a distinction worth keeping: a frame is about what a function does to the world, not about every line inside it.

The shell is the only place with a global variable and a `format`, and it's short enough to check by reading.  Anything that needs testing lives in the core.  The export list is the boundary: code outside `till` can only see `bill` and `change`, and both of them are safe to call from anywhere.  Paradigm-Oriented Programming in Common Lisp is mostly this, a frame for each part of a program, and a boundary between them that the language can see.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-23-reflection-aspects/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-25-choosing/">Next &raquo;</a><li>
</ul>
