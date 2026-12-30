<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-24-00-compiler/">The Compiler</a></li>
  <li class="active">Even Less Consing</li>
</ol>

## Exercise 2.24.7

# Even Less Consing


A *specialized array* holds only one kind of element, and stores it in the form that kind needs, not as a general Lisp object.  An array of `double-float`, made with `:element-type 'double-float`, stores each float as its sixty-four raw bits, unboxed, in the array itself, so putting a float into it conses nothing, provided the compiler knows, where the float is computed, that it's a float, and can keep it in a register on the way to the array.  Telling the compiler that is the job of declarations, which the next three exercises take in turn; this one uses the two it needs, one saying that the state is an array of four floats, and one asking the compiler to optimize for speed.  The type gets a name, `state-vector`, with `deftype`, which names a combination of existing types.  And the function that steps the state is declared `inline`, as Exercise 1.20.6 did with `twice`, so that the compiler copies its body into the loop that calls it: an unboxed float, kept in a register, has to be boxed to be passed as an argument to a function the compiler can't see into, and the loop would box its time step on every call.  Exercise 2.24.14 comes back to inlining.

Which element types an implementation specializes on is up to it: `upgraded-array-element-type` says what an array made for a given element type will really hold.  Every implementation specializes on characters and bits, and most on floats and on integers of common sizes.

The other way to avoid consing is to allocate where the garbage collector never has to look.  A `dynamic-extent` declaration promises the compiler that an object made for a variable won't be used after the variable's scope is left, which lets it allocate the object on the stack, where leaving the scope frees it.  The standard allows the compiler to ignore the declaration, and SBCL honours it for lists, `&rest` lists and arrays, among others.  Breaking the promise, by returning the object or storing it somewhere that lasts, has undefined consequences, which is the price of the optimization.

Create `vectors.lisp`:

```lisp
;;;; vectors.lisp --- the simulator's state in a specialized array

(deftype state-vector ()
  "A state: a simple array of four double-floats, position and velocity across and up."
  '(simple-array double-float (4)))

(declaim (inline step-vector!))

(defun step-vector! (state dt)
  "Change STATE, a state vector, to the state that follows it after DT seconds, and return it."
  (declare (type state-vector state)
           (type double-float dt)
           (optimize speed))
  (let ((gravity *gravity*))
    (declare (type double-float gravity))
    (setf (aref state 0) (+ (aref state 0) (* (aref state 2) dt))
          (aref state 1) (+ (aref state 1) (* (aref state 3) dt))
          (aref state 3) (- (aref state 3) (* gravity dt))))
  state)

(defun range-vector (speed angle &optional (dt 0.01d0))
  "Return how far across a load thrown at SPEED and ANGLE lands, stepping a state vector allocated
on the stack."
  (let ((state (make-array 4 :element-type 'double-float :initial-element 0d0)))
    (declare (type state-vector state)
             (dynamic-extent state))
    (destructuring-bind (x y vx vy) (launch speed angle)
      (setf (aref state 0) (float x 1d0)
            (aref state 1) (float y 1d0)
            (aref state 2) (float vx 1d0)
            (aref state 3) (float vy 1d0)))
    (loop until (minusp (aref state 1))
          do (step-vector! state (float dt 1d0)))
    (aref state 0)))

(defun total (&rest loads)
  "Return the sum of LOADS, with the list of them allocated on the stack."
  (declare (dynamic-extent loads))
  (reduce #'+ loads))
```

### In the REPL

```lisp
(load "catapult.lisp")

(load "bench.lisp")

(load "lighter.lisp")

(load "vectors.lisp")

(upgraded-array-element-type 'double-float)

(upgraded-array-element-type '(integer 0 10))

(upgraded-array-element-type 'symbol)

(defparameter *state* (make-array 4 :element-type 'double-float :initial-contents '(0d0 0d0 70.7d0 70.7d0)))

(bytes-per-call (lambda () (step-vector! *state* 0.01d0)))

(list (range! 100 45) (range-vector 100 45))

(multiple-value-list (measure (lambda () (dotimes (i 10) (best-angle 100 #'range!)))))

(multiple-value-list (measure (lambda () (dotimes (i 10) (best-angle 100 #'range-vector)))))

(bytes-per-call (lambda () (total 1 2 3 4 5)))
```

### What You Should See

```lisp
* (load "catapult.lisp")
T

* (load "bench.lisp")
T

* (load "lighter.lisp")
T

* (load "vectors.lisp")
T

* (upgraded-array-element-type 'double-float)
DOUBLE-FLOAT

* (upgraded-array-element-type '(integer 0 10))
(UNSIGNED-BYTE 4)

* (upgraded-array-element-type 'symbol)
T

* (defparameter *state* (make-array 4 :element-type 'double-float :initial-contents '(0d0 0d0 70.7d0 70.7d0)))
*STATE*

* (bytes-per-call (lambda () (step-vector! *state* 0.01d0)))
0

* (list (range! 100 45) (range-vector 100 45))
(6173.749306540294d0 6173.749306540294d0)

* (multiple-value-list (measure (lambda () (dotimes (i 10) (best-angle 100 #'range!)))))
(0.391999d0 0.392001d0 673328429)

* (multiple-value-list (measure (lambda () (dotimes (i 10) (best-angle 100 #'range-vector)))))
(0.024d0 0.028d0 137536)

* (bytes-per-call (lambda () (total 1 2 3 4 5)))
0
```

An array of `double-float` really holds double-floats, an array of small integers holds them packed in four bits each, and an array of symbols holds anything, `t`, since symbols are general objects.  Stepping a state vector consed nothing at all: the floats went from the array into registers, through the arithmetic, and back into the array without ever being boxed.

The range agreed with `range!` to the last digit, and ten searches consed only a few hundred bytes per flight, the list `launch` makes, its boxed floats, and the float each range returns, since a float returned from a function to an unknown caller has to be boxed.  It ran more than ten times as fast as the version with lists, for a change to one function's data and a few declarations.  Leaving out the declaration of `state` in `range-vector` would have cost a box for every step anyway, in the test `(minusp (aref state 1))`, since without it the compiler wouldn't know what kind of array it was reading, and `aref` on an unknown array returns a general object, which means a boxed float.  `total`, with its `&rest` list on the stack, consed nothing either.

The declarations did most of the work, and they're the subject of the next exercises: what they promise, what happens when the promise is broken, and how the compiler uses what it's told.

<ul class="pager">
  <li class="previous"><a href="/book/2-24-06-less-consing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-24-08-static-typing/">Next &raquo;</a><li>
</ul>
