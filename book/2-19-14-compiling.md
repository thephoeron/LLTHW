<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-19-00-vector-lisps/">Vector Lisps</a></li>
  <li class="active">Compiling Vel</li>
</ol>

## Exercise 2.19.14

# Compiling Vel


The evaluator walks the vectors of a form every time it runs: a function called a thousand times has its body taken apart a thousand times.  A *compiler* takes the form apart once, and produces code that does what the form says, with no more walking.  Vel's compiler produces Common Lisp, and Common Lisp's compiler does the rest, so a Vel program compiled this way runs as Common Lisp code does.

The chapter's language is Vel embedded in Common Lisp: a `vel` macro, whose arguments are strings of Vel source.  At macroexpansion time, it reads each string with Vel's reader, compiles the form to Common Lisp, and expands into the result.  The translation is direct.  A Vel `lambda` becomes a Common Lisp `lambda`, its parameters Common Lisp variables, so a variable bound by an enclosing `lambda` compiles to itself; any other variable is global, and compiles to a `lookup` in Vel's global frame when the code runs.  `if` becomes `if`, testing with `vel-false-p`; `begin` becomes `progn`; `quote` becomes `quote`; `define` becomes `define-global`; and a call becomes a call to `vel-apply`, since the function might be a Vel closure or a Common Lisp function, and only `vel-apply` knows how to apply both.  A compiled `lambda` is a Common Lisp function, which `vel-apply` already handles.  The file starts with a special variable that the next exercise uses, declared first because a variable must be declared special before any function that binds it is compiled.

Create `compile.lisp`:

```lisp
;;;; compile.lisp --- compiling Vel to Common Lisp, at macroexpansion time

(defvar *defining* '()
  "The names the VEL form being expanded defines, which its code may use before they're defined; see Exercise 2.19.15.")

(defun compile-variable (symbol lexicals)
  "Return the Lisp form for the Vel variable SYMBOL, where LEXICALS are the variables bound by enclosing LAMBDAs."
  (cond ((or (null symbol) (eq symbol t)) symbol)
        ((member symbol lexicals) symbol)
        (t `(lookup ',symbol *global*))))

(defun compile-lambda (parameters body lexicals)
  "Return a Lisp LAMBDA form for a Vel function of PARAMETERS and BODY, inside the variables LEXICALS."
  (let ((names (coerce parameters 'list)))
    `(lambda ,names
       (declare (ignorable ,@names))
       ,@(map 'list (lambda (form) (compile-vel form (append names lexicals))) body))))

(defun compile-vel (form lexicals)
  "Return a Lisp form that does what the Vel FORM does, where LEXICALS are the variables bound by enclosing LAMBDAs."
  (cond ((symbolp form) (compile-variable form lexicals))
        ((or (numberp form) (stringp form) (characterp form)) form)
        ((or (not (vel-list-p form)) (vel-null form)) `',form)
        (t (let ((head (vel-car form)))
             (case head
               (quote `',(vel-nth 1 form))
               (if `(if (vel-false-p ,(compile-vel (vel-nth 1 form) lexicals))
                        ,(if (> (vel-length form) 3) (compile-vel (vel-nth 3 form) lexicals) nil)
                        ,(compile-vel (vel-nth 2 form) lexicals)))
               (begin `(progn ,@(map 'list (lambda (each) (compile-vel each lexicals)) (vel-cdr form))))
               (lambda (compile-lambda (vel-nth 1 form) (vel-slice form 2) lexicals))
               (define (let ((target (vel-nth 1 form)))
                         (if (vel-list-p target)
                             `(define-global ',(vel-car target)
                                             ,(compile-lambda (vel-cdr target) (vel-slice form 2) lexicals))
                             `(define-global ',target ,(compile-vel (vel-nth 2 form) lexicals)))))
               (t `(vel-apply ,(compile-vel head lexicals)
                              (vector ,@(map 'list (lambda (each) (compile-vel each lexicals))
                                             (vel-cdr form))))))))))

(defmacro vel (&rest sources)
  "Read each of SOURCES, strings of Vel source, at macroexpansion time, and expand into Lisp code
that does what they do, in turn; the value is the last one's."
  `(progn ,@(loop for source in sources
                  collect (compile-vel (vel-read-from-string source) '()))))
```

### In the REPL

```lisp
(load "vel.lisp")

(load "compile.lisp")

(reset-vel)

(macroexpand-1 '(vel "(define (square x) (* x x))" "(square 12)"))

(vel "(define (square x) (* x x))" "(square 12)")

(run-vel "(square 13)")

(vel "(define (fib n) (if (< n 2) n (+ (fib (- n 1)) (fib (- n 2)))))")

(vel "(fib 20)")

(vel "(((lambda (n) (lambda (x) (+ x n))) 10) 5)")

(functionp (lookup 'fib *global*))
```

### What You Should See

```lisp
* (load "vel.lisp")
T

* (load "compile.lisp")
T

* (reset-vel)
24

* (macroexpand-1 '(vel "(define (square x) (* x x))" "(square 12)"))
(PROGN
 (DEFINE-GLOBAL 'SQUARE
                (LAMBDA (X)
                  (DECLARE (IGNORABLE X))
                  (VEL-APPLY (LOOKUP '* *GLOBAL*) (VECTOR X X))))
 (VEL-APPLY (LOOKUP 'SQUARE *GLOBAL*) (VECTOR 12)))
T

* (vel "(define (square x) (* x x))" "(square 12)")
144

* (run-vel "(square 13)")
"169"

* (vel "(define (fib n) (if (< n 2) n (+ (fib (- n 1)) (fib (- n 2)))))")
FIB

* (vel "(fib 20)")
6765

* (vel "(((lambda (n) (lambda (x) (+ x n))) 10) 5)")
15

* (functionp (lookup 'fib *global*))
T
```

The expansion shows the translation: `square` is defined as a Common Lisp `lambda`, whose `x` is a Common Lisp variable, while `*` is a global, looked up in Vel's frame when the code runs, and every call goes through `vel-apply`.  The compiled `square` is an ordinary Vel definition afterwards: the interpreter, called through `run-vel`, calls it like any other function, because it's in the same global frame.  The closure example works because a compiled `lambda` is a Common Lisp closure, which captures `n` as Common Lisp closures do.

`fib`, compiled, is a Common Lisp function, as `functionp` confirms, and nothing walks vectors when it runs; Exercise 2.19.18 measures what that saves.  The global lookups and `vel-apply` calls are still there, and still cost something; a compiler that knew which globals were primitives could call Common Lisp's `+` directly, which is the next step for anyone who wants Vel to be fast.  The forms are read when the macro expands, so a mistake in the source is found then, which the next exercise builds on.

<ul class="pager">
  <li class="previous"><a href="/book/2-19-13-recursion-indexing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-19-15-checking/">Next &raquo;</a><li>
</ul>
