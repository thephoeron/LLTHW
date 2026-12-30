<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-24-00-compiler/">The Compiler</a></li>
  <li class="active">PROCLAIM and DECLAIM</li>
</ol>

## Exercise 2.24.11

# PROCLAIM and DECLAIM


`declare` is local; a *proclamation* is global, and applies to all code compiled after it.  `proclaim` is a function, so it makes its proclamation when it's called, at run time, and `declaim` is a macro that expands into the same proclamation, and also makes it at compile time when it appears at the top level of a file being compiled, so that the rest of the file is compiled with it.  That's why files use `declaim`, as Exercises 1.20.4 and 1.20.6 did with `optimize` and `inline`: a `proclaim` at the top of a file wouldn't take effect until the file was loaded, after it had already been compiled.

The standard leaves it unspecified whether a `declaim` made while compiling a file lasts after the file is compiled.  SBCL restores the `optimize` policy when `compile-file` finishes, so a `(declaim (optimize speed))` in one file doesn't leak into the next; other implementations needn't.

An `ftype` proclamation declares the type of a function, its arguments and its values, the way `type` declares a variable's: `(declaim (ftype (function (double-float) double-float) half))`.  The compiler checks calls against it, wherever they are, and in SBCL the function's own definition checks its arguments against it too.  `sb-cltl2:declaration-information`, from SBCL's contrib module `sb-cltl2`, which implements the environment access of *Common Lisp the Language*, second edition, reports the current `optimize` policy.

Create `policy.lisp`:

```lisp
;;;; policy.lisp --- a file compiled with its own policy

(declaim (optimize (speed 3) (safety 1)))

(defun policy-while-compiling ()
  "Return the SPEED and SAFETY in force when this file was compiled."
  #.(list 'quote (remove-if-not (lambda (quality) (member (first quality) '(speed safety)))
                                (sb-cltl2:declaration-information 'optimize))))
```

### In the REPL

```lisp
(require :sb-cltl2)

(load "bench.lisp")

(defun policy ()
  "Return the SPEED and SAFETY qualities of the current global policy."
  (remove-if-not (lambda (quality) (member (first quality) '(speed safety)))
                 (sb-cltl2:declaration-information 'optimize)))

(policy)

(proclaim '(optimize (speed 2)))

(policy)

(proclaim '(optimize (speed 1)))

(load (compile-file "policy.lisp"))

(policy-while-compiling)

(policy)

(declaim (ftype (function (double-float) double-float) half))

(defun half (x)
  "Return half of X."
  (/ x 2))

(half 3d0)

(half 3)

(compiler-says '(lambda () (half 3)))
```

### What You Should See

```lisp
* (require :sb-cltl2)
("SB-CLTL2")

* (load "bench.lisp")
T

* (defun policy ()
    "Return the SPEED and SAFETY qualities of the current global policy."
    (remove-if-not (lambda (quality) (member (first quality) '(speed safety)))
                   (sb-cltl2:declaration-information 'optimize)))
POLICY

* (policy)
((SPEED 1) (SAFETY 1))

* (proclaim '(optimize (speed 2)))

* (policy)
((SPEED 2) (SAFETY 1))

* (proclaim '(optimize (speed 1)))

* (load (compile-file "policy.lisp"))
T

* (policy-while-compiling)
((SPEED 3) (SAFETY 1))

* (policy)
((SPEED 1) (SAFETY 1))

* (declaim (ftype (function (double-float) double-float) half))
(HALF)

* (defun half (x)
    "Return half of X."
    (/ x 2))
HALF

* (half 3d0)
1.5d0

* (half 3)
;; Error (TYPE-ERROR): The value 3 is not of type DOUBLE-FLOAT

* (compiler-says '(lambda () (half 3)))
("deleting unreachable code"
 "Constant 3 conflicts with its asserted type DOUBLE-FLOAT.
See also:
  The SBCL Manual, Node \"Handling of Types\"")
```

`proclaim` changed the global policy as soon as it was called, and the second call put it back, which matters, since a policy left at the wrong setting affects every function compiled afterwards.  The `declaim` in `policy.lisp` was in force while the file was compiled, which the `#.` form recorded by reading the policy at that moment, and SBCL put the global policy back afterwards.

The `ftype` proclamation did both of its jobs.  `half`, defined with no declarations of its own, refused an integer at run time, and a call with an integer, compiled later, was warned about at compile time, by the compiler checking the call against the proclaimed type.  An `ftype` proclamation is a promise about every call to the function, in every file, which makes it the most useful kind of declaration for functions other code calls, and the most important to keep true when the function changes.

<ul class="pager">
  <li class="previous"><a href="/book/2-24-10-inference/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-24-12-eval-when/">Next &raquo;</a><li>
</ul>
