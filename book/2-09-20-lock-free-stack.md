<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-09-00-concurrency/">Concurrency</a></li>
  <li class="active">A Lock-Free Stack</li>
</ol>

## Extra Credit Exercise 2.9.20

# A Lock-Free Stack


Compare-and-swap, from Exercise 2.9.6, is enough to build data structures that many threads can update without locks.  A *lock-free stack* keeps its top in one place.  To push, a thread reads the current top, makes a new cons whose `cdr` is that top, and swaps it in with compare-and-swap, if the top is still what it read; if another thread changed the top in between, the swap fails, and the thread tries again from the start.  Popping works the same way, swapping the top for its `cdr`.  No thread ever waits for another, and a thread that's interrupted half-way through can't block the rest.

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "atomics") :silent t)

(defstruct (lock-free-stack (:constructor make-lock-free-stack ()))
  "A stack that threads can share without a lock."
  (top '()))

(defun stack-push (item stack)
  "Push ITEM onto STACK, retrying until no other thread got there first."
  (loop for old = (lock-free-stack-top stack)
        until (atomics:cas (lock-free-stack-top stack) old (cons item old)))
  item)

(defun stack-pop (stack)
  "Pop the top item from STACK, or return NIL if it's empty."
  (loop for old = (lock-free-stack-top stack)
        when (null old) return nil
        when (atomics:cas (lock-free-stack-top stack) old (rest old))
          return (first old)))

(defparameter *stack* (make-lock-free-stack))

(let ((threads (loop for thread from 0 below 4
                     collect (let ((thread thread))
                               (bt:make-thread
                                (lambda ()
                                  (dotimes (i 10000)
                                    (stack-push (+ (* thread 10000) i) *stack*))))))))
  (mapc #'bt:join-thread threads)
  (length (lock-free-stack-top *stack*)))

(let ((threads (loop repeat 4
                     collect (bt:make-thread (lambda () (loop repeat 5000 count (stack-pop *stack*)))))))
  (list (reduce #'+ (mapcar #'bt:join-thread threads))
        (length (lock-free-stack-top *stack*))))
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "atomics") :silent t)
("bordeaux-threads" "atomics")

* (defstruct (lock-free-stack (:constructor make-lock-free-stack ()))
    "A stack that threads can share without a lock."
    (top '()))
LOCK-FREE-STACK

* (defun stack-push (item stack)
    "Push ITEM onto STACK, retrying until no other thread got there first."
    (loop for old = (lock-free-stack-top stack)
          until (atomics:cas (lock-free-stack-top stack) old (cons item old)))
    item)
STACK-PUSH

* (defun stack-pop (stack)
    "Pop the top item from STACK, or return NIL if it's empty."
    (loop for old = (lock-free-stack-top stack)
          when (null old) return nil
          when (atomics:cas (lock-free-stack-top stack) old (rest old))
            return (first old)))
STACK-POP

* (defparameter *stack* (make-lock-free-stack))
*STACK*

* (let ((threads (loop for thread from 0 below 4
                       collect (let ((thread thread))
                                 (bt:make-thread
                                  (lambda ()
                                    (dotimes (i 10000)
                                      (stack-push (+ (* thread 10000) i) *stack*))))))))
    (mapc #'bt:join-thread threads)
    (length (lock-free-stack-top *stack*)))
40000

* (let ((threads (loop repeat 4
                       collect (bt:make-thread (lambda () (loop repeat 5000 count (stack-pop *stack*)))))))
    (list (reduce #'+ (mapcar #'bt:join-thread threads))
          (length (lock-free-stack-top *stack*))))
(20000 20000)
```

Four threads pushed ten thousand items each, and the stack holds all forty thousand: every push that lost a race to another thread retried until it won.  Four threads then popped five thousand each, all twenty thousand pops succeeded, and twenty thousand items are left.

The classic trap of lock-free structures is the *ABA problem*.  A thread reads the top, A, and is interrupted; another thread pops A, pops B, and pushes A back; the first thread wakes, finds A on top as it expected, and swaps in A's old `cdr`, which is B, an item that's no longer on the stack.  In this stack, the danger is defused by the garbage collector: a popped cons is never reused while any thread still holds it, so the A that's pushed back is a new cons, and compare-and-swap, which compares identity, sees the difference.  In languages that free and reuse memory by hand, the same code is wrong, and needs tags or hazard pointers to be right.

Lock-free code is fast under contention and immune to deadlock, and it's also some of the hardest code there is to get right, because every interleaving has to be correct.  Use the ones in well-tested libraries when you can, and write your own when you can't, with a test like this one that runs many threads hard.

<ul class="pager">
  <li class="previous"><a href="/book/2-09-19-costs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-09-21-stm/">Next &raquo;</a><li>
</ul>
