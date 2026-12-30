<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-05-00-clos/">CLOS Object-Oriented Programming</a></li>
  <li class="active">Methods</li>
</ol>

## Exercise 2.5.10

# Methods


A method's specializers decide when it applies.  A parameter written as `(name class)` matches arguments of that class or any subclass; a plain parameter matches anything, as if specialized on `t`; and `(name (eql object))` matches one particular object, compared with `eql`.  Classes can be your own, struct types, or built-in classes like `integer`, `string`, `list` and `symbol`.

When several methods apply, CLOS sorts them by specificity: a method specialized on a subclass is more specific than one on its superclass, and an `eql` specializer is more specific than any class.  The most specific method runs.

### In the REPL

```lisp
(defstruct coin
  "A coin of some world's currency."
  (value 1))

(defgeneric worth (thing)
  (:documentation "Return how much THING is worth, in cents."))

(defmethod worth ((thing t)) 0)

(defmethod worth ((thing number)) thing)

(defmethod worth ((thing integer)) (* thing 100))

(defmethod worth ((thing coin)) (coin-value thing))

(defmethod worth ((thing (eql :dime))) 10)

(defmethod worth ((thing list)) (reduce #'+ (mapcar #'worth thing)))

(mapcar #'worth (list 3 2.5 (make-coin :value 25) :dime :button '(1 :dime "string")))
```

### What You Should See

```lisp
* (defstruct coin
    "A coin of some world's currency."
    (value 1))
COIN

* (defgeneric worth (thing)
    (:documentation "Return how much THING is worth, in cents."))
#<STANDARD-GENERIC-FUNCTION WORTH (0)>

* (defmethod worth ((thing t)) 0)
#<STANDARD-METHOD WORTH (T) {1200FC3603}>

* (defmethod worth ((thing number)) thing)
#<STANDARD-METHOD WORTH (NUMBER) {1201014AD3}>

* (defmethod worth ((thing integer)) (* thing 100))
#<STANDARD-METHOD WORTH (INTEGER) {120105D1C3}>

* (defmethod worth ((thing coin)) (coin-value thing))
#<STANDARD-METHOD WORTH (COIN) {120109B5B3}>

* (defmethod worth ((thing (eql :dime))) 10)
#<STANDARD-METHOD WORTH ((EQL :DIME)) {12011007C3}>

* (defmethod worth ((thing list)) (reduce #'+ (mapcar #'worth thing)))
#<STANDARD-METHOD WORTH (LIST) {1201159A03}>

* (mapcar #'worth (list 3 2.5 (make-coin :value 25) :dime :button '(1 :dime "string")))
(300 2.5 25 10 0 110)
```

Each element finds its most specific method.  The integer 3 matches both `number` and `integer`, and `integer` is more specific, so it's worth 300 cents; `2.5` is a number but not an integer, so it's worth 2.5.  The coin is a struct, and dispatch works on struct types exactly as on classes.  The keyword `:dime` matches its `eql` method, and `:button`, another symbol, falls through to the method on `t`.

The list method calls `worth` on each element, so the last list is worth 100 for the integer 1, 10 for the dime, and 0 for the string, whose only applicable method is the one on `t`.  That's the pattern for recursive data in CLOS: one method for the container, and one for each kind of thing inside it, chosen by dispatch instead of by a `typecase`.

An `eql` specializer is evaluated once, when the method is defined, which is why `(eql :dime)` names an object, not an expression to evaluate on each call.  It's how you write methods for one special value, and it's what Exercise 2.5.9 used to give a method to `pay` itself.

<ul class="pager">
  <li class="previous"><a href="/book/2-05-09-defgeneric/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-05-11-multiple-dispatch/">Next &raquo;</a><li>
</ul>
