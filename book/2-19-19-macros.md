<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-19-00-vector-lisps/">Vector Lisps</a></li>
  <li class="active">Macros and Quasiquote</li>
</ol>

## Extra Credit Exercise 2.19.19

# Macros and Quasiquote


A Lisp whose code is data can let programs write code, and macros are how: a *macro* is a function from code to code, run on a form's unevaluated arguments, whose result is evaluated in the form's place.  In Vel, the code a macro receives and returns is vectors, so a macro builds vectors, and building them by hand, with `list` and `cons`, is as tedious as building lists by hand in Common Lisp.  *Quasiquote*, Common Lisp's backquote from Chapter 2.7, is the remedy: a template, written with a backquote, in which a comma marks a part to evaluate and insert, and a comma followed by an at sign marks one whose elements are spliced in.

Vel's reader turns the three marks into vectors starting with `quasiquote`, `unquote` and `unquote-splicing`, and the evaluator treats `quasiquote` as a special form that copies its template, evaluating and inserting the marked parts, building vectors as it goes.  Macros are defined with `define-macro`, which has the same shape as `define` for functions, and kept in a table of their own; the evaluator checks it before the special forms, and expands a macro call before evaluating it.  These macros are run by the interpreter only; the compiler of Exercise 2.19.14 would need the same expansion step, at macroexpansion time, which is left as an exercise.

Add to the end of `vel.lisp`:

```lisp
(set-macro-character #\` (lambda (stream char)
                           (declare (ignore char))
                           (vector 'quasiquote (read stream t nil t)))
                     nil *vel-readtable*)

(set-macro-character #\, (lambda (stream char)
                           (declare (ignore char))
                           (if (char= (peek-char nil stream t nil t) #\@)
                               (progn (read-char stream t nil t)
                                      (vector 'unquote-splicing (read stream t nil t)))
                               (vector 'unquote (read stream t nil t))))
                     nil *vel-readtable*)

(defvar *macros* (make-hash-table)
  "A hash table from the name of each Vel macro to the closure that expands it.")

(defun marked-p (form mark)
  "Return true if FORM is a Vel list of two elements whose first is the symbol MARK."
  (and (vel-list-p form) (= (vel-length form) 2) (eq (vel-car form) mark)))

(defun quasi (template frame)
  "Return a copy of the Vel TEMPLATE, with each UNQUOTE form replaced by its value in FRAME, and the
elements of each UNQUOTE-SPLICING form's value spliced in."
  (cond ((marked-p template 'unquote) (vel-eval (vel-nth 1 template) frame))
        ((and (vel-list-p template) (not (vel-null template)))
         (coerce (loop for element across template
                       if (marked-p element 'unquote-splicing)
                         append (coerce (vel-eval (vel-nth 1 element) frame) 'list)
                       else
                         collect (quasi element frame))
                 'simple-vector))
        (t template)))

(setf (gethash 'quasiquote *special-forms*)
      (lambda (form frame)
        (quasi (vel-nth 1 form) frame)))

(setf (gethash 'define-macro *special-forms*)
      (lambda (form frame)
        (let ((target (vel-nth 1 form)))
          (setf (gethash (vel-car target) *macros*)
                (make-closure (vel-cdr target) (vel-slice form 2) frame))
          (vel-car target))))

(defun vel-expand (form)
  "Return FORM with its macro, if its first element names one, expanded, repeatedly, until it doesn't."
  (loop while (and (vel-list-p form) (not (vel-null form)) (symbolp (vel-car form))
                   (gethash (vel-car form) *macros*))
        do (setf form (vel-apply (gethash (vel-car form) *macros*) (vel-cdr form))))
  form)
```

Replace `vel-eval` in `vel.lisp` with:

```lisp
(defun vel-eval (form frame)
  "Evaluate the Vel FORM in the environment FRAME, expanding any macro call first, and return its value."
  (let ((form (vel-expand form)))
    (cond ((symbolp form)
           (if (or (null form) (eq form t)) form (lookup form frame)))
          ((or (not (vel-list-p form)) (vel-null form))
           form)
          (t (let ((special (and (symbolp (vel-car form)) (gethash (vel-car form) *special-forms*))))
               (if special
                   (funcall special form frame)
                   (vel-apply (vel-eval (vel-car form) frame)
                              (map 'vector (lambda (argument) (vel-eval argument frame)) (vel-cdr form)))))))))
```

### In the REPL

```lisp
(load "vel.lisp")

(reset-vel)

(vel-read-from-string "`(if ,test () ,@body)")

(run-vel "(begin (define crew '(lapis lorelei)) `(crew ,crew members ,@crew))")

(run-vel "(define-macro (unless test then) `(if ,test () ,then))")

(vel-print-to-string (vel-expand (vel-read-from-string "(unless (< x 3) 'big)")))

(run-vel "(unless (< 5 3) 'big)")

(run-vel "(define-macro (incf! name) `(define ,name (+ ,name 1)))")

(run-vel "(begin (define voyages 6) (incf! voyages) (incf! voyages) voyages)")

(run-vel "(define-macro (unless-all tests then) `(if (not (begin ,@tests)) ,then))")

(run-vel "(unless-all ((print 'checking) ()) 'done)")
```

### What You Should See

```lisp
* (load "vel.lisp")
T

* (reset-vel)
24

* (vel-read-from-string "`(if ,test () ,@body)")
#(QUASIQUOTE #(IF #(UNQUOTE TEST) #() #(UNQUOTE-SPLICING BODY)))

* (run-vel "(begin (define crew '(lapis lorelei)) `(crew ,crew members ,@crew))")
"(CREW (LAPIS LORELEI) MEMBERS LAPIS LORELEI)"

* (run-vel "(define-macro (unless test then) `(if ,test () ,then))")
"UNLESS"

* (vel-print-to-string (vel-expand (vel-read-from-string "(unless (< x 3) 'big)")))
"(IF (< X 3) () 'BIG)"

* (run-vel "(unless (< 5 3) 'big)")
"BIG"

* (run-vel "(define-macro (incf! name) `(define ,name (+ ,name 1)))")
"INCF!"

* (run-vel "(begin (define voyages 6) (incf! voyages) (incf! voyages) voyages)")
"8"

* (run-vel "(define-macro (unless-all tests then) `(if (not (begin ,@tests)) ,then))")
"UNLESS-ALL"

* (run-vel "(unless-all ((print 'checking) ()) 'done)")
CHECKING
"DONE"
```

The backquoted template reads as nested vectors with the three marks in them, and evaluating it inserted the crew's list in one place and spliced its elements in another.  `unless` expanded into an `if`, and evaluated to `big`.  `incf!` expands into a `define`, which is the Vel equivalent of `setf` on a global, and ran twice, so the six voyages became eight.  The last macro splices its first argument, a list of forms, into a `begin`, and the `print` inside it ran when the expansion was evaluated, not when it was built.

These macros have the problems of all non-hygienic macros, which Chapter 2.7 discussed: a macro's template can capture a variable from the place it's used, and nothing like `gensym` exists in Vel yet, though a primitive that returns Common Lisp's `gensym` would be enough to add it.  `vel-expand` expands only the outermost form, and the evaluator calls it again for every form it evaluates, so nested macro calls expand as they're reached.

<ul class="pager">
  <li class="previous"><a href="/book/2-19-18-costs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-19-20-tail-calls/">Next &raquo;</a><li>
</ul>
