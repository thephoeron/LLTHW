<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-cooperative/">Cooperative Programming</a></li>
  <li class="active">Compiling Branches and Loops</li>
</ol>

## Exercise 2.10.7

# Compiling Branches and Loops

An `if` has two branches, and whichever of them runs, the same continuation comes next.  Copying the continuation's code into both would double its size with every `if` in the body, so `share-continuation` does a second job here: it binds the continuation to a variable once, and both branches use the variable's name.

A `block` works in the same way: its continuation gets a name, and `*blocks*` remembers which name goes with which block.  `return-from` then doesn't need to leave anything.  It only has to pass its value to the continuation of the block it names, and never mention its own, and everything between the two is skipped.  `loop`, in its simple form, is a `block` around a local function whose continuation is to call itself again.

The rest of the forms are written in terms of these, by translating one form into another and converting the result.

At the top of `coroutines.lisp`, after the first comment, add a variable for the blocks:

```lisp
(defvar *blocks* '()
  "An association list of the names of the blocks around the form being
converted, and the names of the variables that hold their continuations.")
```

Replace `contains-p` and `must-convert-p`:

```lisp
(defun contains-p (operators form)
  "Return true if FORM has a form in it, outside quoted data and other
coroutines, that starts with one of OPERATORS.  A RETURN inside a loop belongs
to that loop."
  (and (consp form)
       (not (member (first form) '(quote coroutine)))
       (or (member (first form) operators)
           (let ((operators (if (member (first form) '(loop dolist dotimes do do* prog prog*))
                                (remove 'return operators)
                                operators)))
             (loop for rest = form then (cdr rest)
                   while (consp rest)
                   thereis (contains-p operators (car rest)))))))

(defun must-convert-p (form)
  "Return true if FORM can't be left as it is."
  (contains-p '(yield return return-from) form))
```

Then add to the end of the file:

```lisp
(defmethod convert-form ((operator (eql 'if)) form k)
  "Convert an IF, whose branches share a continuation."
  (destructuring-bind (test then &optional else) (rest form)
    (share-continuation
     k (lambda (k)
         (let ((name (gensym "TEST")))
           (convert test `(lambda (,name)
                            (if ,name ,(convert then k) ,(convert else k)))))))))

(defmethod convert-form ((operator (eql 'block)) form k)
  "Convert a BLOCK, and remember its continuation for RETURN-FROM."
  (destructuring-bind (name &rest body) (rest form)
    (share-continuation
     k (lambda (k)
         (let ((*blocks* (acons name k *blocks*)))
           (convert-body body k))))))

(defmethod convert-form ((operator (eql 'return-from)) form k)
  "Pass the value to the continuation of the block, instead of to K."
  (destructuring-bind (name &optional value) (rest form)
    (let ((entry (assoc name *blocks*)))
      (unless entry
        (error 'coroutine-error :format-control "There's no block named ~S around ~S."
                                :format-arguments (list name form)))
      (convert value (cdr entry)))))

(defmethod convert-form ((operator (eql 'return)) form k)
  "Convert a RETURN as a RETURN-FROM the block named NIL."
  (convert `(return-from nil ,@(rest form)) k))

(defmethod convert-form ((operator (eql 'loop)) form k)
  "Convert a simple LOOP into a local function that calls itself."
  (let ((turn (gensym "TURN")) (ignored (gensym "IGNORED")))
    (share-continuation
     k (lambda (k)
         (let ((*blocks* (acons nil k *blocks*)))
           `(labels ((,turn ()
                       ,(convert-body (rest form)
                                      `(lambda (,ignored)
                                         (declare (ignore ,ignored))
                                         (,turn)))))
              (,turn)))))))

(defmethod convert-form ((operator (eql 'when)) form k)
  "Convert a WHEN as an IF."
  (convert `(if ,(second form) (progn ,@(cddr form))) k))

(defmethod convert-form ((operator (eql 'unless)) form k)
  "Convert an UNLESS as an IF."
  (convert `(if ,(second form) nil (progn ,@(cddr form))) k))

(defmethod convert-form ((operator (eql 'cond)) form k)
  "Convert a COND as an IF for each clause."
  (destructuring-bind (&optional clause &rest clauses) (rest form)
    (cond ((null clause) (continue-with k nil))
          ((rest clause)
           (convert `(if ,(first clause) (progn ,@(rest clause)) (cond ,@clauses)) k))
          (t (let ((test (gensym "TEST")))
               (convert `(let ((,test ,(first clause))) (if ,test ,test (cond ,@clauses))) k))))))

(defmethod convert-form ((operator (eql 'dolist)) form k)
  "Convert a DOLIST as a LOOP over the rest of the list."
  (destructuring-bind ((variable list &optional result) &rest body) (rest form)
    (let ((rest (gensym "REST")))
      (convert `(let ((,rest ,list))
                  (loop
                    (when (endp ,rest) (return (let ((,variable nil)) ,variable ,result)))
                    (let ((,variable (first ,rest)))
                      (setq ,rest (rest ,rest))
                      ,@body)))
               k))))

(defmethod convert-form ((operator (eql 'dotimes)) form k)
  "Convert a DOTIMES as a LOOP with a counter."
  (destructuring-bind ((variable count &optional result) &rest body) (rest form)
    (let ((counter (gensym "COUNTER")) (limit (gensym "LIMIT")))
      (convert `(let ((,counter 0) (,limit ,count))
                  (loop
                    (when (>= ,counter ,limit) (return (let ((,variable ,counter)) ,variable ,result)))
                    (let ((,variable ,counter))
                      (setq ,counter (1+ ,counter))
                      ,@body)))
               k))))
```

### In the REPL

```lisp
(load "coroutines.lisp")

(macroexpand-1 '(coroutine (ready) (when ready (yield :liftoff)) :gone))

(defun countdown (n)
  "Return a coroutine that seals the locks, counts down from N, and lifts off."
  (coroutine ()
    (yield :seal-the-locks)
    (dotimes (i n)
      (yield (- n i)))
    (yield :liftoff)
    :gone))

(defun collect-values (coroutine)
  "Resume COROUTINE until it's done, and return a list of the values it yielded."
  (loop for value = (resume coroutine)
        until (done-p coroutine)
        collect value))

(collect-values (countdown 3))

(collect-values (countdown 0))

(collect-values (coroutine ()
                  (dolist (deck '(alpha bravo charlie delta echo))
                    (when (eq deck 'delta) (return))
                    (unless (eq deck 'bravo) (yield deck)))
                  (yield (loop for i from 1 to 3 collect (* i i)))))

(collect-values (coroutine ()
                  (block search
                    (dolist (row '((3 5) (7 8) (9 10)))
                      (dolist (number row)
                        (yield number)
                        (when (evenp number) (return-from search)))))
                  (yield :found)))
```

### What You Should See

```lisp
* (load "coroutines.lisp")
T

* (macroexpand-1 '(coroutine (ready) (when ready (yield :liftoff)) :gone))
(LET ((#:COROUTINE395 (MAKE-COROUTINE)))
  (SETF (COROUTINE-CONTINUATION #:COROUTINE395)
          (LAMBDA (READY)
            (DECLARE (IGNORABLE READY))
            (LET ((#:K407
                   (LAMBDA (#:IGNORED397)
                     (DECLARE (IGNORE #:IGNORED397))
                     (LET ((#:RESULT396 :GONE))
                       (FINISH #:COROUTINE395 #:RESULT396)))))
              (LET ((#:TEST408 READY))
                (IF #:TEST408
                    (SUSPEND #:COROUTINE395 #:K407 :LIFTOFF)
                    (FUNCALL #:K407 NIL))))))
  #:COROUTINE395)
T

* (defun countdown (n)
    "Return a coroutine that seals the locks, counts down from N, and lifts off."
    (coroutine ()
      (yield :seal-the-locks)
      (dotimes (i n)
        (yield (- n i)))
      (yield :liftoff)
      :gone))
COUNTDOWN

* (defun collect-values (coroutine)
    "Resume COROUTINE until it's done, and return a list of the values it yielded."
    (loop for value = (resume coroutine)
          until (done-p coroutine)
          collect value))
COLLECT-VALUES

* (collect-values (countdown 3))
(:SEAL-THE-LOCKS 3 2 1 :LIFTOFF)

* (collect-values (countdown 0))
(:SEAL-THE-LOCKS :LIFTOFF)

* (collect-values (coroutine ()
                    (dolist (deck '(alpha bravo charlie delta echo))
                      (when (eq deck 'delta) (return))
                      (unless (eq deck 'bravo) (yield deck)))
                    (yield (loop for i from 1 to 3 collect (* i i)))))
(ALPHA CHARLIE (1 4 9))

* (collect-values (coroutine ()
                    (block search
                      (dolist (row '((3 5) (7 8) (9 10)))
                        (dolist (number row)
                          (yield number)
                          (when (evenp number) (return-from search)))))
                    (yield :found)))
(3 5 7 8 :FOUND)
```

In the first expansion, `K` holds the rest of the coroutine, `:gone`, and both branches of the `if` end with it: one hands it to `suspend`, and the other calls it right away.

The countdown is back, as the ordinary `dotimes` that you couldn't use in Exercise 2.10.2.  It has no states and no lifted variables in it, and when `n` is 0, the loop simply doesn't run.

The `return` in the third coroutine leaves the `dolist` at `delta`, so `echo` is never yielded, and the coroutine carries on after the loop.  What it yields there is the value of an extended `loop`, which has no `yield` inside it, so it's compiled by your implementation in the usual way.  `return-from`, in the last one, leaves both loops at once, as soon as it has yielded an even number.  In ordinary code, leaving a `block` unwinds the stack.  Here, there's no stack to unwind, because the loops only exist as continuations, and `return-from` calls a different one.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-06-sequences/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-08-trampoline/">Next &raquo;</a><li>
</ul>
