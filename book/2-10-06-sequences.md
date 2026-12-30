<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-cooperative/">Cooperative Programming</a></li>
  <li class="active">Compiling Sequences</li>
</ol>

## Exercise 2.10.6

# Compiling Sequences

Fermata's compiler is a function, `convert`, that takes a form and a continuation, and returns code that evaluates the form and passes its value to the continuation.  At macroexpansion time, a continuation is code too: either the name of a variable that holds a function, or a `lambda` form with one argument.  Most of the work is in putting the right `lambda` in the right place.

There are three rules.  When a form has no `yield` in it, `convert` leaves it alone, and `continue-with` hands its value on.  When it does have one, `convert-form` takes it apart according to its operator, with one method for each operator that Fermata knows, specialized on the operator's symbol with `eql` as in Chapter 2.5, so that later exercises can add to Fermata without changing what's here.  Anything else is a function call, whose arguments `convert-arguments` evaluates one at a time, from left to right, giving each value a name before it goes on to the next.

There's a trap in `let`.  The continuation is the code that comes after the `let`, and if you wrote it inside of the new binding, it would see that binding too, and use the wrong variable whenever the two had the same name.  It's the variable capture of Exercise 1.11.18, made by your own compiler.  `share-continuation` avoids it, by giving the continuation a name of its own before any of the variables are bound, so that its code stays outside, where it belongs.

Add to the end of `coroutines.lisp`:

```lisp
;;; Fermata, a language of coroutines

(defvar *coroutine* nil
  "The name of the variable that holds the coroutine being compiled.")

(defun contains-p (operators form)
  "Return true if FORM has a form in it, outside quoted data and other
coroutines, that starts with one of OPERATORS."
  (and (consp form)
       (not (member (first form) '(quote coroutine)))
       (or (member (first form) operators)
           (loop for rest = form then (cdr rest)
                 while (consp rest)
                 thereis (contains-p operators (car rest))))))

(defun must-convert-p (form)
  "Return true if FORM can't be left as it is."
  (contains-p '(yield) form))

(defgeneric convert-form (operator form k)
  (:documentation "Return code that evaluates FORM, which starts with OPERATOR,
and passes its value to the continuation K."))

(defun continue-with (k form)
  "Return code that passes the value of FORM, which needs no converting, to K."
  (if (symbolp k)
      `(funcall ,k ,form)
      (destructuring-bind ((variable) &rest body) (rest k)
        `(let ((,variable ,form)) ,@body))))

(defun convert (form k)
  "Return code that evaluates FORM and passes its value to the continuation K."
  (if (must-convert-p form)
      (convert-form (first form) form k)
      (continue-with k form)))

(defun convert-body (forms k)
  "Return code that evaluates FORMS in order, and passes the last value to K."
  (cond ((null (rest forms)) (convert (first forms) k))
        ((must-convert-p (first forms))
         (let ((ignored (gensym "IGNORED")))
           (convert (first forms)
                    `(lambda (,ignored)
                       (declare (ignore ,ignored))
                       ,(convert-body (rest forms) k)))))
        (t `(progn ,(first forms) ,(convert-body (rest forms) k)))))

(defun convert-arguments (forms build)
  "Return code that evaluates FORMS from left to right, and then the code that
the function BUILD returns when it's called with the names of their values."
  (labels ((next (forms names)
             (cond ((null forms) (funcall build (reverse names)))
                   ((constantp (first forms)) (next (rest forms) (cons (first forms) names)))
                   (t (let ((name (gensym "VALUE")))
                        (convert (first forms)
                                 `(lambda (,name) ,(next (rest forms) (cons name names)))))))))
    (next forms '())))

(defun share-continuation (k build)
  "Return the code that the function BUILD returns when it's called with a name
for the continuation K, whose own code goes outside of the rest."
  (if (symbolp k)
      (funcall build k)
      (let ((name (gensym "K")))
        `(let ((,name ,k)) ,(funcall build name)))))

(defun binding-parts (binding)
  "Return the name and the value form of BINDING, from a LET or LET*."
  (if (consp binding)
      (values (first binding) (second binding))
      (values binding nil)))

(defmethod convert-form (operator form k)
  "Convert a call to a function."
  (convert-arguments (rest form)
                     (lambda (arguments) (continue-with k `(,operator ,@arguments)))))

(defmethod convert-form ((operator (eql 'yield)) form k)
  "Stop the coroutine, and keep K for when it's resumed."
  (convert-arguments (or (rest form) '(nil))
                     (lambda (arguments) `(suspend ,*coroutine* ,k ,(first arguments)))))

(defmethod convert-form ((operator (eql 'progn)) form k)
  "Convert the forms in a PROGN."
  (convert-body (rest form) k))

(defmethod convert-form ((operator (eql 'setq)) form k)
  "Convert a SETQ, one variable at a time."
  (destructuring-bind (variable value &rest more) (rest form)
    (if more
        (convert `(progn (setq ,variable ,value) (setq ,@more)) k)
        (let ((name (gensym "VALUE")))
          (convert value `(lambda (,name) ,(continue-with k `(setq ,variable ,name))))))))

(defmethod convert-form ((operator (eql 'let*)) form k)
  "Convert a LET*, one binding at a time."
  (destructuring-bind (bindings &rest body) (rest form)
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
    (share-continuation
     k (lambda (k)
         (convert-arguments
          (mapcar (lambda (binding) (nth-value 1 (binding-parts binding))) bindings)
          (lambda (values)
            `(let ,(mapcar #'list (mapcar #'binding-parts bindings) values)
               ,(convert-body body k))))))))

(defmacro coroutine ((&optional (first-value (gensym "FIRST"))) &body body)
  "Return a coroutine that evaluates BODY, stopping at each YIELD.  FIRST-VALUE
is bound to the value of the first RESUME."
  (let ((*coroutine* (gensym "COROUTINE")) (result (gensym "RESULT")))
    `(let ((,*coroutine* (make-coroutine)))
       (setf (coroutine-continuation ,*coroutine*)
             (lambda (,first-value)
               (declare (ignorable ,first-value))
               ,(convert-body body `(lambda (,result) (finish ,*coroutine* ,result)))))
       ,*coroutine*)))
```

### In the REPL

```lisp
(load "coroutines.lisp")

(macroexpand-1 '(coroutine ()
                  (yield :seal-the-locks)
                  (yield :start-the-drive)
                  :liftoff))

(let ((launch (coroutine ()
                (yield :seal-the-locks)
                (yield :start-the-drive)
                :liftoff)))
  (list (resume launch) (resume launch) (resume launch) launch))

(macroexpand-1 '(coroutine (name)
                  (let* ((duty (yield (list :hello name))))
                    (list name duty (yield :where?)))))

(let ((relativist (coroutine (name)
                    (let* ((duty (yield (list :hello name))))
                      (list name duty (yield :where?))))))
  (list (resume relativist :joel) (resume relativist :farmer) (resume relativist :bravo-deck)))

(let ((shadow (coroutine ()
                (let ((deck 'alpha))
                  (let ((deck 'bravo))
                    (yield deck))
                  (yield deck)))))
  (list (resume shadow) (resume shadow)))
```

### What You Should See

```lisp
* (load "coroutines.lisp")
T

* (macroexpand-1 '(coroutine ()
                    (yield :seal-the-locks)
                    (yield :start-the-drive)
                    :liftoff))
(LET ((#:COROUTINE373 (MAKE-COROUTINE)))
  (SETF (COROUTINE-CONTINUATION #:COROUTINE373)
          (LAMBDA (#:FIRST372)
            (DECLARE (IGNORABLE #:FIRST372))
            (SUSPEND #:COROUTINE373
                     (LAMBDA (#:IGNORED375)
                       (DECLARE (IGNORE #:IGNORED375))
                       (SUSPEND #:COROUTINE373
                                (LAMBDA (#:IGNORED376)
                                  (DECLARE (IGNORE #:IGNORED376))
                                  (LET ((#:RESULT374 :LIFTOFF))
                                    (FINISH #:COROUTINE373 #:RESULT374)))
                                :START-THE-DRIVE))
                     :SEAL-THE-LOCKS)))
  #:COROUTINE373)
T

* (let ((launch (coroutine ()
                  (yield :seal-the-locks)
                  (yield :start-the-drive)
                  :liftoff)))
    (list (resume launch) (resume launch) (resume launch) launch))
(:SEAL-THE-LOCKS :START-THE-DRIVE :LIFTOFF #<COROUTINE DONE>)

* (macroexpand-1 '(coroutine (name)
                    (let* ((duty (yield (list :hello name))))
                      (list name duty (yield :where?)))))
(LET ((#:COROUTINE392 (MAKE-COROUTINE)))
  (SETF (COROUTINE-CONTINUATION #:COROUTINE392)
          (LAMBDA (NAME)
            (DECLARE (IGNORABLE NAME))
            (LET ((#:K394 (LAMBDA (#:RESULT393) (FINISH #:COROUTINE392 #:RESULT393))))
              (LET ((#:VALUE398 (LIST :HELLO NAME)))
                (SUSPEND #:COROUTINE392
                         (LAMBDA (DUTY)
                           (LET ((#:VALUE395 NAME))
                             (LET ((#:VALUE396 DUTY))
                               (SUSPEND #:COROUTINE392
                                        (LAMBDA (#:VALUE397)
                                          (FUNCALL #:K394
                                                   (LIST #:VALUE395 #:VALUE396
                                                         #:VALUE397)))
                                        :WHERE?))))
                         #:VALUE398)))))
  #:COROUTINE392)
T

* (let ((relativist (coroutine (name)
                      (let* ((duty (yield (list :hello name))))
                        (list name duty (yield :where?))))))
    (list (resume relativist :joel) (resume relativist :farmer) (resume relativist :bravo-deck)))
((:HELLO :JOEL) :WHERE? (:JOEL :FARMER :BRAVO-DECK))

* (let ((shadow (coroutine ()
                  (let ((deck 'alpha))
                    (let ((deck 'bravo))
                      (yield deck))
                    (yield deck)))))
    (list (resume shadow) (resume shadow)))
(BRAVO ALPHA)
```

The first expansion is the launch that you wrote by hand in Exercise 2.10.3.  Each `yield` has become a `suspend` with a `lambda` around everything that came after it, and the macro has done all of the nesting, so that three lines stay three lines however deep their expansion goes.

In the second, follow the variables.  `name` is the argument of the outermost `lambda`, and `duty` the argument of the one inside it, so that when you resume the coroutine with `:farmer`, that's what `duty` is bound to.  Both are still there when the last `list` is called, two `resume`s later, because every continuation closes over the variables of the ones around it.  Notice that `name` and `duty` were given names of their own, `VALUE`, before the second `yield`: the arguments of a function are evaluated from left to right, and the first two have to be evaluated before the third one stops the coroutine.

The last form has one `deck` inside of another.  The second `yield` comes after the inner `let`, and gives you `alpha`, as it would in ordinary code.

You can already write a coroutine with any number of steps, but only in a straight line.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-05-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-07-branches-loops/">Next &raquo;</a><li>
</ul>
