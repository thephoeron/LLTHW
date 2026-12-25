<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-agent-oriented/">Agent-Oriented Programming</a></li>
  <li class="active">The Contract Net</li>
</ol>

## Exercise 2.15.13

# The Contract Net


When there's work to share out among several agents, who should do it?  Reid Smith's *contract net protocol*, from 1980, answers with a market.  A *manager* announces a task with a *call for proposals*, `cfp`; each *contractor* that can do it replies with a *proposal*, a bid, such as how long it would take; the manager waits for the bids, *accepts* the best, and *rejects* the rest; and the winner does the work and reports.  No agent needs to know the others' abilities or loads in advance: the bids carry that information.

Here, each contractor bids its current load plus the task's size, so a busy agent bids high, and the manager awards each task to the lowest bid, breaking ties by name so the result doesn't depend on which bid arrived first.

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(load "agents.lisp")

(defclass contractor (messenger)
  ((load :initarg :load :initform 0 :accessor contractor-load :documentation "Hours of work already promised."))
  (:documentation "A messenger that bids for tasks and does the ones it wins."))

(defmethod handle ((agent contractor) (performative (eql 'cfp)) message)
  (destructuring-bind (task hours) (message-content message)
    (message 'propose (agent-name agent) (message-sender message)
             (list task (+ (contractor-load agent) hours)) (message-conversation message))))

(defmethod handle ((agent contractor) (performative (eql 'accept)) message)
  (destructuring-bind (task hours) (message-content message)
    (incf (contractor-load agent) hours)
    (message 'done (agent-name agent) (message-sender message) (list task) (message-conversation message))))

(defmethod handle ((agent contractor) (performative (eql 'reject)) message)
  nil)

(defclass manager (messenger)
  ((bids :initform (lparallel.queue:make-queue) :reader bids :documentation "Proposals received, in arrival order.")
   (results :initform '() :accessor results :documentation "Tasks reported done, with who did them."))
  (:documentation "A messenger that hands proposals and reports to the code that runs the contract net."))

(defmethod handle ((agent manager) (performative (eql 'propose)) message)
  (lparallel.queue:push-queue message (bids agent))
  nil)

(defmethod handle ((agent manager) (performative (eql 'done)) message)
  (push (list (first (message-content message)) (message-sender message)) (results agent))
  nil)

(defun award (manager task hours contractors conversation)
  "Run a contract net for TASK of HOURS among CONTRACTORS, as MANAGER, and return the winner's name."
  (dolist (contractor contractors)
    (send (message 'cfp (agent-name manager) contractor (list task hours) conversation)))
  (let* ((proposals (loop repeat (length contractors)
                          collect (lparallel.queue:pop-queue (bids manager))))
         (best (first (sort (copy-list proposals)
                            (lambda (a b) (or (< (second (message-content a)) (second (message-content b)))
                                              (and (= (second (message-content a)) (second (message-content b)))
                                                   (string< (message-sender a) (message-sender b)))))))))
    (dolist (proposal proposals)
      (send (message (if (eq proposal best) 'accept 'reject) (agent-name manager) (message-sender proposal)
                     (list task hours) conversation)))
    (message-sender best)))

(defparameter *minerva* (make-instance 'manager :name "Minerva"))

(defparameter *contractors* (list (make-instance 'contractor :name "Athene")
                                  (make-instance 'contractor :name "Ishtar" :load 3)))

(defparameter *threads* (mapcar #'start (cons *minerva* *contractors*)))

(loop for (task hours) in '((laundry 2) (dinner 3) (garden 4) (library 1))
      for conversation from 1
      collect (list task (award *minerva* task hours '("Athene" "Ishtar") conversation)))

(sleep 0.2)

(mapc #'stop (cons *minerva* *contractors*) *threads*)

(mapcar #'contractor-load *contractors*)

(sort (copy-list (results *minerva*)) #'string< :key #'first)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (load "agents.lisp")
T

* (defclass contractor (messenger)
    ((load :initarg :load :initform 0 :accessor contractor-load :documentation "Hours of work already promised."))
    (:documentation "A messenger that bids for tasks and does the ones it wins."))
#<STANDARD-CLASS CONTRACTOR>

* (defmethod handle ((agent contractor) (performative (eql 'cfp)) message)
    (destructuring-bind (task hours) (message-content message)
      (message 'propose (agent-name agent) (message-sender message)
               (list task (+ (contractor-load agent) hours)) (message-conversation message))))
#<STANDARD-METHOD HANDLE (CONTRACTOR (EQL CFP) T) {1209487893}>

* (defmethod handle ((agent contractor) (performative (eql 'accept)) message)
    (destructuring-bind (task hours) (message-content message)
      (incf (contractor-load agent) hours)
      (message 'done (agent-name agent) (message-sender message) (list task) (message-conversation message))))
#<STANDARD-METHOD HANDLE (CONTRACTOR (EQL ACCEPT) T) {1209582283}>

* (defmethod handle ((agent contractor) (performative (eql 'reject)) message)
    nil)
#<STANDARD-METHOD HANDLE (CONTRACTOR (EQL REJECT) T) {1209587503}>

* (defclass manager (messenger)
    ((bids :initform (lparallel.queue:make-queue) :reader bids :documentation "Proposals received, in arrival order.")
     (results :initform '() :accessor results :documentation "Tasks reported done, with who did them."))
    (:documentation "A messenger that hands proposals and reports to the code that runs the contract net."))
#<STANDARD-CLASS MANAGER>

* (defmethod handle ((agent manager) (performative (eql 'propose)) message)
    (lparallel.queue:push-queue message (bids agent))
    nil)
#<STANDARD-METHOD HANDLE (MANAGER (EQL PROPOSE) T) {120961FCA3}>

* (defmethod handle ((agent manager) (performative (eql 'done)) message)
    (push (list (first (message-content message)) (message-sender message)) (results agent))
    nil)
#<STANDARD-METHOD HANDLE (MANAGER (EQL DONE) T) {120965FD83}>

* (defun award (manager task hours contractors conversation)
    "Run a contract net for TASK of HOURS among CONTRACTORS, as MANAGER, and return the winner's name."
    (dolist (contractor contractors)
      (send (message 'cfp (agent-name manager) contractor (list task hours) conversation)))
    (let* ((proposals (loop repeat (length contractors)
                            collect (lparallel.queue:pop-queue (bids manager))))
           (best (first (sort (copy-list proposals)
                              (lambda (a b) (or (< (second (message-content a)) (second (message-content b)))
                                                (and (= (second (message-content a)) (second (message-content b)))
                                                     (string< (message-sender a) (message-sender b)))))))))
      (dolist (proposal proposals)
        (send (message (if (eq proposal best) 'accept 'reject) (agent-name manager) (message-sender proposal)
                       (list task hours) conversation)))
      (message-sender best)))
AWARD

* (defparameter *minerva* (make-instance 'manager :name "Minerva"))
*MINERVA*

* (defparameter *contractors* (list (make-instance 'contractor :name "Athene")
                                    (make-instance 'contractor :name "Ishtar" :load 3)))
*CONTRACTORS*

* (defparameter *threads* (mapcar #'start (cons *minerva* *contractors*)))
*THREADS*

* (loop for (task hours) in '((laundry 2) (dinner 3) (garden 4) (library 1))
        for conversation from 1
        collect (list task (award *minerva* task hours '("Athene" "Ishtar") conversation)))
((LAUNDRY "Athene") (DINNER "Athene") (GARDEN "Ishtar") (LIBRARY "Athene"))

* (sleep 0.2)
NIL

* (mapc #'stop (cons *minerva* *contractors*) *threads*)
(#<MANAGER Minerva> #<CONTRACTOR Athene> #<CONTRACTOR Ishtar>)

* (mapcar #'contractor-load *contractors*)
(6 7)

* (sort (copy-list (results *minerva*)) #'string< :key #'first)
((DINNER "Athene") (GARDEN "Ishtar") (LAUNDRY "Athene") (LIBRARY "Athene"))
```

The laundry and the dinner went to Athene, whose bids were lower, since she started with no work; by then her load made the garden cheaper for Ishtar; and the small job in the library went back to Athene.  Each award changed a contractor's load, and so its next bids, and the work came out nearly even, six hours and seven, without the manager knowing anything about the contractors except their bids.  Every task was reported done.

`award` runs in the REPL's thread, as the manager's planning, while the manager's own thread only collects the proposals into a queue, from which `award` takes exactly as many as it asked for, waiting until they've all arrived.  In a real system, the manager couldn't count on every contractor answering, and would wait for bids only until a deadline, which FIPA's version of the protocol includes.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-12-conversations/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-14-blackboards/">Next &raquo;</a><li>
</ul>
