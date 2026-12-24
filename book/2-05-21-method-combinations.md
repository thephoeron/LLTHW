<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-05-00-clos/">CLOS Object-Oriented Programming</a></li>
  <li class="active">Other Method Combinations</li>
</ol>

## Extra Credit Exercise 2.5.21

# Other Method Combinations


Standard method combination, from Exercise 2.5.13, runs one primary method, and wraps it with the others.  Sometimes you want something else: every applicable method's result, combined.  CLOS has nine built-in method combinations for that, named after the operators that combine the results: `+`, `and`, `or`, `list`, `append`, `nconc`, `max`, `min` and `progn`.  A generic function chooses one with the `:method-combination` option of `defgeneric`, and each of its primary methods is then qualified with the combination's name.

When the built-in ones aren't enough, the short form of `define-method-combination` makes a new one from any operator.

### In the REPL

```lisp
(defclass pack () () (:documentation "What every traveller carries."))

(defclass bible-mixin () () (:documentation "A pack with a Bible in it."))

(defclass cash-mixin () () (:documentation "A pack with money in it."))

(defclass alecs-pack (bible-mixin cash-mixin pack) ()
  (:documentation "Alec's pack, as he arrives in a new world."))

(defgeneric weight (thing)
  (:method-combination +)
  (:documentation "Return the weight of THING, adding up a part from every class."))

(defmethod weight + ((thing pack)) 2)

(defmethod weight + ((thing bible-mixin)) 1)

(defmethod weight + ((thing cash-mixin)) 1/10)

(weight (make-instance 'alecs-pack))

(weight (make-instance 'pack))

(defgeneric contents (thing)
  (:method-combination append :most-specific-last)
  (:documentation "Return the things in THING, from every class."))

(defmethod contents append ((thing pack)) '(clothes))

(defmethod contents append ((thing bible-mixin)) '(bible))

(defmethod contents append ((thing cash-mixin)) '(wallet))

(contents (make-instance 'alecs-pack))

(define-method-combination strings :operator concatenate-strings)

(defun concatenate-strings (&rest strings)
  "Return STRINGS joined, with a space between each."
  (format nil "~{~A~^ ~}" strings))

(defgeneric label (thing)
  (:method-combination strings)
  (:documentation "Return a label for THING, built from every class."))

(defmethod label strings ((thing pack)) "pack")

(defmethod label strings ((thing bible-mixin)) "holy")

(defmethod label strings ((thing cash-mixin)) "heavy")

(label (make-instance 'alecs-pack))
```

### What You Should See

```lisp
* (defclass pack () () (:documentation "What every traveller carries."))
#<STANDARD-CLASS PACK>

* (defclass bible-mixin () () (:documentation "A pack with a Bible in it."))
#<STANDARD-CLASS BIBLE-MIXIN>

* (defclass cash-mixin () () (:documentation "A pack with money in it."))
#<STANDARD-CLASS CASH-MIXIN>

* (defclass alecs-pack (bible-mixin cash-mixin pack) ()
    (:documentation "Alec's pack, as he arrives in a new world."))
#<STANDARD-CLASS ALECS-PACK>

* (defgeneric weight (thing)
    (:method-combination +)
    (:documentation "Return the weight of THING, adding up a part from every class."))
#<STANDARD-GENERIC-FUNCTION WEIGHT (0)>

* (defmethod weight + ((thing pack)) 2)
#<STANDARD-METHOD WEIGHT + (PACK) {1204214C73}>

* (defmethod weight + ((thing bible-mixin)) 1)
#<STANDARD-METHOD WEIGHT + (BIBLE-MIXIN) {1204259F93}>

* (defmethod weight + ((thing cash-mixin)) 1/10)
#<STANDARD-METHOD WEIGHT + (CASH-MIXIN) {120425F223}>

* (weight (make-instance 'alecs-pack))
31/10

* (weight (make-instance 'pack))
2

* (defgeneric contents (thing)
    (:method-combination append :most-specific-last)
    (:documentation "Return the things in THING, from every class."))
#<STANDARD-GENERIC-FUNCTION CONTENTS (0)>

* (defmethod contents append ((thing pack)) '(clothes))
#<STANDARD-METHOD CONTENTS APPEND (PACK) {120431F4F3}>

* (defmethod contents append ((thing bible-mixin)) '(bible))
#<STANDARD-METHOD CONTENTS APPEND (BIBLE-MIXIN) {1204364873}>

* (defmethod contents append ((thing cash-mixin)) '(wallet))
#<STANDARD-METHOD CONTENTS APPEND (CASH-MIXIN) {12043A9AE3}>

* (contents (make-instance 'alecs-pack))
(CLOTHES WALLET BIBLE)

* (define-method-combination strings :operator concatenate-strings)
STRINGS

* (defun concatenate-strings (&rest strings)
    "Return STRINGS joined, with a space between each."
    (format nil "~{~A~^ ~}" strings))
CONCATENATE-STRINGS

* (defgeneric label (thing)
    (:method-combination strings)
    (:documentation "Return a label for THING, built from every class."))
#<STANDARD-GENERIC-FUNCTION LABEL (0)>

* (defmethod label strings ((thing pack)) "pack")
#<STANDARD-METHOD LABEL STRINGS (PACK) {12044F9543}>

* (defmethod label strings ((thing bible-mixin)) "holy")
#<STANDARD-METHOD LABEL STRINGS (BIBLE-MIXIN) {12044FE763}>

* (defmethod label strings ((thing cash-mixin)) "heavy")
#<STANDARD-METHOD LABEL STRINGS (CASH-MIXIN) {1204553A63}>

* (label (make-instance 'alecs-pack))
"holy heavy pack"
```

`weight` adds up a method from each class Alec's pack inherits from, two for the pack, one for the Bible and a tenth for the cash, so its weight is 31/10, and a plain pack weighs 2.  Each mixin contributes its own part, and no method has to know about the others, which is the mixin style from Exercise 2.5.8 carried into behaviour.

`contents` appends every method's list.  By default, combinations call the most specific method first; `:most-specific-last`, given after the combination's name, reverses that, so the pack's clothes come first and the mixins' items after, in reverse order of the class precedence list.

`strings` is a new combination, made by the short form of `define-method-combination` from an ordinary function that joins its arguments.  The function is defined after the combination, which is fine, because it's only called when `label` is.  Method combination is one of the places where CLOS is most different from other object systems: instead of one method winning, all of them can take part, in a way the generic function's author chooses.  The long form of `define-method-combination`, which can arrange methods in any order you like, belongs to the Metaobject Protocol of Chapter 2.21.

<ul class="pager">
  <li class="previous"><a href="/book/2-05-20-double-dispatch/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-06-00-extended-types/">Next &raquo;</a><li>
</ul>
