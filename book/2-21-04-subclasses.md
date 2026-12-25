<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-21-00-mop/">The Metaobject Protocol</a></li>
  <li class="active">Subclasses</li>
</ol>

## Exercise 2.21.4

# Subclasses


Classes remember their subclasses too: `c2mop:class-direct-subclasses` returns the classes defined with this one as a direct superclass.  CLOS keeps the list so it can update subclasses when a class is redefined, and a program can use it to walk a hierarchy downwards, to list every kind of thing a class covers.  The list grows as classes are defined, so it describes the program as it is now, not as it was written: a class defined later in the session appears when it's defined.

The walk here prints the hierarchy as an indented tree, and visits a class reached by two paths, as in a diamond, only once.

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(defclass person () () (:documentation "Anyone at all."))

(defclass human (person) () (:documentation "A person born of human parents."))

(defclass martian-raised (person) () (:documentation "A person raised by the Old Ones on Mars."))

(defclass man-from-mars (human martian-raised) () (:documentation "A human raised on Mars."))

(defclass fair-witness (human) () (:documentation "A human trained to report only what is observed."))

(defclass journalist (human) () (:documentation "A human who reports the news."))

(c2mop:class-direct-subclasses (find-class 'person))

(defun print-hierarchy (class &optional (depth 0) (seen (make-hash-table)))
  "Print CLASS and its subclasses as an indented tree, showing a class reached again by another path only by name, with a mark."
  (format t "~&~vT~(~A~)~:[~; (again)~]~%" (* 2 depth) (class-name class) (gethash class seen))
  (unless (gethash class seen)
    (setf (gethash class seen) t)
    (dolist (subclass (sort (copy-list (c2mop:class-direct-subclasses class)) #'string< :key #'class-name))
      (print-hierarchy subclass (1+ depth) seen))))

(print-hierarchy (find-class 'person))

(length (c2mop:class-direct-subclasses (find-class 'standard-object)))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (defclass person () () (:documentation "Anyone at all."))
#<STANDARD-CLASS PERSON>

* (defclass human (person) () (:documentation "A person born of human parents."))
#<STANDARD-CLASS HUMAN>

* (defclass martian-raised (person) () (:documentation "A person raised by the Old Ones on Mars."))
#<STANDARD-CLASS MARTIAN-RAISED>

* (defclass man-from-mars (human martian-raised) () (:documentation "A human raised on Mars."))
#<STANDARD-CLASS MAN-FROM-MARS>

* (defclass fair-witness (human) () (:documentation "A human trained to report only what is observed."))
#<STANDARD-CLASS FAIR-WITNESS>

* (defclass journalist (human) () (:documentation "A human who reports the news."))
#<STANDARD-CLASS JOURNALIST>

* (c2mop:class-direct-subclasses (find-class 'person))
(#<STANDARD-CLASS MARTIAN-RAISED> #<STANDARD-CLASS HUMAN>)

* (defun print-hierarchy (class &optional (depth 0) (seen (make-hash-table)))
    "Print CLASS and its subclasses as an indented tree, showing a class reached again by another path only by name, with a mark."
    (format t "~&~vT~(~A~)~:[~; (again)~]~%" (* 2 depth) (class-name class) (gethash class seen))
    (unless (gethash class seen)
      (setf (gethash class seen) t)
      (dolist (subclass (sort (copy-list (c2mop:class-direct-subclasses class)) #'string< :key #'class-name))
        (print-hierarchy subclass (1+ depth) seen))))
PRINT-HIERARCHY

* (print-hierarchy (find-class 'person))
 person
  human
    fair-witness
    journalist
    man-from-mars
  martian-raised
    man-from-mars (again)
NIL

* (length (c2mop:class-direct-subclasses (find-class 'standard-object)))
54
```

`person`'s direct subclasses are the two defined on it, and the tree shows the rest below them: Mike's class under `human`, and again under `martian-raised`, marked, since it's the same class reached a second way.  The subclasses are sorted by name for printing, because the order CLOS keeps them in isn't specified.

`standard-object` has a great many direct subclasses: every class with no superclass of its own given, in the whole image, including the ones Quicklisp, ASDF and closer-mop defined.  The count depends on what's loaded, which is why the walk starts from `person`.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-03-superclasses/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-21-05-slots/">Next &raquo;</a><li>
</ul>
