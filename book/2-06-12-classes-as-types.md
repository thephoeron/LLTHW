<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-06-00-extended-types/">Extended Types</a></li>
  <li class="active">Classes as Types</li>
</ol>

## Exercise 2.6.12

# Classes as Types


Every class is a type, so the name of a struct or a CLOS class can go anywhere a type specifier can: in `typep`, `check-type`, `typecase`, declarations, and `deftype` bodies.  The standard types that have classes, like `integer`, `string`, `cons` and `hash-table`, are *built-in classes*, which is why methods could specialize on them in Exercise 2.5.10.

The types without classes are the ones that describe a set no class has as its instances: ranges, combinations with `and`, `or` and `not`, `member` and `satisfies`.  Methods can't dispatch on those, but `typecase` can, which is the practical difference.

### In the REPL

```lisp
(defstruct crate
  "A crate of cargo."
  (contents "nothing")
  (mass 0))

(defclass crewman ()
  ((name :initarg :name :reader name :documentation "What the crewman is called."))
  (:documentation "Someone on the ship that takes Lummox home."))

(list (typep (make-crate) 'crate) (typep (make-instance 'crewman :name "Betty") 'crewman))

(mapcar (lambda (type) (find-class type nil))
        '(integer string hash-table crate crewman))

(defun classify (thing)
  "Return a word for THING, by type."
  (typecase thing
    ((integer 0 10) "a small count")
    (integer "a count")
    (crate "a crate")
    (crewman "a member of the crew")
    (t "something else")))

(mapcar #'classify (list 3 300 (make-crate) (make-instance 'crewman :name "Betty") "rope"))

(defgeneric classify-by-method (thing)
  (:documentation "Return a word for THING, by class."))

(defmethod classify-by-method ((thing integer)) "a count")

(defmethod classify-by-method ((thing (integer 0 10))) "a small count")
```

### What You Should See

```lisp
* (defstruct crate
    "A crate of cargo."
    (contents "nothing")
    (mass 0))
CRATE

* (defclass crewman ()
    ((name :initarg :name :reader name :documentation "What the crewman is called."))
    (:documentation "Someone on the ship that takes Lummox home."))
#<STANDARD-CLASS CREWMAN>

* (list (typep (make-crate) 'crate) (typep (make-instance 'crewman :name "Betty") 'crewman))
(T T)

* (mapcar (lambda (type) (find-class type nil))
          '(integer string hash-table crate crewman))
(#<BUILT-IN-CLASS COMMON-LISP:INTEGER> #<BUILT-IN-CLASS COMMON-LISP:STRING>
 #<STRUCTURE-CLASS COMMON-LISP:HASH-TABLE> #<STRUCTURE-CLASS CRATE>
 #<STANDARD-CLASS CREWMAN>)

* (defun classify (thing)
    "Return a word for THING, by type."
    (typecase thing
      ((integer 0 10) "a small count")
      (integer "a count")
      (crate "a crate")
      (crewman "a member of the crew")
      (t "something else")))
CLASSIFY

* (mapcar #'classify (list 3 300 (make-crate) (make-instance 'crewman :name "Betty") "rope"))
("a small count" "a count" "a crate" "a member of the crew" "something else")

* (defgeneric classify-by-method (thing)
    (:documentation "Return a word for THING, by class."))
#<STANDARD-GENERIC-FUNCTION CLASSIFY-BY-METHOD (0)>

* (defmethod classify-by-method ((thing integer)) "a count")
#<STANDARD-METHOD CLASSIFY-BY-METHOD (INTEGER) {120CE35E43}>

* (defmethod classify-by-method ((thing (integer 0 10))) "a small count")
;; Error (ERROR): (INTEGER 0 10) is not a valid parameter specializer name for #<STANDARD-GENERIC-FUNCTION COMMON-LISP-USER::CLASSIFY-BY-METHOD (1)>. See also: The ANSI Standard, Macro DEFMETHOD The ANSI Standard, Glossary entry for "parameter specializer name"
```

The struct and the class are types, and `find-class` finds a class for each of these names.  A range like `(integer 0 10)` couldn't be in the list at all, since a class name is a symbol.  Integers and strings have built-in classes, the struct has a `STRUCTURE-CLASS`, and the CLOS class a `STANDARD-CLASS`: three kinds of class, all usable as types.  SBCL happens to implement hash tables as structures, so their class is a structure class too; the Standard only requires that there be a class.

`classify` dispatches on types with `typecase`, so it can test the range first and treat small integers specially.  The method version can't: a method's specializer has to be a class or an `eql`, and `(integer 0 10)` is neither, so SBCL rejects the method.

That's the trade between the two kinds of dispatch.  `typecase` can test any type, but its cases are all in one place, and adding a case means editing it.  Methods can be added from anywhere, as Chapter 2.5 showed, but only on classes.  Variorum, the chapter's language, combines the two: variants that are classes, so that they can have methods, and a `match` that tests them like a `typecase`, with a check that no case is missing.

<ul class="pager">
  <li class="previous"><a href="/book/2-06-11-function-types/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-06-13-overloading/">Next &raquo;</a><li>
</ul>
