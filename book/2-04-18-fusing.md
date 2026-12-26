<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-04-00-pure-functional/">Pure Functional Programming</a></li>
  <li class="active">Fusing Stages</li>
</ol>

## Exercise 2.4.18

# Fusing Stages


Because every stage is pure, the compiler can rearrange a query without changing its answer, by the laws of Exercise 2.4.3.  Two `where` stages in a row keep the records that pass both tests, so they can become one `where` that tests with `and`, in one pass instead of two.  A `where` followed by a `select` can be done in one pass too, testing each record and selecting its fields at once, without building the list in between.  This is *fusion*, and pure languages' compilers do it all the time.

The fusing is a function from a list of stages to a list of stages, run before compiling.  It introduces one stage that Testimony doesn't have, `where-select`, which only the compiler writes.

Add to the end of `anne.lisp`:

```lisp
(defun fuse-stages (stages)
  "Return STAGES with each run of WHERE stages joined into one, and each
WHERE followed by a SELECT done in one pass."
  (cond ((null stages) '())
        ((and (eq (first (first stages)) 'where)
              (eq (first (second stages)) 'where))
         (fuse-stages (cons `(where (and ,(second (first stages))
                                         ,(second (second stages))))
                            (cddr stages))))
        ((and (eq (first (first stages)) 'where)
              (eq (first (second stages)) 'select))
         (cons `(where-select ,(second (first stages)) ,@(rest (second stages)))
               (fuse-stages (cddr stages))))
        (t (cons (first stages) (fuse-stages (rest stages))))))
```

Replace `compile-stage` in `anne.lisp` with:

```lisp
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
      (count `(lambda (records) (length records)))
      (where-select `(lambda (records)
                       (loop for record in records
                             when ,(field-expression (first arguments) 'record)
                               collect (select-fields record ',(rest arguments))))))))
```

Replace `compile-pipeline` in `anne.lisp` with:

```lisp
(defun compile-pipeline (stages &key (fuse t))
  "Check STAGES, and return the code for a function that runs them in order,
with its stages fused unless FUSE is NIL."
  (check-stages stages)
  `(alexandria:compose
    ,@(reverse (mapcar #'compile-stage (if fuse (fuse-stages stages) stages)))))
```

### In the REPL

```lisp
(ql:quickload "alexandria" :silent t)

(load "anne.lisp")

(fuse-stages '((where (> :when 1000)) (where (string= :who "Mike")) (select :who) (count)))

(defparameter *crowd*
  (loop for i below 200000
        collect (list :who (nth (mod i 5) '("Jubal" "Jill" "Mike" "Duke" "Anne"))
                      :where (nth (mod i 3) '("pool" "study" "kitchen"))
                      :when (mod (* i 7) 2400)))
  "Two hundred thousand made-up observations.")

(defparameter *query*
  '((where (string= :where "pool")) (where (> :when 1200)) (select :who :when) (count))
  "A query that fusion can shorten.")

(defparameter *fused* (eval (compile-pipeline *query*)))

(defparameter *unfused* (eval (compile-pipeline *query* :fuse nil)))

(list (funcall *fused* *crowd*) (funcall *unfused* *crowd*))

(time (dotimes (i 10) (funcall *unfused* *crowd*)))

(time (dotimes (i 10) (funcall *fused* *crowd*)))
```

### What You Should See

```lisp
* (ql:quickload "alexandria" :silent t)
("alexandria")

* (load "anne.lisp")
T

* (fuse-stages '((where (> :when 1000)) (where (string= :who "Mike")) (select :who) (count)))
((WHERE-SELECT (AND (> :WHEN 1000) (STRING= :WHO "Mike")) :WHO) (COUNT))

* (defparameter *crowd*
    (loop for i below 200000
          collect (list :who (nth (mod i 5) '("Jubal" "Jill" "Mike" "Duke" "Anne"))
                        :where (nth (mod i 3) '("pool" "study" "kitchen"))
                        :when (mod (* i 7) 2400)))
    "Two hundred thousand made-up observations.")
*CROWD*

* (defparameter *query*
    '((where (string= :where "pool")) (where (> :when 1200)) (select :who :when) (count))
    "A query that fusion can shorten.")
*QUERY*

* (defparameter *fused* (eval (compile-pipeline *query*)))
*FUSED*

* (defparameter *unfused* (eval (compile-pipeline *query* :fuse nil)))
*UNFUSED*

* (list (funcall *fused* *crowd*) (funcall *unfused* *crowd*))
(33231 33231)

* (time (dotimes (i 10) (funcall *unfused* *crowd*)))
Evaluation took:
  0.080 seconds of real time
  0.078869 seconds of total run time (0.078869 user, 0.000000 system)
  98.75% CPU
  165,612,976 processor cycles
  42,573,280 bytes consed

NIL

* (time (dotimes (i 10) (funcall *fused* *crowd*)))
Evaluation took:
  0.044 seconds of real time
  0.045354 seconds of total run time (0.045354 user, 0.000000 system)
  102.27% CPU
  95,267,532 processor cycles
  26,590,304 bytes consed

NIL
```

`fuse-stages` turned four stages into two: the two `where`s became one, with `and`, and that `where` and the `select` after it became a `where-select`.  The fused and unfused versions of the query, made from the same text by `eval`, which SBCL does by compiling, give the same count on two hundred thousand records, as the laws said they would.  The fused version allocates less, because it never builds the lists between the stages it joined; on this run, it was faster too, though your timings will differ.

Notice what made this safe.  Both versions run the same tests on the same records, but in a different order: the unfused version runs the first test on every record before it runs the second test on any, and the fused version runs both tests on one record before it moves to the next.  If a test had a side effect, like printing or counting, you'd see the difference.  With pure stages, the order can't be seen, so it can't change the answer, which is why the purity check in the last exercise comes before the fusion in `compile-pipeline`.

<ul class="pager">
  <li class="previous"><a href="/book/2-04-17-purity-check/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-04-19-costs/">Next &raquo;</a><li>
</ul>
