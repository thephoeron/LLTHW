<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-22-00-aspect-oriented/">Aspect-Oriented Programming</a></li>
  <li class="active">Method Combinations</li>
</ol>

## Exercise 2.22.10

# Method Combinations


The standard method combination decides how `:before`, `:after`, `:around` and primary methods are combined, and it isn't the only one.  Common Lisp has nine more built in, named after operators: `+`, `and`, `or`, `list`, `append`, `nconc`, `max`, `min` and `progn`.  Under each, every applicable primary method runs, most specific first, and their values are combined with the operator: `+` adds them, `and` stops at the first false one, `list` collects them all.  Each method is qualified with the combination's name, and `:around` methods still wrap the lot.

`define-method-combination` defines new ones.  Its *short form* names an operator, and makes a combination like the built-in ones: `(define-method-combination strictest :operator min)`.  A combination built this way is an aspect of a different kind: it decides how every class's contribution to a generic function is combined, so that each class adds its part, and none has to know about the others.  Here, every kind of trooper adds to the weight of kit they carry, and the strictest of several rules decides how far they may advance.

### In the REPL

```lisp
(load "drill.lisp")

(defclass corporal (trooper) () (:documentation "A trooper who leads a section."))

(defclass radio-operator (trooper) () (:documentation "A trooper who carries the radio."))

(defclass section-radio-corporal (corporal radio-operator) () (:documentation "Both."))

(defgeneric kit-weight (trooper)
  (:method-combination +)
  (:documentation "Return how many kilograms of kit TROOPER carries: every class's share, added up."))

(defmethod kit-weight + ((trooper trooper)) 30)

(defmethod kit-weight + ((trooper corporal)) 2)

(defmethod kit-weight + ((trooper radio-operator)) 12)

(mapcar #'kit-weight (list (make-instance 'trooper :name "Rico") (make-instance 'corporal :name "Ace")
                           (make-instance 'section-radio-corporal :name "Dizzy")))

(define-method-combination strictest :operator min)

(defgeneric advance-limit (trooper)
  (:method-combination strictest)
  (:documentation "Return how many metres TROOPER may advance at once: the strictest of every class's limit."))

(defmethod advance-limit strictest ((trooper trooper)) 100)

(defmethod advance-limit strictest ((trooper radio-operator)) 40)

(defmethod advance-limit strictest ((trooper corporal)) 80)

(mapcar #'advance-limit (list (make-instance 'corporal :name "Ace") (make-instance 'section-radio-corporal :name "Dizzy")))

(defgeneric checks (trooper)
  (:method-combination list :most-specific-last)
  (:documentation "Return the list of every class's check of TROOPER, least specific first."))

(defmethod checks list ((trooper trooper)) :weapon)

(defmethod checks list ((trooper radio-operator)) :radio)

(checks (make-instance 'section-radio-corporal :name "Dizzy"))
```

### What You Should See

```lisp
* (load "drill.lisp")
T

* (defclass corporal (trooper) () (:documentation "A trooper who leads a section."))
#<STANDARD-CLASS CORPORAL>

* (defclass radio-operator (trooper) () (:documentation "A trooper who carries the radio."))
#<STANDARD-CLASS RADIO-OPERATOR>

* (defclass section-radio-corporal (corporal radio-operator) () (:documentation "Both."))
#<STANDARD-CLASS SECTION-RADIO-CORPORAL>

* (defgeneric kit-weight (trooper)
    (:method-combination +)
    (:documentation "Return how many kilograms of kit TROOPER carries: every class's share, added up."))
#<STANDARD-GENERIC-FUNCTION KIT-WEIGHT (0)>

* (defmethod kit-weight + ((trooper trooper)) 30)
#<STANDARD-METHOD KIT-WEIGHT + (TROOPER) {1202A299C3}>

* (defmethod kit-weight + ((trooper corporal)) 2)
#<STANDARD-METHOD KIT-WEIGHT + (CORPORAL) {1202A2EC73}>

* (defmethod kit-weight + ((trooper radio-operator)) 12)
#<STANDARD-METHOD KIT-WEIGHT + (RADIO-OPERATOR) {1202A84013}>

* (mapcar #'kit-weight (list (make-instance 'trooper :name "Rico") (make-instance 'corporal :name "Ace")
                             (make-instance 'section-radio-corporal :name "Dizzy")))
(30 32 44)

* (define-method-combination strictest :operator min)
STRICTEST

* (defgeneric advance-limit (trooper)
    (:method-combination strictest)
    (:documentation "Return how many metres TROOPER may advance at once: the strictest of every class's limit."))
#<STANDARD-GENERIC-FUNCTION ADVANCE-LIMIT (0)>

* (defmethod advance-limit strictest ((trooper trooper)) 100)
#<STANDARD-METHOD ADVANCE-LIMIT STRICTEST (TROOPER) {1202BD7DA3}>

* (defmethod advance-limit strictest ((trooper radio-operator)) 40)
#<STANDARD-METHOD ADVANCE-LIMIT STRICTEST (RADIO-OPERATOR) {1202C152A3}>

* (defmethod advance-limit strictest ((trooper corporal)) 80)
#<STANDARD-METHOD ADVANCE-LIMIT STRICTEST (CORPORAL) {1202C5A4C3}>

* (mapcar #'advance-limit (list (make-instance 'corporal :name "Ace") (make-instance 'section-radio-corporal :name "Dizzy")))
(80 40)

* (defgeneric checks (trooper)
    (:method-combination list :most-specific-last)
    (:documentation "Return the list of every class's check of TROOPER, least specific first."))
#<STANDARD-GENERIC-FUNCTION CHECKS (0)>

* (defmethod checks list ((trooper trooper)) :weapon)
#<STANDARD-METHOD CHECKS LIST (TROOPER) {1202D2E603}>

* (defmethod checks list ((trooper radio-operator)) :radio)
#<STANDARD-METHOD CHECKS LIST (RADIO-OPERATOR) {1202D73883}>

* (checks (make-instance 'section-radio-corporal :name "Dizzy"))
(:WEAPON :RADIO)
```

A trooper carries 30 kilograms, a corporal 2 more, and Dizzy, who is a corporal and a radio operator, carries all three shares, 44, without any method adding up the others.  The `strictest` combination took the smallest of the applicable limits, 80 for Ace and 40 for Dizzy, the radio operator's.  The `list` combination, given `:most-specific-last`, which every operator combination accepts, collected the checks in the order of least specific first.

The short form is enough whenever the combination is "apply every method, combine their values with one operator".  When it isn't, when some methods must run before others, or only under conditions, or with values passed between them, the long form, in the next exercise, says exactly how the effective method is built.

<ul class="pager">
  <li class="previous"><a href="/book/2-22-09-unweaving/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-22-11-contracts/">Next &raquo;</a><li>
</ul>
