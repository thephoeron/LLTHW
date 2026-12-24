<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-09-00-concurrency/">Concurrency</a></li>
  <li class="active">Promises</li>
</ol>

## Exercise 2.9.11

# Promises


A *promise*, in lparallel's terms, is a placeholder with no computation attached: it's empty until some thread *fulfills* it with a value, and any thread that forces it waits until then.  `lparallel:promise` makes one, `lparallel:fulfill` fills it, which only works once, and `lparallel:force` waits for the value.  `lparallel:fulfilledp` checks without waiting.  A future is a promise that a computation in the kernel will fulfill; a plain promise is fulfilled by whatever code decides to.

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(defparameter *verdict* (lparallel:promise)
  "The court's verdict, which nobody knows yet.")

(lparallel:fulfilledp *verdict*)

(let ((waiter (bt:make-thread (lambda () (format nil "Eunice hears: ~A" (lparallel:force *verdict*)))
                              :name "Eunice")))
  (sleep 0.5)
  (lparallel:fulfill *verdict* "the will stands")
  (bt:join-thread waiter))

(lparallel:fulfilledp *verdict*)

(lparallel:fulfill *verdict* "the will is overturned")

(lparallel:force *verdict*)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (defparameter *verdict* (lparallel:promise)
    "The court's verdict, which nobody knows yet.")
*VERDICT*

* (lparallel:fulfilledp *verdict*)
NIL

* (let ((waiter (bt:make-thread (lambda () (format nil "Eunice hears: ~A" (lparallel:force *verdict*)))
                                :name "Eunice")))
    (sleep 0.5)
    (lparallel:fulfill *verdict* "the will stands")
    (bt:join-thread waiter))
"Eunice hears: the will stands"

* (lparallel:fulfilledp *verdict*)
T

* (lparallel:fulfill *verdict* "the will is overturned")
NIL

* (lparallel:force *verdict*)
"the will stands"
```

The verdict starts empty.  The thread named Eunice forces it and waits, without spinning, until the main thread fulfills it half a second later; then she hears the verdict, and her thread returns.  The second `fulfill` returns `NIL`, because a promise can only be fulfilled once, and the verdict is still the first one.

Promises are the simplest way for one thread to hand a single result to another: no lock, no condition variable and no queue to write, though all three are inside.  They're the same idea as JavaScript's promises and Java's `CompletableFuture`, although those add callbacks that run when the value arrives, which lparallel leaves to the code that forces.

Futures and promises are about single values.  The next exercise works on whole lists at once, and the one after it on streams of values passed between threads.

<ul class="pager">
  <li class="previous"><a href="/book/2-09-10-futures/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-09-12-pmap/">Next &raquo;</a><li>
</ul>
