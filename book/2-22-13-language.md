<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-22-00-aspect-oriented/">Aspect-Oriented Programming</a></li>
  <li class="active">Reveille: A Language of Aspects</li>
</ol>

## Exercise 2.22.13

# Reveille: A Language of Aspects


The `aspect` class of Exercise 2.22.9 is made with `make-instance` and a list of keyword arguments, and its advice is a function whose parameters must be what `weave` will pass it, which nothing checks.  Reveille, the chapter's language, states an aspect the way aspect-oriented languages do, as a pointcut and its advice, with the advice's parameters written where they're used:

```lisp
(aspect "logging"
  (:on crewman)
  (:pointcut (named advance take-cover fire))
  (:after (order arguments)
    (push order *log*)))
```

`:on` names the class the advice is specialized on, `:pointcut` gives a pointcut expression, built from `named`, `named-like`, `specializes-on`, `all-of`, `any-of` and `none-of`, with names unquoted, and the advice is a clause of its kind, `:before`, `:after` or `:around`, with a parameter list and a body.  Around advice takes a third parameter, the function that calls the next method.  The form returns an unwoven aspect; it isn't a definer, and binds no name, so it can be stored, passed around and woven when wanted.

Add to the end of `aspects.lisp`:

```lisp
(defun pointcut-form (expression)
  "Return a Lisp form that makes the pointcut EXPRESSION describes."
  (ecase (first expression)
    (named `(named ,@(mapcar (lambda (name) `',name) (rest expression))))
    (named-like `(named-like ,(second expression)))
    (specializes-on `(specializes-on ',(second expression)))
    ((all-of any-of none-of) `(,(first expression) ,@(mapcar #'pointcut-form (rest expression))))))

(defmacro aspect (name &body clauses)
  "Return an unwoven aspect named NAME, from CLAUSES: (:ON CLASS), (:POINTCUT EXPRESSION), and one
advice clause, (:BEFORE (ORDER ARGUMENTS) FORM ...), (:AFTER (ORDER ARGUMENTS) FORM ...) or
(:AROUND (ORDER ARGUMENTS NEXT) FORM ...)."
  (let ((advice (find-if (lambda (clause) (member (first clause) '(:before :after :around))) clauses)))
    `(make-instance 'aspect
                    :name ,name
                    :class-name ',(second (assoc :on clauses))
                    :pointcut ,(pointcut-form (second (assoc :pointcut clauses)))
                    :kind ,(first advice)
                    :advice (lambda ,(second advice) ,@(cddr advice)))))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "drill.lisp")

(load "aspects.lisp")

(defvar *log* '()
  "Every order given, newest first.")

(macroexpand-1 '(aspect "logging"
                  (:on crewman)
                  (:pointcut (named advance take-cover fire))
                  (:after (order arguments) (declare (ignore arguments)) (push order *log*))))

(defparameter *logging*
  (aspect "logging"
    (:on crewman)
    (:pointcut (named advance take-cover fire))
    (:after (order arguments) (declare (ignore arguments)) (push order *log*))))

(defparameter *ration-fire*
  (aspect "ration fire"
    (:on crewman)
    (:pointcut (named-like "fire"))
    (:around (order arguments next)
      (declare (ignore order))
      (if (plusp (ammunition (first arguments)))
          (funcall next)
          "Hold fire: no ammunition."))))

(weave-aspect *logging*)

(weave-aspect *ration-fire*)

(defparameter *pat* (make-instance 'crewman :name "Pat" :ammunition 1))

(list (fire *pat* "the natives") (fire *pat* "the natives") (advance *pat* 5))

*log*
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "drill.lisp")
T

* (load "aspects.lisp")
T

* (defvar *log* '()
    "Every order given, newest first.")
*LOG*

* (macroexpand-1 '(aspect "logging"
                    (:on crewman)
                    (:pointcut (named advance take-cover fire))
                    (:after (order arguments) (declare (ignore arguments)) (push order *log*))))
(MAKE-INSTANCE 'ASPECT :NAME "logging" :CLASS-NAME 'CREWMAN :POINTCUT
               (NAMED 'ADVANCE 'TAKE-COVER 'FIRE) :KIND :AFTER :ADVICE
               (LAMBDA (ORDER ARGUMENTS)
                 (DECLARE (IGNORE ARGUMENTS))
                 (PUSH ORDER *LOG*)))
T

* (defparameter *logging*
    (aspect "logging"
      (:on crewman)
      (:pointcut (named advance take-cover fire))
      (:after (order arguments) (declare (ignore arguments)) (push order *log*))))
*LOGGING*

* (defparameter *ration-fire*
    (aspect "ration fire"
      (:on crewman)
      (:pointcut (named-like "fire"))
      (:around (order arguments next)
        (declare (ignore order))
        (if (plusp (ammunition (first arguments)))
            (funcall next)
            "Hold fire: no ammunition."))))
*RATION-FIRE*

* (weave-aspect *logging*)
#<ASPECT logging, woven at 3 join points>

* (weave-aspect *ration-fire*)
#<ASPECT ration fire, woven at 1 join point>

* (defparameter *pat* (make-instance 'crewman :name "Pat" :ammunition 1))
*PAT*

* (list (fire *pat* "the natives") (fire *pat* "the natives") (advance *pat* 5))
("Pat fires at the natives." "Hold fire: no ammunition."
 "Pat advances 5 metres.")

* *log*
(ADVANCE FIRE)
```

The expansion is a `make-instance` with the pointcut built from its expression, names quoted, and the advice as a `lambda` with the clause's parameters and body.  Two aspects were woven at once, the logging after advice on three orders and the rationing around advice on `fire`; they don't collide, because their methods have different qualifiers.  Pat fired his one round, was refused the second time, and advanced, and the refused order wasn't logged.

That last detail is aspect interaction, and it can surprise: an `:around` method wraps everything else, `:after` methods included, so when the rationing advice decided not to call the next method, the logging advice never ran, and the log records orders carried out, not orders given.  Whether that's right depends on what the log is for, which is a question of design no weaving mechanism can answer.

<ul class="pager">
  <li class="previous"><a href="/book/2-22-12-mixins/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-22-14-checking/">Next &raquo;</a><li>
</ul>
