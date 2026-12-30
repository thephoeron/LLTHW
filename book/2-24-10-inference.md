<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-24-00-compiler/">The Compiler</a></li>
  <li class="active">Type Inference and Efficiency Notes</li>
</ol>

## Exercise 2.24.10

# Type Inference and Efficiency Notes


A compiler that knows the types of a function's arguments can work out the types of much of what follows: the sum of two fixnums is an integer one bit wider, the result of `aref` on an array of floats is a float, a variable assigned only floats is a float.  This is *type inference*, and SBCL does a great deal of it, which is why a few declarations in the right places are usually enough.  It also works out the type a whole function returns, its *derived type*, which `describe` reports for a compiled function.

Inference finds mistakes as well as speed.  When the types the compiler derives for a value conflict with the type it's used as, the code can't run without an error, and SBCL warns at compile time, before the program runs at all, which is the most useful thing static typing does in any language.  The standard doesn't require an implementation to warn, and the warnings SBCL gives are one of its strengths; in LispWorks, compiling with `safety` and `speed` set as in Exercise 1.20.4 gives its own type warnings.

### In the REPL

```lisp
(load "bench.lisp")

(defun next-step (count)
  "Return the step after COUNT."
  (declare (fixnum count))
  (+ count 1))

(describe 'next-step)

(defun across (state)
  "Return the position across in STATE, a vector of four double-floats."
  (declare (type (simple-array double-float (4)) state))
  (aref state 0))

(describe 'across)

(compiler-says '(lambda (count) (declare (fixnum count)) (length count)))

(compiler-says '(lambda () (let ((speed "fast")) (declare (double-float speed)) (* speed 2))))

(compiler-says '(lambda (x) (declare (double-float x)) (if (plusp x) (sqrt x) (sqrt (- x)))))

(compiler-says '(lambda (x) (declare (double-float x) (optimize speed)) (sqrt x)))
```

### What You Should See

```lisp
* (load "bench.lisp")
T

* (defun next-step (count)
    "Return the step after COUNT."
    (declare (fixnum count))
    (+ count 1))
NEXT-STEP

* (describe 'next-step)
NEXT-STEP
  [symbol]

NEXT-STEP names a compiled function:
  Lambda-list: (COUNT)
  Derived type: (FUNCTION (FIXNUM)
                 (VALUES (INTEGER -4611686018427387903 4611686018427387904)
                         &OPTIONAL))
  Documentation:
    Return the step after COUNT.
  Source form:
    (LAMBDA (COUNT)
      "Return the step after COUNT."
      (DECLARE (FIXNUM COUNT))
      (BLOCK NEXT-STEP (+ COUNT 1)))

* (defun across (state)
    "Return the position across in STATE, a vector of four double-floats."
    (declare (type (simple-array double-float (4)) state))
    (aref state 0))
ACROSS

* (describe 'across)
ACROSS
  [symbol]

ACROSS names a compiled function:
  Lambda-list: (STATE)
  Derived type: (FUNCTION ((SIMPLE-ARRAY DOUBLE-FLOAT (4)))
                 (VALUES DOUBLE-FLOAT &OPTIONAL))
  Documentation:
    Return the position across in STATE, a vector of four double-floats.
  Source form:
    (LAMBDA (STATE)
      "Return the position across in STATE, a vector of four double-floats."
      (DECLARE (TYPE (SIMPLE-ARRAY DOUBLE-FLOAT (4)) STATE))
      (BLOCK ACROSS (AREF STATE 0)))

* (compiler-says '(lambda (count) (declare (fixnum count)) (length count)))
("deleting unreachable code" "Derived type of COUNT is
  (VALUES FIXNUM &OPTIONAL),
conflicting with its asserted type
  SEQUENCE.
See also:
  The SBCL Manual, Node \"Handling of Types\"")

* (compiler-says '(lambda () (let ((speed "fast")) (declare (double-float speed)) (* speed 2))))
("deleting unreachable code"
 "Constant \"fast\" conflicts with its asserted type DOUBLE-FLOAT.
See also:
  The SBCL Manual, Node \"Handling of Types\"")

* (compiler-says '(lambda (x) (declare (double-float x)) (if (plusp x) (sqrt x) (sqrt (- x)))))
NIL

* (compiler-says '(lambda (x) (declare (double-float x) (optimize speed)) (sqrt x)))
("unable to
  optimize
due to type uncertainty:
  The result is a (VALUES (OR (COMPLEX DOUBLE-FLOAT) (DOUBLE-FLOAT 0.0d0))
                          &OPTIONAL), not a (VALUES FLOAT &REST T).")
```

The derived type of `next-step` is an integer range one wider than a fixnum's on each side, since adding 1 to the largest fixnum leaves the fixnums, and SBCL doesn't assume it won't; the derived type of `across` is simply a double-float.

The two conflicts were caught at compile time, each with a note that the code after it, which could never be reached, had been deleted: a variable declared `fixnum` passed to `length`, which needs a sequence, and the string "fast" bound to a variable declared `double-float`.  Neither function was ever called, and neither needed to be.

The last two forms show inference reasoning about values.  In the first, the compiler knew that `x` was positive in one branch and negative in the other, and so that both square roots were of non-negative numbers and had real results, and it had nothing to say.  In the second, with `speed` at 3, it had to allow for `x` being negative, where the square root of a double-float is a complex number, and its note says so: it couldn't use the machine's square-root instruction, since the result might not be a float.  Declaring `x` to be `(double-float 0d0)`, a non-negative float, would tell it, and a numeric range is a type like any other.

<ul class="pager">
  <li class="previous"><a href="/book/2-24-09-declare/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-24-11-declaim/">Next &raquo;</a><li>
</ul>
