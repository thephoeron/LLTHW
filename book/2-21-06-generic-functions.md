<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-21-00-mop/">The Metaobject Protocol</a></li>
  <li class="active">Generic Functions and Methods</li>
</ol>

## Exercise 2.21.6

# Generic Functions and Methods


A generic function holds its methods, and each method records what it's for: its *specializers*, one per required parameter, which are classes or `eql` specializers, objects wrapped so that a method applies to one particular object; its *qualifiers*, such as `:before` and `:around`; its lambda list; and its function.  `c2mop:generic-function-methods` lists them, and each method can be asked for its parts.  This is how tools such as an inspector or a documentation generator know what methods exist and what they're for.

A method can be found with `find-method`, standard Common Lisp, given its qualifiers and specializers, and removed with `remove-method`, which is the way to undo a `defmethod` in a running image.

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(defclass person () ((name :initarg :name :reader name)) (:documentation "Anyone."))

(defclass writer (person) () (:documentation "Writes for a living."))

(defgeneric greet (person)
  (:documentation "Return how PERSON is greeted."))

(defmethod greet ((person person))
  (format nil "Hello, ~A." (name person)))

(defmethod greet ((person writer))
  (format nil "Swear the oath, ~A." (name person)))

(defmethod greet :before ((person writer))
  (format t "~&(waiting to understand)~%"))

(defmethod greet ((person (eql :lazarus)))
  "Boss.")

(c2mop:generic-function-name #'greet)

(c2mop:generic-function-lambda-list #'greet)

(mapcar (lambda (method)
          (list (method-qualifiers method)
                (mapcar (lambda (specializer)
                          (if (typep specializer 'c2mop:eql-specializer)
                              (list 'eql (c2mop:eql-specializer-object specializer))
                              (class-name specializer)))
                        (c2mop:method-specializers method))))
        (c2mop:generic-function-methods #'greet))

(greet (make-instance 'writer :name "Richard"))

(remove-method #'greet (find-method #'greet '(:before) (list (find-class 'writer))))

(greet (make-instance 'writer :name "Richard"))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (defclass person () ((name :initarg :name :reader name)) (:documentation "Anyone."))
#<STANDARD-CLASS PERSON>

* (defclass writer (person) () (:documentation "Writes for a living."))
#<STANDARD-CLASS WRITER>

* (defgeneric greet (person)
    (:documentation "Return how PERSON is greeted."))
#<STANDARD-GENERIC-FUNCTION GREET (0)>

* (defmethod greet ((person person))
    (format nil "Hello, ~A." (name person)))
#<STANDARD-METHOD GREET (PERSON) {120CDC3FA3}>

* (defmethod greet ((person writer))
    (format nil "Swear the oath, ~A." (name person)))
#<STANDARD-METHOD GREET (WRITER) {120CE12133}>

* (defmethod greet :before ((person writer))
    (format t "~&(waiting to understand)~%"))
#<STANDARD-METHOD GREET :BEFORE (WRITER) {120CE70CB3}>

* (defmethod greet ((person (eql :lazarus)))
    "Boss.")
#<STANDARD-METHOD GREET ((EQL :LAZARUS)) {120CE760E3}>

* (c2mop:generic-function-name #'greet)
GREET

* (c2mop:generic-function-lambda-list #'greet)
(PERSON)

* (mapcar (lambda (method)
            (list (method-qualifiers method)
                  (mapcar (lambda (specializer)
                            (if (typep specializer 'c2mop:eql-specializer)
                                (list 'eql (c2mop:eql-specializer-object specializer))
                                (class-name specializer)))
                          (c2mop:method-specializers method))))
          (c2mop:generic-function-methods #'greet))
((NIL ((EQL :LAZARUS))) ((:BEFORE) (WRITER)) (NIL (WRITER))
 (NIL (PERSON)))

* (greet (make-instance 'writer :name "Richard"))
(waiting to understand)
"Swear the oath, Richard."

* (remove-method #'greet (find-method #'greet '(:before) (list (find-class 'writer))))
#<STANDARD-GENERIC-FUNCTION GREET (3)>

* (greet (make-instance 'writer :name "Richard"))
"Swear the oath, Richard."
```

The generic function knows its name and lambda list, and its four methods each report their qualifiers and specializers: two primary methods on classes, a `:before` method, and one on the object `:lazarus`, through an `eql` specializer.  Greeting Richard ran the `:before` method, then the primary method for his class; after `remove-method` took the `:before` method away, greeting him ran only the primary method.

The methods are listed in whatever order the implementation keeps them, newest first in SBCL.  `find-method` takes specializers as classes, not names, which is why the call uses `find-class`, and signals an error if no such method exists, unless its fourth argument says not to.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-05-slots/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-21-07-applicable/">Next &raquo;</a><li>
</ul>
