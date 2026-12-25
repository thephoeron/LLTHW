<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-21-00-mop/">The Metaobject Protocol</a></li>
  <li class="active">Which Methods Apply</li>
</ol>

## Exercise 2.21.7

# Which Methods Apply


When a generic function is called, CLOS finds the methods that apply to the arguments, sorts them from most to least specific, using the class precedence lists of the arguments' classes, and combines them into an *effective method* by the generic function's *method combination*: for the standard combination, the `:around` methods first, then `:before` methods, most specific first, the primary methods, most specific first, with `call-next-method` running the next, and `:after` methods, least specific first.  `compute-applicable-methods`, standard Common Lisp, does the first two steps for given arguments, and returns the sorted list, without calling anything.

The method combination is a metaobject too.  `c2mop:generic-function-method-combination` returns it, and a generic function defined with `(:method-combination +)`, one of the built-in combinations, adds up the values of all its applicable primary methods instead of calling the most specific.

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(defclass person () () (:documentation "Anyone."))

(defclass human (person) () (:documentation "Born human."))

(defclass martian-raised (person) () (:documentation "Raised on Mars."))

(defclass man-from-mars (human martian-raised) () (:documentation "Both."))

(defgeneric describe-person (person)
  (:documentation "Return a description of PERSON."))

(defmethod describe-person ((person person)) (list 'a-person))

(defmethod describe-person ((person human)) (cons 'human (call-next-method)))

(defmethod describe-person ((person martian-raised)) (cons 'raised-on-mars (call-next-method)))

(defmethod describe-person :around ((person man-from-mars)) (cons 'the-man-from-mars (call-next-method)))

(mapcar (lambda (method)
          (list (method-qualifiers method) (class-name (first (c2mop:method-specializers method)))))
        (compute-applicable-methods #'describe-person (list (make-instance 'man-from-mars))))

(describe-person (make-instance 'man-from-mars))

(defgeneric water-shared (person)
  (:method-combination +)
  (:documentation "Return how many water brothers PERSON has, adding every applicable method's count."))

(defmethod water-shared + ((person human)) 2)

(defmethod water-shared + ((person martian-raised)) 5)

(water-shared (make-instance 'man-from-mars))

(class-name (class-of (c2mop:generic-function-method-combination #'water-shared)))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (defclass person () () (:documentation "Anyone."))
#<STANDARD-CLASS PERSON>

* (defclass human (person) () (:documentation "Born human."))
#<STANDARD-CLASS HUMAN>

* (defclass martian-raised (person) () (:documentation "Raised on Mars."))
#<STANDARD-CLASS MARTIAN-RAISED>

* (defclass man-from-mars (human martian-raised) () (:documentation "Both."))
#<STANDARD-CLASS MAN-FROM-MARS>

* (defgeneric describe-person (person)
    (:documentation "Return a description of PERSON."))
#<STANDARD-GENERIC-FUNCTION DESCRIBE-PERSON (0)>

* (defmethod describe-person ((person person)) (list 'a-person))
#<STANDARD-METHOD DESCRIBE-PERSON (PERSON) {120D116973}>

* (defmethod describe-person ((person human)) (cons 'human (call-next-method)))
#<STANDARD-METHOD DESCRIBE-PERSON (HUMAN) {120D1CFD93}>

* (defmethod describe-person ((person martian-raised)) (cons 'raised-on-mars (call-next-method)))
#<STANDARD-METHOD DESCRIBE-PERSON (MARTIAN-RAISED) {120D28A333}>

* (defmethod describe-person :around ((person man-from-mars)) (cons 'the-man-from-mars (call-next-method)))
#<STANDARD-METHOD DESCRIBE-PERSON :AROUND (MAN-FROM-MARS) {120D304713}>

* (mapcar (lambda (method)
            (list (method-qualifiers method) (class-name (first (c2mop:method-specializers method)))))
          (compute-applicable-methods #'describe-person (list (make-instance 'man-from-mars))))
(((:AROUND) MAN-FROM-MARS) (NIL HUMAN) (NIL MARTIAN-RAISED) (NIL PERSON))

* (describe-person (make-instance 'man-from-mars))
(THE-MAN-FROM-MARS HUMAN RAISED-ON-MARS A-PERSON)

* (defgeneric water-shared (person)
    (:method-combination +)
    (:documentation "Return how many water brothers PERSON has, adding every applicable method's count."))
#<STANDARD-GENERIC-FUNCTION WATER-SHARED (0)>

* (defmethod water-shared + ((person human)) 2)
#<STANDARD-METHOD WATER-SHARED + (HUMAN) {120D3A9313}>

* (defmethod water-shared + ((person martian-raised)) 5)
#<STANDARD-METHOD WATER-SHARED + (MARTIAN-RAISED) {120D3AE6A3}>

* (water-shared (make-instance 'man-from-mars))
7

* (class-name (class-of (c2mop:generic-function-method-combination #'water-shared)))
SB-PCL::SHORT-METHOD-COMBINATION
```

For Mike's class, four methods apply, in this order: the `:around` method, then the primary methods for `human`, `martian-raised` and `person`, the order of his class precedence list.  Calling the function ran them in that order, each `call-next-method` handing on to the next, so the description is built from the outside in.  The `+` combination added both primary methods' values, two and five, instead of choosing one.

The class of the method-combination object is an implementation's own, in SBCL a class from its internals, since the MOP specifies the protocol for method combinations less fully than for classes and methods; it's an area where implementations differ, and closer-mop can only do so much.  Chapter 2.22 builds method combinations of its own, with `define-method-combination`.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-06-generic-functions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-21-08-ensure-class/">Next &raquo;</a><li>
</ul>
