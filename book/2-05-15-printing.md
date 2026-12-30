<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-05-00-clos/">CLOS Object-Oriented Programming</a></li>
  <li class="active">Printing and Describing Objects</li>
</ol>

## Exercise 2.5.15

# Printing and Describing Objects


When the REPL shows an object, it calls `print-object`, a generic function, with the object and a stream.  Its default method for instances prints `#<CLASS {address}>`, which tells you very little.  Define a method for your class, and every printed instance, at the REPL, in the debugger, and in `format` with `~A` or `~S`, shows what you want it to.  `print-unreadable-object` writes the `#<...>` brackets for you, with the type and the address optional, which is the right form for an object the reader can't read back.

`describe` calls `describe-object`, another generic function, for a longer description.

### In the REPL

```lisp
(defclass traveller ()
  ((name :initarg :name :reader name :documentation "What the traveller is called.")
   (world :initarg :world :initform "Kansas" :accessor world
          :documentation "The world the traveller is in."))
  (:documentation "Someone moving from world to world."))

(defmethod print-object ((traveller traveller) stream)
  (print-unreadable-object (traveller stream :type t)
    (format stream "~A in ~A" (name traveller) (world traveller))))

(defparameter *alec* (make-instance 'traveller :name "Alec"))

*alec*

(list *alec* (make-instance 'traveller :name "Margrethe" :world "Denmark"))

(format nil "Today: ~A" *alec*)

(defmethod describe-object ((traveller traveller) stream)
  (format stream "~&~A is a traveller, now in ~A.~%" (name traveller) (world traveller)))

(describe *alec*)

(let ((*print-readably* t))
  (prin1-to-string *alec*))
```

### What You Should See

```lisp
* (defclass traveller ()
    ((name :initarg :name :reader name :documentation "What the traveller is called.")
     (world :initarg :world :initform "Kansas" :accessor world
            :documentation "The world the traveller is in."))
    (:documentation "Someone moving from world to world."))
#<STANDARD-CLASS TRAVELLER>

* (defmethod print-object ((traveller traveller) stream)
    (print-unreadable-object (traveller stream :type t)
      (format stream "~A in ~A" (name traveller) (world traveller))))
#<STANDARD-METHOD COMMON-LISP:PRINT-OBJECT (TRAVELLER T) {1201F17D33}>

* (defparameter *alec* (make-instance 'traveller :name "Alec"))
*ALEC*

* *alec*
#<TRAVELLER Alec in Kansas>

* (list *alec* (make-instance 'traveller :name "Margrethe" :world "Denmark"))
(#<TRAVELLER Alec in Kansas> #<TRAVELLER Margrethe in Denmark>)

* (format nil "Today: ~A" *alec*)
"Today: #<TRAVELLER Alec in Kansas>"

* (defmethod describe-object ((traveller traveller) stream)
    (format stream "~&~A is a traveller, now in ~A.~%" (name traveller) (world traveller)))
#<STANDARD-METHOD COMMON-LISP:DESCRIBE-OBJECT (TRAVELLER T) {1201FE5BF3}>

* (describe *alec*)
Alec is a traveller, now in Kansas.

* (let ((*print-readably* t))
    (prin1-to-string *alec*))
;; Error (PRINT-NOT-READABLE): #<TRAVELLER Alec in Kansas> cannot be printed readably.
```

With the method in place, `*alec*` prints as `#<TRAVELLER Alec in Kansas>`, inside lists too, and `format` uses the same method.  `:type t` asked `print-unreadable-object` for the class name, and leaving out `:identity t` left out the address, which is only worth printing when two objects might look the same.

`describe` uses the new `describe-object` method, so it prints the one line written for it instead of SBCL's slot-by-slot listing.  You'd usually want both, which `call-next-method` inside the method would give you.

The last form asks for printing that the reader can read back, and an unreadable object can't satisfy that, so `print-unreadable-object` signals a `print-not-readable` error instead of printing something that would fail later, when someone tried to read it.  For objects you want to save and read back, Chapter 2.13 looks at serialization.

`print-object` and `describe-object` are generic functions that Common Lisp itself calls.  Adding methods to them is how your classes join in with the rest of the system, and the Standard has a few more like them, `make-load-form` and `initialize-instance` among them, each a place where your code can take part in what Lisp does with objects.

<ul class="pager">
  <li class="previous"><a href="/book/2-05-14-initializing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-05-16-change-class/">Next &raquo;</a><li>
</ul>
