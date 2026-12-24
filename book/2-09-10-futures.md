<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-09-00-concurrency/">Concurrency</a></li>
  <li class="active">Futures</li>
</ol>

## Exercise 2.9.10

# Futures


A *future* is a placeholder for the result of a computation that's running in the background.  `lparallel:future` starts its body in the kernel and returns a future at once, without waiting; `lparallel:force` waits for the computation to finish, if it hasn't already, and returns its value.  So you can start several slow computations, do something else, and collect their results when you need them, without managing threads yourself.  Forcing a future twice returns the same value; the computation runs once.

### In the REPL

```lisp
(ql:quickload "lparallel" :silent t)

(setf lparallel:*kernel* (lparallel:make-kernel 2))

(defun read-testimony (witness)
  "Return a summary of WITNESS's testimony, after a second's reading."
  (sleep 1)
  (format nil "~A says the will is valid." witness))

(time (list (read-testimony "Jake") (read-testimony "Eunice")))

(time (let ((first (lparallel:future (read-testimony "Jake")))
            (second (lparallel:future (read-testimony "Eunice"))))
        (list (lparallel:force first) (lparallel:force second))))

(let ((answer (lparallel:future (* 6 7))))
  (list (lparallel:force answer) (lparallel:force answer) (lparallel:fulfilledp answer)))

(lparallel:end-kernel :wait t)
```

### What You Should See

```lisp
* (ql:quickload "lparallel" :silent t)
("lparallel")

* (setf lparallel:*kernel* (lparallel:make-kernel 2))
#<LPARALLEL.KERNEL:KERNEL :NAME "lparallel" :WORKER-COUNT 2 :USE-CALLER NIL :ALIVE T :SPIN-COUNT 2000 {1202E3CCA3}>

* (defun read-testimony (witness)
    "Return a summary of WITNESS's testimony, after a second's reading."
    (sleep 1)
    (format nil "~A says the will is valid." witness))
READ-TESTIMONY

* (time (list (read-testimony "Jake") (read-testimony "Eunice")))
Evaluation took:
  2.004 seconds of real time
  0.000102 seconds of total run time (0.000087 user, 0.000015 system)
  0.00% CPU
  4,200,836,398 processor cycles
  0 bytes consed

("Jake says the will is valid." "Eunice says the will is valid.")

* (time (let ((first (lparallel:future (read-testimony "Jake")))
              (second (lparallel:future (read-testimony "Eunice"))))
          (list (lparallel:force first) (lparallel:force second))))
Evaluation took:
  1.000 seconds of real time
  0.000289 seconds of total run time (0.000289 user, 0.000000 system)
  0.00% CPU
  2,100,919,992 processor cycles
  0 bytes consed

("Jake says the will is valid." "Eunice says the will is valid.")

* (let ((answer (lparallel:future (* 6 7))))
    (list (lparallel:force answer) (lparallel:force answer) (lparallel:fulfilledp answer)))
(42 42 T)

* (lparallel:end-kernel :wait t)
(#<BT2:THREAD "lparallel" {1202E25173}> #<BT2:THREAD "lparallel" {1202E25393}>)
```

Reading two testimonies one after the other takes two seconds; starting both as futures and forcing them takes one, because both readings run at once in the kernel's two workers.  The code with futures looks almost the same as the code without: a `let` that binds the futures, and a `force` where the value is needed.  That's the appeal of futures over threads: the parallelism is in two words, and the result comes back like a return value.

Forcing the same future twice gives the same answer without computing it again, and `fulfilledp` says that it's done.

A future is a promise to compute a value; what makes it safe is that the computation is usually a pure function of its inputs, from Chapter 2.4, so it doesn't matter when it runs, or on which thread.  A future whose body changes shared state brings back every problem of Exercises 2.9.3 to 2.9.5.  The next exercise looks at the other half of the idea, a placeholder that something else fills in.

<ul class="pager">
  <li class="previous"><a href="/book/2-09-09-thread-pools/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-09-11-promises/">Next &raquo;</a><li>
</ul>
