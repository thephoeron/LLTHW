<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-21-00-mop/">The Metaobject Protocol</a></li>
  <li class="active">Methods without DEFMETHOD</li>
</ol>

## Exercise 2.21.9

# Methods without DEFMETHOD


Methods can be made at run time too.  The MOP's own way, `make-method-lambda` and `add-method`, is notoriously fiddly, because a method's function takes its arguments in an implementation-specific form, so closer-mop provides `ensure-method`, which takes a generic function, a `lambda` expression for the method's body, and its specializers and qualifiers, and adds the method, as `defmethod` would.  A generic function can be made at run time with `ensure-generic-function`, standard Common Lisp, given its name and lambda list.

Together they let a program define behaviour from data.  Here, the household's chores are a table of who does what, and each row becomes a method, specialized on the class of the person who does it.

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(defclass person () ((name :initarg :name :reader name)) (:documentation "Anyone."))

(defclass medic (person) () (:documentation "Looks after patients."))

(defclass captain (person) () (:documentation "Looks after clients."))

(defclass writer (person) () (:documentation "Looks after the bills."))

(ensure-generic-function 'chore :lambda-list '(person))

(defparameter *chores*
  '((medic "checks on Richard") (captain "answers the mail") (writer "dictates a story"))
  "Each class of person in the household, and their chore.")

(dolist (row *chores*)
  (destructuring-bind (class-name chore) row
    (c2mop:ensure-method #'chore
                         `(lambda (person) (format nil "~A ~A." (name person) ,chore))
                         :specializers (list (find-class class-name)))))

(length (c2mop:generic-function-methods #'chore))

(chore (make-instance 'medic :name "Bill"))

(chore (make-instance 'writer :name "Lazarus"))

(c2mop:ensure-method #'chore
                     '(lambda (person) (format t "~&(~A sighs)~%" (name person)))
                     :qualifiers '(:before)
                     :specializers (list (find-class 'writer)))

(chore (make-instance 'writer :name "Lazarus"))

(chore (make-instance 'person :name "Zeb"))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (defclass person () ((name :initarg :name :reader name)) (:documentation "Anyone."))
#<STANDARD-CLASS PERSON>

* (defclass medic (person) () (:documentation "Looks after patients."))
#<STANDARD-CLASS MEDIC>

* (defclass captain (person) () (:documentation "Looks after clients."))
#<STANDARD-CLASS CAPTAIN>

* (defclass writer (person) () (:documentation "Looks after the bills."))
#<STANDARD-CLASS WRITER>

* (ensure-generic-function 'chore :lambda-list '(person))
#<STANDARD-GENERIC-FUNCTION CHORE (0)>

* (defparameter *chores*
    '((medic "checks on Richard") (captain "answers the mail") (writer "dictates a story"))
    "Each class of person in the household, and their chore.")
*CHORES*

* (dolist (row *chores*)
    (destructuring-bind (class-name chore) row
      (c2mop:ensure-method #'chore
                           `(lambda (person) (format nil "~A ~A." (name person) ,chore))
                           :specializers (list (find-class class-name)))))
NIL

* (length (c2mop:generic-function-methods #'chore))
3

* (chore (make-instance 'medic :name "Bill"))
"Bill checks on Richard."

* (chore (make-instance 'writer :name "Lazarus"))
"Lazarus dictates a story."

* (c2mop:ensure-method #'chore
                       '(lambda (person) (format t "~&(~A sighs)~%" (name person)))
                       :qualifiers '(:before)
                       :specializers (list (find-class 'writer)))
#<STANDARD-METHOD CHORE :BEFORE (WRITER) {120D89F333}>

* (chore (make-instance 'writer :name "Lazarus"))
(Lazarus sighs)
"Lazarus dictates a story."

* (chore (make-instance 'person :name "Zeb"))
;; Error (ERROR): There is no applicable method for the generic function #<STANDARD-GENERIC-FUNCTION COMMON-LISP-USER::CHORE (4)> when called with arguments (#<PERSON {120DA48F23}>). See also: The ANSI Standard, Section 7.6.6
```

Three methods were made from the table, one per row, and each person's chore comes from the method for their class.  A fourth, a `:before` method for writers, ran before the primary one, as a `defmethod` would have.  Zeb, a plain person, has no applicable method, and calling the generic function on him signals `no-applicable-method`'s error.

The body of each method was built with backquote, putting the chore's text into the `lambda` expression as a constant, which `ensure-method` then compiles.  That's code generation at run time, and it works because the MOP's functions take code as data, the same way `eval` and `compile` do.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-08-ensure-class/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-21-10-metaclasses/">Next &raquo;</a><li>
</ul>
