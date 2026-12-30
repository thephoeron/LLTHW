<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-29-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">DSLs as Macros</li>
</ol>

## Exercise 1.29.3

# DSLs as Macros

An interpreter decides what a test means every time it runs.  A *compiler* decides once: it translates the test into ordinary Lisp code, and from then on only that code runs.  In Lisp, the natural place to put a compiler for a small language is a macro.

The work goes in a helper function, `compile-test`, which takes a test and returns the Lisp form that does the same job.  It has exactly the same shape as `holds-p`---a `case` on the operator, and recursion into the tests inside---but where `holds-p` returns true or false, `compile-test` returns code, built with the backquote syntax of Exercises 1.11.15--1.11.17.  The macro itself only wraps that code in a `lambda`.

### In the REPL

```lisp
(load "party.lisp")

(defun compile-test (test person)
  (case (first test)
    (is `(eq (getf ,person ,(second test)) ',(third test)))
    (and `(and ,@(mapcar (lambda (sub) (compile-test sub person))
                         (rest test))))
    (or `(or ,@(mapcar (lambda (sub) (compile-test sub person))
                       (rest test))))
    (not `(not ,(compile-test (second test) person)))
    (t (error "Unknown test: ~S" test))))

(defmacro person-test (test)
  (let ((person (gensym "PERSON")))
    `(lambda (,person)
       ,(compile-test test person))))

(compile-test '(is :role keeper) 'p)

(macroexpand-1 '(person-test (and (is :role advocate)
                                  (not (is :name betty)))))

(remove-if-not (person-test (or (is :role keeper) (is :role diplomat)))
               *party*)

(macroexpand-1 '(person-test (is-not :name betty)))
```

### What You Should See

```lisp
* (load "party.lisp")
T

* (defun compile-test (test person)
    (case (first test)
      (is `(eq (getf ,person ,(second test)) ',(third test)))
      (and `(and ,@(mapcar (lambda (sub) (compile-test sub person))
                           (rest test))))
      (or `(or ,@(mapcar (lambda (sub) (compile-test sub person))
                         (rest test))))
      (not `(not ,(compile-test (second test) person)))
      (t (error "Unknown test: ~S" test))))
COMPILE-TEST

* (defmacro person-test (test)
    (let ((person (gensym "PERSON")))
      `(lambda (,person)
         ,(compile-test test person))))
PERSON-TEST

* (compile-test '(is :role keeper) 'p)
(EQ (GETF P :ROLE) 'KEEPER)

* (macroexpand-1 '(person-test (and (is :role advocate)
                                    (not (is :name betty)))))
(LAMBDA (#:PERSON357)
  (AND (EQ (GETF #:PERSON357 :ROLE) 'REPORTER)
       (NOT (EQ (GETF #:PERSON357 :NAME) 'BETTY))))
T

* (remove-if-not (person-test (or (is :role keeper) (is :role diplomat)))
                 *party*)
((:NAME JOHN :ROLE KEEPER) (:NAME KIKU :ROLE DIPLOMAT))

* (macroexpand-1 '(person-test (is-not :name betty)))
;; Error (SIMPLE-ERROR): Unknown test: (IS-NOT :NAME BETTY)
```

Calling `compile-test` on its own shows you the translation: the test `(is :role keeper)` becomes the form `(eq (getf p :role) 'keeper)`, which is exactly what you'd have written by hand.  `macroexpand-1`, from Exercise 1.11.14, shows the whole expansion of `person-test`: a `lambda` whose body is a plain Lisp `and`, `eq` and `not`.  When the compiler compiles that `lambda`, the test language is gone.  Nothing is left to walk at run time.

The `lambda`'s parameter is made with `gensym`, as you learned in Exercise 1.11.18.  The tests themselves never contain Lisp code, so nothing in them could capture the name, but `gensym` costs nothing and keeps it that way if you add an operator later that does take Lisp code.  The numbers after `#:PERSON` count every `gensym` call in your Lisp session, so yours will be different.

Look at the last form.  The unknown operator is caught when the macro expands, before any code runs---and if `person-test` were inside a function in a file, it would be caught when the file was compiled.  Finding mistakes early is one of the best reasons to compile a DSL.

So why keep the interpreter at all?  Because a macro can only compile a test that's written in your source code.  If the test arrives while your program is running---typed by a user, or read from a file with `read`, as in Exercise 1.3.1---there's no source for a macro to expand, and `holds-p` is still the right tool.  Many DSLs keep both: an interpreter for data that arrives at run time, and a macro for programs written in the language.

<ul class="pager">
  <li class="previous"><a href="/book/1-29-02-dsls-as-data/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-29-04-problem-domains/">Next &raquo;</a><li>
</ul>
