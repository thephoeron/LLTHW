<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-02-00-imperative/">Imperative Programming</a></li>
  <li class="active">Compiling BASIC into TAGBODY</li>
</ol>

## Exercise 2.2.15

# Compiling BASIC into TAGBODY


A BASIC program and a `tagbody` have the same shape: a sequence of statements, some of them labelled, run in order unless a jump says otherwise.  So compiling Mike's BASIC into Lisp is a matter of translating each line, and wrapping the result in a `tagbody` with a `let` around it for the variables.  Line numbers are integers, and integers are tags, so each line number can be its own tag.

The compiler is a macro, `basic`, with two helper functions that do the work at macroexpansion time: one finds the variables the program sets, and one translates each line.  Keeping the work in functions, as Chapter 1.29 did, means you can call and test them on their own.

Create `basic.lisp`:

```lisp
;;;; basic.lisp -- Mike's BASIC, compiled into TAGBODY

(defun basic-variables (lines)
  "Return the variables that the LET statements in LINES assign."
  (remove-duplicates
   (loop for (nil keyword variable) in lines
         when (eq keyword 'let)
           collect variable)))

(defun compile-line (line end)
  "Return the statements that LINE compiles into, after its tag.  END is the
tag that the END statement jumps to."
  (destructuring-bind (number keyword &rest arguments) line
    (declare (ignore number))
    (ecase keyword
      (let `((setf ,(first arguments) ,(second arguments))))
      (print `((format t "~{~A~^ ~}~%" (list ,@arguments))))
      (if `((when ,(first arguments) (go ,(third arguments)))))
      (goto `((go ,(first arguments))))
      (end `((go ,end))))))

(defmacro basic (&body lines)
  "Compile LINES, a program in Mike's BASIC, into a TAGBODY, and run it."
  (let ((end (gensym "END")))
    `(let ,(mapcar (lambda (variable) (list variable 0))
                   (basic-variables lines))
       (tagbody
          ,@(loop for line in lines
                  append (cons (first line) (compile-line line end)))
          ,end))))
```

### In the REPL

```lisp
(load "basic.lisp")

(basic-variables '((10 let i 3) (20 print i) (30 let j i) (40 let i 0)))

(compile-line '(40 if (> i 0) goto 20) 'end)

(macroexpand-1 '(basic
                  (10 let i 3)
                  (20 print "Count" i)
                  (30 let i (- i 1))
                  (40 if (> i 0) goto 20)
                  (50 print "Liftoff")
                  (60 end)))

(basic
  (10 let i 3)
  (20 print "Count" i)
  (30 let i (- i 1))
  (40 if (> i 0) goto 20)
  (50 print "Liftoff")
  (60 end))
```

### What You Should See

```lisp
* (load "basic.lisp")
T

* (basic-variables '((10 let i 3) (20 print i) (30 let j i) (40 let i 0)))
(J I)

* (compile-line '(40 if (> i 0) goto 20) 'end)
((WHEN (> I 0) (GO 20)))

* (macroexpand-1 '(basic
                    (10 let i 3)
                    (20 print "Count" i)
                    (30 let i (- i 1))
                    (40 if (> i 0) goto 20)
                    (50 print "Liftoff")
                    (60 end)))
(LET ((I 0))
  (TAGBODY
   10
    (SETF I 3)
   20
    (FORMAT T "~{~A~^ ~}~%" (LIST "Count" I))
   30
    (SETF I (- I 1))
   40
    (WHEN (> I 0) (GO 20))
   50
    (FORMAT T "~{~A~^ ~}~%" (LIST "Liftoff"))
   60
    (GO #:END680)
   #:END680))
T

* (basic
    (10 let i 3)
    (20 print "Count" i)
    (30 let i (- i 1))
    (40 if (> i 0) goto 20)
    (50 print "Liftoff")
    (60 end))
Count 3
Count 2
Count 1
Liftoff
NIL
```

The expansion is the code you'd have written by hand with what you learned in Exercises 2.2.6 to 2.2.8: a `let` for `i`, and a `tagbody` with a tag for each line, a `setf` for each `let`, a `when` around a `go` for each `if`, and a `go` to a tag made by `gensym` for `end`.  Every variable starts at 0, as in most BASICs, so a program that forgets to set one still runs.

Because the program becomes ordinary Lisp code, the compiler that runs on it is SBCL's own: a BASIC program inside a `defun` is compiled to machine code along with the rest of the function, and runs as fast as the Lisp it became.  That's the advantage of compiling a language into its host instead of interpreting it, and you'll measure it in Exercise 2.2.18.

`compile-line` returns a *list* of statements for each line, even though each line here needs only one.  That leaves room for a statement that needs several, and the next one, `gosub`, does.

<ul class="pager">
  <li class="previous"><a href="/book/2-02-14-tiny-basic/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-02-16-gosub/">Next &raquo;</a><li>
</ul>
