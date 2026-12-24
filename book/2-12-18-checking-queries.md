<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-12-00-data-persistence/">Persistence and Databases</a></li>
  <li class="active">Checking Queries</li>
</ol>

## Exercise 2.12.18

# Checking Queries


A misspelt slot in a query fails late and obscurely: in `:select` or `:order-by`, `slot-value` signals an error only when there's a record to read it from, so a query over an empty list "works", and in `:where`, a misspelt name isn't a symbol macro at all, so it's taken for a variable.  Since `find-records` already asks the class for its slots, it can check every name the query gives against them, and refuse the query at macroexpansion time, with a message that lists the slots that do exist.

Add to the end of `query.lisp`:

```lisp
(defun check-query (class order-by select)
  "Signal an error, at macroexpansion time, if CLASS isn't a class, or ORDER-BY or SELECT names a slot it doesn't have."
  (unless (find-class class nil)
    (error "There's no class called ~S to query." class))
  (let ((slots (slot-names class)))
    (dolist (slot (append (when order-by (list (first order-by))) select))
      (unless (member slot slots)
        (error "The class ~S has no slot ~S; its slots are ~{~S~^, ~}." class slot slots)))
    (when (and order-by (not (and (symbolp (second order-by)) (fboundp (second order-by)))))
      (error "~S, in :ORDER-BY, isn't the name of a function." (second order-by)))))
```

Replace `find-records` in `query.lisp` with:

```lisp
(defmacro find-records ((class records) &key (where t) order-by select)
  "Return the instances of CLASS in RECORDS that satisfy WHERE, sorted by ORDER-BY, a slot and a predicate,
as lists of the slots in SELECT, or as the instances themselves if SELECT is empty.
Refuse, at macroexpansion time, a query that names a class or a slot that doesn't exist."
  (check-query class order-by select)
  (let ((record (gensym "RECORD"))
        (found (gensym "FOUND")))
    `(let ((,found (remove-if-not (lambda (,record)
                                    (symbol-macrolet ,(mapcar (lambda (slot) `(,slot (slot-value ,record ',slot)))
                                                              (slot-names class))
                                      ,where))
                                  ,records)))
       ,@(when order-by
           `((setf ,found (sort (copy-list ,found) #',(second order-by)
                                :key (lambda (,record) (slot-value ,record ',(first order-by)))))))
       ,(if select
            `(mapcar (lambda (,record) (list ,@(mapcar (lambda (slot) `(slot-value ,record ',slot)) select)))
                     ,found)
            found))))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "query.lisp")

(defclass contract ()
  ((labourer :initarg :labourer :reader labourer :documentation "Who signed it.")
   (debt :initarg :debt :accessor debt :documentation "What they owe, in credits.")
   (year :initarg :year :reader year :documentation "The year it was signed."))
  (:documentation "A labour contract on the company's books."))

(macroexpand-1 '(find-records (contracts '()) :select (labourer)))

(macroexpand-1 '(find-records (contract '()) :select (labourer debts)))

(macroexpand-1 '(find-records (contract '()) :order-by (debt bigger)))

(find-records (contract (list (make-instance 'contract :labourer "Labourer 4471" :debt 40 :year 2105)))
  :where (< debt 50)
  :order-by (year <)
  :select (labourer debt year))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "query.lisp")
T

* (defclass contract ()
    ((labourer :initarg :labourer :reader labourer :documentation "Who signed it.")
     (debt :initarg :debt :accessor debt :documentation "What they owe, in credits.")
     (year :initarg :year :reader year :documentation "The year it was signed."))
    (:documentation "A labour contract on the company's books."))
#<STANDARD-CLASS CONTRACT>

* (macroexpand-1 '(find-records (contracts '()) :select (labourer)))
;; Error (SIMPLE-ERROR): There's no class called CONTRACTS to query.

* (macroexpand-1 '(find-records (contract '()) :select (labourer debts)))
;; Error (SIMPLE-ERROR): The class CONTRACT has no slot DEBTS; its slots are LABOURER, DEBT, YEAR.

* (macroexpand-1 '(find-records (contract '()) :order-by (debt bigger)))
;; Error (SIMPLE-ERROR): BIGGER, in :ORDER-BY, isn't the name of a function.

* (find-records (contract (list (make-instance 'contract :labourer "Labourer 4471" :debt 40 :year 2105)))
    :where (< debt 50)
    :order-by (year <)
    :select (labourer debt year))
(("Labourer 4471" 40 2105))
```

The misspelt class, the misspelt slot and the misspelt predicate were each refused while the macro expanded, even though the records were an empty list, which would have hidden the slot's mistake at run time.  The slot's message lists the slots that do exist, which usually shows the mistake at once.  The correct query ran as before.

The check can't cover the `:where` condition completely, because any symbol in it might be a variable from around the query rather than a slot, and the macro can't tell which was meant.  A stricter language could require slots in the condition to be marked, as Cells' `^` does in Exercise 2.11.14, which would let the macro check those too, at the cost of a little noise in every query.  Like the other languages in Part Two, this one checks what it can know at macroexpansion time, and leaves the rest to run time.

<ul class="pager">
  <li class="previous"><a href="/book/2-12-17-query-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-12-19-costs/">Next &raquo;</a><li>
</ul>
