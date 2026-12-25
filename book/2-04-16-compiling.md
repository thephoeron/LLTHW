<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-04-00-pure-functional/">Pure Functional Programming</a></li>
  <li class="active">Compiling Pipelines</li>
</ol>

## Exercise 2.4.16

# Compiling Pipelines


Each stage of Anne's language compiles into a `lambda` that takes a list of records and returns the stage's result, and the whole query compiles into the composition of those functions, with `alexandria:compose` from Exercise 2.4.9.  The only translation inside a stage is the one for fields: `field-expression` walks an expression and replaces each keyword with a `getf` on the current record, leaving quoted data alone.

Create `anne.lisp`:

```lisp
;;;; anne.lisp -- Testimony, a pure pipeline language for Anne's reports

(defun field-expression (expression record)
  "Return EXPRESSION with each keyword replaced by a lookup of that field in
the variable RECORD."
  (cond ((keywordp expression) `(getf ,record ,expression))
        ((and (consp expression) (eq (first expression) 'quote)) expression)
        ((consp expression)
         (cons (first expression)
               (mapcar (lambda (argument) (field-expression argument record))
                       (rest expression))))
        (t expression)))

(defun select-fields (record fields)
  "Return a new record with only FIELDS of RECORD."
  (loop for field in fields
        append (list field (getf record field))))

(defun compile-stage (stage)
  "Return a LAMBDA form for a function that does STAGE to a list of records."
  (destructuring-bind (keyword &rest arguments) stage
    (ecase keyword
      (where `(lambda (records)
                (remove-if-not (lambda (record)
                                 ,(field-expression (first arguments) 'record))
                               records)))
      (extend `(lambda (records)
                 (mapcar (lambda (record)
                           (list* ,(first arguments)
                                  ,(field-expression (second arguments) 'record)
                                  record))
                         records)))
      (select `(lambda (records)
                 (mapcar (lambda (record) (select-fields record ',arguments))
                         records)))
      (sort-by `(lambda (records)
                  (stable-sort (copy-list records) #',(or (second arguments) '<)
                               :key (lambda (record) (getf record ,(first arguments))))))
      (take `(lambda (records)
               (subseq records 0 (min ,(first arguments) (length records)))))
      (count `(lambda (records) (length records))))))

(defun compile-pipeline (stages)
  "Return the code for a function that runs STAGES in order."
  `(alexandria:compose ,@(reverse (mapcar #'compile-stage stages))))

(defmacro pipeline (&body stages)
  "Compile STAGES, a query in Anne's pipeline language, into a function of a
list of records."
  (compile-pipeline stages))
```

### In the REPL

```lisp
(ql:quickload "alexandria" :silent t)

(load "observations.lisp")

(load "anne.lisp")

(field-expression '(and (> :when 1000) (string= :who "Mike")) 'record)

(macroexpand-1 '(pipeline (where (string= :where "pool")) (count)))

(funcall (pipeline (where (string= :where "pool"))
                   (select :who :when)
                   (sort-by :when))
         *observations*)

(funcall (pipeline (where (> :when 1000))
                   (where (string= :who "Mike"))
                   (count))
         *observations*)

(funcall (pipeline (extend :hour (floor :when 100))
                   (select :who :hour)
                   (sort-by :hour)
                   (take 3))
         *observations*)

(first *observations*)
```

### What You Should See

```lisp
* (ql:quickload "alexandria" :silent t)
("alexandria")

* (load "observations.lisp")
T

* (load "anne.lisp")
T

* (field-expression '(and (> :when 1000) (string= :who "Mike")) 'record)
(AND (> (GETF RECORD :WHEN) 1000) (STRING= (GETF RECORD :WHO) "Mike"))

* (macroexpand-1 '(pipeline (where (string= :where "pool")) (count)))
(ALEXANDRIA:COMPOSE (LAMBDA (RECORDS) (LENGTH RECORDS))
                    (LAMBDA (RECORDS)
                      (REMOVE-IF-NOT
                       (LAMBDA (RECORD) (STRING= (GETF RECORD :WHERE) "pool"))
                       RECORDS)))
T

* (funcall (pipeline (where (string= :where "pool"))
                     (select :who :when)
                     (sort-by :when))
           *observations*)
((:WHO "Jubal" :WHEN 1400) (:WHO "Mike" :WHEN 1430))

* (funcall (pipeline (where (> :when 1000))
                     (where (string= :who "Mike"))
                     (count))
           *observations*)
2

* (funcall (pipeline (extend :hour (floor :when 100))
                     (select :who :hour)
                     (sort-by :hour)
                     (take 3))
           *observations*)
((:WHO "Jill" :HOUR 9) (:WHO "Jubal" :HOUR 10) (:WHO "Anne" :HOUR 10))

* (first *observations*)
(:WHO "Jubal" :WHERE "pool" :WHEN 1400 :WHAT "swimming")
```

The expansion of a two-stage query is a `compose` of two `lambda`s, written in the reverse of the order they run, as `compose` wants.  Each one is the code you'd have written by hand: `remove-if-not` with a test on `getf`, and `length`.  The three queries from the last exercise answer their questions: Jubal and Mike were at the pool, at 1400 and 1430; Mike was seen twice after ten; and the first three people Anne saw that day were Jill, Jubal and Anne herself.

The last form shows the first record unchanged, without the `:hour` field the third query added, because `extend` made new records with `list*`, which shares the old record as the tail of the new one.  That's the sharing from Exercise 2.4.5 at work: a new record costs one field's worth of conses.

`sort-by` sorts a `copy-list`, for the reason in Exercise 2.4.14.  It's one line in the compiler, written once, and every query gets it, which is the advantage of a language that knows what it's for: the purity of each stage is the compiler's job, not the job of everyone who writes a query.

<ul class="pager">
  <li class="previous"><a href="/book/2-04-15-pipeline-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-04-17-purity-check/">Next &raquo;</a><li>
</ul>
