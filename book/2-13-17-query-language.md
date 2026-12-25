<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-13-00-data-persistence/">Persistence and Databases</a></li>
  <li class="active">Audit: A Language of Queries</li>
</ol>

## Exercise 2.13.17

# Audit: A Language of Queries


S-SQL made SQL into Lisp forms.  Audit, the chapter's language, goes the other way: it brings a small query language, modelled on SQL's `select`, to objects in memory, such as the contracts that cl-store, cl-prevalence or a DAO gives back.  A `find-records` form names a class and a list of its instances, and takes three clauses, any of which can be left out: `:where`, a condition; `:order-by`, a slot and a predicate to sort by; and `:select`, the slots to return.  In the condition, each slot's name stands for that slot of the record being tested, as a column's name does in SQL.

```lisp
(find-records (contract *contracts*)
  :where (> debt 100)
  :order-by (debt >)
  :select (labourer debt))
```

The macro expands into ordinary Lisp: `remove-if-not` with a function of one record, `sort` and `mapcar`.  To let the condition use slot names, it binds each of the class's slots as a symbol macro for `slot-value` on the record, so it has to know the slots when it expands, which it asks the class for, through the MOP of Chapter 2.5.  The Closer to MOP library gives the MOP's functions one portable name.

Create `query.lisp`:

```lisp
;;;; query.lisp --- Audit: a small query language for objects in memory

(defun slot-names (class-name)
  "Return the names of the slots of the class called CLASS-NAME."
  (let ((class (find-class class-name)))
    (closer-mop:ensure-finalized class)
    (mapcar #'closer-mop:slot-definition-name (closer-mop:class-slots class))))

(defmacro find-records ((class records) &key (where t) order-by select)
  "Return the instances of CLASS in RECORDS that satisfy WHERE, sorted by ORDER-BY, a slot and a predicate,
as lists of the slots in SELECT, or as the instances themselves if SELECT is empty."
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

(defparameter *contracts*
  (loop for (labourer debt year) in '(("Humphrey Wingate" 125 2105) ("Sam Houston Jones" 120 2104)
                                      ("Labourer 4471" 40 2105) ("Labourer 5012" 310 2101))
        collect (make-instance 'contract :labourer labourer :debt debt :year year)))

(find-records (contract *contracts*)
  :where (> debt 100)
  :order-by (debt >)
  :select (labourer debt))

(find-records (contract *contracts*)
  :where (and (= year 2105) (< debt 200))
  :order-by (labourer string<)
  :select (labourer))

(length (find-records (contract *contracts*)))

(macroexpand-1 '(find-records (contract *contracts*)
                  :where (> debt 100)
                  :select (labourer)))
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

* (defparameter *contracts*
    (loop for (labourer debt year) in '(("Humphrey Wingate" 125 2105) ("Sam Houston Jones" 120 2104)
                                        ("Labourer 4471" 40 2105) ("Labourer 5012" 310 2101))
          collect (make-instance 'contract :labourer labourer :debt debt :year year)))
*CONTRACTS*

* (find-records (contract *contracts*)
    :where (> debt 100)
    :order-by (debt >)
    :select (labourer debt))
(("Labourer 5012" 310) ("Humphrey Wingate" 125) ("Sam Houston Jones" 120))

* (find-records (contract *contracts*)
    :where (and (= year 2105) (< debt 200))
    :order-by (labourer string<)
    :select (labourer))
(("Humphrey Wingate") ("Labourer 4471"))

* (length (find-records (contract *contracts*)))
4

* (macroexpand-1 '(find-records (contract *contracts*)
                    :where (> debt 100)
                    :select (labourer)))
(LET ((#:FOUND1054
       (REMOVE-IF-NOT
        (LAMBDA (#:RECORD1053)
          (SYMBOL-MACROLET ((LABOURER (SLOT-VALUE #:RECORD1053 'LABOURER))
                            (DEBT (SLOT-VALUE #:RECORD1053 'DEBT))
                            (YEAR (SLOT-VALUE #:RECORD1053 'YEAR)))
            (> DEBT 100)))
        *CONTRACTS*)))
  (MAPCAR (LAMBDA (#:RECORD1053) (LIST (SLOT-VALUE #:RECORD1053 'LABOURER)))
          #:FOUND1054))
T
```

The queries read like the SQL they're modelled on, and return what SQL would: rows of the selected values, in the requested order.  A query with no clauses returns every record, all four here.  The expansion shows how little the macro adds: a `remove-if-not` whose function binds `labourer`, `debt` and `year` as symbol macros around the condition, and a `mapcar` that picks out the selected slots.

The class is looked up when the macro expands, not when the query runs, which is why `contract` had to be defined before the queries were.  That's a dependency of compile time on run-time definitions, as in Chapter 2.7, and it's what the next exercise uses, to check a query against its class before it runs.

<ul class="pager">
  <li class="previous"><a href="/book/2-13-16-dao/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-13-18-checking-queries/">Next &raquo;</a><li>
</ul>
