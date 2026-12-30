<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-05-00-clos/">CLOS Object-Oriented Programming</a></li>
  <li class="active">Generic Functions</li>
</ol>

## Exercise 2.5.9

# Generic Functions


`defmethod` creates a generic function if there isn't one, but it's better to define it yourself with `defgeneric`, which gives it a lambda list and documentation, and makes the interface explicit before any method exists.  The generic function's lambda list sets a rule for all its methods: they must be *congruent* with it, with the same number of required and optional parameters, and the same use of `&rest` or `&key`.  A method can add keyword parameters, if the generic function has `&key`.

When a generic function is called with arguments that no method applies to, it calls another generic function, `no-applicable-method`, whose default method signals an error.  You can add a method to it for your own generic function, to give it a default.

### In the REPL

```lisp
(defgeneric pay (worker hours &key bonus)
  (:documentation "Return what WORKER earns for HOURS of work, plus BONUS."))

(defclass dishwasher ()
  ((wage :initarg :wage :initform 1 :reader wage :documentation "Pay for an hour."))
  (:documentation "Someone who washes dishes for a wage."))

(defmethod pay ((worker dishwasher) hours &key (bonus 0))
  (+ (* (wage worker) hours) bonus))

(pay (make-instance 'dishwasher :wage 2) 8)

(pay (make-instance 'dishwasher) 8 :bonus 5)

(defmethod pay ((worker string) hours)
  0)

(pay "Margrethe" 8)

(defmethod no-applicable-method ((function (eql #'pay)) &rest arguments)
  (declare (ignore arguments))
  :unpaid)

(pay "Margrethe" 8)

(documentation 'pay 'function)
```

### What You Should See

```lisp
* (defgeneric pay (worker hours &key bonus)
    (:documentation "Return what WORKER earns for HOURS of work, plus BONUS."))
#<STANDARD-GENERIC-FUNCTION PAY (0)>

* (defclass dishwasher ()
    ((wage :initarg :wage :initform 1 :reader wage :documentation "Pay for an hour."))
    (:documentation "Someone who washes dishes for a wage."))
#<STANDARD-CLASS DISHWASHER>

* (defmethod pay ((worker dishwasher) hours &key (bonus 0))
    (+ (* (wage worker) hours) bonus))
#<STANDARD-METHOD PAY (DISHWASHER T) {120D7E1D63}>

* (pay (make-instance 'dishwasher :wage 2) 8)
16

* (pay (make-instance 'dishwasher) 8 :bonus 5)
13

* (defmethod pay ((worker string) hours)
    0)
;; Error (PROGRAM-ERROR): attempt to add the method #<STANDARD-METHOD (#<BUILT-IN-CLASS COMMON-LISP:STRING> #<SB-PCL:SYSTEM-CLASS COMMON-LISP:T>) {120DAA94F3}> to the generic function #<STANDARD-GENERIC-FUNCTION COMMON-LISP-USER::PAY (1)>; but the method and generic function differ in whether they accept &REST or &KEY arguments.

* (pay "Margrethe" 8)
;; Error (ERROR): There is no applicable method for the generic function #<STANDARD-GENERIC-FUNCTION COMMON-LISP-USER::PAY (1)> when called with arguments ("Margrethe" 8). See also: The ANSI Standard, Section 7.6.6

* (defmethod no-applicable-method ((function (eql #'pay)) &rest arguments)
    (declare (ignore arguments))
    :unpaid)
#<STANDARD-METHOD COMMON-LISP:NO-APPLICABLE-METHOD ((EQL
                                                     #<STANDARD-GENERIC-FUNCTION PAY (1)>)) {120DAEA2F3}>

* (pay "Margrethe" 8)
:UNPAID

* (documentation 'pay 'function)
"Return what WORKER earns for HOURS of work, plus BONUS."
```

The method on `dishwasher` matches the generic function's lambda list, with two required parameters and `&key`, and supplies its own default for `bonus`.  The method on `string` leaves out the `&key` entirely, so it isn't congruent, and SBCL refuses to add it, with an error that explains the rule.  The first call on a string then finds no applicable method and signals an error.

The method on `no-applicable-method` is specialized with `eql` on the generic function object itself, so it applies only to `pay`, and every call that nothing else handles returns `:unpaid` instead of an error.  It's a blunt tool, since it hides calls that are really mistakes, and it's usually better to write a method on `t`, the class of everything, which is the most general specializer there is.  `documentation` returns the text from `defgeneric`, which is where the description of an interface belongs.

<ul class="pager">
  <li class="previous"><a href="/book/2-05-08-multiple-inheritance/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-05-10-methods/">Next &raquo;</a><li>
</ul>
