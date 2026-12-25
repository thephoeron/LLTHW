<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-coroutines/">Coroutines</a></li>
  <li class="active">Checking Yields</li>
</ol>

## Exercise 2.10.9

# Checking Yields

As it stands, `convert-form` treats every operator that it doesn't know as a function.  Put a `yield` inside a `lambda`, and the macro will happily evaluate the lambda list as an argument.  Like every other language in Part Two, this one can do better, and refuse the program while it's being expanded.

A `yield` can't be resumed from inside just any form.  A `lambda` belongs to a different function, which may not be called until long after the coroutine has stopped, or ever.  The cleanup forms of an `unwind-protect` run whenever control leaves it, and stopping leaves it, so a file would be closed the first time that the coroutine yielded.  The binding of a special variable is undone in the same way, and wouldn't be there when the coroutine carried on.  As for every other macro and special operator, the language doesn't know what they do, so it can't promise anything about them.

`macro-function` and `special-operator-p` are enough to find the operators that aren't functions.  Whether a variable is special is a question about the environment that the macro is expanded in, from Exercise 2.7.13, and the Standard has no function to answer it.  The authors of the Standard considered one, and described it in the second edition of *Common Lisp the Language*, and most implementations provide it.  The `trivial-cltl2` library gives it one portable name, `variable-information`.

At the top of `coroutines.lisp`, after the first comment, load the library, and add a variable for the environment and the functions that do the refusing:

```lisp
(ql:quickload "trivial-cltl2" :silent t)

(defvar *environment* nil
  "The environment that the COROUTINE form is being expanded in.")

(defparameter *reasons*
  '((lambda . "it belongs to another function, not to the coroutine")
    (function . "it belongs to another function, not to the coroutine")
    (unwind-protect . "the cleanup would run every time the coroutine stopped")
    (loop . "only a LOOP in its simple form can stop partway through"))
  "Why the coroutine can't stop inside a form, for each operator with a reason of its own.")

(defun refuse (form &optional reason)
  "Signal that the coroutine can't stop inside FORM, and why."
  (error 'coroutine-error
         :format-control "A coroutine can't stop inside ~S: ~A."
         :format-arguments (list (first form)
                                 (or reason
                                     (cdr (assoc (first form) *reasons*))
                                     "the language of coroutines doesn't include it"))))

(defun check-bindings (bindings body form)
  "Signal an error if one of BINDINGS is of a special variable, or BODY starts
with a declaration."
  (dolist (binding bindings)
    (let ((name (if (consp binding) (first binding) binding)))
      (when (eq (trivial-cltl2:variable-information name *environment*) :special)
        (refuse form (format nil "~S is special, and its binding would be undone" name)))))
  (when (and (consp (first body)) (eq (first (first body)) 'declare))
    (refuse form "it has declarations, which can't be divided among its continuations")))
```

Then replace the methods for function calls, `let*` and `let`, and the macro:

```lisp
(defmethod convert-form (operator form k)
  "Convert a call to a function, or refuse any other kind of form."
  (when (or (not (symbolp operator))
            (special-operator-p operator)
            (macro-function operator *environment*))
    (refuse form))
  (convert-arguments (rest form)
                     (lambda (arguments) (continue-with k `(,operator ,@arguments)))))

(defmethod convert-form ((operator (eql 'let*)) form k)
  "Convert a LET*, one binding at a time."
  (destructuring-bind (bindings &rest body) (rest form)
    (check-bindings bindings body form)
    (share-continuation
     k (lambda (k)
         (if (null bindings)
             (convert-body body k)
             (multiple-value-bind (name value) (binding-parts (first bindings))
               (convert value `(lambda (,name)
                                 ,(convert-form 'let* `(let* ,(rest bindings) ,@body) k)))))))))

(defmethod convert-form ((operator (eql 'let)) form k)
  "Convert a LET, whose values are all computed before any variable is bound."
  (destructuring-bind (bindings &rest body) (rest form)
    (check-bindings bindings body form)
    (share-continuation
     k (lambda (k)
         (convert-arguments
          (mapcar (lambda (binding) (nth-value 1 (binding-parts binding))) bindings)
          (lambda (values)
            `(let ,(mapcar #'list (mapcar #'binding-parts bindings) values)
               ,(convert-body body k))))))))

(defmacro coroutine ((&optional (first-value (gensym "FIRST"))) &body body
                     &environment environment)
  "Return a coroutine that evaluates BODY, stopping at each YIELD.  FIRST-VALUE
is bound to the value of the first RESUME."
  (let ((*coroutine* (gensym "COROUTINE")) (*environment* environment) (result (gensym "RESULT")))
    `(let ((,*coroutine* (make-coroutine)))
       (setf (coroutine-continuation ,*coroutine*)
             (lambda (,first-value)
               (declare (ignorable ,first-value))
               ,(convert-body body `(lambda (,result) (finish ,*coroutine* ,result)))))
       ,*coroutine*)))
```

And add one more method to the end of the file, which runs before the one for `loop`:

```lisp
(defmethod convert-form :before ((operator (eql 'loop)) form k)
  "Refuse an extended LOOP."
  (when (some #'atom (rest form))
    (refuse form)))
```

### In the REPL

```lisp
(load "coroutines.lisp")

(macroexpand-1 '(coroutine ()
                  (mapc (lambda (deck) (yield deck)) '(alpha bravo))))

(macroexpand-1 '(coroutine ()
                  (unwind-protect (yield :drive-on)
                    (print :drive-off))))

(defvar *on-watch* :solomon)

(macroexpand-1 '(coroutine ()
                  (let ((*on-watch* :hideo))
                    (yield *on-watch*))))

(macroexpand-1 '(coroutine ()
                  (loop for deck in '(alpha bravo) do (yield deck))))

(macroexpand-1 '(coroutine ()
                  (push (yield :next) *log*)))

(macroexpand-1 '(coroutine ()
                  (dotimes (i 3) (yield i) (return-from search i))))

(defun fuel-used (path)
  "Return a coroutine that yields the numbers in the file at PATH, one at a time."
  (with-open-file (in path)
    (coroutine ()
      (loop
        (let ((number (read in nil)))
          (unless number (return))
          (yield number))))))

(with-open-file (out "fuel.txt" :direction :output :if-exists :supersede)
  (format out "120 35 7"))

(resume (fuel-used "fuel.txt"))
```

### What You Should See

```lisp
* (load "coroutines.lisp")
T

* (macroexpand-1 '(coroutine ()
                    (mapc (lambda (deck) (yield deck)) '(alpha bravo))))
;; Error (COROUTINE-ERROR): A coroutine can't stop inside LAMBDA: it belongs to another function, not to the coroutine.

* (macroexpand-1 '(coroutine ()
                    (unwind-protect (yield :drive-on)
                      (print :drive-off))))
;; Error (COROUTINE-ERROR): A coroutine can't stop inside UNWIND-PROTECT: the cleanup would run every time the coroutine stopped.

* (defvar *on-watch* :solomon)
*ON-WATCH*

* (macroexpand-1 '(coroutine ()
                    (let ((*on-watch* :hideo))
                      (yield *on-watch*))))
;; Error (COROUTINE-ERROR): A coroutine can't stop inside LET: *ON-WATCH* is special, and its binding would be undone.

* (macroexpand-1 '(coroutine ()
                    (loop for deck in '(alpha bravo) do (yield deck))))
;; Error (COROUTINE-ERROR): A coroutine can't stop inside LOOP: only a LOOP in its simple form can stop partway through.

* (macroexpand-1 '(coroutine ()
                    (push (yield :next) *log*)))
;; Error (COROUTINE-ERROR): A coroutine can't stop inside PUSH: the language of coroutines doesn't include it.

* (macroexpand-1 '(coroutine ()
                    (dotimes (i 3) (yield i) (return-from search i))))
;; Error (COROUTINE-ERROR): There's no block named SEARCH around (RETURN-FROM SEARCH I).

* (defun fuel-used (path)
    "Return a coroutine that yields the numbers in the file at PATH, one at a time."
    (with-open-file (in path)
      (coroutine ()
        (loop
          (let ((number (read in nil)))
            (unless number (return))
            (yield number))))))
FUEL-USED

* (with-open-file (out "fuel.txt" :direction :output :if-exists :supersede)
    (format out "120 35 7"))
NIL

* (resume (fuel-used "fuel.txt"))
;; Error (STREAM-ERROR): #<SB-SYS:FD-STREAM for "file /home/you/coroutines/fuel.txt" {120360F693}> is closed
```

Each refusal names the form that the `yield` is inside, and the reason that it can't be there.  The `push` is only a macro that the language doesn't include, and `setq` with `cons` would do the same job.  You could add a method for it, or for any other macro whose meaning you know.  The last of them is a mistake of a different kind, a `return-from` with no block to leave.

`fuel-used` is accepted, and then it fails.  There's no `yield` inside the `with-open-file`, only a whole coroutine, which is a perfectly good value for it to return.  By the time that you resume it, `with-open-file` has closed the stream.  No check at macroexpansion time can catch this one in general, since the macro can only see the code that's written inside it, and not what will be left of the code around it when the coroutine runs.  You will come back to that in Exercise 2.10.15.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-08-trampoline/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-10-generators/">Next &raquo;</a><li>
</ul>
