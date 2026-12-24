<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-09-00-concurrency/">Concurrency</a></li>
  <li class="active">Thread Pools</li>
</ol>

## Exercise 2.9.9

# Thread Pools


Starting a thread takes time and memory, so a program that makes a new thread for every small job spends much of its effort on threads.  A *thread pool* keeps a fixed set of worker threads alive, and hands jobs to them as they come; when a job is done, the worker takes the next one.  The lparallel library, by James M. Lawrence, calls its pool a *kernel*, and sizes it to the number of processors.

`lparallel:make-kernel` makes one, and `lparallel:*kernel*` is the kernel that lparallel's functions use.  The lower-level interface is a *channel*: `lparallel:submit-task` gives a channel a function to run in the pool, and `lparallel:receive-result` waits for the next result to come back, in whatever order the tasks finish.

### In the REPL

```lisp
(ql:quickload "lparallel" :silent t)

(setf lparallel:*kernel* (lparallel:make-kernel 2 :name "Johann's staff"))

(lparallel:kernel-worker-count)

(defun slow-length (text)
  "Return the length of TEXT, after a moment's thought."
  (sleep 0.3)
  (length text))

(let ((channel (lparallel:make-channel)))
  (dolist (text '("a will" "a codicil" "an appeal" "a deed"))
    (lparallel:submit-task channel #'slow-length text))
  (time (sort (loop repeat 4 collect (lparallel:receive-result channel)) #'<)))

(lparallel:end-kernel :wait t)
```

### What You Should See

```lisp
* (ql:quickload "lparallel" :silent t)
("lparallel")

* (setf lparallel:*kernel* (lparallel:make-kernel 2 :name "Johann's staff"))
#<LPARALLEL.KERNEL:KERNEL :NAME "Johann's staff" :WORKER-COUNT 2 :USE-CALLER NIL :ALIVE T :SPIN-COUNT 2000 {120291A5B3}>

* (lparallel:kernel-worker-count)
2

* (defun slow-length (text)
    "Return the length of TEXT, after a moment's thought."
    (sleep 0.3)
    (length text))
SLOW-LENGTH

* (let ((channel (lparallel:make-channel)))
    (dolist (text '("a will" "a codicil" "an appeal" "a deed"))
      (lparallel:submit-task channel #'slow-length text))
    (time (sort (loop repeat 4 collect (lparallel:receive-result channel)) #'<)))
Evaluation took:
  0.604 seconds of real time
  0.000553 seconds of total run time (0.000471 user, 0.000082 system)
  0.17% CPU
  1,261,545,376 processor cycles
  0 bytes consed

(6 6 9 9)

* (lparallel:end-kernel :wait t)
(#<BT2:THREAD "Johann's staff" {120298F493}>
 #<BT2:THREAD "Johann's staff" {120298FB83}>)
```

The kernel has two workers, the number this computer's processors suggested; on yours, `make-kernel` with a larger number would make more.  Four tasks, each taking 0.3 seconds, finish in about 0.6 seconds: two workers, two rounds.  The results come back in the order the tasks finish, which isn't the order they were submitted, which is why they're sorted before they're shown.

`end-kernel` stops the workers when you're done.  A kernel that's never ended keeps its threads alive until the image exits, which is harmless at the REPL but a leak in a long-running program that makes many kernels.  The usual pattern is one kernel for the whole program, made when it starts.

Channels are lparallel's foundation, but rarely what you use directly.  The next three exercises use the higher-level tools built on them: futures, promises and parallel mapping, which all run their work in the same kernel.

<ul class="pager">
  <li class="previous"><a href="/book/2-09-08-specials/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-09-10-futures/">Next &raquo;</a><li>
</ul>
