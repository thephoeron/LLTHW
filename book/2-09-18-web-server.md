<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-09-00-concurrency/">Concurrency</a></li>
  <li class="active">A Concurrent Web Server</li>
</ol>

## Exercise 2.9.18

# A Concurrent Web Server


A web server is concurrent by nature: requests arrive at any time, and a slow one shouldn't hold up the others.  Hunchentoot, a web server written in Common Lisp, handles each connection in a thread of its own, taken from a pool its *taskmaster* manages, so every handler you write for it is concurrent code, whether you meant it to be or not.  Two requests can run the same handler at the same moment, and anything the handler shares with other requests needs the care of Exercises 2.9.3 to 2.9.6.

Here's a handler that builds a report on a case from three slow lookups, run in parallel with `task-let`, and a counter of requests protected by a lock.  Requests come from Dexador, an HTTP client library, sent from several threads at once.

### In the REPL

```lisp
(ql:quickload '("hunchentoot" "dexador" "lparallel" "bordeaux-threads") :silent t)

(setf lparallel:*kernel* (lparallel:make-kernel 2))

(load "tasks.lisp")

(defvar *requests* 0
  "How many reports have been served.")

(defvar *requests-lock* (bt:make-lock "requests"))

(defun look-up (what matter)
  "Spend a third of a second looking up WHAT about MATTER, and return it."
  (sleep 1/3)
  (format nil "~A of ~A" what matter))

(hunchentoot:define-easy-handler (case-report :uri "/report") (matter)
  (setf (hunchentoot:content-type*) "text/plain")
  (bt:with-lock-held (*requests-lock*)
    (incf *requests*))
  (task-let ((parties (look-up "the parties" matter))
             (filings (look-up "the filings" matter))
             (judge (look-up "the judge" matter)))
    (format nil "~A: ~A; ~A; ~A" matter parties filings judge)))

(defparameter *server*
  (hunchentoot:start (make-instance 'hunchentoot:easy-acceptor :port 4242 :access-log-destination nil)))

(time (dex:get "http://localhost:4242/report?matter=Smith"))

(time (let ((threads (loop for matter in '("Smith" "Branca" "Salomon")
                           collect (let ((matter matter))
                                     (bt:make-thread
                                      (lambda () (dex:get (format nil "http://localhost:4242/report?matter=~A" matter))))))))
        (mapcar #'bt:join-thread threads)))

*requests*

(hunchentoot:stop *server*)

(lparallel:end-kernel :wait t)
```

### What You Should See

```lisp
* (ql:quickload '("hunchentoot" "dexador" "lparallel" "bordeaux-threads") :silent t)
("hunchentoot" "dexador" "lparallel" "bordeaux-threads")

* (setf lparallel:*kernel* (lparallel:make-kernel 2))
#<LPARALLEL.KERNEL:KERNEL :NAME "lparallel" :WORKER-COUNT 2 :USE-CALLER NIL :ALIVE T :SPIN-COUNT 2000 {12037075B3}>

* (load "tasks.lisp")
T

* (defvar *requests* 0
    "How many reports have been served.")
*REQUESTS*

* (defvar *requests-lock* (bt:make-lock "requests"))
*REQUESTS-LOCK*

* (defun look-up (what matter)
    "Spend a third of a second looking up WHAT about MATTER, and return it."
    (sleep 1/3)
    (format nil "~A of ~A" what matter))
LOOK-UP

* (hunchentoot:define-easy-handler (case-report :uri "/report") (matter)
    (setf (hunchentoot:content-type*) "text/plain")
    (bt:with-lock-held (*requests-lock*)
      (incf *requests*))
    (task-let ((parties (look-up "the parties" matter))
               (filings (look-up "the filings" matter))
               (judge (look-up "the judge" matter)))
      (format nil "~A: ~A; ~A; ~A" matter parties filings judge)))
CASE-REPORT

* (defparameter *server*
    (hunchentoot:start (make-instance 'hunchentoot:easy-acceptor :port 4242 :access-log-destination nil)))
*SERVER*

* (time (dex:get "http://localhost:4242/report?matter=Smith"))
Evaluation took:
  0.424 seconds of real time
  0.095688 seconds of total run time (0.095688 user, 0.000000 system)
  22.64% CPU
  244 lambdas converted
  887,064,508 processor cycles
  34,744,432 bytes consed

"Smith: the parties of Smith; the filings of Smith; the judge of Smith"
200
#<HASH-TABLE :TEST EQUAL :COUNT 4 {120538D153}>
#<QURI.URI.HTTP:URI-HTTP http://localhost:4242/report?matter=Smith>
NIL

* (time (let ((threads (loop for matter in '("Smith" "Branca" "Salomon")
                             collect (let ((matter matter))
                                       (bt:make-thread
                                        (lambda () (dex:get (format nil "http://localhost:4242/report?matter=~A" matter))))))))
          (mapcar #'bt:join-thread threads)))
Evaluation took:
  1.004 seconds of real time
  0.006945 seconds of total run time (0.006945 user, 0.000000 system)
  0.70% CPU
  2,105,376,944 processor cycles
  524,448 bytes consed

("Smith: the parties of Smith; the filings of Smith; the judge of Smith"
 "Branca: the parties of Branca; the filings of Branca; the judge of Branca"
 "Salomon: the parties of Salomon; the filings of Salomon; the judge of Salomon")

* *requests*
4

* (hunchentoot:stop *server*)
#<HUNCHENTOOT:EASY-ACCEPTOR (host *, port 4242)>

* (lparallel:end-kernel :wait t)
(#<BT2:THREAD "lparallel" {12036E7803}> #<BT2:THREAD "lparallel" {12036E7B73}>)
```

`hunchentoot:define-easy-handler` defines a handler, here named `case-report`, for the path `/report`, and fills each name in its parameter list, here `matter`, from the request's query string; whatever the handler returns is the response.  `hunchentoot:start` starts an *acceptor* listening on port 4242, and `:access-log-destination nil` stops it from logging every request.  `dex:get` sends a request and returns the response's body, its status code, its headers and the address, as four values, which `time` shows.  Chapter 1.22, which is Extra Credit, goes much further with Hunchentoot, but nothing here needs it.

One request takes a little over a third of a second, not a whole second, because its three lookups run as tasks in parallel, in the lparallel kernel.  Three requests sent at once from three threads take longer, because there are three times as many lookups and only two workers in the kernel to run them, but much less than the three seconds they'd take one after another.  Hunchentoot ran the three handlers at the same time, each in its own thread.

`*requests*` counts all four requests exactly, because the increment is inside the lock.  Without it, two handlers could increment the counter at the same moment and lose an update, as in Exercise 2.9.3, and a busy site would undercount its traffic without any visible error.

`matter`, the handler's parameter, comes from the request's query string, and each handler thread has its own, as special bindings did in Exercise 2.9.8; Hunchentoot binds `hunchentoot:*request*` the same way.  The parts of a handler that only use its own request are safe without any locks; it's only shared state, like the counter, a cache, or a database connection, that needs them.  Stopping the server and ending the kernel at the end frees the port and the threads.

<ul class="pager">
  <li class="previous"><a href="/book/2-09-17-deadlock-check/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-09-19-costs/">Next &raquo;</a><li>
</ul>
