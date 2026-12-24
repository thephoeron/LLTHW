<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-03-00-structured/">Structured Programming</a></li>
  <li class="active">Checking Exits</li>
</ol>

## Exercise 2.3.17

# Checking Exits


The structure of Dora's language makes it easy to check.  A walk down the program, statement by statement, can carry two things with it: the names of the loops around the current statement, and the variables that some `set` or `for` has given a value so far.  With those, two of the commonest mistakes can be caught before the program runs: an `exit` that names a loop it isn't inside, or that isn't inside any loop at all, and a variable that's used before anything sets it.  This is the same kind of check as Exercise 2.2.17, and it's simpler, because in a structured program, which loops surround a statement is written in the program's shape.

The variable check goes in the order the statements are written, so a variable has to be set by an earlier statement, or by an earlier one in an enclosing structure, before a later one can use it.

Add to the end of `dora.lisp`:

```lisp
(defun expression-variables (expression)
  "Return the symbols that EXPRESSION uses as variables, not as the names of
functions."
  (cond ((and (symbolp expression) expression (not (eq expression t))
              (not (keywordp expression)))
         (list expression))
        ((and (consp expression) (eq (first expression) 'quote))
         '())
        ((consp expression)
         (loop for argument in (rest expression)
               append (expression-variables argument)))
        (t '())))

(defun check-program (statements)
  "Signal an error if STATEMENTS exit a loop they aren't inside, or use a
variable before any SET or FOR gives it a value."
  (let ((known '()))
    (labels ((use (statement expression)
               (dolist (variable (expression-variables expression))
                 (unless (member variable known)
                   (error "~S uses ~S before any SET gives it a value."
                          statement variable))))
             (walk (statement loops)
               (destructuring-bind (keyword &rest arguments) statement
                 (ecase keyword
                   (set (use statement (second arguments))
                        (pushnew (first arguments) known))
                   (print (dolist (argument arguments)
                            (use statement argument)))
                   (if (use statement (first arguments))
                       (dolist (inner (remove :else (rest arguments)))
                         (walk inner loops)))
                   (while (use statement (first arguments))
                     (multiple-value-bind (name body) (loop-name (rest arguments))
                       (dolist (inner body)
                         (walk inner (cons name loops)))))
                   (repeat (multiple-value-bind (name body) (loop-name arguments)
                             (let ((until (position :until body)))
                               (dolist (inner (subseq body 0 until))
                                 (walk inner (cons name loops)))
                               (use statement (nth (1+ until) body)))))
                   (for (destructuring-bind (variable from start to end &rest rest)
                            arguments
                          (declare (ignore from to))
                          (use statement start)
                          (use statement end)
                          (pushnew variable known)
                          (multiple-value-bind (name body) (loop-name rest)
                            (dolist (inner body)
                              (walk inner (cons name loops))))))
                   (exit (cond ((null loops)
                                (error "~S isn't inside any loop." statement))
                               ((and arguments
                                     (not (member (first arguments) loops)))
                                (error "~S isn't inside a loop named ~S."
                                       statement (first arguments)))))))))
      (dolist (statement statements)
        (walk statement '())))))
```

Replace `dora` in `dora.lisp` with:

```lisp
(defmacro dora (&body statements)
  "Check STATEMENTS, a program in Dora's language, compile it into Lisp, and
run it."
  (check-program statements)
  `(let ,(mapcar (lambda (variable) (list variable 0))
                 (program-variables statements))
     ,@(compile-statements statements '())
     nil))
```

### In the REPL

```lisp
(load "dora.lisp")

(macroexpand-1 '(dora
                  (set i 3)
                  (while (> i 0)
                    (exit outer))))

(macroexpand-1 '(dora
                  (set i 3)
                  (exit)))

(macroexpand-1 '(dora
                  (set total (+ total 1))))

(macroexpand-1 '(dora
                  (set x 1)
                  (print x y)))

(dora
  (for i from 1 to 3 :named outer
    (for j from 1 to 3
      (if (= (* i j) 4)
          (print i "times" j "is 4")
          (exit outer)))))
```

### What You Should See

```lisp
* (load "dora.lisp")
T

* (macroexpand-1 '(dora
                    (set i 3)
                    (while (> i 0)
                      (exit outer))))
;; Error (SIMPLE-ERROR): (EXIT OUTER) isn't inside a loop named OUTER.

* (macroexpand-1 '(dora
                    (set i 3)
                    (exit)))
;; Error (SIMPLE-ERROR): (EXIT) isn't inside any loop.

* (macroexpand-1 '(dora
                    (set total (+ total 1))))
;; Error (SIMPLE-ERROR): (SET TOTAL (+ TOTAL 1)) uses TOTAL before any SET gives it a value.

* (macroexpand-1 '(dora
                    (set x 1)
                    (print x y)))
;; Error (SIMPLE-ERROR): (PRINT X Y) uses Y before any SET gives it a value.

* (dora
    (for i from 1 to 3 :named outer
      (for j from 1 to 3
        (if (= (* i j) 4)
            (print i "times" j "is 4")
            (exit outer)))))
2 times 2 is 4
NIL
```

Each of the four bad programs is refused while it's being expanded, and the error quotes the statement at fault and says what's wrong with it in the language's own terms: a loop name, a variable, a `set`.  The good program passes the check, since `(exit outer)` is inside a loop named `outer`, and finds that 2 times 2 is 4.

The walk is the same shape as the compiler in the last exercise, which is the advantage of a structured language: the list of loops around a statement that the compiler needs to choose a block is exactly what the check needs to know whether an exit is valid.  In Mike's BASIC, checking that a `goto` went somewhere sensible meant collecting every line number first; here, the structure carries the answer down to the statement that asks.

The variable check is stricter than it has to be.  A loop body that sets a variable on one pass and uses it on the next, after a `set` lower in the body, is refused, because the use comes first in the text.  That's a choice: it keeps the rule simple enough to state in one sentence, and the fix is always to set the variable before the loop.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-16-compiling/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-18-structuring-basic/">Next &raquo;</a><li>
</ul>
