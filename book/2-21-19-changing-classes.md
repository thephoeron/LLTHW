<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-21-00-mop/">The Metaobject Protocol</a></li>
  <li class="active">Changing Classes</li>
</ol>

## Extra Credit Exercise 2.21.19

# Changing Classes


Lisp programs change while they run, and CLOS is built for it.  Redefining a class with `defclass` while instances of it exist doesn't break them: CLOS updates each instance, lazily, the next time it's touched, adding slots the new definition has, dropping slots it doesn't, and calling `update-instance-for-redefined-class`, a generic function a program can give methods to, to fill the new slots from the old ones.  `change-class` goes further, and changes one instance's class to another, keeping the slots the two share, and calling `update-instance-for-different-class` for the rest.

Both are protocol, standard Common Lisp, and both are why a running Lisp image, a server or a long session, can take a new version of its classes without restarting.

### In the REPL

```lisp
(defclass visitor ()
  ((name :initarg :name :reader name :documentation "The visitor's name.")
   (age :initarg :age :reader age :documentation "The visitor's age, in Earth years."))
  (:documentation "Someone visiting Jubal's house."))

(defparameter *ben* (make-instance 'visitor :name "Ben Caxton" :age 32))

(defclass visitor ()
  ((name :initarg :name :reader name :documentation "The visitor's name.")
   (birth-year :initarg :birth-year :reader birth-year :documentation "The year the visitor was born."))
  (:documentation "Someone visiting Jubal's house, by birth year."))

(defmethod update-instance-for-redefined-class :after ((visitor visitor) added discarded plist &rest initargs)
  (declare (ignore initargs))
  (when (and (member 'birth-year added) (getf plist 'age))
    (setf (slot-value visitor 'birth-year) (- 2026 (getf plist 'age)))))

(birth-year *ben*)

(slot-exists-p *ben* 'age)

(defclass water-brother (visitor)
  ((shared-with :initarg :shared-with :reader shared-with :documentation "Who the visitor shared water with."))
  (:documentation "A visitor who has shared water."))

(defmethod update-instance-for-different-class :after ((old visitor) (new water-brother) &rest initargs)
  (declare (ignore initargs))
  (setf (slot-value new 'shared-with) "Mike"))

(change-class *ben* 'water-brother)

(list (name *ben*) (birth-year *ben*) (shared-with *ben*) (class-name (class-of *ben*)))
```

### What You Should See

```lisp
* (defclass visitor ()
    ((name :initarg :name :reader name :documentation "The visitor's name.")
     (age :initarg :age :reader age :documentation "The visitor's age, in Earth years."))
    (:documentation "Someone visiting Jubal's house."))
#<STANDARD-CLASS VISITOR>

* (defparameter *ben* (make-instance 'visitor :name "Ben Caxton" :age 32))
*BEN*

* (defclass visitor ()
    ((name :initarg :name :reader name :documentation "The visitor's name.")
     (birth-year :initarg :birth-year :reader birth-year :documentation "The year the visitor was born."))
    (:documentation "Someone visiting Jubal's house, by birth year."))
#<STANDARD-CLASS VISITOR>

* (defmethod update-instance-for-redefined-class :after ((visitor visitor) added discarded plist &rest initargs)
    (declare (ignore initargs))
    (when (and (member 'birth-year added) (getf plist 'age))
      (setf (slot-value visitor 'birth-year) (- 2026 (getf plist 'age)))))
#<STANDARD-METHOD COMMON-LISP:UPDATE-INSTANCE-FOR-REDEFINED-CLASS :AFTER (VISITOR
                                                                          T T T) {120AA116A3}>

* (birth-year *ben*)
1994

* (slot-exists-p *ben* 'age)
NIL

* (defclass water-brother (visitor)
    ((shared-with :initarg :shared-with :reader shared-with :documentation "Who the visitor shared water with."))
    (:documentation "A visitor who has shared water."))
#<STANDARD-CLASS WATER-BROTHER>

* (defmethod update-instance-for-different-class :after ((old visitor) (new water-brother) &rest initargs)
    (declare (ignore initargs))
    (setf (slot-value new 'shared-with) "Mike"))
#<STANDARD-METHOD COMMON-LISP:UPDATE-INSTANCE-FOR-DIFFERENT-CLASS :AFTER (VISITOR
                                                                          WATER-BROTHER) {120AC3ED13}>

* (change-class *ben* 'water-brother)
#<WATER-BROTHER {120A8E9A53}>

* (list (name *ben*) (birth-year *ben*) (shared-with *ben*) (class-name (class-of *ben*)))
("Ben Caxton" 1994 "Mike" WATER-BROTHER)
```

Ben was made with an age, and then the class was redefined to keep a birth year instead.  The method on `update-instance-for-redefined-class` ran when Ben was next touched, saw the new slot among the added ones and the old age among the discarded values, in the property list, and computed his birth year from it; his object has no `age` slot any more.  Then `change-class` made him a water brother, keeping his name and birth year, and the method for the new class filled the slot the old class didn't have.

The method on `update-instance-for-redefined-class` had to be defined after the redefinition, and before Ben was touched again, since the update is lazy, which is how the example could add it in between.  A program that redefines classes in a running image ships those methods with the new definitions, so that every old instance is updated correctly whenever it's next used.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-18-costs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-21-20-funcallable/">Next &raquo;</a><li>
</ul>
