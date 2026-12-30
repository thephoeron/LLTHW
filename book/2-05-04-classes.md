<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-05-00-clos/">CLOS Object-Oriented Programming</a></li>
  <li class="active">Classes</li>
</ol>

## Exercise 2.5.4

# Classes


`defclass` defines a class.  Its arguments are the class's name, a list of its superclasses, which is empty for now, a list of slot specifiers, and options such as `:documentation`.  `make-instance` makes an instance, taking the class's name and the initial values of its slots.

A class is an object too.  `find-class` returns the class with a given name, `class-of` returns an object's class, and `class-name` returns a class's name.  A class is also a type, so `typep` and `typecase` work on its instances, which is what lets methods dispatch on it.

### In the REPL

```lisp
(defclass person ()
  ((name :initarg :name))
  (:documentation "Someone in one of Alec's worlds."))

(defparameter *alec* (make-instance 'person :name "Alec"))

*alec*

(class-of *alec*)

(eq (class-of *alec*) (find-class 'person))

(class-name (class-of *alec*))

(type-of *alec*)

(typep *alec* 'person)

(typecase *alec*
  (person "a person")
  (t "something else"))

(defclass stranger ()
  ()
  (:documentation "Someone Alec doesn't know.  No slots at all."))

(typep (make-instance 'stranger) 'person)

(find-class 'nonexistent)
```

### What You Should See

```lisp
* (defclass person ()
    ((name :initarg :name))
    (:documentation "Someone in one of Alec's worlds."))
#<STANDARD-CLASS PERSON>

* (defparameter *alec* (make-instance 'person :name "Alec"))
*ALEC*

* *alec*
#<PERSON {120CC17513}>

* (class-of *alec*)
#<STANDARD-CLASS PERSON>

* (eq (class-of *alec*) (find-class 'person))
T

* (class-name (class-of *alec*))
PERSON

* (type-of *alec*)
PERSON

* (typep *alec* 'person)
T

* (typecase *alec*
    (person "a person")
    (t "something else"))
"a person"

* (defclass stranger ()
    ()
    (:documentation "Someone Alec doesn't know.  No slots at all."))
#<STANDARD-CLASS STRANGER>

* (typep (make-instance 'stranger) 'person)
NIL

* (find-class 'nonexistent)
;; Error (CELL-ERROR): There is no class named COMMON-LISP-USER::NONEXISTENT.
```

`*alec*` prints as `#<PERSON {...}>`, with a number in the braces that identifies the object in memory and will differ on your computer.  That's the default printed form of an instance, and it isn't something the reader can read back; Exercise 2.5.15 gives `person` a better one.

The class itself is an object, the same one whether you get it from the instance or by name, and its name is the symbol `person`.  `type-of` and `typep` treat the class as a type, so everything Part One did with types works on your own classes.

`stranger` has no slots at all, and it's still useful: a class is a type, so you can write methods that dispatch on it, even if its instances carry no data.  `find-class` signals an error for a name that isn't a class, and takes an optional second argument, `nil`, to return `NIL` instead.

There's a lot `defclass` didn't write here.  There's no accessor for `name`, so the only way to read it so far is `slot-value`, and no constructor function of its own.  The next two exercises add what's missing, and show why CLOS makes you ask for it.

<ul class="pager">
  <li class="previous"><a href="/book/2-05-03-structure-options/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-05-05-slots/">Next &raquo;</a><li>
</ul>
