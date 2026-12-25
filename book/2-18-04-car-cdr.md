<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-18-00-vector-lisps/">Vector Lisps</a></li>
  <li class="active">CAR, CDR and Displaced Arrays</li>
</ol>

## Exercise 2.18.4

# CAR, CDR and Displaced Arrays


`car` is easy: the element at index 0.  `cdr` is the interesting one.  The rest of a vector, after its first element, could be a new vector with all the other elements copied into it, but then walking down a list of n elements with `cdr` would copy n - 1 elements, then n - 2, and so on, about n²/2 in all, and recursion down a list, the most common pattern in Lisp, would be quadratic.

A *displaced array*, from Exercise 1.7.8, is the way out: an array with no storage of its own, which refers to a range of another array's elements.  The `cdr` of a vector is a vector displaced to it, starting at index 1, which takes constant time and space, whatever the length.  It shares its elements with the original, so a change to one shows in the other, just as a list shares its tail with its `cdr`.

There's one catch.  The `cdr` of a `cdr` displaced to the first `cdr` would work, but each access would go through two levels of displacement, and after walking down a list of a thousand elements, through a thousand.  So `vel-cdr` asks `array-displacement` whether its argument is itself displaced, and if it is, displaces the new vector to the same underlying vector, one place further on.  Every `cdr`, however deep, is then one step from the real elements.

Add to the end of `vel.lisp`:

```lisp
(defun vel-null (list)
  "Return true if LIST, a Vel list, is empty."
  (zerop (length list)))

(defun vel-car (list)
  "Return the first element of LIST, a Vel list."
  (aref list 0))

(defun vel-cdr (list)
  "Return a Vel list of all but the first element of LIST, sharing its elements, without copying them."
  (multiple-value-bind (base offset) (array-displacement list)
    (if base
        (make-array (1- (length list)) :displaced-to base :displaced-index-offset (1+ offset))
        (make-array (1- (length list)) :displaced-to list :displaced-index-offset 1))))
```

### In the REPL

```lisp
(load "vel.lisp")

(defparameter *names* (vector 'lazarus 'minerva 'lapis 'lorelei))

(vel-car *names*)

(vel-cdr *names*)

(vel-cdr (vel-cdr (vel-cdr *names*)))

(array-displacement (vel-cdr (vel-cdr (vel-cdr *names*))))

(let ((rest (vel-cdr *names*)))
  (setf (aref rest 0) 'athene)
  *names*)

(vel-null (vel-cdr (vel-cdr (vel-cdr (vel-cdr *names*)))))

(vel-cdr #())
```

### What You Should See

```lisp
* (load "vel.lisp")
T

* (defparameter *names* (vector 'lazarus 'minerva 'lapis 'lorelei))
*NAMES*

* (vel-car *names*)
LAZARUS

* (vel-cdr *names*)
#(MINERVA LAPIS LORELEI)

* (vel-cdr (vel-cdr (vel-cdr *names*)))
#(LORELEI)

* (array-displacement (vel-cdr (vel-cdr (vel-cdr *names*))))
#(LAZARUS MINERVA LAPIS LORELEI)
3

* (let ((rest (vel-cdr *names*)))
    (setf (aref rest 0) 'athene)
    *names*)
#(LAZARUS ATHENE LAPIS LORELEI)

* (vel-null (vel-cdr (vel-cdr (vel-cdr (vel-cdr *names*)))))
T

* (vel-cdr #())
;; Error (TYPE-ERROR): The value -1 is not of type (OR LIST (UNSIGNED-BYTE 44))
```

The `cdr` of the four names is a vector of the last three, and the `cdr` of that, taken twice more, is a vector of the last one, displaced to the original vector at index 3, not to the intermediate vectors, which can be garbage collected.  Changing the first element of the `cdr` changed the second element of the original, because they're the same place.  The `cdr` of a one-element vector is empty, so `vel-null` is true.

The `cdr` of an empty vector is an error, because a displaced array can't have a negative length.  In Common Lisp, `(cdr nil)` is `nil`, a convenience that the standard makes part of the language; Vel could do the same, by checking for an empty vector first, but signalling an error catches more mistakes, and the chapter leaves it that way.

<ul class="pager">
  <li class="previous"><a href="/book/2-18-03-printing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-18-05-cons/">Next &raquo;</a><li>
</ul>
