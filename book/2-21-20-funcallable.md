<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-21-00-mop/">The Metaobject Protocol</a></li>
  <li class="active">Funcallable Instances</li>
</ol>

## Extra Credit Exercise 2.21.20

# Funcallable Instances


A generic function is an object, with slots and a class, that can also be called as a function.  The MOP makes the same combination available to any class, through the metaclass `funcallable-standard-class`: an instance of a class of that metaclass is a *funcallable instance*, an object with slots that `funcall` and `apply` accept, calling whatever function has been installed in it with `set-funcallable-instance-function`.  Such classes inherit from `funcallable-standard-object`, as generic functions do.

They're the right tool when a function needs a state that other code can inspect and change: a memoized function whose cache can be examined, a counter, a function with documentation and statistics attached.  Here, Mike, the computer the Time Corps rescues, is a function that answers questions, and remembers how many it has answered.

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(defclass oracle (c2mop:funcallable-standard-object)
  ((answers :initarg :answers :reader answers :documentation "An alist of questions and their answers.")
   (asked :initform 0 :accessor asked :documentation "How many questions the oracle has answered."))
  (:metaclass c2mop:funcallable-standard-class)
  (:documentation "A function that answers questions from its alist, and counts them."))

(defmethod initialize-instance :after ((oracle oracle) &key)
  (c2mop:set-funcallable-instance-function
   oracle
   (lambda (question)
     (incf (asked oracle))
     (or (cdr (assoc question (answers oracle))) "Waiting is."))))

(defparameter *mike* (make-instance 'oracle :answers '((:tanstaafl . "There ain't no such thing as a free lunch.") (:oath . "Keep it."))))

(funcall *mike* :tanstaafl)

(mapcar *mike* '(:oath :earth))

(asked *mike*)

(functionp *mike*)

(list (typep *mike* 'function) (typep #'print-object 'c2mop:funcallable-standard-object))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (defclass oracle (c2mop:funcallable-standard-object)
    ((answers :initarg :answers :reader answers :documentation "An alist of questions and their answers.")
     (asked :initform 0 :accessor asked :documentation "How many questions the oracle has answered."))
    (:metaclass c2mop:funcallable-standard-class)
    (:documentation "A function that answers questions from its alist, and counts them."))
#<SB-MOP:FUNCALLABLE-STANDARD-CLASS ORACLE>

* (defmethod initialize-instance :after ((oracle oracle) &key)
    (c2mop:set-funcallable-instance-function
     oracle
     (lambda (question)
       (incf (asked oracle))
       (or (cdr (assoc question (answers oracle))) "Waiting is."))))
#<STANDARD-METHOD COMMON-LISP:INITIALIZE-INSTANCE :AFTER (ORACLE) {120B0BFD73}>

* (defparameter *mike* (make-instance 'oracle :answers '((:tanstaafl . "There ain't no such thing as a free lunch.") (:oath . "Keep it."))))
*MIKE*

* (funcall *mike* :tanstaafl)
"There ain't no such thing as a free lunch."

* (mapcar *mike* '(:oath :earth))
("Keep it." "Waiting is.")

* (asked *mike*)
3

* (functionp *mike*)
T

* (list (typep *mike* 'function) (typep #'print-object 'c2mop:funcallable-standard-object))
(T T)
```

The oracle answered as a function, through `funcall` and through `mapcar`, and as an object it kept count: three questions.  It's a function by `functionp`, and an object with slots by `typep`, and so is a generic function, such as `print-object`, which is where the idea came from.

The installed function closes over the oracle itself, so it can read and change the oracle's slots, which makes the object its own state.  Installing a new function later, with another call to `set-funcallable-instance-function`, changes what the object does when called, without changing its identity: every reference to it, anywhere, gets the new behaviour, which is how generic functions update themselves when methods are added.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-19-changing-classes/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-22-00-aspect-oriented/">Next &raquo;</a><li>
</ul>
