<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-21-00-mop/">The Metaobject Protocol</a></li>
  <li class="active">Classes as Objects</li>
</ol>

## Exercise 2.21.2

# Classes as Objects


`find-class` turns a class's name into the class, and `class-name` goes back.  `class-of` returns the class of any object at all, including numbers, symbols and lists, whose classes are *built-in classes*, metaobjects of class `built-in-class`: they're classes in the sense that methods can specialize on them, but they can't be subclassed or given slots, since their instances are made by the implementation.  Structures defined with `defstruct` have classes too, of class `structure-class`.

The three metaclasses, `standard-class`, `built-in-class` and `structure-class`, are themselves classes of class `standard-class`, so all three can be examined the same way.  `typep` and `subtypep` accept class objects as well as names, so a program that's holding a class doesn't need its name to test against it.

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(defclass person ()
  ((name :initarg :name :reader name :documentation "What the person is called."))
  (:documentation "Someone in Lazarus Long's household."))

(defstruct operative
  "A Time Corps agent's record of one observation."
  observer observation)

(find-class 'person)

(class-name (find-class 'person))

(mapcar #'class-of (list 42 "Bill" 'tanstaafl '(comrade) (make-operative :observer "Gwen")))

(mapcar (lambda (object) (class-name (class-of (class-of object))))
        (list 42 (make-instance 'person :name "Lazarus") (make-operative)))

(typep (make-instance 'person :name "Jake") (find-class 'person))

(find-class 'cat nil)

(find-class 'cat)
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (defclass person ()
    ((name :initarg :name :reader name :documentation "What the person is called."))
    (:documentation "Someone in Lazarus Long's household."))
#<STANDARD-CLASS PERSON>

* (defstruct operative
    "A Time Corps agent's record of one observation."
    observer observation)
OPERATIVE

* (find-class 'person)
#<STANDARD-CLASS PERSON>

* (class-name (find-class 'person))
PERSON

* (mapcar #'class-of (list 42 "Bill" 'tanstaafl '(comrade) (make-operative :observer "Gwen")))
(#<BUILT-IN-CLASS COMMON-LISP:FIXNUM>
 #<BUILT-IN-CLASS SB-KERNEL:SIMPLE-CHARACTER-STRING>
 #<BUILT-IN-CLASS COMMON-LISP:SYMBOL> #<BUILT-IN-CLASS COMMON-LISP:CONS>
 #<STRUCTURE-CLASS OPERATIVE>)

* (mapcar (lambda (object) (class-name (class-of (class-of object))))
          (list 42 (make-instance 'person :name "Lazarus") (make-operative)))
(BUILT-IN-CLASS STANDARD-CLASS STRUCTURE-CLASS)

* (typep (make-instance 'person :name "Jake") (find-class 'person))
T

* (find-class 'cat nil)
NIL

* (find-class 'cat)
;; Error (CELL-ERROR): There is no class named COMMON-LISP-USER::CAT.
```

Each object's class is a metaobject, and the classes of those metaobjects say what kind of class each is: a fixnum's class is built in, a person's standard, an operative's a structure class.  `typep` took the class object directly.  `find-class` with a second argument of `nil` returns `nil` for a name that isn't a class, and without it, signals an error, the same choice `gethash` and `find-package` offer in their own ways.

The class of 42 is `fixnum` in SBCL; the standard only requires it to be a subclass of `integer`, so another implementation might answer `integer`, or a class of its own.  Built-in classes are where implementations differ most, since they describe each implementation's own representations.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-01-mop/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-21-03-superclasses/">Next &raquo;</a><li>
</ul>
