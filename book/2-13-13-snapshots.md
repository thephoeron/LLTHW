<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-13-00-data-persistence/">Persistence and Databases</a></li>
  <li class="active">Snapshots and Recovery</li>
</ol>

## Exercise 2.13.13

# Snapshots and Recovery


When a prevalence system starts, it rebuilds its data from what's on disk: the last *snapshot*, a copy of all the root objects, if there is one, and then every transaction logged since.  Replaying a long log takes time, so now and then the program takes a snapshot, which writes the root objects out in full and starts a new, empty log.  After a crash, at most the transactions since the snapshot are replayed.

Here, the system keeps its files in a new folder, `accounts`, and the first system is closed, which stands for the program stopping, and a new system is made from the same folder, which stands for it starting again.

### In the REPL

```lisp
(ql:quickload "cl-prevalence" :silent t)

(defun tx-charge (system labourer amount)
  "Add AMOUNT to LABOURER's debt in SYSTEM's books, and return the new debt."
  (let ((debts (or (cl-prevalence:get-root-object system :debts)
                   (setf (cl-prevalence:get-root-object system :debts) (make-hash-table :test 'equal)))))
    (incf (gethash labourer debts 0) amount)))

(defparameter *books* (cl-prevalence:make-prevalence-system (merge-pathnames "accounts/")))

(cl-prevalence:execute-transaction (tx-charge *books* "Humphrey Wingate" 85))

(cl-prevalence:execute-transaction (tx-charge *books* "Humphrey Wingate" 40))

(cl-prevalence:close-open-streams *books*)

(defparameter *restarted* (cl-prevalence:make-prevalence-system (merge-pathnames "accounts/")))

(gethash "Humphrey Wingate" (cl-prevalence:get-root-object *restarted* :debts))

(cl-prevalence:snapshot *restarted*)

(probe-file "accounts/snapshot.xml")

(cl-prevalence:execute-transaction (tx-charge *restarted* "Humphrey Wingate" 15))

(cl-prevalence:close-open-streams *restarted*)

(defparameter *again* (cl-prevalence:make-prevalence-system (merge-pathnames "accounts/")))

(gethash "Humphrey Wingate" (cl-prevalence:get-root-object *again* :debts))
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

* (defparameter *books* (cl-prevalence:make-prevalence-system (merge-pathnames "accounts/")))
*BOOKS*

* (cl-prevalence:execute-transaction (tx-charge *books* "Humphrey Wingate" 85))
85

* (cl-prevalence:execute-transaction (tx-charge *books* "Humphrey Wingate" 40))
125

* (cl-prevalence:close-open-streams *books*)
NIL

* (defparameter *restarted* (cl-prevalence:make-prevalence-system (merge-pathnames "accounts/")))
*RESTARTED*

* (gethash "Humphrey Wingate" (cl-prevalence:get-root-object *restarted* :debts))
125
T

* (cl-prevalence:snapshot *restarted*)
T

* (probe-file "accounts/snapshot.xml")
#P"/home/you/ledger/accounts/snapshot.xml"

* (cl-prevalence:execute-transaction (tx-charge *restarted* "Humphrey Wingate" 15))
140

* (cl-prevalence:close-open-streams *restarted*)
NIL

* (defparameter *again* (cl-prevalence:make-prevalence-system (merge-pathnames "accounts/")))
*AGAIN*

* (gethash "Humphrey Wingate" (cl-prevalence:get-root-object *again* :debts))
140
T
```

The restarted system had Wingate's debt of 125 without anyone storing it, because it replayed the two logged transactions.  The snapshot wrote the debts out in full, and the third system found 140, the snapshot's 125 plus the one transaction logged after it.  `snapshot` also keeps the old log and snapshot, renamed with the date and time, so the folder holds a history, which you may want to clean up now and then.

The price of prevalence is that all the data has to fit in memory, and every transaction function has to be deterministic, giving the same result from the same data and arguments, as the pure functions of Chapter 2.4 do, or replaying the log won't rebuild the same data.  A transaction that reads the clock, for instance, should take the time as an argument, so that the log records it.  Within those limits, it's the simplest persistence there is: the program works with ordinary objects, and the persistence is a few lines around the changes.

<ul class="pager">
  <li class="previous"><a href="/book/2-13-12-prevalence/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-13-14-relational/">Next &raquo;</a><li>
</ul>
