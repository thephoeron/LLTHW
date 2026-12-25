<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-06-00-extended-types/">Extended Types</a></li>
  <li class="active">Operator Overloading</li>
</ol>

## Exercise 2.6.13

# Operator Overloading


In many languages, you can teach `+` to add your own types, which is called *operator overloading*.  In Common Lisp, `+` is an ordinary function, not a generic one, so you can't add methods to it, and redefining it is forbidden by the package lock on `common-lisp`.  The standard arithmetic was kept out of CLOS on purpose, so that the compiler can turn `(+ a b)` on two fixnums into a single machine instruction.

What you can do is write a generic function of your own, with a method for each combination of types, and use it wherever your types appear.  Multiple dispatch, from Exercise 2.5.11, makes this neater than in single-dispatch languages: the method for a number and a vector is chosen by both arguments.

### In the REPL

```lisp
(defclass vec2 ()
  ((x :initarg :x :reader x :documentation "The first coordinate.")
   (y :initarg :y :reader y :documentation "The second coordinate."))
  (:documentation "A vector in two dimensions."))

(defun vec2 (x y)
  "Return a new VEC2 with coordinates X and Y."
  (make-instance 'vec2 :x x :y y))

(defmethod print-object ((v vec2) stream)
  (format stream "#<VEC2 ~A ~A>" (x v) (y v)))

(defgeneric plus (a b)
  (:documentation "Return the sum of A and B, for numbers and VEC2s."))

(defmethod plus ((a number) (b number)) (+ a b))

(defmethod plus ((a vec2) (b vec2)) (vec2 (+ (x a) (x b)) (+ (y a) (y b))))

(defmethod plus ((a number) (b vec2)) (vec2 (+ a (x b)) (+ a (y b))))

(defmethod plus ((a vec2) (b number)) (plus b a))

(list (plus 2 3) (plus (vec2 1 2) (vec2 10 20)) (plus 5 (vec2 1 2)) (plus (vec2 1 2) 5))

(reduce #'plus (list (vec2 1 1) (vec2 2 2) 10))

(defun + (&rest numbers) numbers)
```

### What You Should See

```lisp
* (defclass vec2 ()
    ((x :initarg :x :reader x :documentation "The first coordinate.")
     (y :initarg :y :reader y :documentation "The second coordinate."))
    (:documentation "A vector in two dimensions."))
#<STANDARD-CLASS VEC2>

* (defun vec2 (x y)
    "Return a new VEC2 with coordinates X and Y."
    (make-instance 'vec2 :x x :y y))
VEC2

* (defmethod print-object ((v vec2) stream)
    (format stream "#<VEC2 ~A ~A>" (x v) (y v)))
#<STANDARD-METHOD COMMON-LISP:PRINT-OBJECT (VEC2 T) {120CF88FB3}>

* (defgeneric plus (a b)
    (:documentation "Return the sum of A and B, for numbers and VEC2s."))
#<STANDARD-GENERIC-FUNCTION PLUS (0)>

* (defmethod plus ((a number) (b number)) (+ a b))
#<STANDARD-METHOD PLUS (NUMBER NUMBER) {120CFE4AB3}>

* (defmethod plus ((a vec2) (b vec2)) (vec2 (+ (x a) (x b)) (+ (y a) (y b))))
#<STANDARD-METHOD PLUS (VEC2 VEC2) {120D02AF83}>

* (defmethod plus ((a number) (b vec2)) (vec2 (+ a (x b)) (+ a (y b))))
#<STANDARD-METHOD PLUS (NUMBER VEC2) {120D0A99F3}>

* (defmethod plus ((a vec2) (b number)) (plus b a))
#<STANDARD-METHOD PLUS (VEC2 NUMBER) {120D0AFD63}>

* (list (plus 2 3) (plus (vec2 1 2) (vec2 10 20)) (plus 5 (vec2 1 2)) (plus (vec2 1 2) 5))
(5 #<VEC2 11 22> #<VEC2 6 7> #<VEC2 6 7>)

* (reduce #'plus (list (vec2 1 1) (vec2 2 2) 10))
#<VEC2 13 13>

* (defun + (&rest numbers) numbers)
;; Error (PACKAGE-ERROR): Lock on package COMMON-LISP violated
```

`plus` adds numbers with `+`, vectors coordinate by coordinate, and a number to a vector in either order, with the last method handing off to the one before it, so that the logic is written once.  `reduce` folds `plus` over a mixed list, from Exercise 2.4.10, and each step finds the right method by both its arguments.

The last form tries to redefine `+`, and SBCL refuses: the `common-lisp` package is locked, and changing the definition of one of its functions is undefined behaviour by the Standard anyway (CLHS 11.1.2.1.2).  Shadowing `+` in a package of your own is the other way, and some libraries do it for vector maths, at the cost of every arithmetic call in that package going through a generic function.

Defining a function and a class both named `vec2` is fine: classes and functions are in separate namespaces, as Chapter 1.12 showed, and naming the constructor after the class is a common style.  The next exercise starts on Variorum, the chapter's language, where every variant of a type gets a constructor named after it in just this way.

<ul class="pager">
  <li class="previous"><a href="/book/2-06-12-classes-as-types/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-06-14-adts/">Next &raquo;</a><li>
</ul>
