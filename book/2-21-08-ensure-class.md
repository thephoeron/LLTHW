<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-21-00-mop/">The Metaobject Protocol</a></li>
  <li class="active">Classes without DEFCLASS</li>
</ol>

## Exercise 2.21.8

# Classes without DEFCLASS


`defclass` is a macro, and what it expands into, in every implementation, is a call to `ensure-class`, the MOP's function for creating a class or redefining an existing one.  Calling it directly makes classes at run time from data: the name, the direct superclasses, and the direct slots, each as a property list of `:name`, `:initargs`, `:readers` and the rest, the same information `defclass` takes, in the form the MOP uses internally.  A program that reads class descriptions from a file, a database schema or a network message can build real classes from them, with real methods, at run time.

This exercise makes the classes for the household's occupations from a list, and checks that they behave like classes `defclass` made.

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(defclass person ()
  ((name :initarg :name :reader name :documentation "What the person is called."))
  (:documentation "Anyone in Jubal Harshaw's household."))

(defparameter *occupations*
  '((nurse shift) (lawyer clients) (writer books))
  "Each occupation in the household, and the slot that goes with it.")

(dolist (occupation *occupations*)
  (destructuring-bind (name slot) occupation
    (c2mop:ensure-class name
                        :direct-superclasses (list (find-class 'person))
                        :direct-slots (list (list :name slot
                                                  :initargs (list (intern (symbol-name slot) :keyword))
                                                  :readers (list slot))))))

(find-class 'nurse)

(defparameter *jill* (make-instance 'nurse :name "Jill Boardman" :shift "nights"))

(list (name *jill*) (shift *jill*) (typep *jill* 'person))

(books (make-instance 'writer :name "Jubal Harshaw" :books 23))

(macroexpand-1 '(defclass pilot (person) ((ship :initarg :ship))))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (defclass person ()
    ((name :initarg :name :reader name :documentation "What the person is called."))
    (:documentation "Anyone in Jubal Harshaw's household."))
#<STANDARD-CLASS PERSON>

* (defparameter *occupations*
    '((nurse shift) (lawyer clients) (writer books))
    "Each occupation in the household, and the slot that goes with it.")
*OCCUPATIONS*

* (dolist (occupation *occupations*)
    (destructuring-bind (name slot) occupation
      (c2mop:ensure-class name
                          :direct-superclasses (list (find-class 'person))
                          :direct-slots (list (list :name slot
                                                    :initargs (list (intern (symbol-name slot) :keyword))
                                                    :readers (list slot))))))
NIL

* (find-class 'nurse)
#<STANDARD-CLASS NURSE>

* (defparameter *jill* (make-instance 'nurse :name "Jill Boardman" :shift "nights"))
*JILL*

* (list (name *jill*) (shift *jill*) (typep *jill* 'person))
("Jill Boardman" "nights" T)

* (books (make-instance 'writer :name "Jubal Harshaw" :books 23))
23

* (macroexpand-1 '(defclass pilot (person) ((ship :initarg :ship))))
(PROGN
 (EVAL-WHEN (:COMPILE-TOPLEVEL)
   (SB-KERNEL::%COMPILER-DEFCLASS 'PILOT 'NIL 'NIL '(SHIP)))
 (LET ()
   (SB-PCL::LOAD-DEFCLASS 'PILOT 'STANDARD-CLASS '(PERSON)
                          (LIST
                           (LIST* :NAME 'SHIP :READERS 'NIL :WRITERS 'NIL
                                  :INITARGS '(:SHIP) 'SB-PCL::SOURCE
                                  #S(SB-C:DEFINITION-SOURCE-LOCATION
                                     :NAMESTRING NIL
                                     :INDICES 0)
                                  'NIL))
                          (LIST :DIRECT-DEFAULT-INITARGS NIL) 'NIL 'NIL '(SHIP)
                          (SB-C:SOURCE-LOCATION))))
T
```

The three classes exist, as if `defclass` had made them: Jill is a nurse with a shift, and a person, and the reader methods were made too, so `shift` and `books` work.  The keywords for the initargs were made by interning each slot's name in the keyword package, which is what `:initarg` usually names.

The expansion of a `defclass`, in SBCL, shows the same thing underneath, though SBCL calls internal functions of its own, which end in a call to `ensure-class`, and records source locations and compile-time information as well.  What `defclass` adds is syntax, and the right timing: it makes the class known to the compiler as well as at load time, which a call to `ensure-class` at run time doesn't.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-07-applicable/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-21-09-ensure-method/">Next &raquo;</a><li>
</ul>
