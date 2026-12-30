<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-02-00-imperative/">Imperative Programming</a></li>
  <li class="active">Checking a Program before It Runs</li>
</ol>

## Exercise 2.2.17

# Checking a Program before It Runs


A macro runs when the code that uses it is compiled, before the program it writes ever runs, and it can see the whole program while it does.  That makes a macro the right place to check a little language for the mistakes its users are likely to make, and to refuse a bad program with an error that speaks the language's own terms.  This is Paradigm-Oriented Programming at work: the frame defines what a correct program is, and the macro enforces it.

For Mike's BASIC, the two worst mistakes are a jump to a line that doesn't exist, which in a `tagbody` would give an unhelpful error about a missing tag, and a variable that's used but never set, which would quietly be 0, or worse, would refer to some variable outside the program.  Both can be checked from the program alone.

Add to the end of `basic.lisp`:

```lisp
(defun jump-targets (lines)
  "Return every line number that a GOTO, IF or GOSUB in LINES jumps to."
  (loop for line in lines
        for target = (case (second line)
                       ((goto gosub) (third line))
                       (if (fifth line)))
        when target
          collect target))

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

(defun check-program (lines)
  "Signal an error if LINES jump to a line that doesn't exist, or use a
variable that no LET statement sets."
  (let ((numbers (mapcar #'first lines))
        (variables (basic-variables lines)))
    (dolist (target (jump-targets lines))
      (unless (member target numbers)
        (error "Line ~D doesn't exist, but the program jumps to it." target)))
    (dolist (line lines)
      (let ((expressions (case (second line)
                           (let (list (fourth line)))
                           (print (cddr line))
                           (if (list (third line))))))
        (dolist (variable (remove-duplicates
                           (mapcan #'expression-variables expressions)))
          (unless (member variable variables)
            (error "Line ~D uses ~S, which no LET statement sets."
                   (first line) variable)))))))
```

The macro needs only one new line, a call to `check-program` as the first form of its body, so that every program is checked before it's compiled.

Replace `basic` in `basic.lisp` with:

```lisp
(defmacro basic (&body lines)
  "Check LINES, a program in Mike's BASIC, compile it into a TAGBODY, and
run it."
  (check-program lines)
  (let ((stack (gensym "STACK")) (end (gensym "END")) (back (gensym "BACK")))
    `(let (,@(mapcar (lambda (variable) (list variable 0))
                     (basic-variables lines))
           (,stack '()))
       (declare (ignorable ,stack))
       (tagbody
          ,@(loop for line in lines
                  append (cons (first line)
                               (compile-line line lines stack end back)))
          (go ,end)
          ,back
          (case (pop ,stack)
            ,@(loop for target in (return-lines lines)
                    collect `(,target (go ,target))))
          ,end))))
```

### In the REPL

```lisp
(load "basic.lisp")

(jump-targets '((10 goto 30) (20 if (> x 1) goto 10) (30 gosub 20)))

(expression-variables '(+ (* d d) n 'yes))

(macroexpand-1 '(basic
                  (10 let i 3)
                  (20 if (> i 0) goto 99)
                  (30 end)))

(macroexpand-1 '(basic
                  (10 let total 0)
                  (20 let total (+ total price))
                  (30 print total)))

(basic
  (10 let i 2)
  (20 print "Two squared is" (* i i))
  (30 end))
```

### What You Should See

```lisp
* (load "basic.lisp")
T

* (jump-targets '((10 goto 30) (20 if (> x 1) goto 10) (30 gosub 20)))
(30 10 20)

* (expression-variables '(+ (* d d) n 'yes))
(D D N)

* (macroexpand-1 '(basic
                    (10 let i 3)
                    (20 if (> i 0) goto 99)
                    (30 end)))
;; Error (SIMPLE-ERROR): Line 99 doesn't exist, but the program jumps to it.

* (macroexpand-1 '(basic
                    (10 let total 0)
                    (20 let total (+ total price))
                    (30 print total)))
;; Error (SIMPLE-ERROR): Line 20 uses PRICE, which no LET statement sets.

* (basic
    (10 let i 2)
    (20 print "Two squared is" (* i i))
    (30 end))
Two squared is 4
NIL
```

`expression-variables` walks an expression and keeps the symbols in argument positions, skipping the function in the first position, quoted data, keywords, `t` and `nil`, so `(+ (* d d) n 'yes)` uses `d` and `n` but not `yes`.  It lists `d` twice, once for each use, and `check-program` removes the duplicates.  It's a rough walker, because it treats every list as a function call, but every expression in Mike's BASIC is one, and the check only has to be right for the language it guards.

The two bad programs never run: the macro signals an error while it's being expanded, and the error names the line and the mistake.  If the same programs were inside a `defun`, the error would come when the `defun` was compiled, as SBCL turns an error during macroexpansion into a compiler error, and the function would signal it if you called it anyway.  A jump to line 99 in a program you never run is still caught, and that's what a check at compile time catches that a test at run time might miss: the branch nobody's test went down.

<ul class="pager">
  <li class="previous"><a href="/book/2-02-16-gosub/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-02-18-running/">Next &raquo;</a><li>
</ul>
