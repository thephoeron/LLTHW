<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-13-00-data-persistence/">Persistence and Databases</a></li>
  <li class="active">Object Prevalence</li>
</ol>

## Exercise 2.13.12

# Object Prevalence


Storing the whole ledger every time it changes, as Exercises 2.13.4 and 2.13.8 would, gets slow as the ledger grows, and anything that changed since the last save is lost if the program crashes.  *Object prevalence* takes a different approach, set out by Klaus Wuestefeld for Java in Prevayler: all the data lives in memory, as ordinary objects, and every change is made through a *transaction*, a function with its arguments, which is written to a log on disk before it's applied.  The log is small, since it only records what was done, and after a crash, replaying it from the start rebuilds the data exactly.

The cl-prevalence library implements this for Common Lisp.  A *prevalence system* keeps its data under named *root objects*, and `execute-transaction` logs a call to a transaction function and then runs it.  A transaction function takes the system as its first argument, and must change the data only through the system's root objects, so that replaying the log gives the same result.

### In the REPL

```lisp
(ql:quickload "cl-prevalence" :silent t)

(defun tx-charge (system labourer amount)
  "Add AMOUNT to LABOURER's debt in SYSTEM's books, and return the new debt."
  (let ((debts (or (cl-prevalence:get-root-object system :debts)
                   (setf (cl-prevalence:get-root-object system :debts) (make-hash-table :test 'equal)))))
    (incf (gethash labourer debts 0) amount)))

(defparameter *books* (cl-prevalence:make-prevalence-system (merge-pathnames "books/")))

(cl-prevalence:execute-transaction (tx-charge *books* "Humphrey Wingate" 85))

(cl-prevalence:execute-transaction (tx-charge *books* "Humphrey Wingate" 40))

(cl-prevalence:execute-transaction (tx-charge *books* "Sam Houston Jones" 120))

(gethash "Humphrey Wingate" (cl-prevalence:get-root-object *books* :debts))

(with-open-file (in "books/transaction-log.xml")
  (loop for line = (read-line in nil) while line count t))

(with-open-file (in "books/transaction-log.xml")
  (subseq (read-line in) 0 120))
```

### What You Should See

```lisp
* (ql:quickload "cl-prevalence" :silent t)
("cl-prevalence")

* (defun tx-charge (system labourer amount)
    "Add AMOUNT to LABOURER's debt in SYSTEM's books, and return the new debt."
    (let ((debts (or (cl-prevalence:get-root-object system :debts)
                     (setf (cl-prevalence:get-root-object system :debts) (make-hash-table :test 'equal)))))
      (incf (gethash labourer debts 0) amount)))
TX-CHARGE

* (defparameter *books* (cl-prevalence:make-prevalence-system (merge-pathnames "books/")))
*BOOKS*

* (cl-prevalence:execute-transaction (tx-charge *books* "Humphrey Wingate" 85))
85

* (cl-prevalence:execute-transaction (tx-charge *books* "Humphrey Wingate" 40))
125

* (cl-prevalence:execute-transaction (tx-charge *books* "Sam Houston Jones" 120))
120

* (gethash "Humphrey Wingate" (cl-prevalence:get-root-object *books* :debts))
125
T

* (with-open-file (in "books/transaction-log.xml")
    (loop for line = (read-line in nil) while line count t))
3

* (with-open-file (in "books/transaction-log.xml")
    (subseq (read-line in) 0 120))
"<OBJECT ID=\"1\" CLASS=\"CL-PREVALENCE::TRANSACTION\"><SLOT NAME=\"CL-PREVALENCE::ARGS\"><SEQUENCE ID=\"2\" CLASS=\"CL:LIST\" SIZE"
```

Each `execute-transaction` ran its transaction and returned its value, the new debt, and the data in memory is an ordinary hash table, as fast to read as any other.  The log has one line per transaction, three so far, each recording the function's name and its arguments; the format is XML, which cl-prevalence writes by default, and the line is cut short here to fit.

`execute-transaction` is a macro: it takes the call as you'd write it, and turns it into a transaction object that it can log, which is why the transaction function's name, not the function itself, is what goes in the log, as in Exercise 2.13.9.  The data is never written out on each change; only the log is, which makes changes cheap and durable at once.  The next exercise shows what happens when the program starts again.

<ul class="pager">
  <li class="previous"><a href="/book/2-13-11-saving-image/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-13-13-snapshots/">Next &raquo;</a><li>
</ul>
