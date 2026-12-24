<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-05-00-clos/">CLOS Object-Oriented Programming</a></li>
  <li class="active">CALL-NEXT-METHOD</li>
</ol>

## Exercise 2.5.12

# CALL-NEXT-METHOD


When several methods apply, only the most specific runs, but it can call the next one with `call-next-method`.  Called with no arguments, it passes on the arguments the method received; called with arguments, it passes those instead, and they have to select the same methods.  `next-method-p` tells you whether there's a next method to call.  Together, they let a subclass extend its superclass's behaviour instead of replacing it.

### In the REPL

```lisp
(defclass person ()
  ((name :initarg :name :reader name :documentation "What the person is called."))
  (:documentation "Someone in one of Alec's worlds."))

(defclass minister (person)
  ((church :initarg :church :reader church :documentation "The church served."))
  (:documentation "A person who serves a church."))

(defclass bishop (minister) () (:documentation "A minister who oversees others."))

(defgeneric credentials (who)
  (:documentation "Return a list of WHO's credentials, most important first."))

(defmethod credentials ((who person))
  (list (name who)))

(defmethod credentials ((who minister))
  (append (call-next-method) (list (format nil "of ~A" (church who)))))

(defmethod credentials ((who bishop))
  (cons "Bishop" (call-next-method)))

(credentials (make-instance 'bishop :name "Alec" :church "the Churches of God"))

(credentials (make-instance 'person :name "Margrethe"))

(defgeneric title (who)
  (:documentation "Return WHO's title, or a default."))

(defmethod title ((who minister))
  (if (next-method-p) (call-next-method) "Reverend"))

(title (make-instance 'minister :name "Alec"))
```

### What You Should See

```lisp
* (defclass person ()
    ((name :initarg :name :reader name :documentation "What the person is called."))
    (:documentation "Someone in one of Alec's worlds."))
#<STANDARD-CLASS PERSON>

* (defclass minister (person)
    ((church :initarg :church :reader church :documentation "The church served."))
    (:documentation "A person who serves a church."))
#<STANDARD-CLASS MINISTER>

* (defclass bishop (minister) () (:documentation "A minister who oversees others."))
#<STANDARD-CLASS BISHOP>

* (defgeneric credentials (who)
    (:documentation "Return a list of WHO's credentials, most important first."))
#<STANDARD-GENERIC-FUNCTION CREDENTIALS (0)>

* (defmethod credentials ((who person))
    (list (name who)))
#<STANDARD-METHOD CREDENTIALS (PERSON) {1201595773}>

* (defmethod credentials ((who minister))
    (append (call-next-method) (list (format nil "of ~A" (church who)))))
#<STANDARD-METHOD CREDENTIALS (MINISTER) {120166FD03}>

* (defmethod credentials ((who bishop))
    (cons "Bishop" (call-next-method)))
#<STANDARD-METHOD CREDENTIALS (BISHOP) {1201712033}>

* (credentials (make-instance 'bishop :name "Alec" :church "the Churches of God"))
("Bishop" "Alec" "of the Churches of God")

* (credentials (make-instance 'person :name "Margrethe"))
("Margrethe")

* (defgeneric title (who)
    (:documentation "Return WHO's title, or a default."))
#<STANDARD-GENERIC-FUNCTION TITLE (0)>

* (defmethod title ((who minister))
    (if (next-method-p) (call-next-method) "Reverend"))
#<STANDARD-METHOD TITLE (MINISTER) {1201802DB3}>

* (title (make-instance 'minister :name "Alec"))
"Reverend"
```

The bishop's method runs first, because it's the most specific.  It calls the next method, the minister's, which calls the person's, and each one adds its part to what the next one returned: the person's method gives the name, the minister's adds the church, and the bishop's puts its title in front.  Each class only writes what's new about it, and the chain of `call-next-method` assembles the whole.

`title` has only one method, so `next-method-p` returns false inside it, and the method falls back on its own default.  Calling `call-next-method` with no next method would signal an error through `no-next-method`, which is the check `next-method-p` lets you make first.

Calling the next method is a choice, not an obligation: a method that doesn't call it replaces the less specific behaviour entirely, and one that does extends it.  The next exercise shows a way to extend behaviour that doesn't depend on every method remembering to call the next one.

<ul class="pager">
  <li class="previous"><a href="/book/2-05-11-multiple-dispatch/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-05-13-method-combination/">Next &raquo;</a><li>
</ul>
