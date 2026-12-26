<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-19-00-vector-lisps/">Vector Lisps</a></li>
  <li class="active">Functions</li>
</ol>

## Exercise 2.19.9

# Functions


A Vel function is a *closure*, from Chapter 1.10, kept here as an instance of a class: a list of parameters, a body of forms, and the environment it was made in.  `lambda` makes one, without evaluating anything: `(lambda (x y) (+ x y))` keeps `(x y)` as the parameters, `((+ x y))` as the body, and the current frame.  Applying a closure makes a new frame binding its parameters to the arguments, whose parent is the closure's own frame, not the caller's, and evaluates the body in it.  That's *lexical scope*: a function sees the variables around the place it was written.

Vel's frames take a vector of names and a vector of values, and a closure has its parameters as a vector already, from the reader, and its arguments arrive as a vector from `vel-eval`, so the new frame is made from the two vectors exactly as they are.  Calls with the wrong number of arguments are checked, since a frame with more names than values would fail in a confusing way later.

Add to the end of `vel.lisp`:

```lisp
(defclass closure ()
  ((parameters :initarg :parameters :reader closure-parameters
               :documentation "The Vel list of the function's parameters.")
   (body :initarg :body :reader closure-body
         :documentation "The Vel list of the forms of the function's body.")
   (frame :initarg :frame :reader closure-frame
          :documentation "The environment the function was made in."))
  (:documentation "A Vel function: its parameters, its body forms, and the frame it was made in."))

(defun make-closure (parameters body frame)
  "Return a Vel closure with PARAMETERS, BODY and FRAME."
  (make-instance 'closure :parameters parameters :body body :frame frame))

(defun closure-p (object)
  "Return true if OBJECT is a Vel closure."
  (typep object 'closure))

(setf (gethash 'lambda *special-forms*)
      (lambda (form frame)
        (make-closure (vel-nth 1 form) (vel-slice form 2) frame)))
```

Replace `vel-apply` in `vel.lisp` with:

```lisp
(defun vel-apply (function arguments)
  "Apply FUNCTION, a Vel closure or a Lisp function, to the elements of the Vel list ARGUMENTS."
  (if (closure-p function)
      (let ((parameters (closure-parameters function)))
        (unless (= (vel-length parameters) (vel-length arguments))
          (error "Vel: a function of ~D argument~:P was given ~D." (vel-length parameters) (vel-length arguments)))
        (vel-eval-body (closure-body function)
                       (make-frame parameters arguments (closure-frame function))))
      (apply function (coerce arguments 'list))))
```

### In the REPL

```lisp
(load "vel.lisp")

(define-global '+ #'+)

(define-global '* #'*)

(defun run (string)
  "Read STRING as Vel, evaluate it in the global environment, and return the value printed as Vel."
  (vel-print-to-string (vel-eval (vel-read-from-string string) *global*)))

(run "((lambda (x) (* x x)) 12)")

(run "((lambda (x y) (+ x y)) 2 3)")

(run "(((lambda (n) (lambda (x) (+ x n))) 10) 5)")

(run "((lambda (f) (f (f 3))) (lambda (x) (* x 2)))")

(closure-p (vel-eval (vel-read-from-string "(lambda (x) x)") *global*))

(run "((lambda (x y) x) 1)")
```

### What You Should See

```lisp
* (load "vel.lisp")
T

* (define-global '+ #'+)
+

* (define-global '* #'*)
*

* (defun run (string)
    "Read STRING as Vel, evaluate it in the global environment, and return the value printed as Vel."
    (vel-print-to-string (vel-eval (vel-read-from-string string) *global*)))
RUN

* (run "((lambda (x) (* x x)) 12)")
"144"

* (run "((lambda (x y) (+ x y)) 2 3)")
"5"

* (run "(((lambda (n) (lambda (x) (+ x n))) 10) 5)")
"15"

* (run "((lambda (f) (f (f 3))) (lambda (x) (* x 2)))")
"12"

* (closure-p (vel-eval (vel-read-from-string "(lambda (x) x)") *global*))
T

* (run "((lambda (x y) x) 1)")
;; Error (SIMPLE-ERROR): Vel: a function of 2 arguments was given 1.
```

The third example is a function that makes functions: calling it with 10 returns a closure that remembers `n` is 10, from the frame of the call that made it, and calling that closure with 5 gives 15, long after the call that bound `n` has returned.  The fourth passes a function as an argument, and applies it twice.  These are the things that make closures closures, and they work in Vel as in Common Lisp, because the frame chain does the same job as Common Lisp's lexical environments.

A function called with too few arguments signals Vel's error, with both counts.  A closure prints as an unreadable object, `#<CLOSURE ...>`, if printed at all, because the printer doesn't know how to print it as Vel, which is the honest answer: a function isn't code, it's the result of evaluating code.

<ul class="pager">
  <li class="previous"><a href="/book/2-19-08-eval/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-19-10-definitions/">Next &raquo;</a><li>
</ul>
