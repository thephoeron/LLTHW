<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Concurrent Programming</li>
</ol>

## Exercise 2.1.15

# Concurrent Programming


A *concurrent* program does more than one thing at a time, with several threads of control running side by side.  Van Roy's concept of *independence* is what makes it possible: parts of the program that don't depend on each other's order.  The trouble starts when two of those parts share state that both of them change, because then the order does matter, and nobody's controlling it.

Common Lisp's standard says nothing about threads, so the library `bordeaux-threads` gives you the same interface on every implementation that has them.  Here are two threads that each add 1 to a shared counter a million times, first without any protection, and then with a *lock*, which lets only one thread at a time into the code it guards.

### In the REPL

```lisp
(ql:quickload "bordeaux-threads" :silent t)

(defparameter *count* 0)

(defun count-up (times)
  "Add 1 to *COUNT*, TIMES times."
  (dotimes (i times)
    (incf *count*)))

(let ((threads (list (bt:make-thread (lambda () (count-up 1000000)))
                     (bt:make-thread (lambda () (count-up 1000000))))))
  (mapc #'bt:join-thread threads)
  *count*)

(defparameter *lock* (bt:make-lock "count"))

(defun count-up-safely (times)
  "Add 1 to *COUNT*, TIMES times, holding *LOCK* for each addition."
  (dotimes (i times)
    (bt:with-lock-held (*lock*)
      (incf *count*))))

(setf *count* 0)

(let ((threads (list (bt:make-thread (lambda () (count-up-safely 1000000)))
                     (bt:make-thread (lambda () (count-up-safely 1000000))))))
  (mapc #'bt:join-thread threads)
  *count*)
```

### What You Should See

```lisp
* (ql:quickload "bordeaux-threads" :silent t)
("bordeaux-threads")

* (defparameter *count* 0)
*COUNT*

* (defun count-up (times)
    "Add 1 to *COUNT*, TIMES times."
    (dotimes (i times)
      (incf *count*)))
COUNT-UP

* (let ((threads (list (bt:make-thread (lambda () (count-up 1000000)))
                       (bt:make-thread (lambda () (count-up 1000000))))))
    (mapc #'bt:join-thread threads)
    *count*)
1220999

* (defparameter *lock* (bt:make-lock "count"))
*LOCK*

* (defun count-up-safely (times)
    "Add 1 to *COUNT*, TIMES times, holding *LOCK* for each addition."
    (dotimes (i times)
      (bt:with-lock-held (*lock*)
        (incf *count*))))
COUNT-UP-SAFELY

* (setf *count* 0)
0

* (let ((threads (list (bt:make-thread (lambda () (count-up-safely 1000000)))
                       (bt:make-thread (lambda () (count-up-safely 1000000))))))
    (mapc #'bt:join-thread threads)
    *count*)
2000000
```

Two million additions should give 2000000, and the first run gives much less.  `incf` reads the counter, adds 1, and writes it back, and when both threads read the same value before either writes, one addition is lost.  The number you see will be different every time you run it, and on some computers it might even come out right, which is the worst thing about bugs like this one: they come and go with the timing.  With the lock, each read-add-write happens while the other thread waits, and the count comes out exactly right.

Locks fix the problem by putting the threads back in order, one at a time, for the part that shares state, which is why they're slower, and why a program that takes too many of them in the wrong order can stop altogether.  Chapter 2.9 covers concurrent programming in full: threads and locks, condition variables, atomic operations, and the frames that avoid shared state altogether, such as message passing between threads.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-14-series/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-16-cooperative/">Next &raquo;</a><li>
</ul>
