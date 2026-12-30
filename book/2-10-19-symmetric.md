<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-cooperative/">Cooperative Programming</a></li>
  <li class="active">Symmetric Coroutines</li>
</ol>

## Exercise 2.10.19

# Symmetric Coroutines

Delegation goes down and comes back up, as calls do.  Sometimes neither of two coroutines is a part of the other, and each just wants to let the other one run.  The obvious way to write that is for each of them to `resume` the other, and it doesn't work, because the first is still running, in the middle of its call to `resume`, when the second one tries to resume it.

`transfer` hands control over for good.  A coroutine that transfers to another doesn't wait for it, and isn't in the middle of anything afterwards.  It has stopped, and can be resumed by anyone.  To do that, it yields a request that names the coroutine to run next, and a function called a *dispatcher*, at the bottom of it all, resumes whichever one the last request named.  This is the trampoline of Exercise 2.10.8, bouncing between coroutines where it used to bounce between the turns of a loop.

Add to the end of `coroutines.lisp`:

```lisp
;;; Symmetric coroutines

(defstruct request
  "A request to run COROUTINE next, and resume it with VALUE."
  coroutine
  value)

(defun transfer (coroutine &optional value)
  "Return a request to resume COROUTINE with VALUE, for a coroutine to yield."
  (make-request :coroutine coroutine :value value))

(defun dispatch (coroutine &optional value)
  "Resume COROUTINE with VALUE, and then whichever coroutine each request names,
until one of them stops with anything else.  Return that."
  (loop
    (let ((result (resume coroutine value)))
      (if (request-p result)
          (setf coroutine (request-coroutine result)
                value (request-value result))
          (return result)))))
```

### In the REPL

```lisp
(load "coroutines.lisp")

(let (joel evelyn)
  (setf joel (coroutine () (resume evelyn) :joel-is-done)
        evelyn (coroutine () (resume joel) :evelyn-is-done))
  (resume joel))

(let (joel evelyn)
  (setf joel (coroutine ()
               (format t "~&Joel: Knock, knock.~%")
               (let* ((answer (yield (transfer evelyn :knock-knock))))
                 (format t "~&Joel heard ~S.~%" answer)
                 :joel-is-done))
        evelyn (coroutine (heard)
                 (format t "~&Evelyn heard ~S.~%" heard)
                 (yield (transfer joel :who-is-there))
                 :never-reached))
  (list (dispatch joel) joel evelyn))

(defvar *caller* nil
  "The coroutine that the generator goes back to.")

(let (generator main)
  (setf generator (coroutine ()
                    (dolist (deck '(alpha bravo charlie))
                      (yield (transfer *caller* deck)))
                    (yield (transfer *caller* :none)))
        main (coroutine ()
               (setq *caller* main)
               (let ((decks '()))
                 (loop
                   (let ((deck (yield (transfer generator))))
                     (when (eq deck :none) (return (reverse decks)))
                     (setq decks (cons deck decks)))))))
  (dispatch main))
```

### What You Should See

```lisp
* (load "coroutines.lisp")
T

* (let (joel evelyn)
    (setf joel (coroutine () (resume evelyn) :joel-is-done)
          evelyn (coroutine () (resume joel) :evelyn-is-done))
    (resume joel))
;; Error (COROUTINE-ERROR): You can't resume a coroutine that's running.

* (let (joel evelyn)
    (setf joel (coroutine ()
                 (format t "~&Joel: Knock, knock.~%")
                 (let* ((answer (yield (transfer evelyn :knock-knock))))
                   (format t "~&Joel heard ~S.~%" answer)
                   :joel-is-done))
          evelyn (coroutine (heard)
                   (format t "~&Evelyn heard ~S.~%" heard)
                   (yield (transfer joel :who-is-there))
                   :never-reached))
    (list (dispatch joel) joel evelyn))
Joel: Knock, knock.
Evelyn heard :KNOCK-KNOCK.
Joel heard :WHO-IS-THERE.
(:JOEL-IS-DONE #<COROUTINE DONE> #<COROUTINE SUSPENDED>)

* (defvar *caller* nil
    "The coroutine that the generator goes back to.")
*CALLER*

* (let (generator main)
    (setf generator (coroutine ()
                      (dolist (deck '(alpha bravo charlie))
                        (yield (transfer *caller* deck)))
                      (yield (transfer *caller* :none)))
          main (coroutine ()
                 (setq *caller* main)
                 (let ((decks '()))
                   (loop
                     (let ((deck (yield (transfer generator))))
                       (when (eq deck :none) (return (reverse decks)))
                       (setq decks (cons deck decks)))))))
    (dispatch main))
(ALPHA BRAVO CHARLIE)
```

The first pair is stopped by the check that you wrote in Exercise 2.10.4.  Joel is running until Evelyn returns, and Evelyn can't return until Joel does.

The second pair has the conversation that the first one couldn't.  When Joel transfers to Evelyn, he's suspended, like any coroutine that has yielded, so there's nothing to stop her from transferring back.  `dispatch` returns when Joel finishes, and Evelyn is left suspended, in the middle of her code, because nobody ever transferred to her again.

Ana Lúcia de Moura and Roberto Ierusalimschy proved that symmetric and asymmetric coroutines can each express everything that the other can.  You have just seen half of that: `transfer` needs nothing from Fermata but an ordinary `yield`, along with a loop that knows what to do with it.  The last form is the other half.  The generator never yields to a caller, because it doesn't have one, but with `*caller*` to remember who asked, transferring to it is the same as resuming it, and transferring back is the same as yielding.  You can choose between the two by which of them makes your program easier to read.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-18-waiting-parser/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-20-mutual/">Next &raquo;</a><li>
</ul>
