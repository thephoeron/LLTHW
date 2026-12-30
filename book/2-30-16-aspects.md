<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-30-00-review/">Term Project: Part Two in Review</a></li>
  <li class="active">Orders as Aspects</li>
</ol>

## Exercise 2.30.16

# Orders as Aspects


A relief is an order: one trooper takes another's station for a watch.  `relieve` makes the change to a watch bill, and it's a generic function, so that other concerns can be added to it without changing it.  Two concerns cut across every order the ship gives: every order belongs in the ship's order log, and no order should put a trooper somewhere they can't stand.  Chapter 2.22 called concerns like these *aspects*, and wove them in with method combination: an `:around` method that records the order after the primary method has made it, and a `:before` method that checks the order before anything is made, as a contract.

The aspect lives in a file of its own, `order-log.lisp`, so that it can be read, and removed, on its own; loading it weaves it in.  The contract signals a continuable error with `cerror`, so that the officer of the watch can see what's wrong and still give the order, with the `continue` restart, if the ship's need is greater than the rule.

Create `orders.lisp`:

```lisp
(in-package :watch-bill)

(defgeneric relieve (bill watch station person)
  (:documentation "Return a watch bill like BILL, with PERSON relieving whoever stands STATION for WATCH."))

(defmethod relieve (bill watch station person)
  (assign bill watch station person))
```

Create `order-log.lisp`:

```lisp
;;;; order-log.lisp --- an aspect: the ship's order log, and a contract for reliefs

(in-package :watch-bill)

(defvar *orders* '()
  "Every relief ordered, most recent first, as (watch station relieved relief).")

(defmethod relieve :around (bill watch station person)
  (let ((new-bill (call-next-method)))
    (push (list watch station (on-duty bill watch station) person) *orders*)
    new-bill))

(defmethod relieve :before (bill watch station person)
  (unless (member person (standing-candidates station))
    (cerror "Give the order anyway."
            "~:(~A~) can't stand the ~(~A~) now." person station)))
```

Add the component `orders` to `watch-bill.asd`, after `board`.

Add the component `order-log` to `watch-bill.asd`, after `orders`.

Add to the exports in `package.lisp`:

```lisp
#:relieve #:*orders*
```

### In the REPL

```lisp
(ql:quickload "watch-bill" :silent t)

(in-package :watch-bill)

(load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))

(setf *orders* '())

(defparameter *bill* (relieve (plan-day) 'first 'bridge 'rasczak))

(on-duty *bill* 'first 'bridge)

*orders*

(relieve *bill* 'first 'engines 'carmen)

(handler-bind ((error #'continue))
  (on-duty (relieve *bill* 'first 'engines 'carmen) 'first 'engines))

*orders*

(remove-method #'relieve (find-method #'relieve '(:before) '(t t t t)))

(on-duty (relieve *bill* 'middle 'engines 'carmen) 'middle 'engines)

(length *orders*)
```

### What You Should See

```lisp
* (ql:quickload "watch-bill" :silent t)
("watch-bill")

* (in-package :watch-bill)
#<PACKAGE "WATCH-BILL">

* (load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))
T

* (setf *orders* '())
NIL

* (defparameter *bill* (relieve (plan-day) 'first 'bridge 'rasczak))
*BILL*

* (on-duty *bill* 'first 'bridge)
RASCZAK

* *orders*
((FIRST BRIDGE CARMEN RASCZAK))

* (relieve *bill* 'first 'engines 'carmen)
;; Error (SIMPLE-ERROR): Carmen can't stand the engines now.

* (handler-bind ((error #'continue))
    (on-duty (relieve *bill* 'first 'engines 'carmen) 'first 'engines))
CARMEN

* *orders*
((FIRST ENGINES ACE CARMEN) (FIRST BRIDGE CARMEN RASCZAK))

* (remove-method #'relieve (find-method #'relieve '(:before) '(t t t t)))
#<STANDARD-GENERIC-FUNCTION WATCH-BILL:RELIEVE (2)>

* (on-duty (relieve *bill* 'middle 'engines 'carmen) 'middle 'engines)
CARMEN

* (length *orders*)
3
```

Lieutenant Rasczak relieved the first watch's pilot on the bridge, and the order log recorded it, with who was relieved, though `relieve`'s primary method knows nothing of logs.  Putting Carmen, a pilot, at the engines broke the contract, and the error offered its restart; a handler that took the restart gave the order anyway, and the log recorded that too, since the order was given.

Removing the `:before` method unwove the contract: `find-method` named it by its qualifier and its four unspecialized arguments, and `remove-method` took it away, so the next unqualified order went through without a word, and the log, still woven in, recorded it.  Reloading the system would weave the contract in again, from its file.

### Your Own Schedule

Find two concerns that cut across your schedule's changes, a log and a rule are the usual two, and write each as an aspect, in a file of its own, on a generic function for your changes.

<ul class="pager">
  <li class="previous"><a href="/book/2-30-15-board/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-30-17-running-ship/">Next &raquo;</a><li>
</ul>
