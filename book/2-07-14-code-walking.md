<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-07-00-metaprogramming/">Metaprogramming</a></li>
  <li class="active">Code Walking</li>
</ol>

## Exercise 2.7.14

# Code Walking


A *code walker* is a program that goes through code and understands it: which parts are forms to be evaluated, which are names being bound, and which are data.  Macros that look inside their bodies, like the checks of Part Two's languages, need some of that understanding.  It's harder than it looks, because Lisp code is a tree, but not every part of the tree is code.  `(quote x)` holds data, the first element of a `let` binding is a name, a `flet` defines functions, and a macro call could expand into anything.

The usual way to make walking manageable is to expand every macro in the code first, with a function like `macroexpand-all`, which the Standard doesn't have, but the trivial-macroexpand-all library provides portably.  What's left is built only from function calls and the twenty-five special operators, which a walker can understand one by one.

Here's a function that finds the variables a body assigns to with `setq`, which is what `setf` on a variable, `incf`, `push` and the rest expand into.

### In the REPL

```lisp
(ql:quickload "trivial-macroexpand-all" :silent t)

(defun naive-assigned (form)
  "Return the symbols FORM assigns with SETQ or SETF, by a naive tree walk."
  (cond ((atom form) '())
        ((member (first form) '(setq setf)) (list (second form)))
        (t (mapcan #'naive-assigned form))))

(defun assigned (form)
  "Return the variables FORM assigns, after expanding every macro in it."
  (let ((expanded (trivial-macroexpand-all:macroexpand-all form)))
    (labels ((walk (form)
               (cond ((atom form) '())
                     ((eq (first form) 'quote) '())
                     ((eq (first form) 'setq)
                      (append (loop for (variable) on (rest form) by #'cddr collect variable)
                              (mapcan #'walk (rest form))))
                     (t (mapcan #'walk form)))))
      (remove-duplicates (walk expanded)))))

(defparameter *body*
  '(let ((count 0) (log '()))
     (incf count)
     (push "started" log)
     (print '(setq ignored 1))
     (setf (car log) "begun")
     (values count log)))

(naive-assigned *body*)

(assigned *body*)
```

### What You Should See

```lisp
* (ql:quickload "trivial-macroexpand-all" :silent t)
("trivial-macroexpand-all")

* (defun naive-assigned (form)
    "Return the symbols FORM assigns with SETQ or SETF, by a naive tree walk."
    (cond ((atom form) '())
          ((member (first form) '(setq setf)) (list (second form)))
          (t (mapcan #'naive-assigned form))))
NAIVE-ASSIGNED

* (defun assigned (form)
    "Return the variables FORM assigns, after expanding every macro in it."
    (let ((expanded (trivial-macroexpand-all:macroexpand-all form)))
      (labels ((walk (form)
                 (cond ((atom form) '())
                       ((eq (first form) 'quote) '())
                       ((eq (first form) 'setq)
                        (append (loop for (variable) on (rest form) by #'cddr collect variable)
                                (mapcan #'walk (rest form))))
                       (t (mapcan #'walk form)))))
        (remove-duplicates (walk expanded)))))
ASSIGNED

* (defparameter *body*
    '(let ((count 0) (log '()))
       (incf count)
       (push "started" log)
       (print '(setq ignored 1))
       (setf (car log) "begun")
       (values count log)))
*BODY*

* (naive-assigned *body*)
(IGNORED (CAR LOG))

* (assigned *body*)
(COUNT LOG)
```

The naive walk gets it wrong both ways.  It misses `count` and `log`, which are assigned by `incf` and `push`, macros whose expansions it never looks at; and it reports `ignored`, which is only mentioned inside quoted data, and `(car log)`, which is a place, not a variable.

The walker after `macroexpand-all` gets it right: `incf` and `push` have become `setq`s, quoted data is skipped, and `(setf (car log) ...)` has become a call to a function that sets the `car`, so it isn't a variable assignment at all.  It still treats every other list as a list of forms, which is wrong for a few special operators, like the bindings of `let` and the lambda lists of `function`, but harmless here, because nothing in those positions is a `setq`.

That's the honest state of code walking in Common Lisp: expanding everything first solves the hardest part, and the rest is a case for each special operator that has non-form parts.  Full walkers, like the one in the hu.dwim.walker library, handle every case; the languages in Part Two avoid needing one by keeping their checks to the parts of the code they defined themselves, as the next four exercises do too.

<ul class="pager">
  <li class="previous"><a href="/book/2-07-13-environments/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-15-rewrite-language/">Next &raquo;</a><li>
</ul>
