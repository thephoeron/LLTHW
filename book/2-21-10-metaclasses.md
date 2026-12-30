<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-21-00-mop/">The Metaobject Protocol</a></li>
  <li class="active">Metaclasses</li>
</ol>

## Exercise 2.21.10

# Metaclasses


A class's class is its *metaclass*, and `standard-class` is the usual one.  Subclassing `standard-class` makes a new metaclass, whose instances are classes that behave like standard ones except where its methods say otherwise; `defclass` uses it when given the option `(:metaclass name)`.  A metaclass can have slots, which every class of it will have: information about the class as a whole, kept with the class.

One rule guards the boundary.  A class can't have a superclass of an incompatible metaclass unless the MOP is told they're compatible, by a method on `c2mop:validate-superclass` that returns true for the pair; without it, defining a class of the new metaclass that inherits from `standard-object`, as every such class does, signals an error.  The method is one line, and every metaclass needs it.

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(defclass documented-class (standard-class)
  ((author :initarg :author :initform nil :reader class-author
           :documentation "Who wrote the class's definition."))
  (:documentation "A metaclass whose classes record who wrote them."))

(defclass agent-report ()
  ((text :initarg :text :reader text))
  (:metaclass documented-class)
  (:author "Gwen"))

(defmethod c2mop:validate-superclass ((class documented-class) (superclass standard-class))
  t)

(defclass agent-report ()
  ((text :initarg :text :reader text :documentation "What the report says."))
  (:metaclass documented-class)
  (:author "Gwen")
  (:documentation "A Time Corps agent's report."))

(class-of (find-class 'agent-report))

(class-author (find-class 'agent-report))

(text (make-instance 'agent-report :text "It's white on this side."))

(class-name (class-of (class-of (find-class 'agent-report))))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (defclass documented-class (standard-class)
    ((author :initarg :author :initform nil :reader class-author
             :documentation "Who wrote the class's definition."))
    (:documentation "A metaclass whose classes record who wrote them."))
#<STANDARD-CLASS DOCUMENTED-CLASS>

* (defclass agent-report ()
    ((text :initarg :text :reader text))
    (:metaclass documented-class)
    (:author "Gwen"))
;; Error (ERROR): The class #<STANDARD-CLASS COMMON-LISP:STANDARD-OBJECT> was specified as a superclass of the class #<DOCUMENTED-CLASS COMMON-LISP-USER::AGENT-REPORT {12010A7A53}>, but the metaclasses #<STANDARD-CLASS COMMON-LISP:STANDARD-CLASS> and #<STANDARD-CLASS COMMON-LISP-USER::DOCUMENTED-CLASS> are incompatible.  Define a method for SB-MOP:VALIDATE-SUPERCLASS to avoid this error. See also: AMOP, Generic Function SB-MOP:VALIDATE-SUPERCLASS

* (defmethod c2mop:validate-superclass ((class documented-class) (superclass standard-class))
    t)
#<STANDARD-METHOD SB-MOP:VALIDATE-SUPERCLASS (DOCUMENTED-CLASS STANDARD-CLASS) {1201124853}>

* (defclass agent-report ()
    ((text :initarg :text :reader text :documentation "What the report says."))
    (:metaclass documented-class)
    (:author "Gwen")
    (:documentation "A Time Corps agent's report."))
#<DOCUMENTED-CLASS AGENT-REPORT>

* (class-of (find-class 'agent-report))
#<STANDARD-CLASS DOCUMENTED-CLASS>

* (class-author (find-class 'agent-report))
("Gwen")

* (text (make-instance 'agent-report :text "It's white on this side."))
"It's white on this side."

* (class-name (class-of (class-of (find-class 'agent-report))))
STANDARD-CLASS
```

The first attempt to define `agent-report` failed, because `documented-class` wasn't declared compatible with `standard-object`, its superclass by default.  After the `validate-superclass` method, the definition worked, and the class is an instance of `documented-class`, with its author in its own slot, while instances of `agent-report` are ordinary objects.  It isn't called `report`, because SBCL's profiler package exports that symbol, and `cl-user` uses it, so defining a class of that name would hit SBCL's package lock.  The metaclass is itself an instance of `standard-class`, so the tower stops one level up.

A class option such as `(:author "Gwen")` becomes an initarg to the metaclass, `:author`, with the list of the option's arguments as its value, which is why the author is a list of one string here: `defclass` passes class options through unevaluated, as a list, since an option may have any number of arguments, and the metaclass decides what they mean.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-09-ensure-method/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-21-11-counting/">Next &raquo;</a><li>
</ul>
