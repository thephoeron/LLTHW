<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-21-00-mop/">The Metaobject Protocol</a></li>
  <li class="active">Quiddity: A Language of Kinds</li>
</ol>

## Exercise 2.21.15

# Quiddity: A Language of Kinds


The *quiddity* of a thing is its "whatness": whatever makes it the kind of thing that it is, and not some other kind.  It's a word from medieval philosophy, and the name of this chapter's language, which describes what things are, and then holds them to it.

You already have a language for that, up to a point.  Variorum, from Chapter 2.6, describes algebraic data types: a type is a fixed set of *variants*, each with its own fields, and `match` refuses to compile unless it handles every one of them.  Its types are classes of a metaclass, `data-class`, but all that the metaclass does is remember the names of the variants and fields.  It has no say in what happens to the objects.  You can put anything that you like in a field, and a letter whose sender is the number 4 is still a letter as far as Variorum is concerned.

Quiddity's metaclass, `kind-class`, is a subclass of Variorum's.  In `define-kind`, a field can be written with a type, `(cost (integer 0))`, and it can be any type specifier from Chapter 2.6.  The macro only copies the type into the slot's `:type` option, which `defclass` has always had.  The standard says that this option declares what the slot will always contain, but leaves undefined what happens when a program stores something else, so you can't count on it to check anything.  You don't need a slot option of your own for this one, as you did in Exercise 2.21.13, because every slot definition already records its type.  All that's missing is the check, and that's a single method on the slot-access protocol.

Copy `data.lisp` from Exercise 2.6.18 into this chapter's folder, and create `quiddity.lisp`:

```lisp
;;;; quiddity.lisp --- Quiddity: data types that keep their fields' types, and their variants to themselves

(defclass kind-class (data-class) ()
  (:documentation "The metaclass of Quiddity's data types and their variants."))

(define-condition field-error (type-error)
  ((field :initarg :field :reader field-error-field :documentation "The name of the field.")
   (variant :initarg :variant :reader field-error-variant :documentation "The name of the variant it belongs to."))
  (:report (lambda (condition stream)
             (format stream "~S can't be the ~S of a ~S, which has to be of type ~S."
                     (type-error-datum condition) (field-error-field condition)
                     (field-error-variant condition) (type-error-expected-type condition))))
  (:documentation "Signalled when a value of the wrong type is about to be stored in a field."))

(defmethod (setf c2mop:slot-value-using-class) :before (value (class kind-class) object slot)
  (declare (ignore object))
  (unless (typep value (c2mop:slot-definition-type slot))
    (error 'field-error :datum value :expected-type (c2mop:slot-definition-type slot)
                        :field (c2mop:slot-definition-name slot) :variant (class-name class))))

(defun field-name (field)
  "Return the name of FIELD, which is written as a name or as (name type)."
  (if (consp field) (first field) field))

(defun field-type (field)
  "Return the type of FIELD, which is T if it's written as a name alone."
  (if (consp field) (second field) t))

(defun variant-forms (kind variant fields)
  "Return the forms that define VARIANT of KIND, with FIELDS, as Variorum does, but typed."
  (let ((names (mapcar #'field-name fields)))
    `((defclass ,variant (,kind)
        ,(loop for field in fields
               for name = (field-name field)
               collect `(,name :initarg ,name :type ,(field-type field)
                               :reader ,(intern (format nil "~A-~A" variant name))))
        (:metaclass kind-class))
      (setf (data-fields (find-class ',variant)) ',names)
      (defun ,variant ,names
        ,(format nil "Make a ~A of kind ~A." variant kind)
        (make-instance ',variant ,@(loop for name in names append `(',name ,name))))
      (defun ,(intern (format nil "~A-P" variant)) (object)
        ,(format nil "Return true if OBJECT is a ~A." variant)
        (typep object ',variant))
      ,(variant-printer variant names))))

(defmacro define-kind (name &body variants)
  "Define NAME as a data type with VARIANTS, each (variant field...), where a
field is a name or (name type).  A documentation string can come first."
  (let ((documentation (when (stringp (first variants)) (pop variants))))
    `(eval-when (:compile-toplevel :load-toplevel :execute)
       (defclass ,name () ()
         (:metaclass kind-class)
         ,@(when documentation `((:documentation ,documentation))))
       (setf (data-variants (find-class ',name)) ',(mapcar #'first variants))
       ,@(loop for (variant . fields) in variants
               append (variant-forms name variant fields))
       ',name)))

```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "data.lisp")

(load "quiddity.lisp")

(define-kind message
  "Something that arrives at Jubal's house."
  (letter (sender string))
  (telegram (sender string) (cost (integer 0)))
  (grokking))

(list (letter "Jill") (telegram "Ben" 3) (grokking))

(telegram "Ben" -3)

(letter 4)

(defparameter *telegram* (telegram "Ben" 3))

(setf (slot-value *telegram* 'cost) "a lot")

(with-slots (cost) *telegram*
  (incf cost 1/2))

(with-slots (cost) *telegram*
  (incf cost 2))

(defun describe-message (message)
  "Return a description of MESSAGE."
  (match message
    ((letter from) (format nil "A letter from ~A." from))
    ((telegram from cost) (format nil "A telegram from ~A, which cost ~D." from cost))
    ((grokking) "Mike has grokked it in fullness.")))

(mapcar #'describe-message (list (letter "Jill") *telegram* (grokking)))

(macroexpand-1 '(match message ((letter from) from)))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "data.lisp")
T

* (load "quiddity.lisp")
T

* (define-kind message
    "Something that arrives at Jubal's house."
    (letter (sender string))
    (telegram (sender string) (cost (integer 0)))
    (grokking))
MESSAGE

* (list (letter "Jill") (telegram "Ben" 3) (grokking))
((LETTER "Jill") (TELEGRAM "Ben" 3) (GROKKING))

* (telegram "Ben" -3)
;; Error (FIELD-ERROR): -3 can't be the COST of a TELEGRAM, which has to be of type (INTEGER 0).

* (letter 4)
;; Error (FIELD-ERROR): 4 can't be the SENDER of a LETTER, which has to be of type STRING.

* (defparameter *telegram* (telegram "Ben" 3))
*TELEGRAM*

* (setf (slot-value *telegram* 'cost) "a lot")
;; Error (FIELD-ERROR): "a lot" can't be the COST of a TELEGRAM, which has to be of type (INTEGER 0).

* (with-slots (cost) *telegram*
    (incf cost 1/2))
;; Error (FIELD-ERROR): 7/2 can't be the COST of a TELEGRAM, which has to be of type (INTEGER 0).

* (with-slots (cost) *telegram*
    (incf cost 2))
5

* (defun describe-message (message)
    "Return a description of MESSAGE."
    (match message
      ((letter from) (format nil "A letter from ~A." from))
      ((telegram from cost) (format nil "A telegram from ~A, which cost ~D." from cost))
      ((grokking) "Mike has grokked it in fullness.")))
DESCRIBE-MESSAGE

* (mapcar #'describe-message (list (letter "Jill") *telegram* (grokking)))
("A letter from Jill." "A telegram from Ben, which cost 5."
 "Mike has grokked it in fullness.")

* (macroexpand-1 '(match message ((letter from) from)))
;; Error (SIMPLE-ERROR): This match on MESSAGE doesn't handle TELEGRAM, GROKKING.
```

Every way of storing a value goes through the same method: the constructor, `slot-value`, and `with-slots` in the last few forms.  A refused value never reaches the object, so the telegram still cost 3 when the 2 was added to it.  `field-error` is a subclass of the standard's `type-error`, so that code which already handles type errors will handle these, and it adds the name of the field, and of the variant that it belongs to.

`match` is Variorum's, and you haven't changed a line of it.  It asks whether a class is a `data-class`, and looks up its variants and fields, and a `kind-class` is a `data-class` that has them.  Metaclasses are classes, and inheritance works for them in the same way that it does for everything else: Quiddity is a Variorum that also checks its fields, written as one subclass and one method.

`define-kind` is a definer, a kind of macro that this book usually avoids, but an algebraic data type is a case where the style guide in Exercise 1.1.7 allows one, as in Exercise 2.6.15.  Most of the code above is there to generate the same constructors, readers and predicates that `define-data` does.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-14-history/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-21-16-sealed/">Next &raquo;</a><li>
</ul>
