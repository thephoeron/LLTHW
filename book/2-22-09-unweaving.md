<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-22-00-aspect-oriented/">Aspect-Oriented Programming</a></li>
  <li class="active">Unweaving</li>
</ol>

## Exercise 2.22.9

# Unweaving


An aspect that can be added at run time should be removable at run time, and since `weave` returns the methods it added, removing them is a loop over the list, calling `remove-method` on each, with its generic function, which a method knows, through `c2mop:method-generic-function`.  An aspect becomes an object, with its name, its pointcut, its advice and the methods it has woven, so that weaving and unweaving can be done by the aspect's name, and weaving the same aspect twice can be refused, since it would add a second copy of every method, or rather replace the first, silently.

A method with the same generic function, qualifiers and specializers as an existing one replaces it, which is how `defmethod` redefines a method.  So weaving a logging aspect and then a timing aspect, both `:around` methods on crewmen, would leave only the second: aspects that share a join point must differ in qualifier or specializer, a limit of weaving with methods that Exercise 2.22.20 returns to.

Add to the end of `aspects.lisp`:

```lisp
(defclass aspect ()
  ((name :initarg :name :reader aspect-name :documentation "The aspect's name.")
   (pointcut :initarg :pointcut :reader aspect-pointcut :documentation "The pointcut choosing the aspect's join points.")
   (kind :initarg :kind :reader aspect-kind :documentation "The kind of advice: :BEFORE, :AFTER or :AROUND.")
   (advice :initarg :advice :reader aspect-advice :documentation "The advice function.")
   (class-name :initarg :class-name :reader aspect-class-name :documentation "The class the advice is specialized on.")
   (methods :initform '() :accessor aspect-methods :documentation "The methods the aspect has woven, if it's woven."))
  (:documentation "An aspect: advice, and the pointcut that says where it applies."))

(defmethod print-object ((aspect aspect) stream)
  (print-unreadable-object (aspect stream :type t)
    (format stream "~A, ~:[unwoven~;woven at ~:*~D join point~:P~]"
            (aspect-name aspect) (and (aspect-methods aspect) (length (aspect-methods aspect))))))

(defun weave-aspect (aspect &optional (package *package*))
  "Weave ASPECT into the generic functions of PACKAGE its pointcut chooses, unless it's woven already; return ASPECT."
  (when (aspect-methods aspect)
    (error "The aspect ~A is already woven." (aspect-name aspect)))
  (setf (aspect-methods aspect)
        (weave (aspect-pointcut aspect) package (aspect-kind aspect) (aspect-advice aspect) (aspect-class-name aspect)))
  aspect)

(defun unweave-aspect (aspect)
  "Remove every method ASPECT has woven; return ASPECT."
  (dolist (method (aspect-methods aspect))
    (remove-method (c2mop:method-generic-function method) method))
  (setf (aspect-methods aspect) '())
  aspect)
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "drill.lisp")

(load "aspects.lisp")

(defvar *log* '()
  "Every order given, newest first.")

(defparameter *logging*
  (make-instance 'aspect :name "logging" :kind :after :class-name 'crewman
                         :pointcut (named 'advance 'take-cover 'fire)
                         :advice (lambda (name arguments) (declare (ignore arguments)) (push name *log*))))

(weave-aspect *logging*)

(defparameter *babcock* (make-instance 'crewman :name "Babcock"))

(advance *babcock* 10)

(weave-aspect *logging*)

(unweave-aspect *logging*)

(advance *babcock* 10)

(list *log* (length (c2mop:generic-function-methods #'advance)))

(weave-aspect *logging*)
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

* (defparameter *logging*
    (make-instance 'aspect :name "logging" :kind :after :class-name 'crewman
                           :pointcut (named 'advance 'take-cover 'fire)
                           :advice (lambda (name arguments) (declare (ignore arguments)) (push name *log*))))
*LOGGING*

* (weave-aspect *logging*)
#<ASPECT logging, woven at 3 join points>

* (defparameter *babcock* (make-instance 'crewman :name "Babcock"))
*BABCOCK*

* (advance *babcock* 10)
"Babcock advances 10 metres."

* (weave-aspect *logging*)
;; Error (SIMPLE-ERROR): The aspect logging is already woven.

* (unweave-aspect *logging*)
#<ASPECT logging, unwoven>

* (advance *babcock* 10)
"Babcock advances 10 metres."

* (list *log* (length (c2mop:generic-function-methods #'advance)))
((ADVANCE) 1)

* (weave-aspect *logging*)
#<ASPECT logging, woven at 3 join points>
```

Woven, the aspect logged Babcock's advance, and refused to be woven a second time.  Unwoven, it removed its three methods, so the next advance wasn't logged, and `advance` is back to its one primary method.  Woven again, it's back at three join points: an aspect can be switched on and off as often as needed, in a running program.

The aspect prints its state, woven or not, and at how many join points, which is the first thing to want to know when a program behaves as if advice were there, or weren't.  Development environments for aspect-oriented languages show it in the editor, beside each advised method; in Lisp, the MOP can answer the question at the REPL, for any generic function, by looking at its methods.

<ul class="pager">
  <li class="previous"><a href="/book/2-22-08-weaving/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-22-10-method-combinations/">Next &raquo;</a><li>
</ul>
