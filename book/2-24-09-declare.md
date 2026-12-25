<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-24-00-compiler/">The Compiler</a></li>
  <li class="active">DECLARE</li>
</ol>

## Exercise 2.24.9

# DECLARE


`declare` can appear at the start of the body of `defun`, `lambda`, `let`, `let*` and most other forms that bind variables, and it applies to that body only.  Besides types, it can say which variables are deliberately unused, with `ignore` and `ignorable`, which are `special`, which can live on the stack, with `dynamic-extent`, which functions to inline, and how to weigh the five `optimize` qualities, `speed`, `safety`, `debug`, `space` and `compilation-speed`, from 0 to 3, for the code in its scope.

With `speed` at 3, SBCL does something unusual among compilers: it reports what it *couldn't* optimize, in *efficiency notes*, each naming an operation, the cost of the generic way it was forced to use, and the type information that would have let it do better.  The notes are compiler conditions, of type `sb-ext:compiler-note`, which SBCL prints while it compiles.  `compiler-says` compiles a lambda expression and collects every note and warning as a string, instead of letting them scroll past.  LispWorks doesn't give efficiency notes in the same way; its compiler's warnings about types and its `compilation-speed` settings are described in its manual's chapter on the compiler.

Add to the end of `bench.lisp`:

```lisp
(defun compiler-says (lambda-expression)
  "Compile LAMBDA-EXPRESSION, and return the messages of the warnings and efficiency notes the
compiler signalled, as a list of strings."
  (let ((messages '()))
    (handler-bind ((warning (lambda (condition)
                              (push (princ-to-string condition) messages)
                              (muffle-warning condition)))
                   (sb-ext:compiler-note (lambda (condition)
                                           (push (princ-to-string condition) messages)
                                           (muffle-warning condition))))
      (compile nil lambda-expression))
    (reverse messages)))
```

### In the REPL

```lisp
(load "bench.lisp")

(length (compiler-says '(lambda (x vx dt) (declare (optimize speed)) (+ x (* vx dt)))))

(first (compiler-says '(lambda (x vx dt) (declare (optimize speed)) (+ x (* vx dt)))))

(compiler-says '(lambda (x vx dt)
                 (declare (optimize speed) (double-float x vx dt))
                 (+ x (* vx dt))))

(compiler-says '(lambda (x vx dt)
                 (declare (optimize speed) (double-float x vx dt))
                 (let ((next (+ x (* vx dt))))
                   (declare (double-float next))
                   (if (minusp next) 0d0 next))))

(compiler-says '(lambda (x unused) (* x 2)))

(compiler-says '(lambda (x unused) (declare (ignore unused)) (* x 2)))
```

### What You Should See

```lisp
* (load "bench.lisp")
T

* (length (compiler-says '(lambda (x vx dt) (declare (optimize speed)) (+ x (* vx dt)))))
3

* (first (compiler-says '(lambda (x vx dt) (declare (optimize speed)) (+ x (* vx dt)))))
"unable to
  optimize
due to type uncertainty:
  The first argument is a NUMBER, not a RATIONAL.
  The second argument is a NUMBER, not a RATIONAL."

* (compiler-says '(lambda (x vx dt)
                   (declare (optimize speed) (double-float x vx dt))
                   (+ x (* vx dt))))
("doing float to pointer coercion (cost 13) to \"<return value>\"")

* (compiler-says '(lambda (x vx dt)
                   (declare (optimize speed) (double-float x vx dt))
                   (let ((next (+ x (* vx dt))))
                     (declare (double-float next))
                     (if (minusp next) 0d0 next))))
("doing float to pointer coercion (cost 13) to \"<return value>\"")

* (compiler-says '(lambda (x unused) (* x 2)))
("The variable UNUSED is defined but never used.")

* (compiler-says '(lambda (x unused) (declare (ignore unused)) (* x 2)))
NIL
```

Without types, the compiler gave three notes for one line of arithmetic.  The first says it couldn't apply an optimization because it couldn't tell whether the numbers were rationals; the other two, which `first` left out, say that it was forced to call the generic versions of `*` and `+`, at a cost of dozens of units where inline float or fixnum arithmetic would have cost a few, because it didn't know the arguments were floats or fixnums.  With the three variables declared `double-float`, the arithmetic was no trouble, but the compiler still had one note: the result had to be returned from the function, and a float returned to an unknown caller has to be boxed, which it reports as a cost it couldn't avoid.  The version that only returned a constant or the float, in the same function, kept the same note, for the same reason.

The last two forms are a different kind of message: a style warning about a variable that's never used, which `ignore` silences, by saying it's deliberate.  `compiler-says` collected that too, since a style warning is a warning.

Efficiency notes are a list of the places where your program pays for not saying what it knows.  They're worth reading in the inner loop, and only there: a program full of declarations everywhere is harder to read and change, for speed nobody will notice.  Declare the types in the code a profile shows is hot, and leave the rest as it was.

<ul class="pager">
  <li class="previous"><a href="/book/2-24-08-static-typing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-24-10-inference/">Next &raquo;</a><li>
</ul>
