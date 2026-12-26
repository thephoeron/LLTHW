<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-agent-oriented/">Agent-Oriented Programming</a></li>
  <li class="active">Agents in Threads</li>
</ol>

## Exercise 2.15.11

# Agents in Threads


Agents are meant to run on their own, so each one should have a thread, from Chapter 2.9, and a *mailbox*, a queue of messages waiting to be handled.  Sending a message puts it in the receiver's mailbox and returns at once; the receiver's thread takes messages from its mailbox one at a time, handles each, and sends any reply.  Because each agent handles its own messages in its own thread, one at a time, its beliefs need no locks: only the mailboxes are shared, and lparallel's queues are thread-safe.

The agents find each other by name, in a registry, and everything they do is written to one log, protected by a lock, as in Exercise 2.9.4.

Add to the end of `agents.lisp`:

```lisp
(defvar *registry* (make-hash-table :test 'equal)
  "The running agents, by name.")

(defvar *log* '()
  "What the running agents have done, newest first.")

(defvar *log-lock* (bt:make-lock "agent log")
  "The lock that protects *LOG*.")

(defun log-event (control &rest arguments)
  "Add a line made from CONTROL and ARGUMENTS to *LOG*."
  (bt:with-lock-held (*log-lock*)
    (push (apply #'format nil control arguments) *log*)))

(defclass messenger (agent)
  ((mailbox :initform (lparallel.queue:make-queue) :reader mailbox
            :documentation "The messages waiting for the agent."))
  (:documentation "An agent with a mailbox, which runs in a thread of its own."))

(defun send (message)
  "Put MESSAGE in its receiver's mailbox, and log it."
  (log-event "~A -> ~A: ~(~A~) ~S" (message-sender message) (message-receiver message)
             (message-performative message) (message-content message))
  (lparallel.queue:push-queue message (mailbox (gethash (message-receiver message) *registry*))))

(defun start (agent)
  "Register AGENT, and start a thread that handles its messages until it gets :STOP; return the thread."
  (setf (gethash (agent-name agent) *registry*) agent)
  (bt:make-thread (lambda ()
                    (loop for message = (lparallel.queue:pop-queue (mailbox agent))
                          until (eq message :stop)
                          do (let ((reply (handle agent (message-performative message) message)))
                               (when reply (send reply)))))
                  :name (agent-name agent)))

(defun stop (agent thread)
  "Tell AGENT to stop once its mailbox is empty, and wait for THREAD to finish."
  (lparallel.queue:push-queue :stop (mailbox agent))
  (bt:join-thread thread))
```

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(load "agents.lisp")

(defclass helper (messenger)
  ((abilities :initarg :abilities :reader abilities :documentation "The actions the agent can do."))
  (:documentation "A messenger that agrees to requests for actions it can do."))

(defmethod handle ((agent helper) (performative (eql 'request)) message)
  (let ((action (message-content message)))
    (if (member (first action) (abilities agent))
        (message 'agree (agent-name agent) (message-sender message) action)
        (call-next-method))))

(defclass listener (messenger) ()
  (:documentation "A messenger that believes whatever it's told, and remembers every reply."))

(defmethod handle ((agent listener) performative message)
  (believe agent (list performative (message-sender message) (message-content message)))
  nil)

(defparameter *minerva* (make-instance 'listener :name "Minerva"))

(defparameter *ishtar* (make-instance 'helper :name "Ishtar" :abilities '(heat cook)))

(defparameter *threads* (list (start *minerva*) (start *ishtar*)))

(send (message 'request "Minerva" "Ishtar" '(cook dinner)))

(send (message 'request "Minerva" "Ishtar" '(fly ship)))

(sleep 0.2)

(stop *ishtar* (second *threads*))

(stop *minerva* (first *threads*))

(belief-list *minerva*)

(length *log*)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (load "agents.lisp")
T

* (defclass helper (messenger)
    ((abilities :initarg :abilities :reader abilities :documentation "The actions the agent can do."))
    (:documentation "A messenger that agrees to requests for actions it can do."))
#<STANDARD-CLASS HELPER>

* (defmethod handle ((agent helper) (performative (eql 'request)) message)
    (let ((action (message-content message)))
      (if (member (first action) (abilities agent))
          (message 'agree (agent-name agent) (message-sender message) action)
          (call-next-method))))
#<STANDARD-METHOD HANDLE (HELPER (EQL REQUEST) T) {1206D936B3}>

* (defclass listener (messenger) ()
    (:documentation "A messenger that believes whatever it's told, and remembers every reply."))
#<STANDARD-CLASS LISTENER>

* (defmethod handle ((agent listener) performative message)
    (believe agent (list performative (message-sender message) (message-content message)))
    nil)
#<STANDARD-METHOD HANDLE (LISTENER T T) {1206E20303}>

* (defparameter *minerva* (make-instance 'listener :name "Minerva"))
*MINERVA*

* (defparameter *ishtar* (make-instance 'helper :name "Ishtar" :abilities '(heat cook)))
*ISHTAR*

* (defparameter *threads* (list (start *minerva*) (start *ishtar*)))
*THREADS*

* (send (message 'request "Minerva" "Ishtar" '(cook dinner)))

* (send (message 'request "Minerva" "Ishtar" '(fly ship)))

* (sleep 0.2)
NIL

* (stop *ishtar* (second *threads*))
NIL

* (stop *minerva* (first *threads*))
NIL

* (belief-list *minerva*)
((AGREE "Ishtar" (COOK DINNER)) (REFUSE "Ishtar" (FLY SHIP)))

* (length *log*)
4
```

Minerva's two requests went into Ishtar's mailbox, and Ishtar, in her own thread, agreed to cook and refused to fly, sending each reply back to Minerva's mailbox, where Minerva's thread recorded it as a belief.  The REPL only sent the requests and waited a moment; everything else happened in the agents' threads.  The log has four lines, the two requests and the two replies; their order can vary, because two threads write to it, which is why the transcript shows only the count.

`stop` sends `:stop` after any waiting messages, so each agent finishes its mailbox before it ends, and Ishtar is stopped first, so that her replies reach Minerva while Minerva is still running.  An agent in a thread is an object with its own flow of control, which is exactly Shoham's idea: the agent decides what to do with each message, when it gets to it, and nobody calls its methods but itself.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-10-speech-acts/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-12-conversations/">Next &raquo;</a><li>
</ul>
