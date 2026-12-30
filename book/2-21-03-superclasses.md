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

The household gives a small diamond: Richard is a soldier and a writer, so his class has two superclasses, which share a third.

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(defclass person () ()
  (:documentation "Anyone at all."))

(defclass soldier (person) ()
  (:documentation "A person trained as a soldier."))

(defclass writer (person) ()
  (:documentation "Someone who writes for a living."))

(defclass colonel-campbell (soldier writer) ()
  (:documentation "A soldier who writes."))

(c2mop:class-direct-superclasses (find-class 'colonel-campbell))

(c2mop:class-finalized-p (find-class 'colonel-campbell))

(mapcar #'class-name (c2mop:class-precedence-list (c2mop:ensure-finalized (find-class 'colonel-campbell))))

(c2mop:class-finalized-p (find-class 'colonel-campbell))

(defclass soldier-writer (writer soldier) ()
  (:documentation "The same two superclasses, in the other order."))

(mapcar #'class-name (c2mop:class-precedence-list (c2mop:ensure-finalized (find-class 'soldier-writer))))

(subtypep 'colonel-campbell 'person)
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (defclass person () ()
    (:documentation "Anyone at all."))
#<STANDARD-CLASS PERSON>

* (defclass soldier (person) ()
    (:documentation "A person trained as a soldier."))
#<STANDARD-CLASS SOLDIER>

* (defclass writer (person) ()
    (:documentation "Someone who writes for a living."))
#<STANDARD-CLASS WRITER>

* (defclass colonel-campbell (soldier writer) ()
    (:documentation "A soldier who writes."))
#<STANDARD-CLASS COLONEL-CAMPBELL>

* (c2mop:class-direct-superclasses (find-class 'colonel-campbell))
(#<STANDARD-CLASS SOLDIER> #<STANDARD-CLASS WRITER>)

* (c2mop:class-finalized-p (find-class 'colonel-campbell))
NIL

* (mapcar #'class-name (c2mop:class-precedence-list (c2mop:ensure-finalized (find-class 'colonel-campbell))))
(COLONEL-CAMPBELL SOLDIER WRITER PERSON STANDARD-OBJECT SB-PCL::SLOT-OBJECT T)

* (c2mop:class-finalized-p (find-class 'colonel-campbell))
T

* (defclass soldier-writer (writer soldier) ()
    (:documentation "The same two superclasses, in the other order."))
#<STANDARD-CLASS SOLDIER-WRITER>

* (mapcar #'class-name (c2mop:class-precedence-list (c2mop:ensure-finalized (find-class 'soldier-writer))))
(SOLDIER-WRITER WRITER SOLDIER PERSON STANDARD-OBJECT SB-PCL::SLOT-OBJECT T)

* (subtypep 'colonel-campbell 'person)
T
T
```

The direct superclasses are the two given in the definition, in order.  The class wasn't finalized until `ensure-finalized` was called, and then its precedence list ran from itself, through `soldier` and `writer` in the order written, to their shared superclass `person`, and on through `standard-object` and `t`, which every standard class inherits from; between them, SBCL lists a class of its own internals, `slot-object`, which another implementation might not have.  Swapping the order of the superclasses swapped their places in the list: the order in `defclass` is a statement of which superclass takes precedence.

`person` comes after both its subclasses, though `soldier`, the first, inherits from it directly; that's the rule CLOS's *linearization* follows: a class always comes before its superclasses, and the superclasses of a class keep the order they were given in.  Where those rules can't both be met, CLOS signals an error rather than guess, which Chapter 2.5 showed.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-02-classes/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-21-04-subclasses/">Next &raquo;</a><li>
</ul>
