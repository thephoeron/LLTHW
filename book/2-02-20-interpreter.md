<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-02-00-imperative/">Imperative Programming</a></li>
  <li class="active">An Interpreter for the Same BASIC</li>
</ol>

## Extra Credit Exercise 2.2.20

# An Interpreter for the Same BASIC


The `basic` macro compiles a program into Lisp.  The other way to run a language is to *interpret* it: to write a program that reads the statements one at a time and does what each one says.  An interpreter for Mike's BASIC is a loop with a *program counter*, which holds the number of the line to run next, a hash table for the variables, a stack for `gosub`, and a `case` on each statement's keyword.

It also needs to evaluate the Lisp expressions in the statements, with the program's variables in them.  `eval` won't do that by itself, because it can't see the hash table, and binding the variables around `eval` with `progv` from Exercise 2.2.12 would work, but it would compile each expression afresh every time the line runs.  A small evaluator of its own is faster and simpler: numbers and strings are themselves, symbols are looked up in the table, quoted forms are their contents, and anything else is a function call.

### In the REPL

```lisp
(load "basic.lisp")

(defun basic-value (expression variables)
  "Return the value of EXPRESSION, with its variables looked up in VARIABLES."
  (cond ((and (symbolp expression) expression (not (eq expression t)))
         (gethash expression variables 0))
        ((atom expression) expression)
        ((eq (first expression) 'quote) (second expression))
        (t (apply (fdefinition (first expression))
                  (mapcar (lambda (argument) (basic-value argument variables))
                          (rest expression))))))

(defun run-basic (lines)
  "Run LINES, a program in Mike's BASIC, with an interpreter."
  (check-program lines)
  (let ((variables (make-hash-table)) (stack '()) (counter (first (first lines))))
    (loop
      (let ((line (assoc counter lines)))
        (when (null line) (return))
        (destructuring-bind (number keyword &rest arguments) line
          (setf counter (next-line number lines))
          (ecase keyword
            (let (setf (gethash (first arguments) variables)
                       (basic-value (second arguments) variables)))
            (print (format t "~&~{~A~^ ~}~%"
                           (mapcar (lambda (argument) (basic-value argument variables))
                                   arguments)))
            (if (when (basic-value (first arguments) variables)
                  (setf counter (third arguments))))
            (goto (setf counter (first arguments)))
            (gosub (push counter stack)
                   (setf counter (first arguments)))
            (return (setf counter (pop stack)))
            (end (return))))))))

(defparameter *primes*
  '((10 let count 0) (20 let n 2) (30 let d 2)
    (40 if (> (* d d) n) goto 80)
    (50 if (zerop (mod n d)) goto 90)
    (60 let d (+ d 1)) (70 goto 40)
    (80 let count (+ count 1))
    (90 let n (+ n 1))
    (100 if (< n 20000) goto 30)
    (110 print "Primes:" count)
    (120 end))
  "The program from Exercise 2.2.18, as data, with a smaller limit.")

(run-basic '((10 let x 1) (20 gosub 100) (30 let x 5) (40 gosub 100) (50 end)
             (100 print "x is" x) (110 return)))

(time (run-basic *primes*))

(time (funcall (compile nil `(lambda () (basic ,@*primes*)))))
```

### What You Should See

```lisp
* (load "basic.lisp")
T

* (defun basic-value (expression variables)
    "Return the value of EXPRESSION, with its variables looked up in VARIABLES."
    (cond ((and (symbolp expression) expression (not (eq expression t)))
           (gethash expression variables 0))
          ((atom expression) expression)
          ((eq (first expression) 'quote) (second expression))
          (t (apply (fdefinition (first expression))
                    (mapcar (lambda (argument) (basic-value argument variables))
                            (rest expression))))))
BASIC-VALUE

* (defun run-basic (lines)
    "Run LINES, a program in Mike's BASIC, with an interpreter."
    (check-program lines)
    (let ((variables (make-hash-table)) (stack '()) (counter (first (first lines))))
      (loop
        (let ((line (assoc counter lines)))
          (when (null line) (return))
          (destructuring-bind (number keyword &rest arguments) line
            (setf counter (next-line number lines))
            (ecase keyword
              (let (setf (gethash (first arguments) variables)
                         (basic-value (second arguments) variables)))
              (print (format t "~&~{~A~^ ~}~%"
                             (mapcar (lambda (argument) (basic-value argument variables))
                                     arguments)))
              (if (when (basic-value (first arguments) variables)
                    (setf counter (third arguments))))
              (goto (setf counter (first arguments)))
              (gosub (push counter stack)
                     (setf counter (first arguments)))
              (return (setf counter (pop stack)))
              (end (return))))))))
RUN-BASIC

* (defparameter *primes*
    '((10 let count 0) (20 let n 2) (30 let d 2)
      (40 if (> (* d d) n) goto 80)
      (50 if (zerop (mod n d)) goto 90)
      (60 let d (+ d 1)) (70 goto 40)
      (80 let count (+ count 1))
      (90 let n (+ n 1))
      (100 if (< n 20000) goto 30)
      (110 print "Primes:" count)
      (120 end))
    "The program from Exercise 2.2.18, as data, with a smaller limit.")
*PRIMES*

* (run-basic '((10 let x 1) (20 gosub 100) (30 let x 5) (40 gosub 100) (50 end)
               (100 print "x is" x) (110 return)))
x is 1
x is 5
NIL

* (time (run-basic *primes*))
Primes: 2262
Evaluation took:
  0.080 seconds of real time
  0.080990 seconds of total run time (0.080962 user, 0.000028 system)
  101.25% CPU
  170,118,556 processor cycles
  44,313,456 bytes consed

NIL

* (time (funcall (compile nil `(lambda () (basic ,@*primes*)))))
Primes: 2262
Evaluation took:
  0.004 seconds of real time
  0.005280 seconds of total run time (0.005209 user, 0.000071 system)
  125.00% CPU
  16 lambdas converted
  11,082,874 processor cycles
  818,880 bytes consed

NIL
```

The interpreter runs the subroutine program and the primes correctly, using the same `check-program` and `next-line` as the compiler, so the two agree on what a program means.  It's many times slower, because for every statement it looks up the line in the program with `assoc`, dispatches on the keyword, walks the expression and looks up each variable in a hash table, all work that the compiled version did once, at macroexpansion time.  The last form compiles the same list with `basic` at run time, which takes a moment, and then runs at the speed of Exercise 2.2.18.

What the interpreter buys for that price is flexibility.  The program is data the whole time it runs, so the interpreter could let a program change its own lines, stop at a line and show the variables, or run one step at a time, which is how the BASIC systems that Mike's programmers used actually worked.  Compiling is the better choice for a language whose programs are fixed when they're written; interpreting is the better choice when the program, or the person running it, needs to change things while it runs.  Many systems do both, and Common Lisp itself is one of them.

<ul class="pager">
  <li class="previous"><a href="/book/2-02-19-costs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-02-21-jump-tables/">Next &raquo;</a><li>
</ul>
