<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-03-00-structured/">Structured Programming</a></li>
  <li class="active">Compiling Dora's Language</li>
</ol>

## Exercise 2.3.16

# Compiling Dora's Language


Each statement in Dora's language has a direct translation into Lisp.  `set` becomes `setf`, `print` becomes `format`, and `if` becomes `if` with a `progn` on each side.  The loops become `loop` inside a `block`: the block gets the loop's name, or a name made by `gensym` if it has none, and `exit` becomes `return-from` that block.  The compiler passes a list of the names of the loops around each statement down as it goes, innermost first, so that an `exit` with no name knows which loop it leaves.

Create `dora.lisp`:

```lisp
;;;; dora.lisp -- Dora's structured language, compiled into Lisp

(defun split-else (statements)
  "Return the statements of STATEMENTS before :ELSE, and those after it."
  (let ((position (position :else statements)))
    (if position
        (values (subseq statements 0 position) (subseq statements (1+ position)))
        (values statements '()))))

(defun loop-name (arguments)
  "Return the name that :NAMED gives at the start of ARGUMENTS, or NIL, and
the arguments after it."
  (if (eq (first arguments) :named)
      (values (second arguments) (cddr arguments))
      (values nil arguments)))

(defun compile-statement (statement loops)
  "Return the Lisp code for STATEMENT.  LOOPS lists the block names of the
loops around it, innermost first."
  (destructuring-bind (keyword &rest arguments) statement
    (ecase keyword
      (set `(setf ,(first arguments) ,(second arguments)))
      (print `(format t "~{~A~^ ~}~%" (list ,@arguments)))
      (if (multiple-value-bind (then else) (split-else (rest arguments))
            `(if ,(first arguments)
                 (progn ,@(compile-statements then loops))
                 (progn ,@(compile-statements else loops)))))
      (while (multiple-value-bind (name body) (loop-name (rest arguments))
               (let ((block (or name (gensym "WHILE"))))
                 `(block ,block
                    (loop (unless ,(first arguments) (return-from ,block))
                          ,@(compile-statements body (cons block loops)))))))
      (repeat (multiple-value-bind (name body) (loop-name arguments)
                (let ((block (or name (gensym "REPEAT")))
                      (until (position :until body)))
                  `(block ,block
                     (loop ,@(compile-statements (subseq body 0 until)
                                                 (cons block loops))
                           (when ,(nth (1+ until) body) (return-from ,block)))))))
      (for (destructuring-bind (variable from start to end &rest rest) arguments
             (declare (ignore from to))
             (multiple-value-bind (name body) (loop-name rest)
               (let ((block (or name (gensym "FOR"))))
                 `(block ,block
                    (setf ,variable ,start)
                    (loop (when (> ,variable ,end) (return-from ,block))
                          ,@(compile-statements body (cons block loops))
                          (incf ,variable)))))))
      (exit `(return-from ,(if arguments (first arguments) (first loops)) nil)))))

(defun compile-statements (statements loops)
  "Return the Lisp code for each of STATEMENTS, inside LOOPS."
  (mapcar (lambda (statement) (compile-statement statement loops)) statements))

(defun program-variables (statements)
  "Return the variables that STATEMENTS set with SET or FOR, at any depth."
  (let ((variables '()))
    (labels ((walk (statement)
               (case (first statement)
                 ((set for) (pushnew (second statement) variables)))
               (when (member (first statement) '(if while repeat for))
                 (mapc #'walk (remove-if-not #'consp (rest statement))))))
      (mapc #'walk statements))
    (nreverse variables)))

(defmacro dora (&body statements)
  "Compile STATEMENTS, a program in Dora's language, into Lisp, and run it."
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
                  (repeat (print "Count" i)
                          (set i (- i 1))
                          :until (= i 0))
                  (print "Liftoff")))

(dora
  (set i 3)
  (repeat (print "Count" i)
          (set i (- i 1))
          :until (= i 0))
  (print "Liftoff"))

(dora
  (set count 0)
  (for n from 2 to 30
    (set prime t)
    (for d from 2 to (isqrt n)
      (if (zerop (mod n d))
          (set prime nil)
          (exit)))
    (if prime (set count (+ count 1))))
  (print "Primes below 31:" count))

(dora
  (for i from 0 to 3 :named fore
    (for j from 0 to 3
      (if (= (+ (nth i '(12 30 45 61)) (nth j '(8 22 37 50))) 82)
          (print "Crates" i "and" j)
          (exit fore)))))
```

### What You Should See

```lisp
* (load "dora.lisp")
T

* (macroexpand-1 '(dora
                    (set i 3)
                    (repeat (print "Count" i)
                            (set i (- i 1))
                            :until (= i 0))
                    (print "Liftoff")))
(LET ((I 0))
  (SETF I 3)
  (BLOCK #:REPEAT667
    (LOOP (FORMAT T "~{~A~^ ~}~%" (LIST "Count" I))
          (SETF I (- I 1))
          (WHEN (= I 0) (RETURN-FROM #:REPEAT667))))
  (FORMAT T "~{~A~^ ~}~%" (LIST "Liftoff"))
  NIL)
T

* (dora
    (set i 3)
    (repeat (print "Count" i)
            (set i (- i 1))
            :until (= i 0))
    (print "Liftoff"))
Count 3
Count 2
Count 1
Liftoff
NIL

* (dora
    (set count 0)
    (for n from 2 to 30
      (set prime t)
      (for d from 2 to (isqrt n)
        (if (zerop (mod n d))
            (set prime nil)
            (exit)))
      (if prime (set count (+ count 1))))
    (print "Primes below 31:" count))
Primes below 31: 10
NIL

* (dora
    (for i from 0 to 3 :named fore
      (for j from 0 to 3
        (if (= (+ (nth i '(12 30 45 61)) (nth j '(8 22 37 50))) 82)
            (print "Crates" i "and" j)
            (exit fore)))))
Crates 2 and 2
NIL
```

The expansion of the countdown is a `let` for `i`, a `setf`, and a `block` around a `loop` that runs the two statements and then tests, which is the code you'd write by hand with what this chapter has covered.  There's a `return-from` in it, but no tag and no `go`: the jumps are all exits from blocks.

The primes program counts the 10 primes from 2 to 30, with an `exit` that leaves the inner `for` as soon as a divisor turns up, and the crate search finds 45 and 37 at positions 2 and 2 and leaves both loops at once, through the outer loop's name.  `program-variables` finds `prime` and `d` inside the loops as well as `count` and `n`, so all four get bindings, even though they're set inside the structure.

The next exercise adds checks.  As it stands, an `exit` that names a loop that isn't there compiles into a `return-from` that Lisp rejects with its own message, about a block, which says nothing about Dora's language.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-15-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-17-checking/">Next &raquo;</a><li>
</ul>
