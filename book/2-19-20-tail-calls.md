<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-19-00-vector-lisps/">Vector Lisps</a></li>
  <li class="active">Proper Tail Calls</li>
</ol>

## Extra Credit Exercise 2.19.20

# Proper Tail Calls


Vel has no loops, so every repetition is recursion, and the evaluator recurses in Common Lisp for every Vel call: a Vel function that calls itself a million times uses a million levels of Common Lisp's stack, several frames each, and runs out long before then.  But a call in *tail position*, the last thing a function does, such as the recursive call in a function that counts down, has nothing left to do after it returns, so its caller's state is no longer needed.  An evaluator with *proper tail calls* reuses it: instead of calling itself to evaluate a form in tail position, it replaces the form and the environment it's working on, and goes round its loop again.  Scheme requires this of every implementation; Common Lisp leaves it to the implementation, and SBCL does it in compiled code unless the `debug` optimization quality is set high, though the standard doesn't promise it.

The forms in tail position are the branch `if` chooses, the last form of a `begin`, and the last form of a function's body; a call to a closure in tail position becomes a new environment and the closure's body.  The new `vel-eval` is a `loop` that handles those cases by setting `form` and `frame`, and returns directly for everything else.

Replace `vel-eval` in `vel.lisp` with:

```lisp
(defun vel-eval (form frame)
  "Evaluate the Vel FORM in the environment FRAME, expanding macro calls, and return its value,
evaluating forms in tail position by looping instead of recursing."
  (loop
    (setf form (vel-expand form))
    (cond ((symbolp form)
           (return (if (or (null form) (eq form t)) form (lookup form frame))))
          ((or (not (vel-list-p form)) (vel-null form))
           (return form))
          ((eq (vel-car form) 'if)
           (setf form (if (vel-false-p (vel-eval (vel-nth 1 form) frame))
                          (if (> (vel-length form) 3) (vel-nth 3 form) nil)
                          (vel-nth 2 form))))
          ((eq (vel-car form) 'begin)
           (loop for i from 1 below (1- (vel-length form))
                 do (vel-eval (vel-nth i form) frame))
           (setf form (vel-nth (1- (vel-length form)) form)))
          ((and (symbolp (vel-car form)) (gethash (vel-car form) *special-forms*))
           (return (funcall (gethash (vel-car form) *special-forms*) form frame)))
          (t (let ((function (vel-eval (vel-car form) frame))
                   (arguments (map 'vector (lambda (argument) (vel-eval argument frame)) (vel-cdr form))))
               (if (closure-p function)
                   (let ((body (closure-body function))
                         (parameters (closure-parameters function)))
                     (unless (= (vel-length parameters) (vel-length arguments))
                       (error "Vel: a function of ~D argument~:P was given ~D."
                              (vel-length parameters) (vel-length arguments)))
                     (setf frame (make-frame parameters arguments (closure-frame function)))
                     (loop for i from 0 below (1- (vel-length body))
                           do (vel-eval (vel-nth i body) frame))
                     (setf form (vel-nth (1- (vel-length body)) body)))
                   (return (apply function (coerce arguments 'list)))))))))
```

### In the REPL

```lisp
(load "vel.lisp")

(reset-vel)

(run-vel "(define (count-down n) (if (= n 0) 'done (count-down (- n 1))))")

(run-vel "(count-down 1000000)")

(run-vel "(define (sum-to n total) (if (= n 0) total (sum-to (- n 1) (+ total n))))")

(run-vel "(sum-to 1000000 0)")

(run-vel "(define (count-up n) (if (= n 0) 0 (+ 1 (count-up (- n 1)))))")

(run-vel "(count-up 1000)")
```

### What You Should See

```lisp
* (load "vel.lisp")
T

* (reset-vel)
24

* (run-vel "(define (count-down n) (if (= n 0) 'done (count-down (- n 1))))")
"COUNT-DOWN"

* (run-vel "(count-down 1000000)")
"DONE"

* (run-vel "(define (sum-to n total) (if (= n 0) total (sum-to (- n 1) (+ total n))))")
"SUM-TO"

* (run-vel "(sum-to 1000000 0)")
"500000500000"

* (run-vel "(define (count-up n) (if (= n 0) 0 (+ 1 (count-up (- n 1)))))")
"COUNT-UP"

* (run-vel "(count-up 1000)")
"1000"
```

`count-down` and `sum-to` call themselves in tail position a million times each, and the evaluator ran them in constant stack, as loops, which is what they are.  `count-up` isn't tail recursive, since it adds one after its recursive call returns, so the evaluator still has to remember the pending additions, on Common Lisp's stack.  A thousand of them fit.  A few thousand don't, since each Vel call takes several Common Lisp frames, and this transcript doesn't try: SBCL usually signals exhausting the stack as a `storage-condition`, which a handler can catch, but when the stack runs out deep inside the runtime's own code, it can end the whole Lisp instead, as it did when this exercise was first tested.  Try it yourself in a Lisp you don't mind restarting.

The `if` and `begin` that the loop handles itself are no longer looked up in `*special-forms*`, though their entries are still there, and harmless: the loop checks for them first.  Tail calls make recursion a complete substitute for loops, which is what lets Scheme, and Vel, do without them; the price is that a stack backtrace no longer shows every call, because the calls in tail position have left no frames behind.

<ul class="pager">
  <li class="previous"><a href="/book/2-19-19-macros/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-20-00-data-parallel-lisps/">Next &raquo;</a><li>
</ul>
