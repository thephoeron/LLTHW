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

(defclass soldier (person) () (:documentation "Trained as a soldier."))

(defclass writer (person) () (:documentation "Writes for a living."))

(defclass colonel-campbell (soldier writer) () (:documentation "Both."))

(defgeneric describe-person (person)
  (:documentation "Return a description of PERSON."))

(defmethod describe-person ((person person)) (list 'a-person))

(defmethod describe-person ((person soldier)) (cons 'soldier (call-next-method)))

(defmethod describe-person ((person writer)) (cons 'writes (call-next-method)))

(defmethod describe-person :around ((person colonel-campbell)) (cons 'the-colonel (call-next-method)))

(mapcar (lambda (method)
          (list (method-qualifiers method) (class-name (first (c2mop:method-specializers method)))))
        (compute-applicable-methods #'describe-person (list (make-instance 'colonel-campbell))))

(describe-person (make-instance 'colonel-campbell))

(defgeneric oath-sworn (person)
  (:method-combination +)
  (:documentation "Return how many comrades PERSON has, adding every applicable method's count."))

(defmethod oath-sworn + ((person soldier)) 2)

(defmethod oath-sworn + ((person writer)) 5)

(oath-sworn (make-instance 'colonel-campbell))

(class-name (class-of (c2mop:generic-function-method-combination #'oath-sworn)))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (defclass person () () (:documentation "Anyone."))
#<STANDARD-CLASS PERSON>

* (defclass soldier (person) () (:documentation "Trained as a soldier."))
#<STANDARD-CLASS SOLDIER>

* (defclass writer (person) () (:documentation "Writes for a living."))
#<STANDARD-CLASS WRITER>

* (defclass colonel-campbell (soldier writer) () (:documentation "Both."))
#<STANDARD-CLASS COLONEL-CAMPBELL>

* (defgeneric describe-person (person)
    (:documentation "Return a description of PERSON."))
#<STANDARD-GENERIC-FUNCTION DESCRIBE-PERSON (0)>

* (defmethod describe-person ((person person)) (list 'a-person))
#<STANDARD-METHOD DESCRIBE-PERSON (PERSON) {120D116973}>

* (defmethod describe-person ((person soldier)) (cons 'soldier (call-next-method)))
#<STANDARD-METHOD DESCRIBE-PERSON (SOLDIER) {120D1CFD93}>

* (defmethod describe-person ((person writer)) (cons 'writes (call-next-method)))
#<STANDARD-METHOD DESCRIBE-PERSON (WRITER) {120D28A333}>

* (defmethod describe-person :around ((person colonel-campbell)) (cons 'the-colonel (call-next-method)))
#<STANDARD-METHOD DESCRIBE-PERSON :AROUND (COLONEL-CAMPBELL) {120D304713}>

* (mapcar (lambda (method)
            (list (method-qualifiers method) (class-name (first (c2mop:method-specializers method)))))
          (compute-applicable-methods #'describe-person (list (make-instance 'colonel-campbell))))
(((:AROUND) COLONEL-CAMPBELL) (NIL SOLDIER) (NIL WRITER) (NIL PERSON))

* (describe-person (make-instance 'colonel-campbell))
(THE-COLONEL SOLDIER WRITES A-PERSON)

* (defgeneric oath-sworn (person)
    (:method-combination +)
    (:documentation "Return how many comrades PERSON has, adding every applicable method's count."))
#<STANDARD-GENERIC-FUNCTION OATH-SWORN (0)>

* (defmethod oath-sworn + ((person soldier)) 2)
#<STANDARD-METHOD OATH-SWORN + (SOLDIER) {120D3A9313}>

* (defmethod oath-sworn + ((person writer)) 5)
#<STANDARD-METHOD OATH-SWORN + (WRITER) {120D3AE6A3}>

* (oath-sworn (make-instance 'colonel-campbell))
7

* (class-name (class-of (c2mop:generic-function-method-combination #'oath-sworn)))
SB-PCL::SHORT-METHOD-COMBINATION
```

For Richard's class, four methods apply, in this order: the `:around` method, then the primary methods for `soldier`, `writer` and `person`, the order of his class precedence list.  Calling the function ran them in that order, each `call-next-method` handing on to the next, so the description is built from the outside in.  The `+` combination added both primary methods' values, two and five, instead of choosing one.

The class of the method-combination object is an implementation's own, in SBCL a class from its internals, since the MOP specifies the protocol for method combinations less fully than for classes and methods; it's an area where implementations differ, and closer-mop can only do so much.  Chapter 2.22 builds method combinations of its own, with `define-method-combination`.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-06-generic-functions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-21-08-ensure-class/">Next &raquo;</a><li>
</ul>
