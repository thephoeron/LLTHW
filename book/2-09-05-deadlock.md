<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-09-00-concurrency/">Concurrency</a></li>
  <li class="active">Deadlock</li>
</ol>

## Exercise 2.9.5

# Deadlock


Locks cure races and bring a problem of their own.  Suppose a transfer between two accounts takes the lock of the account it takes money from, then the lock of the account it pays into.  Two transfers in opposite directions can each take their first lock at the same moment, and then each waits forever for the lock the other holds.  That's a *deadlock*, and nothing in either thread is wrong on its own; the bug is in the order of the steps across threads, like a race.

There are two usual cures.  Always take locks in the same global order, so that no two threads can hold them in opposite orders; or take the second lock without waiting, with `bt:acquire-lock` and `nil` as its second argument, which returns `nil` instead of waiting, and back off.  This exercise uses the second to *detect* the deadlock without hanging your REPL, and the first to fix it.

### In the REPL

```lisp
(ql:quickload "bordeaux-threads" :silent t)

(defstruct account
  "A bank account with a lock of its own."
  name
  (balance 0)
  (lock (bt:make-lock)))

(defun try-transfer (from to amount)
  "Move AMOUNT from FROM to TO, taking FROM's lock and then TO's, without
waiting for the second.  Return T, or :WOULD-DEADLOCK if TO's lock was taken."
  (bt:with-lock-held ((account-lock from))
    (sleep 0.5)
    (if (bt:acquire-lock (account-lock to) nil)
        (unwind-protect (progn (decf (account-balance from) amount)
                               (incf (account-balance to) amount)
                               t)
          (bt:release-lock (account-lock to)))
        :would-deadlock)))

(defparameter *johann* (make-account :name "Johann" :balance 1000))

(defparameter *eunice* (make-account :name "Eunice" :balance 10))

(let ((one (bt:make-thread (lambda () (try-transfer *johann* *eunice* 100))))
      (two (bt:make-thread (lambda () (try-transfer *eunice* *johann* 5)))))
  (list (bt:join-thread one) (bt:join-thread two)))

(defun ordered-transfer (from to amount)
  "Move AMOUNT from FROM to TO, always taking the locks in order of the accounts' names."
  (destructuring-bind (first second)
      (sort (list from to) #'string< :key #'account-name)
    (bt:with-lock-held ((account-lock first))
      (sleep 0.1)
      (bt:with-lock-held ((account-lock second))
        (decf (account-balance from) amount)
        (incf (account-balance to) amount)
        t))))

(let ((one (bt:make-thread (lambda () (ordered-transfer *johann* *eunice* 100))))
      (two (bt:make-thread (lambda () (ordered-transfer *eunice* *johann* 5)))))
  (list (bt:join-thread one) (bt:join-thread two)
        (+ (account-balance *johann*) (account-balance *eunice*))))
```

### What You Should See

```lisp
* (ql:quickload "bordeaux-threads" :silent t)
("bordeaux-threads")

* (defstruct account
    "A bank account with a lock of its own."
    name
    (balance 0)
    (lock (bt:make-lock)))
ACCOUNT

* (defun try-transfer (from to amount)
    "Move AMOUNT from FROM to TO, taking FROM's lock and then TO's, without
waiting for the second.  Return T, or :WOULD-DEADLOCK if TO's lock was taken."
    (bt:with-lock-held ((account-lock from))
      (sleep 0.5)
      (if (bt:acquire-lock (account-lock to) nil)
          (unwind-protect (progn (decf (account-balance from) amount)
                                 (incf (account-balance to) amount)
                                 t)
            (bt:release-lock (account-lock to)))
          :would-deadlock)))
TRY-TRANSFER

* (defparameter *johann* (make-account :name "Johann" :balance 1000))
*JOHANN*

* (defparameter *eunice* (make-account :name "Eunice" :balance 10))
*EUNICE*

* (let ((one (bt:make-thread (lambda () (try-transfer *johann* *eunice* 100))))
        (two (bt:make-thread (lambda () (try-transfer *eunice* *johann* 5)))))
    (list (bt:join-thread one) (bt:join-thread two)))
(T :WOULD-DEADLOCK)

* (defun ordered-transfer (from to amount)
    "Move AMOUNT from FROM to TO, always taking the locks in order of the accounts' names."
    (destructuring-bind (first second)
        (sort (list from to) #'string< :key #'account-name)
      (bt:with-lock-held ((account-lock first))
        (sleep 0.1)
        (bt:with-lock-held ((account-lock second))
          (decf (account-balance from) amount)
          (incf (account-balance to) amount)
          t))))
ORDERED-TRANSFER

* (let ((one (bt:make-thread (lambda () (ordered-transfer *johann* *eunice* 100))))
        (two (bt:make-thread (lambda () (ordered-transfer *eunice* *johann* 5)))))
    (list (bt:join-thread one) (bt:join-thread two)
          (+ (account-balance *johann*) (account-balance *eunice*))))
(T T 1010)
```

The two `try-transfer` threads each took their first lock and slept long enough for the other to take its own.  Then one of them found its second lock taken, reported `:would-deadlock`, and gave up its first lock as it left `bt:with-lock-held`, which let the other one through.  Which thread loses varies from run to run, since both try at almost the same moment.  With the ordinary `bt:with-lock-held` for the second lock, neither would have given up: both would have waited for ever, and so would your REPL, at `bt:join-thread`.  Giving up and trying again later is one way out of a deadlock, but it wastes work, and two threads that keep giving way to each other can go on doing it for a long time.

`ordered-transfer` takes the locks in the order of the account names, whichever way the money moves, so both threads go for Eunice's lock first.  One gets it, the other waits for it, and there's no cycle: both transfers succeed, one after the other.  The balances depend on which `try-transfer` got through earlier, but no money appeared or vanished: the two accounts still hold 1,010 between them.

Deadlocks are easier to prevent than to find, and lock ordering is the standard prevention.  But it relies on every piece of code that takes two locks following the same rule, which no compiler checks.  Counterpoint, the chapter's language, from Exercise 2.9.15, finds a different kind of deadlock, between tasks that wait for each other's results, and refuses it at macroexpansion time.

<ul class="pager">
  <li class="previous"><a href="/book/2-09-04-locks/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-09-06-atomics/">Next &raquo;</a><li>
</ul>
