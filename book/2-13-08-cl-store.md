<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-13-00-data-persistence/">Persistence and Databases</a></li>
  <li class="active">Storing Objects</li>
</ol>

## Exercise 2.13.8

# Storing Objects


Converting each kind of value by hand, as in Exercise 2.13.4, gets tedious, and it misses one thing that a ledger may need: shared structure.  If two lists hold the same contract object, printing them writes it twice, and reading them back makes two different objects, so a change to one no longer shows in the other.  The cl-store library stores almost any Lisp value in a file, in its own binary format, including instances of your own classes, hash tables, and structure that's shared or circular, and restores it with the sharing intact.

### In the REPL

```lisp
(ql:quickload "cl-store" :silent t)

(defclass contract ()
  ((labourer :initarg :labourer :reader labourer :documentation "Who signed it.")
   (debt :initarg :debt :accessor debt :documentation "What they owe, in credits.")
   (signed-on :initarg :signed-on :reader signed-on :documentation "When, as a universal time."))
  (:documentation "A labour contract on the company's books."))

(defparameter *wingate* (make-instance 'contract :labourer "Humphrey Wingate" :debt 85
                                                 :signed-on (encode-universal-time 0 0 0 1 3 2105 0)))

(defparameter *books* (list :contracts (list *wingate*)
                            :overdue (list *wingate*)
                            :rates (let ((table (make-hash-table :test 'equal)))
                                     (setf (gethash "interest" table) 5)
                                     table)))

(cl-store:store *books* "books.store")

(defparameter *restored* (cl-store:restore "books.store"))

(debt (first (getf *restored* :contracts)))

(eq (first (getf *restored* :contracts)) (first (getf *restored* :overdue)))

(eq (first (getf *restored* :contracts)) *wingate*)

(gethash "interest" (getf *restored* :rates))

(setf (debt (first (getf *restored* :overdue))) 140)

(debt (first (getf *restored* :contracts)))
```

### What You Should See

```lisp
* (ql:quickload "cl-store" :silent t)
("cl-store")

* (defclass contract ()
    ((labourer :initarg :labourer :reader labourer :documentation "Who signed it.")
     (debt :initarg :debt :accessor debt :documentation "What they owe, in credits.")
     (signed-on :initarg :signed-on :reader signed-on :documentation "When, as a universal time."))
    (:documentation "A labour contract on the company's books."))
#<STANDARD-CLASS CONTRACT>

* (defparameter *wingate* (make-instance 'contract :labourer "Humphrey Wingate" :debt 85
                                                   :signed-on (encode-universal-time 0 0 0 1 3 2105 0)))
*WINGATE*

* (defparameter *books* (list :contracts (list *wingate*)
                              :overdue (list *wingate*)
                              :rates (let ((table (make-hash-table :test 'equal)))
                                       (setf (gethash "interest" table) 5)
                                       table)))
*BOOKS*

* (cl-store:store *books* "books.store")
(:CONTRACTS (#<CONTRACT {12015F4973}>) :OVERDUE (#<CONTRACT {12015F4973}>)
 :RATES #<HASH-TABLE :TEST EQUAL :COUNT 1 {12016361D3}>)

* (defparameter *restored* (cl-store:restore "books.store"))
*RESTORED*

* (debt (first (getf *restored* :contracts)))
85

* (eq (first (getf *restored* :contracts)) (first (getf *restored* :overdue)))
T

* (eq (first (getf *restored* :contracts)) *wingate*)
NIL

* (gethash "interest" (getf *restored* :rates))
5
T

* (setf (debt (first (getf *restored* :overdue))) 140)
140

* (debt (first (getf *restored* :contracts)))
140
```

The restored books have a contract with the right debt, and the hash table of rates, and the contract in the overdue list is the very same object as the one in the list of contracts, so raising the debt through one shows through the other, as it did before the books were stored.  The restored contract isn't `*wingate*` itself, of course: it's a new object, made from the file, with the same class and slot values.

cl-store found the class of the contract by its name, `contract`, when it restored it, so the class has to be defined, with the same name, in the image that restores the file, with every slot the file has a value for; Exercise 2.13.19 shows what happens when it isn't.  Its format is compact and fast, and only cl-store can read it, which is the trade against the text of Exercise 2.13.4: a person can't read or fix a `.store` file, and a program in another language can't use it.

<ul class="pager">
  <li class="previous"><a href="/book/2-13-07-memo-limits/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-13-09-cannot-store/">Next &raquo;</a><li>
</ul>
