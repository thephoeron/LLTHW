<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-05-00-clos/">CLOS Object-Oriented Programming</a></li>
  <li class="active">Checking Prototypes</li>
</ol>

## Exercise 2.5.18

# Checking Prototypes


The `prototype` macro sees all of an object's definitions at once, so it can check them before the object exists.  Two mistakes are easy to make and easy to catch: defining the same slot or method twice, where the second would silently replace the first, and using a slot with `@` that the object doesn't have.  The second can only be checked when the object has no parent, because a parent is an expression, evaluated at run time, and the macro can't know what slots it will have.

Add to the end of `prototype.lisp`:

```lisp
(defun slot-references (form)
  "Return the slot names used with @ anywhere in FORM."
  (cond ((atom form) '())
        ((and (eq (first form) '@) (symbolp (second form))) (list (second form)))
        (t (loop for part in form append (slot-references part)))))

(defun check-prototype (parent definitions)
  "Signal an error if DEFINITIONS name a slot or method twice, or, when PARENT
is NIL, use a slot with @ that they don't define."
  (let ((slots (loop for definition in definitions
                     unless (eq (first definition) :method)
                       collect (first definition)))
        (methods (loop for definition in definitions
                       when (eq (first definition) :method)
                         collect (second definition))))
    (dolist (names (list slots methods))
      (loop for (name . rest) on names
            when (member name rest)
              do (error "The prototype defines ~S twice." name)))
    (when (null parent)
      (dolist (definition definitions)
        (when (eq (first definition) :method)
          (dolist (name (slot-references (cdddr definition)))
            (unless (member name slots)
              (error "The method ~S uses the slot ~S, which the prototype doesn't have."
                     (second definition) name))))))))
```

Replace `prototype` in `prototype.lisp` with:

```lisp
(defmacro prototype (parent &body definitions)
  "Check DEFINITIONS, and return a new object that inherits from PARENT, with
slots defined by (name value) and methods by (:method name lambda-list
body...).  Inside a method, SELF is the object that received the message,
and (@ name) is its slot."
  (check-prototype parent definitions)
  (let ((object (gensym "OBJECT")))
    `(let ((,object (make-proto ,parent)))
       ,@(loop for definition in definitions
               collect (if (eq (first definition) :method)
                           (destructuring-bind (name lambda-list &body body)
                               (rest definition)
                             `(setf (gethash ',name (proto-methods ,object))
                                    (lambda (self ,@lambda-list)
                                      (declare (ignorable self))
                                      (macrolet ((@ (name) `(slot-of self ',name)))
                                        ,@body))))
                           `(setf (slot-of ,object ',(first definition))
                                  ,(second definition))))
       ,object)))
```

### In the REPL

```lisp
(load "prototype.lisp")

(macroexpand-1 '(prototype nil
                  (name "Alec")
                  (name "Alex")))

(macroexpand-1 '(prototype nil
                  (name "Alec")
                  (:method introduce () (format nil "~A, aged ~A" (@ name) (@ age)))))

(macroexpand-1 '(prototype *person*
                  (:method introduce () (format nil "~A, aged ~A" (@ name) (@ age)))))

(defparameter *counter*
  (prototype nil
    (count 0)
    (:method tick () (incf (@ count)))))

(list (send *counter* 'tick) (send *counter* 'tick) (send *counter* 'count))
```

### What You Should See

```lisp
* (load "prototype.lisp")
T

* (macroexpand-1 '(prototype nil
                    (name "Alec")
                    (name "Alex")))
;; Error (SIMPLE-ERROR): The prototype defines NAME twice.

* (macroexpand-1 '(prototype nil
                    (name "Alec")
                    (:method introduce () (format nil "~A, aged ~A" (@ name) (@ age)))))
;; Error (SIMPLE-ERROR): The method INTRODUCE uses the slot AGE, which the prototype doesn't have.

* (macroexpand-1 '(prototype *person*
                    (:method introduce () (format nil "~A, aged ~A" (@ name) (@ age)))))
(LET ((#:OBJECT765 (MAKE-PROTO *PERSON*)))
  (SETF (GETHASH 'INTRODUCE (PROTO-METHODS #:OBJECT765))
          (LAMBDA (SELF)
            (DECLARE (IGNORABLE SELF))
            (MACROLET ((@ (NAME)
                         `(SLOT-OF SELF ',NAME)))
              (FORMAT NIL "~A, aged ~A" (@ NAME) (@ AGE)))))
  #:OBJECT765)
T

* (defparameter *counter*
    (prototype nil
      (count 0)
      (:method tick () (incf (@ count)))))
*COUNTER*

* (list (send *counter* 'tick) (send *counter* 'tick) (send *counter* 'count))
(1 2 2)
```

The first two prototypes are refused while they're being expanded, with errors that name the slot and say what's wrong.  The third passes, though it uses the same `age` slot, because it has a parent, and the parent might have an `age`; if it doesn't, the error comes from `slot-of` when `introduce` runs.

That's the honest limit of checking a prototype language like Changeling: since inheritance is decided at run time, by whatever object the parent expression returns, most of what CLOS checks when it compiles a method, which classes have which slots and accessors, can't be known in advance.  Classes give the compiler a fixed description of an object to check against; prototypes give you an object to change instead.

The counter shows the macro and `@` working together with `incf`: `(@ count)` expands into a call to `slot-of`, which has a `setf` function, so every modify macro from Exercise 2.2.2 works on it, and the counter keeps its state in its own slot.

<ul class="pager">
  <li class="previous"><a href="/book/2-05-17-prototypes/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-05-19-costs/">Next &raquo;</a><li>
</ul>
