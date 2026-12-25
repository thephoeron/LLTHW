<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-06-00-extended-types/">Extended Types</a></li>
  <li class="active">Defining Data Types with CLOS</li>
</ol>

## Exercise 2.6.16

# Defining Data Types with CLOS


`define-data` turns each data type into a CLOS class, and each variant into a subclass of it, so that every variant is a subtype of its data type, and methods can specialize on either.  Both get a metaclass of their own, `data-class`, a subclass of `standard-class` with two extra slots: the list of variants, kept on the data type's class, and the list of fields, kept on each variant's.  That's what lets the `match` of the next two exercises find a type's variants at macroexpansion time, by asking its class.

A new metaclass needs one method from the Metaobject Protocol: `validate-superclass`, which tells CLOS that a class of the new metaclass may have superclasses of the standard one, and the reverse.  Chapter 2.21 explains the protocol; here it's one method, written through closer-mop, so that it's portable.

The expansion is wrapped in `eval-when`, so that the classes exist at compile time as well as at load time, since `match` will look them up while a file is being compiled.

Create `data.lisp`:

```lisp
;;;; data.lisp -- Variorum: algebraic data types as CLOS classes

(defclass data-class (standard-class)
  ((variants :initform '() :accessor data-variants
             :documentation "For a data type, the names of its variants, in order.")
   (fields :initform '() :accessor data-fields
           :documentation "For a variant, the names of its fields, in order."))
  (:documentation "The metaclass of algebraic data types and their variants."))

(defmethod closer-mop:validate-superclass ((class data-class) (superclass standard-class))
  t)

(defun variant-printer (name fields)
  "Return a PRINT-OBJECT method that prints variant NAME as a call to its constructor."
  `(defmethod print-object ((object ,name) stream)
     (format stream "(~S~{ ~S~})" ',name
             (list ,@(loop for field in fields
                           collect `(slot-value object ',field))))))

(defmacro define-data (name &body variants)
  "Define NAME as an algebraic data type with VARIANTS, each (variant field...).
Each variant becomes a subclass of NAME, with a positional constructor named
for the variant, a predicate ending in -P, and a reader for each field."
  (let ((documentation (when (stringp (first variants)) (pop variants))))
    `(eval-when (:compile-toplevel :load-toplevel :execute)
       (defclass ,name ()
         ()
         (:metaclass data-class)
         ,@(when documentation `((:documentation ,documentation))))
       ,@(loop for (variant . fields) in variants
               append `((defclass ,variant (,name)
                          ,(loop for field in fields
                                 collect `(,field
                                           :initarg ,field
                                           :reader ,(intern (format nil "~A-~A" variant field))))
                          (:metaclass data-class))
                        (defun ,variant ,fields
                          ,(format nil "Make a ~A of type ~A." variant name)
                          (make-instance ',variant ,@(loop for field in fields
                                                            append `(',field ,field))))
                        (defun ,(intern (format nil "~A-P" variant)) (object)
                          ,(format nil "Return true if OBJECT is a ~A." variant)
                          (typep object ',variant))
                        (setf (data-fields (find-class ',variant)) ',fields)
                        ,(variant-printer variant fields)))
       (setf (data-variants (find-class ',name)) ',(mapcar #'first variants))
       ',name)))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "data.lisp")

(define-data shape
  "A flat shape."
  (circle radius)
  (rect width height)
  (triangle base height))

(list (circle 3) (rect 2 5) (triangle 3 4))

(list (circle-radius (circle 3)) (rect-height (rect 2 5)) (triangle-p (circle 1)))

(list (typep (circle 1) 'shape) (subtypep 'rect 'shape) (subtypep 'shape 'rect))

(list (class-name (class-of (find-class 'shape)))
      (data-variants (find-class 'shape))
      (data-fields (find-class 'rect)))

(documentation 'shape 'type)

(defgeneric perimeter (shape)
  (:documentation "Return the perimeter of SHAPE."))

(defmethod perimeter ((shape circle)) (* 2 pi (circle-radius shape)))

(perimeter (circle 1))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "data.lisp")
T

* (define-data shape
    "A flat shape."
    (circle radius)
    (rect width height)
    (triangle base height))
SHAPE

* (list (circle 3) (rect 2 5) (triangle 3 4))
((CIRCLE 3) (RECT 2 5) (TRIANGLE 3 4))

* (list (circle-radius (circle 3)) (rect-height (rect 2 5)) (triangle-p (circle 1)))
(3 5 NIL)

* (list (typep (circle 1) 'shape) (subtypep 'rect 'shape) (subtypep 'shape 'rect))
(T T NIL)

* (list (class-name (class-of (find-class 'shape)))
        (data-variants (find-class 'shape))
        (data-fields (find-class 'rect)))
(DATA-CLASS (CIRCLE RECT TRIANGLE) (WIDTH HEIGHT))

* (documentation 'shape 'type)
"A flat shape."

* (defgeneric perimeter (shape)
    (:documentation "Return the perimeter of SHAPE."))
#<STANDARD-GENERIC-FUNCTION PERIMETER (0)>

* (defmethod perimeter ((shape circle)) (* 2 pi (circle-radius shape)))
#<STANDARD-METHOD PERIMETER (CIRCLE) {1201907173}>

* (perimeter (circle 1))
6.283185307179586d0
```

One `define-data` made four classes, three constructors, three predicates and five readers.  The variants print as the calls that make them, `(CIRCLE 3)`, so a printed shape reads like code; and every variant is a subtype of `shape`, but not the reverse.

The data type's class is an instance of `data-class`, the new metaclass, and it knows its variants, in order; each variant's class knows its fields.  That's the information `match` will use, kept where any code can find it with `find-class`.  `documentation` finds the type's docstring, which `defclass` stored, and `perimeter` shows that ordinary generic functions work on the variants, because they're classes.

Everything here is a standard CLOS feature, apart from the metaclass, which adds two slots and one method.  That's the point of building on CLOS rather than inventing a new kind of object: every tool that works on classes, from the inspector to `describe` to the libraries of Part Three, works on these data types too.

<ul class="pager">
  <li class="previous"><a href="/book/2-06-15-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-06-17-match/">Next &raquo;</a><li>
</ul>
