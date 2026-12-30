<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-22-00-aspect-oriented/">Aspect-Oriented Programming</a></li>
  <li class="active">Checking Aspects</li>
</ol>

## Exercise 2.22.14

# Checking Aspects


The `aspect` macro sees the whole aspect when it expands, and can refuse, before anything is woven:

* a clause it doesn't know, or one given twice;
* an aspect without `:on` or `:pointcut`, or with no advice clause, or more than one;
* an `:on` that doesn't name a class, checked with `find-class` at expansion time, since weaving needs the class;
* a pointcut expression that isn't one of `named`, `named-like`, `specializes-on`, `all-of`, `any-of` and `none-of`, with the right arguments;
* advice whose parameter list isn't two symbols for `:before` and `:after`, or three for `:around`, which is what `weave` will call it with.

The last check catches the most common mistake, writing `:around` advice that forgets the `next` parameter, at the point where it's written, instead of as a wrong-number-of-arguments error the first time a woven method runs.  The errors are of their own condition type, `aspect-error`.

Add to the end of `aspects.lisp`:

```lisp
(define-condition aspect-error (error)
  ((part :initarg :part :reader aspect-error-part :documentation "The part of the aspect at fault.")
   (reason :initarg :reason :reader aspect-error-reason :documentation "What is wrong with it."))
  (:report (lambda (condition stream)
             (format stream "~A: ~S" (aspect-error-reason condition) (aspect-error-part condition))))
  (:documentation "Signalled at macroexpansion time when an ASPECT form states its aspect wrongly."))

(defun aspect-error (part reason)
  "Signal an ASPECT-ERROR about PART, for REASON."
  (error 'aspect-error :part part :reason reason))

(defun check-pointcut (expression)
  "Signal an ASPECT-ERROR unless EXPRESSION is a pointcut expression."
  (unless (consp expression)
    (aspect-error expression "A pointcut is a list starting with its kind"))
  (case (first expression)
    (named (unless (and (rest expression) (every #'symbolp (rest expression)))
             (aspect-error expression "NAMED takes one or more names")))
    (named-like (unless (and (= (length expression) 2) (stringp (second expression)))
                  (aspect-error expression "NAMED-LIKE takes one string")))
    (specializes-on (unless (and (= (length expression) 2) (symbolp (second expression)))
                      (aspect-error expression "SPECIALIZES-ON takes one class name")))
    ((all-of any-of none-of) (mapc #'check-pointcut (rest expression)))
    (t (aspect-error expression "The pointcut isn't NAMED, NAMED-LIKE, SPECIALIZES-ON, ALL-OF, ANY-OF or NONE-OF"))))

(defun check-aspect (clauses)
  "Signal an ASPECT-ERROR if CLAUSES don't state an aspect properly."
  (dolist (clause clauses)
    (unless (and (consp clause) (member (first clause) '(:on :pointcut :before :after :around)))
      (aspect-error clause "The clause isn't one of :on, :pointcut, :before, :after or :around"))
    (unless (= 1 (count (first clause) clauses :key #'first))
      (aspect-error clause "The clause is given more than once")))
  (dolist (key '(:on :pointcut))
    (unless (assoc key clauses)
      (aspect-error key "An aspect needs this clause")))
  (unless (and (symbolp (second (assoc :on clauses))) (find-class (second (assoc :on clauses)) nil))
    (aspect-error (assoc :on clauses) "The :on clause must name a class"))
  (check-pointcut (second (assoc :pointcut clauses)))
  (let ((advice (remove-if-not (lambda (clause) (member (first clause) '(:before :after :around))) clauses)))
    (unless (= (length advice) 1)
      (aspect-error advice "An aspect has exactly one :before, :after or :around clause"))
    (let ((parameters (second (first advice)))
          (wanted (if (eq (first (first advice)) :around) 3 2)))
      (unless (and (listp parameters) (= (length parameters) wanted) (every #'symbolp parameters))
        (aspect-error (first advice)
                      (format nil "~S advice takes ~D parameters: the order, its arguments~:[~;, and the next method~]"
                              (first (first advice)) wanted (= wanted 3)))))))
```

Replace `aspect` in `aspects.lisp` with:

```lisp
(defmacro aspect (name &body clauses)
  "Return an unwoven aspect named NAME, from CLAUSES: (:ON CLASS), (:POINTCUT EXPRESSION), and one
advice clause, (:BEFORE (ORDER ARGUMENTS) FORM ...), (:AFTER (ORDER ARGUMENTS) FORM ...) or
(:AROUND (ORDER ARGUMENTS NEXT) FORM ...); signal an ASPECT-ERROR if they don't state an aspect."
  (check-aspect clauses)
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

(macroexpand-1 '(aspect "a" (:on crewman) (:pointcut (named fire)) (:around (order arguments) (print order))))

(macroexpand-1 '(aspect "a" (:on native) (:pointcut (named fire)) (:after (order arguments) order)))

(macroexpand-1 '(aspect "a" (:on crewman) (:pointcut (called fire)) (:after (order arguments) order)))

(macroexpand-1 '(aspect "a" (:on crewman) (:pointcut (named-like fire)) (:after (order arguments) order)))

(macroexpand-1 '(aspect "a" (:on crewman) (:pointcut (named fire))))

(macroexpand-1 '(aspect "a" (:on crewman) (:pointcut (named fire)) (:after (o a) o) (:before (o a) o)))

(macroexpand-1 '(aspect "a" (:on crewman) (:poincut (named fire)) (:after (o a) o)))

(handler-case (macroexpand-1 '(aspect "a" (:on crewman) (:pointcut (all-of (named fire) (bogus))) (:after (o a) o)))
  (aspect-error (condition) (list (type-of condition) (aspect-error-part condition))))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "drill.lisp")
T

* (load "aspects.lisp")
T

* (macroexpand-1 '(aspect "a" (:on crewman) (:pointcut (named fire)) (:around (order arguments) (print order))))
;; Error (ERROR): :AROUND advice takes 3 parameters: the order, its arguments, and the next method: (:AROUND (ORDER ARGUMENTS) (PRINT ORDER))

* (macroexpand-1 '(aspect "a" (:on native) (:pointcut (named fire)) (:after (order arguments) order)))
;; Error (ERROR): The :on clause must name a class: (:ON NATIVE)

* (macroexpand-1 '(aspect "a" (:on crewman) (:pointcut (called fire)) (:after (order arguments) order)))
;; Error (ERROR): The pointcut isn't NAMED, NAMED-LIKE, SPECIALIZES-ON, ALL-OF, ANY-OF or NONE-OF: (CALLED FIRE)

* (macroexpand-1 '(aspect "a" (:on crewman) (:pointcut (named-like fire)) (:after (order arguments) order)))
;; Error (ERROR): NAMED-LIKE takes one string: (NAMED-LIKE FIRE)

* (macroexpand-1 '(aspect "a" (:on crewman) (:pointcut (named fire))))
;; Error (ERROR): An aspect has exactly one :before, :after or :around clause: NIL

* (macroexpand-1 '(aspect "a" (:on crewman) (:pointcut (named fire)) (:after (o a) o) (:before (o a) o)))
;; Error (ERROR): An aspect has exactly one :before, :after or :around clause: ((:AFTER (O A) O) (:BEFORE (O A) O))

* (macroexpand-1 '(aspect "a" (:on crewman) (:poincut (named fire)) (:after (o a) o)))
;; Error (ERROR): The clause isn't one of :on, :pointcut, :before, :after or :around: (:POINCUT (NAMED FIRE))

* (handler-case (macroexpand-1 '(aspect "a" (:on crewman) (:pointcut (all-of (named fire) (bogus))) (:after (o a) o)))
    (aspect-error (condition) (list (type-of condition) (aspect-error-part condition))))
(ASPECT-ERROR (BOGUS))
```

Each malformed aspect was refused as it expanded: around advice with two parameters, the `:on` clause naming no class, an unknown pointcut, `named-like` given a symbol instead of a string, an aspect with no advice, one with two, and a misspelled `:pointcut`, reported as an unknown clause.  The error object names the part at fault, here the bogus pointcut nested inside `all-of`, which the check found by recursing.

The check of `:on` looks the class up when the macro expands, so an aspect must come after its class is defined, in a file loaded or compiled after the class's file, which is the usual order anyway.  What the macro can't check is whether the pointcut will choose anything: an aspect whose pointcut matches no generic function weaves at no join points, silently, and its printed state, woven at zero join points, is the only sign.

<ul class="pager">
  <li class="previous"><a href="/book/2-22-13-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-22-15-dynamic/">Next &raquo;</a><li>
</ul>
