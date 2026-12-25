<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-19-00-vector-lisps/">Vector Lisps</a></li>
  <li class="active">Environments</li>
</ol>

## Exercise 2.19.7

# Environments


An evaluator needs to know what each variable means: an *environment*, from Chapter 1.10, maps variable names to values.  Function calls make new bindings, which must disappear when the call returns, and must be visible to any function created inside the call, so an environment is a chain of *frames*, each holding the bindings made at one time, and pointing to the frame it extends, its *parent*.  Looking a variable up searches the innermost frame first, then its parent, and so on, out to the *global* frame, whose parent is `nil`.

In Vel, a frame is itself a vector of three elements: a vector of names, a vector of values in the same order, and the parent.  A function call's frame is made from the function's parameter vector and its argument vector, exactly as they are, without building anything.  The global frame's two vectors have fill pointers, from Chapter 1.7, so that new global definitions can be added to the end with `vector-push-extend`.

Add to the end of `vel.lisp`:

```lisp
(defun make-frame (names values parent)
  "Return an environment frame binding the symbols in the vector NAMES to the elements of the vector VALUES, inside the frame PARENT."
  (vector names values parent))

(defvar *global*
  (make-frame (make-array 0 :adjustable t :fill-pointer t)
              (make-array 0 :adjustable t :fill-pointer t)
              nil)
  "Vel's global environment.")

(defun lookup (symbol frame)
  "Return the value of SYMBOL in FRAME or the nearest of its parents that binds it; signal an error if none does."
  (loop for f = frame then (aref f 2)
        while f
        do (let ((index (position symbol (aref f 0))))
             (when index
               (return-from lookup (aref (aref f 1) index)))))
  (error "Vel: the variable ~S has no value." symbol))

(defun define-global (symbol value)
  "Give SYMBOL the VALUE in Vel's global environment, replacing any value it had; return SYMBOL."
  (let ((index (position symbol (aref *global* 0))))
    (if index
        (setf (aref (aref *global* 1) index) value)
        (progn (vector-push-extend symbol (aref *global* 0))
               (vector-push-extend value (aref *global* 1)))))
  symbol)
```

### In the REPL

```lisp
(load "vel.lisp")

(define-global 'minerva 'computer)

(define-global 'lazarus 2360)

(lookup 'lazarus *global*)

(defparameter *call* (make-frame #(lazarus age) (vector 'senior 23) *global*))

(list (lookup 'lazarus *call*) (lookup 'age *call*) (lookup 'minerva *call*))

(lookup 'lazarus *global*)

(define-global 'lazarus 2361)

(lookup 'lazarus *global*)

(lookup 'galahad *call*)
```

### What You Should See

```lisp
* (load "vel.lisp")
T

* (define-global 'minerva 'computer)
MINERVA

* (define-global 'lazarus 2360)
LAZARUS

* (lookup 'lazarus *global*)
2360

* (defparameter *call* (make-frame #(lazarus age) (vector 'senior 23) *global*))
*CALL*

* (list (lookup 'lazarus *call*) (lookup 'age *call*) (lookup 'minerva *call*))
(SENIOR 23 COMPUTER)

* (lookup 'lazarus *global*)
2360

* (define-global 'lazarus 2361)
LAZARUS

* (lookup 'lazarus *global*)
2361

* (lookup 'galahad *call*)
;; Error (SIMPLE-ERROR): Vel: the variable GALAHAD has no value.
```

The frame for a call binds `lazarus` to something else, which *shadows* the global binding inside that frame and nothing outside it, so the global value is still there afterwards, and `minerva`, which the call's frame doesn't bind, is found in the global frame, its parent.  Defining `lazarus` again replaced its value instead of adding a second binding, because `define-global` looks for the name first.  An unbound variable is an error, with Vel's name in it.

A frame of vectors is about as compact as an environment can be, and finding a name means scanning a short vector, which for the handful of parameters of a typical function is as fast as anything cleverer.  The global frame grows as definitions are added, and a scan of hundreds of names on every global reference would be slow; real Lisps keep global values in the symbols themselves, which is what Common Lisp's `symbol-value` does, and what Vel's compiler, later in the chapter, could do too.

<ul class="pager">
  <li class="previous"><a href="/book/2-19-06-indexes/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-19-08-eval/">Next &raquo;</a><li>
</ul>
