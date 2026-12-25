<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-19-00-vector-lisps/">Vector Lisps</a></li>
  <li class="active">Definitions and Recursion</li>
</ol>

## Exercise 2.19.10

# Definitions and Recursion


`define` gives a name a value in the global environment, in one of two shapes, as in Scheme: `(define name value)` evaluates the value and binds the name to it, and `(define (name parameter ...) body ...)` is short for defining the name as a `lambda`, which is how functions are usually written.  Since a function's body looks its name up when it runs, not when it's defined, a function can call itself: the name is defined by the time the call happens.

With `define`, Vel can run the usual recursive functions.  The ones that walk a list use `null`, `car` and `cdr`, exactly as they would in a Lisp of conses, and each `cdr` is a displaced vector, so walking a list makes one small object per step but copies nothing.

Add to the end of `vel.lisp`:

```lisp
(setf (gethash 'define *special-forms*)
      (lambda (form frame)
        (let ((target (vel-nth 1 form)))
          (if (vel-list-p target)
              (define-global (vel-car target) (make-closure (vel-cdr target) (vel-slice form 2) frame))
              (define-global target (vel-eval (vel-nth 2 form) frame))))))
```

### In the REPL

```lisp
(load "vel.lisp")

(loop for (name function) in (list (list '+ #'+) (list '- #'-) (list '* #'*) (list '= #'=)
                                   (list '< #'<) (list 'null #'vel-null) (list 'car #'vel-car)
                                   (list 'cdr #'vel-cdr) (list 'cons #'vel-cons))
      do (define-global name function))

(defun run (string)
  "Read STRING as Vel, evaluate it in the global environment, and return the value printed as Vel."
  (vel-print-to-string (vel-eval (vel-read-from-string string) *global*)))

(run "(define notebook-entries 17)")

(run "notebook-entries")

(run "(define (factorial n) (if (= n 0) 1 (* n (factorial (- n 1)))))")

(run "(factorial 20)")

(run "(define (count-items list) (if (null list) 0 (+ 1 (count-items (cdr list)))))")

(run "(count-items '(lazarus minerva lapis lorelei))")

(run "(define (reverse-onto list done) (if (null list) done (reverse-onto (cdr list) (cons (car list) done))))")

(run "(reverse-onto '(1 2 3 4) '())")

(run "(define (fib n) (if (< n 2) n (+ (fib (- n 1)) (fib (- n 2)))))")

(run "(fib 15)")
```

### What You Should See

```lisp
* (load "vel.lisp")
T

* (loop for (name function) in (list (list '+ #'+) (list '- #'-) (list '* #'*) (list '= #'=)
                                     (list '< #'<) (list 'null #'vel-null) (list 'car #'vel-car)
                                     (list 'cdr #'vel-cdr) (list 'cons #'vel-cons))
        do (define-global name function))
NIL

* (defun run (string)
    "Read STRING as Vel, evaluate it in the global environment, and return the value printed as Vel."
    (vel-print-to-string (vel-eval (vel-read-from-string string) *global*)))
RUN

* (run "(define notebook-entries 17)")
"NOTEBOOK-ENTRIES"

* (run "notebook-entries")
"17"

* (run "(define (factorial n) (if (= n 0) 1 (* n (factorial (- n 1)))))")
"FACTORIAL"

* (run "(factorial 20)")
"2432902008176640000"

* (run "(define (count-items list) (if (null list) 0 (+ 1 (count-items (cdr list)))))")
"COUNT-ITEMS"

* (run "(count-items '(lazarus minerva lapis lorelei))")
"4"

* (run "(define (reverse-onto list done) (if (null list) done (reverse-onto (cdr list) (cons (car list) done))))")
"REVERSE-ONTO"

* (run "(reverse-onto '(1 2 3 4) '())")
"(4 3 2 1)"

* (run "(define (fib n) (if (< n 2) n (+ (fib (- n 1)) (fib (- n 2)))))")
"FIB"

* (run "(fib 15)")
"610"
```

`define` returns the name it defined, as `defun` does in Common Lisp, and every function here works as it would in a Lisp of conses.  `count-items` walks the list with `cdr`, four displaced vectors for four elements.  `reverse-onto` builds its result with `cons`, which copies, but since it conses onto the short list it's building, the copies are 0, then 1, then 2, and the total stays small for a short list; for a long one it's the quadratic cost of Exercise 2.19.5.

The definitions go into the global frame, and Common Lisp's own definitions of `car`, `cons` and the rest are untouched: Vel's `car` is a binding in Vel's environment, to Common Lisp's function `vel-car`, and the symbol `car` itself means nothing special to Vel until a frame binds it.

<ul class="pager">
  <li class="previous"><a href="/book/2-19-09-functions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-19-11-primitives/">Next &raquo;</a><li>
</ul>
