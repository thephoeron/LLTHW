<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-14-00-agent-oriented/">Agent-Oriented Programming</a></li>
  <li class="active">Speech Acts</li>
</ol>

## Exercise 2.14.10

# Speech Acts


Agents talk to each other, and agent communication languages borrow their structure from the philosophy of language, from John Austin's and John Searle's theory of *speech acts*: saying something is also doing something, such as informing, requesting, promising or refusing.  A message between agents names the act, its *performative*, separately from its *content*: `(inform athene (guest ira))` tells Athene a fact, while `(request athene (heat library))` asks her to do something.  KQML, in the early 1990s, and then FIPA's Agent Communication Language, standardized lists of performatives and what they mean, so that agents written by different people could understand each other.

A message here is a structure with a performative, a sender, a receiver, its content, and a conversation identifier, which Exercise 2.14.12 uses.  `message` checks the performative against a fixed list, and `handle`, a generic function with a method for each performative, decides what an agent does with a message it receives.  `eql` specializers, from Chapter 2.5, select the method by the performative's value.

Add to the end of `agents.lisp`:

```lisp
(defparameter *performatives* '(inform request agree refuse done failure cfp propose accept reject)
  "The kinds of message agents may send.")

(defstruct (message (:constructor %make-message (performative sender receiver content conversation)))
  "A message from one agent to another."
  performative sender receiver content conversation)

(defun message (performative sender receiver content &optional conversation)
  "Return a message, signalling an error if PERFORMATIVE isn't one of *PERFORMATIVES*."
  (unless (member performative *performatives*)
    (error "~S isn't a performative; the performatives are ~{~S~^, ~}." performative *performatives*))
  (%make-message performative sender receiver content conversation))

(defgeneric handle (agent performative message)
  (:documentation "Respond to MESSAGE, whose performative is PERFORMATIVE, as AGENT, returning any reply."))

(defmethod handle ((agent agent) (performative (eql 'inform)) message)
  (believe agent (message-content message))
  nil)

(defmethod handle ((agent agent) performative message)
  (message 'refuse (agent-name agent) (message-sender message) (message-content message)
           (message-conversation message)))
```

### In the REPL

```lisp
(load "agents.lisp")

(defparameter *athene* (make-instance 'agent :name "Athene"))

(handle *athene* 'inform (message 'inform "Minerva" "Athene" '(guest ira)))

(belief-list *athene*)

(defparameter *refusal* (handle *athene* 'request (message 'request "Minerva" "Athene" '(heat library))))

(list (message-performative *refusal*) (message-receiver *refusal*) (message-content *refusal*))

(defclass helper (agent)
  ((abilities :initarg :abilities :reader abilities :documentation "The actions the agent can do."))
  (:documentation "An agent that agrees to requests for actions it can do."))

(defmethod handle ((agent helper) (performative (eql 'request)) message)
  (let ((action (message-content message)))
    (if (member (first action) (abilities agent))
        (progn (believe agent (list 'doing action))
               (message 'agree (agent-name agent) (message-sender message) action))
        (call-next-method))))

(defparameter *ishtar* (make-instance 'helper :name "Ishtar" :abilities '(heat cook)))

(message-performative (handle *ishtar* 'request (message 'request "Minerva" "Ishtar" '(heat library))))

(message-performative (handle *ishtar* 'request (message 'request "Minerva" "Ishtar" '(fly ship))))

(message 'demand "Minerva" "Ishtar" '(cook dinner))
```

### What You Should See

```lisp
* (load "agents.lisp")
T

* (defparameter *athene* (make-instance 'agent :name "Athene"))
*ATHENE*

* (handle *athene* 'inform (message 'inform "Minerva" "Athene" '(guest ira)))
NIL

* (belief-list *athene*)
((GUEST IRA))

* (defparameter *refusal* (handle *athene* 'request (message 'request "Minerva" "Athene" '(heat library))))
*REFUSAL*

* (list (message-performative *refusal*) (message-receiver *refusal*) (message-content *refusal*))
(REFUSE "Minerva" (HEAT LIBRARY))

* (defclass helper (agent)
    ((abilities :initarg :abilities :reader abilities :documentation "The actions the agent can do."))
    (:documentation "An agent that agrees to requests for actions it can do."))
#<STANDARD-CLASS HELPER>

* (defmethod handle ((agent helper) (performative (eql 'request)) message)
    (let ((action (message-content message)))
      (if (member (first action) (abilities agent))
          (progn (believe agent (list 'doing action))
                 (message 'agree (agent-name agent) (message-sender message) action))
          (call-next-method))))
#<STANDARD-METHOD HANDLE (HELPER (EQL REQUEST) T) {12044746C3}>

* (defparameter *ishtar* (make-instance 'helper :name "Ishtar" :abilities '(heat cook)))
*ISHTAR*

* (message-performative (handle *ishtar* 'request (message 'request "Minerva" "Ishtar" '(heat library))))
AGREE

* (message-performative (handle *ishtar* 'request (message 'request "Minerva" "Ishtar" '(fly ship))))
REFUSE

* (message 'demand "Minerva" "Ishtar" '(cook dinner))
;; Error (SIMPLE-ERROR): DEMAND isn't a performative; the performatives are INFORM, REQUEST, AGREE, REFUSE, DONE, FAILURE, CFP, PROPOSE, ACCEPT, REJECT.
```

Informing Athene made her believe the content, and nothing came back.  An ordinary agent refuses any request, through the default method, which handles every performative without a method of its own by refusing.  Ishtar, a `helper`, agreed to heat the library, which she can do, and refused to fly the ship, which she can't, by calling the next method, the default refusal.  A made-up performative, `demand`, was refused by `message` itself, before any agent saw it.

Separating the performative from the content is what lets agents understand messages they've never seen before: an agent that doesn't know what `(heat library)` involves still knows that a `request` wants an `agree` or a `refuse` in return.  The next exercise puts each agent in a thread of its own, so that messages are really sent, rather than handed over by a function call.

<ul class="pager">
  <li class="previous"><a href="/book/2-14-09-commitment/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-14-11-threads/">Next &raquo;</a><li>
</ul>
