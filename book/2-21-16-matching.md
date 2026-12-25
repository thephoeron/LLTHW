<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-21-00-mop/">The Metaobject Protocol</a></li>
  <li class="active">Matching Variants</li>
</ol>

## Exercise 2.21.16

# Matching Variants


`match` takes a value of a data type apart by variant: `(match message m (letter (from) ...) (telegram (from cost) ...) (grokking () ...))` evaluates `m`, finds which variant it is, binds that variant's fields to the names given, in order, and evaluates that clause's body.  An `otherwise` clause, if present, handles any variant not listed.  Because the type is named in the form, the macro can look its class up at macroexpansion time, and check the clauses against the variants and fields `define-data` recorded:

* the type must be a data type, a class of the metaclass `data-class`;
* every clause must name one of its variants, or be `otherwise`, last;
* every clause must give exactly as many names as its variant has fields;
* no variant may have two clauses;
* and every variant must have a clause, unless there's an `otherwise`.

The last check is the one that makes algebraic data types worth having: add a variant to a type, and every `match` on it that doesn't handle the new variant is refused, at the next compile, wherever it is.  The checks signal a `match-error`, a condition type of the language's own.  The expansion is an `etypecase` on the variants' classes, with each clause's fields bound by `let` to the variant's readers.

Add to the end of `data.lisp`:

```lisp
(define-condition match-error (error)
  ((part :initarg :part :reader match-error-part :documentation "The part of the MATCH form at fault.")
   (reason :initarg :reason :reader match-error-reason :documentation "What is wrong with it."))
  (:report (lambda (condition stream)
             (format stream "~A: ~S" (match-error-reason condition) (match-error-part condition))))
  (:documentation "Signalled at macroexpansion time when a MATCH form doesn't fit its data type."))

(defun match-error (part reason)
  "Signal a MATCH-ERROR about PART, for REASON."
  (error 'match-error :part part :reason reason))

(defun check-match (type clauses)
  "Signal a MATCH-ERROR unless CLAUSES fit the data type named TYPE."
  (let ((class (find-class type nil)))
    (unless (and class (typep class 'data-class) (data-variants class))
      (match-error type "The type isn't a data type defined by DEFINE-DATA"))
    (let ((variants (data-variants class))
          (named (mapcar #'first clauses)))
      (loop for (clause . rest) on clauses
            do (cond ((eq (first clause) 'otherwise)
                      (when rest (match-error clause "The OTHERWISE clause must be last")))
                     ((not (member (first clause) variants))
                      (match-error (first clause) (format nil "The variant isn't one of ~S's" type)))
                     ((member (first clause) (mapcar #'first rest))
                      (match-error (first clause) "The variant has more than one clause"))
                     ((/= (length (second clause)) (length (data-fields (find-class (first clause)))))
                      (match-error clause (format nil "The variant has ~D field~:P"
                                                  (length (data-fields (find-class (first clause)))))))))
      (unless (member 'otherwise named)
        (let ((missing (set-difference variants named)))
          (when missing
            (match-error missing (format nil "The MATCH on ~S doesn't handle every variant; these are missing" type))))))))

(defmacro match (type expression &body clauses)
  "Evaluate EXPRESSION, a value of the data type TYPE, and evaluate the body of the clause for its
variant, (VARIANT (FIELD-NAME ...) FORM ...), with its fields bound to the names given, or of the
last clause, (OTHERWISE FORM ...), for any variant without a clause of its own.  Signal a
MATCH-ERROR at macroexpansion time unless the clauses fit TYPE, and handle every variant."
  (check-match type clauses)
  (let ((value (gensym "VALUE")))
    `(let ((,value ,expression))
       (etypecase ,value
         ,@(loop for clause in clauses
                 collect (if (eq (first clause) 'otherwise)
                             `(,type ,@(rest clause))
                             (destructuring-bind (variant names &rest body) clause
                               `(,variant
                                 (let ,(loop for name in names
                                             for field in (data-fields (find-class variant))
                                             collect `(,name (,(field-reader variant field) ,value)))
                                   ,@body)))))))))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "data.lisp")

(define-data message
  (letter sender)
  (telegram sender cost)
  (grokking))

(defun describe-message (message)
  "Return a description of MESSAGE."
  (match message message
    (letter (from) (format nil "A letter from ~A." from))
    (telegram (from cost) (format nil "A telegram from ~A, which cost ~D." from cost))
    (grokking () "Mike has grokked it in fullness.")))

(mapcar #'describe-message (list (letter "Jill") (telegram "Ben" 3) (grokking)))

(macroexpand-1 '(match message m (letter (from) from) (telegram (from cost) cost)))

(macroexpand-1 '(match message m (letter (from cost) from) (otherwise nil)))

(macroexpand-1 '(match message m (postcard (from) from) (otherwise nil)))

(macroexpand-1 '(match message m (otherwise nil) (letter (from) from)))

(macroexpand-1 '(match person m (otherwise nil)))

(handler-case (macroexpand-1 '(match message m (letter (from) from)))
  (match-error (condition) (list (type-of condition) (match-error-part condition))))

(match message (telegram "Ben" 3)
  (telegram (from cost) (declare (ignore from)) (* cost 2))
  (otherwise 0))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "data.lisp")
T

* (define-data message
    (letter sender)
    (telegram sender cost)
    (grokking))
MESSAGE

* (defun describe-message (message)
    "Return a description of MESSAGE."
    (match message message
      (letter (from) (format nil "A letter from ~A." from))
      (telegram (from cost) (format nil "A telegram from ~A, which cost ~D." from cost))
      (grokking () "Mike has grokked it in fullness.")))
DESCRIBE-MESSAGE

* (mapcar #'describe-message (list (letter "Jill") (telegram "Ben" 3) (grokking)))
("A letter from Jill." "A telegram from Ben, which cost 3."
 "Mike has grokked it in fullness.")

* (macroexpand-1 '(match message m (letter (from) from) (telegram (from cost) cost)))
;; Error (ERROR): The MATCH on MESSAGE doesn't handle every variant; these are missing: (GROKKING)

* (macroexpand-1 '(match message m (letter (from cost) from) (otherwise nil)))
;; Error (ERROR): The variant has 1 field: (LETTER (FROM COST) FROM)

* (macroexpand-1 '(match message m (postcard (from) from) (otherwise nil)))
;; Error (ERROR): The variant isn't one of MESSAGE's: POSTCARD

* (macroexpand-1 '(match message m (otherwise nil) (letter (from) from)))
;; Error (ERROR): The OTHERWISE clause must be last: (OTHERWISE NIL)

* (macroexpand-1 '(match person m (otherwise nil)))
;; Error (ERROR): The type isn't a data type defined by DEFINE-DATA: PERSON

* (handler-case (macroexpand-1 '(match message m (letter (from) from)))
    (match-error (condition) (list (type-of condition) (match-error-part condition))))
(MATCH-ERROR (GROKKING TELEGRAM))

* (match message (telegram "Ben" 3)
    (telegram (from cost) (declare (ignore from)) (* cost 2))
    (otherwise 0))
6
```

`describe-message` handles all three variants, binding each one's fields to the names in its clause.  The checks refused a `match` that left out `grokking`, a letter given two fields, a variant `message` doesn't have, an `otherwise` that isn't last, and a type that isn't a data type; the error object names the part at fault, here the list of missing variants.  The last form has an `otherwise` that covers the letter and `grokking`, and a `declare` at the start of a clause's body, which works because the body goes into a `let`.

The exhaustiveness check is a check of the program against its own types, made by the compiler's macroexpander, before any of it runs: a modest version of what statically typed functional languages do for every program.  It can only be as current as the classes it looks at, so a `match` compiled before its type gained a variant won't be rechecked until it's compiled again; recompiling everything after changing a type, as a build system does, is what makes it reliable.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-15-data-types/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-21-17-nest/">Next &raquo;</a><li>
</ul>
