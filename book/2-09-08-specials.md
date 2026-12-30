<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-09-00-concurrency/">Concurrency</a></li>
  <li class="active">Special Variables and Threads</li>
</ol>

## Exercise 2.9.8

# Special Variables and Threads


Special variables, from Exercise 1.8.10, behave in a particular way across threads, and it's the way you'd want.  A special variable's *global* value is shared by every thread, so setting it with `setf` at the top level changes it for all of them.  But a *binding* made with `let` belongs only to the thread that made it: other threads still see the global value, or their own bindings.  So rebinding a special variable is always safe in a thread, and assigning its global value is shared state, with all of Exercise 2.9.3's problems.

A new thread starts with only the global values, not the bindings of the thread that made it.  Bordeaux Threads' `*default-special-bindings*` is a list of variables and forms that each new thread binds first, which is how you pass a setting like `*print-base*` along.

### In the REPL

```lisp
(ql:quickload "bordeaux-threads" :silent t)

(defvar *case* "unknown"
  "The case a thread is working on.")

(let ((*case* "Nelson estate"))
  (list *case*
        (bt:join-thread (bt:make-thread (lambda () *case*)))))

(let ((*print-base* 16))
  (list (format nil "~A" 255)
        (bt:join-thread (bt:make-thread (lambda () (format nil "~A" 255))))))

(let ((*print-base* 16))
  (let ((bt:*default-special-bindings* (acons '*print-base* *print-base*
                                              bt:*default-special-bindings*)))
    (bt:join-thread (bt:make-thread (lambda () (format nil "~A" 255))))))

(bt:join-thread (bt:make-thread (lambda () (let ((*case* "Olga's appeal")) *case*))))

*case*
```

### What You Should See

```lisp
* (ql:quickload "bordeaux-threads" :silent t)
("bordeaux-threads")

* (defvar *case* "unknown"
    "The case a thread is working on.")
*CASE*

* (let ((*case* "Nelson estate"))
    (list *case*
          (bt:join-thread (bt:make-thread (lambda () *case*)))))
("Nelson estate" "unknown")

* (let ((*print-base* 16))
    (list (format nil "~A" 255)
          (bt:join-thread (bt:make-thread (lambda () (format nil "~A" 255))))))
("FF" "255")

* (let ((*print-base* 16))
    (let ((bt:*default-special-bindings* (acons '*print-base* *print-base*
                                                bt:*default-special-bindings*)))
      (bt:join-thread (bt:make-thread (lambda () (format nil "~A" 255))))))
"FF"

* (bt:join-thread (bt:make-thread (lambda () (let ((*case* "Olga's appeal")) *case*))))
"Olga's appeal"

* *case*
"unknown"
```

Inside the `let`, the REPL's thread sees "Nelson estate", but the new thread sees the global value, "unknown": the binding didn't follow it.  The same happens with `*print-base*`, so the new thread prints 255 in decimal, which is the kind of surprise that turns up when a function that works at the REPL is moved into a thread.

`bt:*default-special-bindings*` fixes it.  Bound around the call to `bt:make-thread`, it carries `*print-base*`'s current value into the new thread, which prints `FF`.  The value is evaluated when the thread starts, so binding it to the current value, as here, passes along whatever the REPL's thread had.

The last two forms show the other direction: a binding made inside a thread stays there, and the global `*case*` is still "unknown" afterwards.  That's what makes special variables a good fit for per-thread settings and context, and it's how Hunchentoot, in Exercise 2.9.18, gives each request's thread its own `hunchentoot:*request*`.

<ul class="pager">
  <li class="previous"><a href="/book/2-09-07-condition-variables/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-09-09-thread-pools/">Next &raquo;</a><li>
</ul>
