<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-09-00-concurrency/">Concurrency</a></li>
  <li class="active">Condition Variables</li>
</ol>

## Exercise 2.9.7

# Condition Variables


Sometimes a thread needs to wait until something has happened: work has arrived, or a result is ready.  Checking again and again in a loop, *spinning*, wastes a processor.  A *condition variable* lets a thread sleep until another thread wakes it.  `bt:condition-wait` takes a condition variable and a lock the thread holds, releases the lock, sleeps, and takes the lock back when it's woken; `bt:condition-notify` wakes a thread waiting on the variable.

The thread that wakes has to check again for what it was waiting for, in a loop, because by the time it has the lock back, another thread may have got there first, and some implementations can wake a thread for no reason at all, which is called a *spurious wakeup*.

### In the REPL

```lisp
(ql:quickload "bordeaux-threads" :silent t)

(defvar *inbox* '()
  "Letters waiting for Jake to read.")

(defvar *inbox-lock* (bt:make-lock "inbox"))

(defvar *inbox-ready* (bt:make-condition-variable :name "inbox ready"))

(defun post (letter)
  "Put LETTER in *INBOX*, and wake a reader."
  (bt:with-lock-held (*inbox-lock*)
    (setf *inbox* (append *inbox* (list letter)))
    (bt:condition-notify *inbox-ready*)))

(defun take-letter ()
  "Wait until *INBOX* has a letter, then take the oldest and return it."
  (bt:with-lock-held (*inbox-lock*)
    (loop while (null *inbox*)
          do (bt:condition-wait *inbox-ready* *inbox-lock*))
    (pop *inbox*)))

(let ((reader (bt:make-thread (lambda () (loop repeat 3 collect (take-letter)))
                              :name "Jake")))
  (sleep 0.2)
  (post "from Johann")
  (sleep 0.2)
  (post "from Eunice")
  (post "from the court")
  (bt:join-thread reader))
```

### What You Should See

```lisp
* (ql:quickload "bordeaux-threads" :silent t)
("bordeaux-threads")

* (defvar *inbox* '()
    "Letters waiting for Jake to read.")
*INBOX*

* (defvar *inbox-lock* (bt:make-lock "inbox"))
*INBOX-LOCK*

* (defvar *inbox-ready* (bt:make-condition-variable :name "inbox ready"))
*INBOX-READY*

* (defun post (letter)
    "Put LETTER in *INBOX*, and wake a reader."
    (bt:with-lock-held (*inbox-lock*)
      (setf *inbox* (append *inbox* (list letter)))
      (bt:condition-notify *inbox-ready*)))
POST

* (defun take-letter ()
    "Wait until *INBOX* has a letter, then take the oldest and return it."
    (bt:with-lock-held (*inbox-lock*)
      (loop while (null *inbox*)
            do (bt:condition-wait *inbox-ready* *inbox-lock*))
      (pop *inbox*)))
TAKE-LETTER

* (let ((reader (bt:make-thread (lambda () (loop repeat 3 collect (take-letter)))
                                :name "Jake")))
    (sleep 0.2)
    (post "from Johann")
    (sleep 0.2)
    (post "from Eunice")
    (post "from the court")
    (bt:join-thread reader))
("from Johann" "from Eunice" "from the court")
```

The reader thread starts first, finds the inbox empty, and waits, without using any processor, until the main thread posts the first letter and wakes it.  It takes that letter, waits again, and the next two letters, posted together, are taken without waiting, because the loop only waits while the inbox is empty.  The letters come out in the order they were posted.

`take-letter`'s `loop while` is the essential part.  A thread that simply called `condition-wait` once, and assumed that the inbox had a letter when it woke, would be wrong whenever two readers were woken for one letter, or a wakeup came without one.

This pattern, a lock, a condition variable and a shared queue, is the producer-consumer pattern, and it's so common that libraries package it: the queues of lparallel, in Exercise 2.9.13, are exactly this, with the lock and the condition variable hidden inside.  Writing it once by hand is the best way to know what they're doing for you.

<ul class="pager">
  <li class="previous"><a href="/book/2-09-06-atomics/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-09-08-specials/">Next &raquo;</a><li>
</ul>
