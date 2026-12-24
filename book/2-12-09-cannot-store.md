<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-12-00-data-persistence/">Persistence and Databases</a></li>
  <li class="active">What Can't Be Stored</li>
</ol>

## Exercise 2.12.9

# What Can't Be Stored


Some values make sense only inside the image that made them.  A stream is a connection to a file or a terminal that's open now; a closure carries bindings that exist only in this image's memory; and a compiled function is machine code at an address in this image.  None of these can be stored and restored as they are.  cl-store stores a global function by its name, and finds it by name when it restores it, which works when the restoring image defines a function with that name, and fails for a closure, which has no name to find.

### In the REPL

```lisp
(ql:quickload "cl-store" :silent t)

(defun simple-interest (debt)
  "Return DEBT plus five percent."
  (round (* debt 105) 100))

(cl-store:store #'simple-interest "rule.store")

(funcall (cl-store:restore "rule.store") 100)

(defun make-interest (rate)
  "Return a function that adds RATE percent to a debt."
  (lambda (debt) (round (* debt (+ 100 rate)) 100)))

(cl-store:store (make-interest 10) "closure.store")

(cl-store:restore "closure.store")

(with-open-file (out "notes.txt" :direction :output :if-exists :supersede)
  (cl-store:store out "stream.store"))

(cl-store:store (list :interest 10) "description.store")

(funcall (apply #'make-interest (cdr (cl-store:restore "description.store"))) 100)
```

### What You Should See

```lisp
* (ql:quickload "cl-store" :silent t)
("cl-store")

* (defun simple-interest (debt)
    "Return DEBT plus five percent."
    (round (* debt 105) 100))
SIMPLE-INTEREST

* (cl-store:store #'simple-interest "rule.store")
#<FUNCTION SIMPLE-INTEREST>

* (funcall (cl-store:restore "rule.store") 100)
105
0

* (defun make-interest (rate)
    "Return a function that adds RATE percent to a debt."
    (lambda (debt) (round (* debt (+ 100 rate)) 100)))
MAKE-INTEREST

* (cl-store:store (make-interest 10) "closure.store")
#<FUNCTION (LAMBDA (DEBT) :IN MAKE-INTEREST) {1201C69FAB}>

* (cl-store:restore "closure.store")
;; Error (TYPE-ERROR): Invalid function name: (LAMBDA (DEBT) :IN MAKE-INTEREST)

* (with-open-file (out "notes.txt" :direction :output :if-exists :supersede)
    (cl-store:store out "stream.store"))
;; Error (ERROR): Cannot store objects of type SYSTEM-AREA-POINTER with backend cl-store.

* (cl-store:store (list :interest 10) "description.store")
(:INTEREST 10)

* (funcall (apply #'make-interest (cdr (cl-store:restore "description.store"))) 100)
110
0
```

The named function came back, because `simple-interest` is defined in this image, and restoring found it by name; restored in an image without it, the file would be useless.  The closure was stored without complaint, but restoring it failed, because what cl-store wrote was the closure's internal name in SBCL, which names no function anyone could find.  The stream, open on a file, couldn't even be stored.  The 0 after each number is `round`'s second value, the remainder.

The fix is the last two forms: store a *description* of the function instead, the data it was made from, and make the function again from the description when it's restored.  The interest rule is stored as `(:interest 10)`, and `make-interest` turns it back into a function.  The same idea applies to streams, stored as the name of the file to open, and to connections, stored as the address to connect to.  It's a small instance of a larger principle: store data, not machinery, and rebuild the machinery from the data.

<ul class="pager">
  <li class="previous"><a href="/book/2-12-08-cl-store/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-12-10-storing-code/">Next &raquo;</a><li>
</ul>
