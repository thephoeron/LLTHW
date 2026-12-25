<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-20-00-data-parallel-lisps/">Data-Parallel Lisps</a></li>
  <li class="active">Lockstep: A Language of Parallel Expressions</li>
</ol>

## Exercise 2.20.15

# Lockstep: A Language of Parallel Expressions


An expression like `(+!! (*!! 2 x) (mod!! x 4))` takes three steps, and makes two pvars that exist only to be used once and thrown away.  A data-parallel machine is faster if each processor works the whole expression out at once, from its own values, in one step: double its `x`, take its `x` modulo 4, add the two, and store the result.  Combining several elementwise operations into one pass like this is called *fusion*, and it's what compilers for graphics processors spend much of their effort on.

Lockstep, the chapter's language, has a `parallel` form that does it.  `(parallel (x) (+ (* 2 x) (mod x 4)))` names the pvars the expression uses, and writes the expression with Common Lisp's ordinary operators, as if `x` were a number; the macro compiles it into one loop over the processors, in which each active processor evaluates the expression with its own values.  The symbol `address` stands for each processor's own address, as `self-address!!` would.  And `if` really is `if`: each processor evaluates only the branch it takes, which `if!!` couldn't do.

Create `parallel.lisp`:

```lisp
;;;; parallel.lisp --- parallel expressions, compiled into one pass over the processors

(defun compile-parallel (expression variables index)
  "Return a Lisp form for EXPRESSION, evaluated in the processor numbered by the variable INDEX, where
VARIABLES is an alist from each pvar's name to the variable holding its vector of values."
  (cond ((eq expression 'address) index)
        ((and (symbolp expression) (assoc expression variables))
         `(svref ,(cdr (assoc expression variables)) ,index))
        ((atom expression) expression)
        (t `(,(first expression)
             ,@(mapcar (lambda (argument) (compile-parallel argument variables index))
                       (rest expression))))))

(defmacro parallel (pvars expression)
  "Return a pvar of EXPRESSION, evaluated in every active processor in one step, with each of PVARS,
the names of variables holding pvars, standing for the processor's own value, and ADDRESS for its address."
  (let* ((variables (mapcar (lambda (pvar) (cons pvar (gensym (symbol-name pvar)))) pvars))
         (index (gensym "PROCESSOR"))
         (result (gensym "RESULT")))
    `(let (,@(mapcar (lambda (pair) `(,(cdr pair) (pvar-values ,(car pair)))) variables)
           (,result (make-pvar)))
       (incf *steps*)
       (dotimes (,index *processors* ,result)
         (when (active-p ,index)
           (setf (svref (pvar-values ,result) ,index)
                 ,(compile-parallel expression variables index)))))))
```

### In the REPL

```lisp
(load "para.lisp")

(load "parallel.lisp")

(boot 16)

(defparameter *x* (self-address!!))

(let ((before *steps*))
  (ppp (+!! (*!! 2 *x*) (mod!! *x* 4)))
  (- *steps* before))

(let ((before *steps*))
  (ppp (parallel (*x*) (+ (* 2 *x*) (mod *x* 4))))
  (- *steps* before))

(macroexpand-1 '(parallel (*x*) (+ (* 2 *x*) (mod *x* 4))))

(ppp (parallel (*x*) (if (zerop *x*) 'none (floor 100 *x*))))

(ppp (parallel () (* address address)))

(*when (evenp!! *x*)
  (ppp (parallel (*x*) (- *x*))))
```

### What You Should See

```lisp
* (load "para.lisp")
T

* (load "parallel.lisp")
T

* (boot 16)
16

* (defparameter *x* (self-address!!))
*X*

* (let ((before *steps*))
    (ppp (+!! (*!! 2 *x*) (mod!! *x* 4)))
    (- *steps* before))
0 3 6 9 8 11 14 17 16 19 22 25 24 27 30 33
3

* (let ((before *steps*))
    (ppp (parallel (*x*) (+ (* 2 *x*) (mod *x* 4))))
    (- *steps* before))
0 3 6 9 8 11 14 17 16 19 22 25 24 27 30 33
1

* (macroexpand-1 '(parallel (*x*) (+ (* 2 *x*) (mod *x* 4))))
(LET ((#:*X*660 (PVAR-VALUES *X*)) (#:RESULT662 (MAKE-PVAR)))
  (INCF *STEPS*)
  (DOTIMES (#:PROCESSOR661 *PROCESSORS* #:RESULT662)
    (WHEN (ACTIVE-P #:PROCESSOR661)
      (SETF (SVREF (PVAR-VALUES #:RESULT662) #:PROCESSOR661)
              (+ (* 2 (SVREF #:*X*660 #:PROCESSOR661))
                 (MOD (SVREF #:*X*660 #:PROCESSOR661) 4))))))
T

* (ppp (parallel (*x*) (if (zerop *x*) 'none (floor 100 *x*))))
NONE 100 50 33 25 20 16 14 12 11 10 9 8 7 7 6

* (ppp (parallel () (* address address)))
0 1 4 9 16 25 36 49 64 81 100 121 144 169 196 225

* (*when (evenp!! *x*)
    (ppp (parallel (*x*) (- *x*))))
0 - -2 - -4 - -6 - -8 - -10 - -12 - -14 -
```

The same expression took three steps with the `!!` functions, and one with `parallel`, and made one pvar instead of three.  The expansion shows how: it fetches each pvar's vector once, then loops over the processors, evaluating the whole expression in each active one, with the pvar replaced by an `svref` of its vector at the processor's index.

The `if` example divides 100 by every address except zero, and processor 0 takes the other branch, so it never divides by zero; with `if!!`, both branches would be computed in every processor, and the division by zero would signal an error before the choice was made.  The expression runs in the current context, as every parallel operation does, so inside `*when` only the even processors computed.  The macro passes any operator it doesn't know straight through as a function call, which is too trusting: the next exercise checks.

<ul class="pager">
  <li class="previous"><a href="/book/2-20-14-alpha-beta/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-20-16-checking/">Next &raquo;</a><li>
</ul>
