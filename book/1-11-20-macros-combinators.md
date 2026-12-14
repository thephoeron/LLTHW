<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-11-00-functions/">Functions and Macros</a></li>
  <li class="active">Macros and Combinators</li>
</ol>

## Exercise 1.11.20

# Macros and Combinators

The Z combinator in Exercise 1.11.12 lets an anonymous function recurse, but every call has to go through `funcall`, and each step has to be written as a function that returns a function.  A macro can hide all of that.  This exercise writes `y-lambda`, which looks like a `lambda` with a name and expands into the combinator, and `rec-lambda`, which looks exactly the same but expands into `labels`.  It brings together almost everything in this chapter.

### In the REPL

```lisp
(defmacro y-lambda (name lambda-list &body body)
  (let ((f (gensym "F"))
        (self (gensym "SELF"))
        (x (gensym "X"))
        (args (gensym "ARGS")))
    `(funcall (lambda (,f)
                (funcall (lambda (,x)
                           (funcall ,f (lambda (&rest ,args) (apply (funcall ,x ,x) ,args))))
                         (lambda (,x)
                           (funcall ,f (lambda (&rest ,args) (apply (funcall ,x ,x) ,args))))))
              (lambda (,self)
                (flet ((,name (&rest ,args) (apply ,self ,args)))
                  (lambda ,lambda-list ,@body))))))

(funcall (y-lambda fib (n)
           (if (< n 2)
               n
               (+ (fib (- n 1)) (fib (- n 2)))))
         10)

(mapcar (y-lambda fact (n)
          (if (zerop n) 1 (* n (fact (1- n)))))
        '(0 1 2 3 4 5))

(macroexpand-1 '(y-lambda fact (n) (if (zerop n) 1 (* n (fact (1- n))))))

(defmacro rec-lambda (name lambda-list &body body)
  `(labels ((,name ,lambda-list ,@body))
     #',name))

(macroexpand-1 '(rec-lambda fact (n) (if (zerop n) 1 (* n (fact (1- n))))))

(mapcar (rec-lambda fact (n)
          (if (zerop n) 1 (* n (fact (1- n)))))
        '(0 1 2 3 4 5))
```

### What You Should See

```lisp
* (defmacro y-lambda (name lambda-list &body body)
    (let ((f (gensym "F"))
          (self (gensym "SELF"))
          (x (gensym "X"))
          (args (gensym "ARGS")))
      `(funcall (lambda (,f)
                  (funcall (lambda (,x)
                             (funcall ,f (lambda (&rest ,args) (apply (funcall ,x ,x) ,args))))
                           (lambda (,x)
                             (funcall ,f (lambda (&rest ,args) (apply (funcall ,x ,x) ,args))))))
                (lambda (,self)
                  (flet ((,name (&rest ,args) (apply ,self ,args)))
                    (lambda ,lambda-list ,@body))))))
Y-LAMBDA

* (funcall (y-lambda fib (n)
             (if (< n 2)
                 n
                 (+ (fib (- n 1)) (fib (- n 2)))))
           10)
55

* (mapcar (y-lambda fact (n)
            (if (zerop n) 1 (* n (fact (1- n)))))
          '(0 1 2 3 4 5))
(1 1 2 6 24 120)

* (macroexpand-1 '(y-lambda fact (n) (if (zerop n) 1 (* n (fact (1- n))))))
(FUNCALL
 (LAMBDA (#:F365)
   (FUNCALL
    (LAMBDA (#:X367)
      (FUNCALL #:F365
               (LAMBDA (&REST #:ARGS368)
                 (APPLY (FUNCALL #:X367 #:X367) #:ARGS368))))
    (LAMBDA (#:X367)
      (FUNCALL #:F365
               (LAMBDA (&REST #:ARGS368)
                 (APPLY (FUNCALL #:X367 #:X367) #:ARGS368))))))
 (LAMBDA (#:SELF366)
   (FLET ((FACT (&REST #:ARGS368)
            (APPLY #:SELF366 #:ARGS368)))
     (LAMBDA (N)
       (IF (ZEROP N)
           1
           (* N (FACT (1- N))))))))
T

* (defmacro rec-lambda (name lambda-list &body body)
    `(labels ((,name ,lambda-list ,@body))
       #',name))
REC-LAMBDA

* (macroexpand-1 '(rec-lambda fact (n) (if (zerop n) 1 (* n (fact (1- n))))))
(LABELS ((FACT (N)
           (IF (ZEROP N)
               1
               (* N (FACT (1- N))))))
  #'FACT)
T

* (mapcar (rec-lambda fact (n)
            (if (zerop n) 1 (* n (fact (1- n)))))
          '(0 1 2 3 4 5))
(1 1 2 6 24 120)
```

`y-lambda` takes a name, a lambda list and a body.  Its expansion is the Z combinator from Exercise 1.11.12, applied to a step function, and the step function uses `flet` to give the recursive function a local name, so the body can call `(fib (- n 1))` directly, with no `funcall` in sight.  Every variable the expansion introduces is a gensym, from Exercise 1.11.18, so the body you pass in can use any names it likes.  The macro returns a function, and it works anywhere a function does: called with `funcall`, or given to `mapcar`.

The expansion is long, and the gensyms in it will have different numbers for you.  It contains a name, but only as an `flet` wrapper around the anonymous function that the combinator supplies: the recursion itself still goes through self-application.

`rec-lambda` has the same syntax, and the same results, but expands into a `labels` form that returns the local function with `#'`, from Exercise 1.9.3.  Its expansion is much shorter, and so is the work it does at run time, so `rec-lambda` is the one you'd actually use.  That's the lesson to take from this exercise: a macro lets you choose how a piece of syntax is implemented, without changing a single line of the code that uses it.  If you ever need to change your mind, change the macro, recompile, and every `rec-lambda` in your program changes with it.

<ul class="pager">
  <li class="previous"><a href="/book/1-11-19-symbol-macros/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-12-00-text-adventure/">Next &raquo;</a><li>
</ul>
