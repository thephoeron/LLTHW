<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-21-00-mop/">The Metaobject Protocol</a></li>
  <li class="active">Algebraic Data Types</li>
</ol>

## Exercise 2.21.15

# Algebraic Data Types


An *algebraic data type* is a type made of named *variants*, each with its own fields: a shape is a circle, with a radius, or a rectangle, with a width and a height; a message in the household is a letter, with a sender, or a telegram, with a sender and a cost.  Languages in the ML family, Haskell, OCaml, F#, Rust and Swift, build their programs on them, with `match` forms that take a value apart by variant, and check that every variant is handled.

The chapter's language brings them to Common Lisp as first-class CLOS classes.  `define-data` is a definer, which this book usually avoids, but an algebraic data type is the case where one is right: it adds something the canonical definers don't have, the type's list of variants and each variant's list of fields, recorded in a metaclass of its own, `data-class`, so that `match`, in the next exercise, can check its clauses against them.  Each type is an abstract class, each variant a subclass with a slot and a reader for each field, and each variant gets a constructor of the same name, a predicate, and a printer, all ordinary functions and methods, so the types work with `typep`, generic functions and everything else in CLOS.

Create `data.lisp`:

```lisp
;;;; data.lisp --- algebraic data types as first-class CLOS classes

(defclass data-class (standard-class)
  ((variants :initform '() :accessor data-variants
             :documentation "For a data type, the names of its variants, in order.")
   (fields :initform '() :accessor data-fields
           :documentation "For a variant, the names of its fields, in order."))
  (:documentation "The metaclass of algebraic data types and their variants."))

(defmethod c2mop:validate-superclass ((class data-class) (superclass standard-class))
  t)

(defun field-reader (variant field)
  "Return the name of the reader of VARIANT's FIELD: the two names joined by a hyphen."
  (intern (format nil "~A-~A" (symbol-name variant) (symbol-name field))))

(defun field-initarg (field)
  "Return the initarg for FIELD: its name as a keyword."
  (intern (symbol-name field) :keyword))

(defun predicate-name (variant)
  "Return the name of VARIANT's predicate: its name followed by -P."
  (intern (format nil "~A-P" (symbol-name variant))))

(defun variant-forms (type variant fields)
  "Return the forms that define VARIANT of TYPE, with FIELDS: its class, constructor, predicate and printer."
  `((defclass ,variant (,type)
      ,(loop for field in fields
             collect `(,field :initarg ,(field-initarg field) :reader ,(field-reader variant field)
                              :documentation ,(format nil "The ~(~A~) of a ~(~A~)." field variant)))
      (:metaclass data-class)
      (:documentation ,(format nil "The ~(~A~) variant of the data type ~(~A~)." variant type)))
    (setf (data-fields (find-class ',variant)) ',fields)
    (defun ,variant ,fields
      ,(format nil "Return a new ~(~A~) of ~{~A~^, ~}." variant (or fields '("no fields")))
      (make-instance ',variant ,@(loop for field in fields append (list (field-initarg field) field))))
    (defun ,(predicate-name variant) (object)
      ,(format nil "Return true if OBJECT is a ~(~A~)." variant)
      (typep object ',variant))
    (defmethod print-object ((object ,variant) stream)
      (format stream "#<~S~{ ~S~}>" ',variant
              (list ,@(loop for field in fields collect `(,(field-reader variant field) object)))))))

(defmacro define-data (type &body variants)
  "Define the algebraic data type TYPE, whose VARIANTS are each a list of a name and field names:
an abstract class for TYPE, and for each variant a subclass with a reader for each field, a
constructor of the variant's name, and a predicate; record the variants and fields in their
classes, of the metaclass DATA-CLASS, for MATCH."
  `(eval-when (:compile-toplevel :load-toplevel :execute)
     (defclass ,type () ()
       (:metaclass data-class)
       (:documentation ,(format nil "The algebraic data type ~(~A~), whose variants are ~{~(~A~)~^, ~}."
                                type (mapcar #'first variants))))
     ,@(loop for (variant . fields) in variants
             append (variant-forms type variant fields))
     (setf (data-variants (find-class ',type)) ',(mapcar #'first variants))
     ',type))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "data.lisp")

(define-data message
  (letter sender)
  (telegram sender cost)
  (grokking))

(list (letter "Jill") (telegram "Ben" 3) (grokking))

(telegram-cost (telegram "Ben" 3))

(list (letter-p (letter "Jill")) (letter-p (grokking)) (typep (telegram "Ben" 3) 'message))

(data-variants (find-class 'message))

(data-fields (find-class 'telegram))

(class-name (class-of (find-class 'telegram)))

(documentation 'telegram 'function)

(defgeneric postage (message)
  (:documentation "Return what MESSAGE cost to send."))

(defmethod postage ((message letter)) 1)

(defmethod postage ((message telegram)) (telegram-cost message))

(mapcar #'postage (list (letter "Jill") (telegram "Ben" 3)))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "data.lisp")
T

* (define-data message
    (letter sender)
    (telegram sender cost)
    (grokking))
MESSAGE

* (list (letter "Jill") (telegram "Ben" 3) (grokking))
(#<LETTER "Jill"> #<TELEGRAM "Ben" 3> #<GROKKING>)

* (telegram-cost (telegram "Ben" 3))
3

* (list (letter-p (letter "Jill")) (letter-p (grokking)) (typep (telegram "Ben" 3) 'message))
(T NIL T)

* (data-variants (find-class 'message))
(LETTER TELEGRAM GROKKING)

* (data-fields (find-class 'telegram))
(SENDER COST)

* (class-name (class-of (find-class 'telegram)))
DATA-CLASS

* (documentation 'telegram 'function)
"Return a new telegram of SENDER, COST."

* (defgeneric postage (message)
    (:documentation "Return what MESSAGE cost to send."))
#<STANDARD-GENERIC-FUNCTION POSTAGE (0)>

* (defmethod postage ((message letter)) 1)
#<STANDARD-METHOD POSTAGE (LETTER) {120595FCF3}>

* (defmethod postage ((message telegram)) (telegram-cost message))
#<STANDARD-METHOD POSTAGE (TELEGRAM) {12059A5413}>

* (mapcar #'postage (list (letter "Jill") (telegram "Ben" 3)))
(1 3)
```

Each variant has a constructor, readers named for the variant and field, a predicate, and a printer that shows the variant and its fields.  A telegram is a `message`, by `typep`, because its class is a subclass of the type's class.  The type's class records its three variants, and each variant's class its fields, as metaobjects of class `data-class`; the generated functions have docstrings, made from the names.  And the types are ordinary classes as far as the rest of CLOS is concerned, so a generic function can have methods for each variant.

`define-data` puts everything inside `eval-when`, so that when a file of definitions is compiled, the classes and their records exist at compile time, for `match` forms later in the same file, as well as when it's loaded.  A variant with no fields, `grokking`, is a constructor of no arguments, which makes a fresh instance each time; it could have been a single shared value, as some languages make such variants, at the cost of treating it differently from the others.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-14-history/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-21-16-matching/">Next &raquo;</a><li>
</ul>
