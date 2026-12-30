<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-22-00-aspect-oriented/">Aspect-Oriented Programming</a></li>
  <li class="active">Contracts as a Method Combination</li>
</ol>

## Exercise 2.22.11

# Contracts as a Method Combination


*Design by contract*, from Bertrand Meyer's Eiffel, attaches *preconditions* to a function, which must hold when it's called, and *postconditions*, which must hold when it returns: a promise each side makes the other.  They're a cross-cutting concern of a particular kind, written beside the function but run around it, and the long form of `define-method-combination` can build them into the object system, as two new qualifiers: `:require` methods, which must all return true before the primary methods run, and `:ensure` methods, which must all return true after.

The long form divides the applicable methods into named groups by their qualifiers, and its body is a Lisp form that builds the effective method, as code, from them: `call-method` calls a method, given the list of methods `call-next-method` should call next, and `make-method` turns a form into a method, so it can stand in such a list.  `:around` methods still wrap everything, as in the standard combination, which the body arranges itself, since the long form starts from nothing.

Create `contracts.lisp`:

```lisp
;;;; contracts.lisp --- design by contract, as a method combination

(define-condition contract-broken (error)
  ((method :initarg :method :reader broken-method :documentation "The :REQUIRE or :ENSURE method that returned false."))
  (:report (lambda (condition stream)
             (format stream "The contract ~S was broken." (broken-method condition))))
  (:documentation "Signalled when a :REQUIRE or :ENSURE method returns false."))

(define-method-combination contract ()
  ((arounds (:around))
   (requires (:require))
   (primaries () :required t)
   (ensures (:ensure)))
  "Run every :REQUIRE method, signalling CONTRACT-BROKEN if one returns false, then the primary
methods, most specific first, then every :ENSURE method, likewise, returning the primary methods'
value; :AROUND methods wrap it all, as in the standard method combination."
  (flet ((checks (methods)
           (mapcar (lambda (method)
                     `(unless (call-method ,method)
                        (error 'contract-broken :method ',method)))
                   methods)))
    (let ((body `(progn ,@(checks requires)
                        (multiple-value-prog1 (call-method ,(first primaries) ,(rest primaries))
                          ,@(checks ensures)))))
      (if arounds
          `(call-method ,(first arounds) (,@(rest arounds) (make-method ,body)))
          body))))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "drill.lisp")

(load "contracts.lisp")

(defgeneric spend-rounds (crewman rounds)
  (:method-combination contract)
  (:documentation "Have CREWMAN fire ROUNDS rounds, and return how many are left."))

(defmethod spend-rounds ((crewman crewman) rounds)
  (decf (ammunition crewman) rounds))

(defmethod spend-rounds :require ((crewman crewman) rounds)
  (and (integerp rounds) (plusp rounds)))

(defmethod spend-rounds :require ((crewman crewman) rounds)
  (<= rounds (ammunition crewman)))

(defmethod spend-rounds :ensure ((crewman crewman) rounds)
  (declare (ignore rounds))
  (not (minusp (ammunition crewman))))

(defparameter *steve* (make-instance 'crewman :name "Steve" :ammunition 10))

(spend-rounds *steve* 4)

(spend-rounds *steve* 20)

(ammunition *steve*)

(length (c2mop:generic-function-methods #'spend-rounds))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "drill.lisp")
T

* (load "contracts.lisp")
T

* (defgeneric spend-rounds (crewman rounds)
    (:method-combination contract)
    (:documentation "Have CREWMAN fire ROUNDS rounds, and return how many are left."))
#<STANDARD-GENERIC-FUNCTION SPEND-ROUNDS (0)>

* (defmethod spend-rounds ((crewman crewman) rounds)
    (decf (ammunition crewman) rounds))
#<STANDARD-METHOD SPEND-ROUNDS (CREWMAN T) {120324F123}>

* (defmethod spend-rounds :require ((crewman crewman) rounds)
    (and (integerp rounds) (plusp rounds)))
#<STANDARD-METHOD SPEND-ROUNDS :REQUIRE (CREWMAN T) {12032CA7D3}>

* (defmethod spend-rounds :require ((crewman crewman) rounds)
    (<= rounds (ammunition crewman)))
#<STANDARD-METHOD SPEND-ROUNDS :REQUIRE (CREWMAN T) {12033306D3}>

* (defmethod spend-rounds :ensure ((crewman crewman) rounds)
    (declare (ignore rounds))
    (not (minusp (ammunition crewman))))
#<STANDARD-METHOD SPEND-ROUNDS :ENSURE (CREWMAN T) {1203336933}>

* (defparameter *steve* (make-instance 'crewman :name "Steve" :ammunition 10))
*STEVE*

* (spend-rounds *steve* 4)
6

* (spend-rounds *steve* 20)
;; Error (ERROR): The contract #<STANDARD-METHOD COMMON-LISP-USER::SPEND-ROUNDS :REQUIRE (CREWMAN T) {12033306D3}> was broken.

* (ammunition *steve*)
6

* (length (c2mop:generic-function-methods #'spend-rounds))
3
```

Spending four rounds met the precondition and left six.  Spending twenty didn't: the precondition failed, the contract error named the method that refused, and Steve's ammunition was untouched, since the primary method never ran.  But only three methods are on the generic function, not four: the second `:require` method replaced the first, since both had the same qualifier and specializers, so the check that the number of rounds is a positive integer is gone.

That's a real trap of the design, not of this example: methods are identified by qualifiers and specializers, so a class can have only one `:require` method per generic function, and two conditions must go in one method, joined with `and`.  Contract systems in other languages let a function have any number of conditions; here, the method combination would need another way to tell them apart, such as a second qualifier, a name, so that a method is qualified `:require positive`, which the long form's qualifier patterns can match, with `(:require *)`.

<ul class="pager">
  <li class="previous"><a href="/book/2-22-10-method-combinations/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-22-12-mixins/">Next &raquo;</a><li>
</ul>
