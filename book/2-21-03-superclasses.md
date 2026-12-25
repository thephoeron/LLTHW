<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-21-00-mop/">The Metaobject Protocol</a></li>
  <li class="active">Superclasses and Precedence</li>
</ol>

## Exercise 2.21.3

# Superclasses and Precedence


`c2mop:class-direct-superclasses` returns the classes a class was defined with, in order.  The full list of classes it inherits from, itself first and `t` last, is its *class precedence list*, from Chapter 2.5, which decides which of two applicable methods is more specific and which of two inherited slot options wins; `c2mop:class-precedence-list` returns it.  CLOS computes it when a class is *finalized*, which happens, at the latest, when its first instance is made, since until then a class's superclasses might not all be defined yet.  `c2mop:ensure-finalized` finalizes a class at once, if it isn't already, and returns it, which a program must do before asking for anything inheritance computes.

The household gives a small diamond: Mike is a human by birth and raised by Martians, so his class has two superclasses, which share a third.

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(defclass person () ()
  (:documentation "Anyone at all."))

(defclass human (person) ()
  (:documentation "A person born of human parents."))

(defclass martian-raised (person) ()
  (:documentation "A person raised by the Old Ones on Mars."))

(defclass man-from-mars (human martian-raised) ()
  (:documentation "A human raised on Mars."))

(c2mop:class-direct-superclasses (find-class 'man-from-mars))

(c2mop:class-finalized-p (find-class 'man-from-mars))

(mapcar #'class-name (c2mop:class-precedence-list (c2mop:ensure-finalized (find-class 'man-from-mars))))

(c2mop:class-finalized-p (find-class 'man-from-mars))

(defclass raised-human (martian-raised human) ()
  (:documentation "The same two superclasses, in the other order."))

(mapcar #'class-name (c2mop:class-precedence-list (c2mop:ensure-finalized (find-class 'raised-human))))

(subtypep 'man-from-mars 'person)
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (defclass person () ()
    (:documentation "Anyone at all."))
#<STANDARD-CLASS PERSON>

* (defclass human (person) ()
    (:documentation "A person born of human parents."))
#<STANDARD-CLASS HUMAN>

* (defclass martian-raised (person) ()
    (:documentation "A person raised by the Old Ones on Mars."))
#<STANDARD-CLASS MARTIAN-RAISED>

* (defclass man-from-mars (human martian-raised) ()
    (:documentation "A human raised on Mars."))
#<STANDARD-CLASS MAN-FROM-MARS>

* (c2mop:class-direct-superclasses (find-class 'man-from-mars))
(#<STANDARD-CLASS HUMAN> #<STANDARD-CLASS MARTIAN-RAISED>)

* (c2mop:class-finalized-p (find-class 'man-from-mars))
NIL

* (mapcar #'class-name (c2mop:class-precedence-list (c2mop:ensure-finalized (find-class 'man-from-mars))))
(MAN-FROM-MARS HUMAN MARTIAN-RAISED PERSON STANDARD-OBJECT SB-PCL::SLOT-OBJECT
 T)

* (c2mop:class-finalized-p (find-class 'man-from-mars))
T

* (defclass raised-human (martian-raised human) ()
    (:documentation "The same two superclasses, in the other order."))
#<STANDARD-CLASS RAISED-HUMAN>

* (mapcar #'class-name (c2mop:class-precedence-list (c2mop:ensure-finalized (find-class 'raised-human))))
(RAISED-HUMAN MARTIAN-RAISED HUMAN PERSON STANDARD-OBJECT SB-PCL::SLOT-OBJECT T)

* (subtypep 'man-from-mars 'person)
T
T
```

The direct superclasses are the two given in the definition, in order.  The class wasn't finalized until `ensure-finalized` was called, and then its precedence list ran from itself, through `human` and `martian-raised` in the order written, to their shared superclass `person`, and on through `standard-object` and `t`, which every standard class inherits from; between them, SBCL lists a class of its own internals, `slot-object`, which another implementation might not have.  Swapping the order of the superclasses swapped their places in the list: the order in `defclass` is a statement of which superclass takes precedence.

`person` comes after both its subclasses, though `human`, the first, inherits from it directly; that's the rule CLOS's *linearization* follows: a class always comes before its superclasses, and the superclasses of a class keep the order they were given in.  Where those rules can't both be met, CLOS signals an error rather than guess, which Chapter 2.5 showed.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-02-classes/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-21-04-subclasses/">Next &raquo;</a><li>
</ul>
