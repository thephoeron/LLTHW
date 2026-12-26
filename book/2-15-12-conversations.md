<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-agent-oriented/">Agent-Oriented Programming</a></li>
  <li class="active">Conversations</li>
</ol>

## Exercise 2.15.12

# Conversations


A single message rarely does the job.  Asking another agent to do something is a small *protocol*: a request, then an agreement or a refusal, and then, if it agreed, a report of the result, `done` or `failure`.  FIPA calls this the *request interaction protocol*, and every message in one exchange carries the same *conversation identifier*, so that an agent juggling several conversations can tell which message belongs to which.

The helper here agrees to a request, does the work, and reports that it's done, sending two replies to one request; the client tracks each conversation's state in a hash table, from identifier to the performatives it has received so far.  `handle` returns at most one reply, so the helper sends the agreement itself, with `send`, and returns the report.

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(load "agents.lisp")

(defclass worker (messenger)
  ((abilities :initarg :abilities :reader abilities :documentation "The actions the agent can do."))
  (:documentation "A messenger that agrees to requests it can do, does them, and reports when they're done."))

(defmethod handle ((agent worker) (performative (eql 'request)) message)
  (let ((action (message-content message))
        (sender (message-sender message))
        (conversation (message-conversation message)))
    (cond ((not (member (first action) (abilities agent)))
           (message 'refuse (agent-name agent) sender action conversation))
          (t (send (message 'agree (agent-name agent) sender action conversation))
             (sleep 0.05)
             (if (eq (second action) 'everything)
                 (message 'failure (agent-name agent) sender action conversation)
                 (message 'done (agent-name agent) sender action conversation))))))

(defclass client (messenger)
  ((conversations :initform (make-hash-table) :reader conversations
                  :documentation "For each conversation, the performatives received in it, in order."))
  (:documentation "A messenger that keeps track of the replies in each of its conversations."))

(defmethod handle ((agent client) performative message)
  (setf (gethash (message-conversation message) (conversations agent))
        (append (gethash (message-conversation message) (conversations agent)) (list performative)))
  nil)

(defparameter *minerva* (make-instance 'client :name "Minerva"))

(defparameter *athene* (make-instance 'worker :name "Athene" :abilities '(clean)))

(defparameter *threads* (list (start *minerva*) (start *athene*)))

(send (message 'request "Minerva" "Athene" '(clean library) 1))

(send (message 'request "Minerva" "Athene" '(cook dinner) 2))

(send (message 'request "Minerva" "Athene" '(clean everything) 3))

(sleep 0.5)

(stop *athene* (second *threads*))

(stop *minerva* (first *threads*))

(loop for conversation from 1 to 3
      collect (list conversation (gethash conversation (conversations *minerva*))))
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (load "agents.lisp")
T

* (defclass worker (messenger)
    ((abilities :initarg :abilities :reader abilities :documentation "The actions the agent can do."))
    (:documentation "A messenger that agrees to requests it can do, does them, and reports when they're done."))
#<STANDARD-CLASS WORKER>

* (defmethod handle ((agent worker) (performative (eql 'request)) message)
    (let ((action (message-content message))
          (sender (message-sender message))
          (conversation (message-conversation message)))
      (cond ((not (member (first action) (abilities agent)))
             (message 'refuse (agent-name agent) sender action conversation))
            (t (send (message 'agree (agent-name agent) sender action conversation))
               (sleep 0.05)
               (if (eq (second action) 'everything)
                   (message 'failure (agent-name agent) sender action conversation)
                   (message 'done (agent-name agent) sender action conversation))))))
#<STANDARD-METHOD HANDLE (WORKER (EQL REQUEST) T) {12080B5743}>

* (defclass client (messenger)
    ((conversations :initform (make-hash-table) :reader conversations
                    :documentation "For each conversation, the performatives received in it, in order."))
    (:documentation "A messenger that keeps track of the replies in each of its conversations."))
#<STANDARD-CLASS CLIENT>

* (defmethod handle ((agent client) performative message)
    (setf (gethash (message-conversation message) (conversations agent))
          (append (gethash (message-conversation message) (conversations agent)) (list performative)))
    nil)
#<STANDARD-METHOD HANDLE (CLIENT T T) {120814F2F3}>

* (defparameter *minerva* (make-instance 'client :name "Minerva"))
*MINERVA*

* (defparameter *athene* (make-instance 'worker :name "Athene" :abilities '(clean)))
*ATHENE*

* (defparameter *threads* (list (start *minerva*) (start *athene*)))
*THREADS*

* (send (message 'request "Minerva" "Athene" '(clean library) 1))

* (send (message 'request "Minerva" "Athene" '(cook dinner) 2))

* (send (message 'request "Minerva" "Athene" '(clean everything) 3))

* (sleep 0.5)
NIL

* (stop *athene* (second *threads*))
NIL

* (stop *minerva* (first *threads*))
NIL

* (loop for conversation from 1 to 3
        collect (list conversation (gethash conversation (conversations *minerva*))))
((1 (AGREE DONE)) (2 (REFUSE)) (3 (AGREE FAILURE)))
```

Each conversation ended the way the protocol allows: the first with an agreement and a report that the library was clean, the second with a refusal, since Athene can't cook, and the third with an agreement and then a failure, since cleaning everything turned out to be too much.  The replies of each conversation arrived in order, because Athene handles one request at a time and sends its replies in order, and they were sorted out by their identifiers, whatever order the conversations interleaved in.

A protocol is a contract between agents about which messages may follow which, and it's what makes agents written separately able to work together.  Here it's only in the code's habits; a stricter system would describe each protocol as a state machine, and refuse messages that break it, much as Hexapod, the chapter's language, refuses, later, plans that use actions an agent doesn't have.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-11-threads/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-13-contract-net/">Next &raquo;</a><li>
</ul>
