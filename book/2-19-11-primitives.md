<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-19-00-vector-lisps/">Vector Lisps</a></li>
  <li class="active">Primitives</li>
</ol>

## Exercise 2.19.11

# Primitives


The *primitives* are the functions a language provides without defining them in itself: arithmetic, comparisons, and the operations on its data structures.  Vel borrows all of them from Common Lisp, as functions, and `vel-apply` calls them directly.  Writing them out one `define-global` at a time is error-prone, so they go in a table, a list of a Vel name and a Common Lisp function, installed by one function, which makes a fresh Vel with nothing but the primitives in it.

Most primitives are Common Lisp's own functions: arithmetic and comparisons work on numbers the same way in both languages.  The list operations are the ones this chapter wrote, and a few more are short lambdas: `list` builds a list from its arguments, which in Vel is a vector, and `eq` and `not` return `t` or `nil`, Vel's truth values.  `print` prints a value as Vel, on a line of its own, and returns it.

Add to the end of `vel.lisp`:

```lisp
(defparameter *primitives*
  (list (list '+ #'+) (list '- #'-) (list '* #'*) (list '/ #'/) (list 'mod #'mod)
        (list '= #'=) (list '< #'<) (list '> #'>) (list '<= #'<=) (list '>= #'>=)
        (list 'floor #'floor) (list 'eq #'eq) (list 'not #'vel-false-p)
        (list 'null #'vel-null) (list 'car #'vel-car) (list 'cdr #'vel-cdr) (list 'cons #'vel-cons)
        (list 'length #'vel-length) (list 'nth #'vel-nth) (list 'slice #'vel-slice)
        (list 'list #'vector)
        (list 'make-list (lambda (n) (make-array n :initial-element nil)))
        (list 'set-nth (lambda (index list value) (setf (aref list index) value)))
        (list 'print (lambda (object) (fresh-line) (vel-print object) (terpri) object)))
  "Each of Vel's primitive functions: its name in Vel, and the Lisp function that does its work.")

(defun reset-vel ()
  "Empty Vel's global environment, install its primitives, and return how many there are."
  (setf *global* (make-frame (make-array 0 :adjustable t :fill-pointer t)
                             (make-array 0 :adjustable t :fill-pointer t)
                             nil))
  (loop for (name function) in *primitives*
        do (define-global name function))
  (length *primitives*))

(defun run-vel (string)
  "Read STRING as Vel, evaluate it in the global environment, and return the value printed as Vel."
  (vel-print-to-string (vel-eval (vel-read-from-string string) *global*)))
```

### In the REPL

```lisp
(load "vel.lisp")

(reset-vel)

(run-vel "(list 1 (+ 1 1) 'three)")

(run-vel "(nth 2 (list 'lazarus 'minerva 'lapis 'lorelei))")

(run-vel "(slice '(a b c d e) 1 3)")

(run-vel "(not (eq 'lapis 'lorelei))")

(run-vel "(begin (print '(minerva says hello)) 'done)")

(run-vel "(define squares (make-list 5))")

(run-vel "(begin (set-nth 0 squares 0) (set-nth 1 squares 1) (set-nth 2 squares 4) squares)")

(run-vel "(mod 2360 7)")
```

### What You Should See

```lisp
* (load "vel.lisp")
T

* (reset-vel)
24

* (run-vel "(list 1 (+ 1 1) 'three)")
"(1 2 THREE)"

* (run-vel "(nth 2 (list 'lazarus 'minerva 'lapis 'lorelei))")
"LAPIS"

* (run-vel "(slice '(a b c d e) 1 3)")
"(B C)"

* (run-vel "(not (eq 'lapis 'lorelei))")
"T"

* (run-vel "(begin (print '(minerva says hello)) 'done)")
(MINERVA SAYS HELLO)
"DONE"

* (run-vel "(define squares (make-list 5))")
"SQUARES"

* (run-vel "(begin (set-nth 0 squares 0) (set-nth 1 squares 1) (set-nth 2 squares 4) squares)")
"(0 1 4 NIL NIL)"

* (run-vel "(mod 2360 7)")
"1"
```

`list` is Common Lisp's `vector`, given the evaluated arguments, which makes a Vel list in one step; `slice` takes its end optionally, as `vel-slice` does.  `print` wrote its argument on a line of its own, as Vel, before `begin` returned `done`.  `make-list` and `set-nth` are the index-based way to build a list: make it at its full length, then fill it in, which copies nothing, and the next exercise uses them.

Every name in the table is a symbol read in the current package, the same package Vel's reader interns its symbols in, so `car` in Vel source finds the binding for `car` here.  `reset-vel` replaces the whole global frame, which also throws away anything the REPL defined, the way restarting a Lisp does.

<ul class="pager">
  <li class="previous"><a href="/book/2-19-10-definitions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-19-12-repl/">Next &raquo;</a><li>
</ul>
