<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-22-00-aspect-oriented/">Aspect-Oriented Programming</a></li>
  <li class="active">Weaving</li>
</ol>

## Exercise 2.22.8

# Weaving


*Weaving* applies an aspect's advice at every join point its pointcut chooses.  AspectJ weaves when it compiles, rewriting the program's bytecode; Lisp can weave while the program runs, by adding methods.  For each chosen generic function, `weave` builds a method with the advice's qualifier, `:before`, `:after` or `:around`, specialized on the aspect's class in its first parameter and on `t` in the rest, whose body calls the advice with the generic function's name and the list of arguments, and for around advice, a function that calls the next method.  `ensure-method` from Chapter 2.21 compiles and adds it.

The method's parameters are copied from the generic function's lambda list, so the new method is *congruent* with it, as every method must be; the weaving here handles only required parameters, which covers the drill, and a fuller version would copy optional and keyword parameters too.  `weave` returns the methods it added, so that they can be removed again.

Add to the end of `aspects.lisp`:

```lisp
(defun advice-method (function kind advice class-name)
  "Add to FUNCTION a method with the qualifier KIND, specialized on CLASS-NAME in its first parameter,
whose body calls ADVICE with FUNCTION's name, the list of arguments and, for :AROUND advice, a
function that calls the next method; return the method."
  (let ((parameters (c2mop:generic-function-lambda-list function))
        (name (c2mop:generic-function-name function)))
    (when (intersection parameters lambda-list-keywords)
      (error "~S has optional or keyword parameters, which weaving doesn't handle." name))
    (c2mop:ensure-method function
                         (if (eq kind :around)
                             `(lambda ,parameters
                                (funcall ,advice ',name (list ,@parameters) (lambda () (call-next-method))))
                             `(lambda ,parameters
                                (funcall ,advice ',name (list ,@parameters))))
                         :qualifiers (list kind)
                         :specializers (cons (find-class class-name)
                                             (mapcar (constantly (find-class t)) (rest parameters))))))

(defun weave (pointcut package kind advice class-name)
  "Add ADVICE, as a method with the qualifier KIND specialized on CLASS-NAME, to every generic function in PACKAGE that POINTCUT chooses; return the list of methods added."
  (mapcar (lambda (function) (advice-method function kind advice class-name))
          (join-points pointcut package)))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "drill.lisp")

(load "aspects.lisp")

(defvar *log* '()
  "Every order given, newest first.")

(defun log-order (name arguments)
  "Advice: log an order, by its generic function's NAME and its ARGUMENTS."
  (push (cons name (mapcar (lambda (argument) (if (typep argument 'trooper) (name argument) argument)) arguments))
        *log*))

(defparameter *woven*
  (weave (named 'advance 'take-cover 'fire) *package* :after #'log-order 'trooper))

*woven*

(defparameter *flores* (make-instance 'trooper :name "Flores"))

(list (advance *flores* 30) (fire *flores* "the bugs") (take-cover *flores*))

(reverse *log*)

(defgeneric dig-in (trooper)
  (:documentation "Order TROOPER to dig a foxhole."))

(defmethod dig-in ((trooper trooper))
  (format nil "~A digs in." (name trooper)))

(dig-in *flores*)

(length *log*)
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "drill.lisp")
T

* (load "aspects.lisp")
T

* (defvar *log* '()
    "Every order given, newest first.")
*LOG*

* (defun log-order (name arguments)
    "Advice: log an order, by its generic function's NAME and its ARGUMENTS."
    (push (cons name (mapcar (lambda (argument) (if (typep argument 'trooper) (name argument) argument)) arguments))
          *log*))
LOG-ORDER

* (defparameter *woven*
    (weave (named 'advance 'take-cover 'fire) *package* :after #'log-order 'trooper))
*WOVEN*

* *woven*
(#<STANDARD-METHOD ADVANCE :AFTER (TROOPER T) {12017F1B73}>
 #<STANDARD-METHOD FIRE :AFTER (TROOPER T) {12017F6923}>
 #<STANDARD-METHOD TAKE-COVER :AFTER (TROOPER) {1201869F63}>)

* (defparameter *flores* (make-instance 'trooper :name "Flores"))
*FLORES*

* (list (advance *flores* 30) (fire *flores* "the bugs") (take-cover *flores*))
("Flores advances 30 metres." "Flores fires at the bugs." "Flores takes cover.")

* (reverse *log*)
((ADVANCE "Flores" 30) (FIRE "Flores" "the bugs") (TAKE-COVER "Flores"))

* (defgeneric dig-in (trooper)
    (:documentation "Order TROOPER to dig a foxhole."))
#<STANDARD-GENERIC-FUNCTION DIG-IN (0)>

* (defmethod dig-in ((trooper trooper))
    (format nil "~A digs in." (name trooper)))
#<STANDARD-METHOD DIG-IN (TROOPER) {1201BD1F83}>

* (dig-in *flores*)
"Flores digs in."

* (length *log*)
3
```

One call to `weave` added three `:after` methods, one to each order the pointcut named, and every order Flores was given was logged, with her name instead of the object, since the advice turned troopers into names.  Nothing in `drill.lisp` changed, and the advice is written once, as `log-order`.

`dig-in`, defined after the weaving, wasn't logged: weaving applies to the join points that exist when it runs.  AspectJ, which weaves at compile time, has the same property for code compiled without the aspect.  An aspect that must cover future functions has to be woven again after they're defined, or woven by a hook that runs when generic functions are created, which the MOP makes possible, by specializing `ensure-generic-function-using-class`, and which is a step further than this chapter goes.

<ul class="pager">
  <li class="previous"><a href="/book/2-22-07-finding/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-22-09-unweaving/">Next &raquo;</a><li>
</ul>
