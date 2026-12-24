<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-09-00-concurrency/">Concurrency</a></li>
  <li class="active">Channels</li>
</ol>

## Exercise 2.9.13

# Channels


Locks, atomics and condition variables all manage shared state.  The other approach to concurrency avoids sharing altogether: threads that only communicate by sending each other messages, through queues.  Tony Hoare described it in 1978 as *communicating sequential processes*, and it's the model behind Go's channels and Erlang's mailboxes.  Each thread owns its own data, so there's nothing to lock, and the only coordination is in the queues.

lparallel's queues are thread-safe, with the lock and condition variable of Exercise 2.9.7 inside: `lparallel.queue:make-queue`, `lparallel.queue:push-queue`, and `lparallel.queue:pop-queue`, which waits when the queue is empty.  Here's a pipeline of three threads, each with one job, passing documents along.

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(defun stage (name in out function)
  "Start a thread called NAME that pops from IN, applies FUNCTION, and pushes to OUT,
until it pops :DONE, which it passes on."
  (bt:make-thread
   (lambda ()
     (loop for item = (lparallel.queue:pop-queue in)
           do (if (eq item :done)
                  (progn (lparallel.queue:push-queue :done out) (return))
                  (lparallel.queue:push-queue (funcall function item) out))))
   :name name))

(let* ((drafts (lparallel.queue:make-queue))
       (typed (lparallel.queue:make-queue))
       (signed (lparallel.queue:make-queue))
       (typist (stage "typist" drafts typed #'string-upcase))
       (notary (stage "notary" typed signed (lambda (text) (format nil "~A (witnessed)" text)))))
  (dolist (draft '("last will" "codicil" "power of attorney"))
    (lparallel.queue:push-queue draft drafts))
  (lparallel.queue:push-queue :done drafts)
  (bt:join-thread typist)
  (bt:join-thread notary)
  (loop for item = (lparallel.queue:pop-queue signed)
        until (eq item :done)
        collect item))
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (defun stage (name in out function)
    "Start a thread called NAME that pops from IN, applies FUNCTION, and pushes to OUT,
until it pops :DONE, which it passes on."
    (bt:make-thread
     (lambda ()
       (loop for item = (lparallel.queue:pop-queue in)
             do (if (eq item :done)
                    (progn (lparallel.queue:push-queue :done out) (return))
                    (lparallel.queue:push-queue (funcall function item) out))))
     :name name))
STAGE

* (let* ((drafts (lparallel.queue:make-queue))
         (typed (lparallel.queue:make-queue))
         (signed (lparallel.queue:make-queue))
         (typist (stage "typist" drafts typed #'string-upcase))
         (notary (stage "notary" typed signed (lambda (text) (format nil "~A (witnessed)" text)))))
    (dolist (draft '("last will" "codicil" "power of attorney"))
      (lparallel.queue:push-queue draft drafts))
    (lparallel.queue:push-queue :done drafts)
    (bt:join-thread typist)
    (bt:join-thread notary)
    (loop for item = (lparallel.queue:pop-queue signed)
          until (eq item :done)
          collect item))
("LAST WILL (witnessed)" "CODICIL (witnessed)" "POWER OF ATTORNEY (witnessed)")
```

Three drafts went into the first queue, and three typed, witnessed documents came out of the last, in order.  The typist and the notary ran at the same time, each working on a different document whenever there was one waiting, and neither ever touched the other's data: the only things they shared were the queues between them.

`:done` is a *sentinel*, a message that means "no more", passed down the pipeline so that each stage knows when to stop.  Without it, the stages would wait on their queues forever, and `bt:join-thread` would never return.

This style scales in a way that locks don't: adding a stage, or several workers to one stage, doesn't change the others, and none of them can deadlock on each other's locks, because there are none.  The price is that every piece of data has to be passed, and a pipeline is only as fast as its slowest stage.  It's the same pipeline shape as Anne's in Chapter 2.4 and Series in Chapter 2.8, with threads for the stages.

<ul class="pager">
  <li class="previous"><a href="/book/2-09-12-pmap/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-09-14-event-loops/">Next &raquo;</a><li>
</ul>
