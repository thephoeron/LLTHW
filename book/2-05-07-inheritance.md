<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-05-00-clos/">CLOS Object-Oriented Programming</a></li>
  <li class="active">Inheritance</li>
</ol>

## Exercise 2.5.7

# Inheritance


A class can be built on another, by naming it in the list of superclasses.  The subclass inherits every slot of its superclass, with all its options, and can add slots of its own or redefine inherited ones; when it redefines one, the options combine: a new `:initform` replaces the old, while `:initarg`s and accessors accumulate.  Every method written for the superclass applies to instances of the subclass, because an instance of the subclass *is* an instance of the superclass.

### In the REPL

```lisp
(defclass person ()
  ((name :initarg :name :reader name
         :documentation "What the person is called.")
   (calling :initarg :calling :initform "none" :accessor calling
            :documentation "What the person does for a living."))
  (:documentation "Someone in one of Alec's worlds."))

(defclass minister (person)
  ((calling :initform "minister")
   (church :initarg :church :reader church
           :documentation "The church the minister serves."))
  (:documentation "A person who serves a church."))

(defgeneric introduce (person)
  (:documentation "Return a sentence in which PERSON introduces themself."))

(defmethod introduce ((person person))
  (format nil "I'm ~A, and I work as a ~A." (name person) (calling person)))

(defparameter *alec* (make-instance 'minister :name "Alec" :church "the Churches of God"))

(list (name *alec*) (calling *alec*) (church *alec*))

(introduce *alec*)

(list (typep *alec* 'minister) (typep *alec* 'person) (subtypep 'minister 'person))

(introduce (make-instance 'person :name "Margrethe"))
```

### What You Should See

```lisp
* (defclass person ()
    ((name :initarg :name :reader name
           :documentation "What the person is called.")
     (calling :initarg :calling :initform "none" :accessor calling
              :documentation "What the person does for a living."))
    (:documentation "Someone in one of Alec's worlds."))
#<STANDARD-CLASS PERSON>

* (defclass minister (person)
    ((calling :initform "minister")
     (church :initarg :church :reader church
             :documentation "The church the minister serves."))
    (:documentation "A person who serves a church."))
#<STANDARD-CLASS MINISTER>

* (defgeneric introduce (person)
    (:documentation "Return a sentence in which PERSON introduces themself."))
#<STANDARD-GENERIC-FUNCTION INTRODUCE (0)>

* (defmethod introduce ((person person))
    (format nil "I'm ~A, and I work as a ~A." (name person) (calling person)))
#<STANDARD-METHOD INTRODUCE (PERSON) {120D134493}>

* (defparameter *alec* (make-instance 'minister :name "Alec" :church "the Churches of God"))
*ALEC*

* (list (name *alec*) (calling *alec*) (church *alec*))
("Alec" "minister" "the Churches of God")

* (introduce *alec*)
"I'm Alec, and I work as a minister."

* (list (typep *alec* 'minister) (typep *alec* 'person) (subtypep 'minister 'person))
(T T T)

* (introduce (make-instance 'person :name "Margrethe"))
"I'm Margrethe, and I work as a none."
```

A `minister` has three slots: `name` and `calling` from `person`, and `church` of its own.  `minister` redefines `calling` only to give it a new default, and the slot keeps the initarg and accessor that `person` gave it, so Alec's calling is "minister" without being told.  The method on `introduce` was written for `person`, and runs unchanged for a minister.

`typep` and `subtypep` show that a class's subclasses are subtypes: every minister is a person, but not every person is a minister.  That's the whole contract of inheritance, and it's what lets a method on `person` be trusted with a minister.  The next exercise adds a twist that most other languages leave out: more than one superclass.

<ul class="pager">
  <li class="previous"><a href="/book/2-05-06-accessors/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-05-08-multiple-inheritance/">Next &raquo;</a><li>
</ul>
