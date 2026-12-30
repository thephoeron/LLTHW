<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-22-00-aspect-oriented/">Aspect-Oriented Programming</a></li>
  <li class="active">Aspects for a Dynamic Extent</li>
</ol>

## Exercise 2.22.15

# Aspects for a Dynamic Extent


Some aspects are wanted only for a while: trace every order during one drill, check every contract during a test run, time every call while profiling one request.  A macro can weave an aspect at the start of a form and unweave it at the end, with `unwind-protect`, from Chapter 1.21, so that it's unwoven however the form exits, normally, by an error, or by a non-local exit such as `return-from`.  Without the `unwind-protect`, an error inside the form would leave the aspect woven for ever after, quietly advising code that was never meant to be advised.

`with-aspects` takes a list of aspects and a body; it's a control construct, like `with-open-file`, rather than a definer.  The weaving is global, not per thread: every thread that calls an advised generic function while the body runs sees the advice, which is the right behaviour for tracing a single-threaded program, and the wrong one for a server, where a per-request aspect would need its advice to check a special variable bound in the request's own thread.

Add to the end of `aspects.lisp`:

```lisp
(defmacro with-aspects ((&rest aspects) &body body)
  "Evaluate BODY with each of ASPECTS woven into the current package, and unweave them afterwards, however BODY exits."
  (let ((woven (gensym "WOVEN")))
    `(let ((,woven '()))
       (unwind-protect
            (progn
              (dolist (aspect (list ,@aspects))
                (weave-aspect aspect)
                (push aspect ,woven))
              ,@body)
         (mapc #'unweave-aspect ,woven)))))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "drill.lisp")

(load "aspects.lisp")

(defparameter *tracing*
  (aspect "tracing"
    (:on crewman)
    (:pointcut (named advance take-cover fire))
    (:before (order arguments)
      (format t "~&-> ~(~A~) ~A~%" order (name (first arguments))))))

(defparameter *dusty* (make-instance 'crewman :name "Dusty"))

(with-aspects (*tracing*)
  (advance *dusty* 15)
  (fire *dusty* "the natives"))

(advance *dusty* 15)

*tracing*

(handler-case (with-aspects (*tracing*)
                (take-cover *dusty*)
                (error "The natives broke through."))
  (error (condition) (princ-to-string condition)))

*tracing*
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "drill.lisp")
T

* (load "aspects.lisp")
T

* (defparameter *tracing*
    (aspect "tracing"
      (:on crewman)
      (:pointcut (named advance take-cover fire))
      (:before (order arguments)
        (format t "~&-> ~(~A~) ~A~%" order (name (first arguments))))))
*TRACING*

* (defparameter *dusty* (make-instance 'crewman :name "Dusty"))
*DUSTY*

* (with-aspects (*tracing*)
    (advance *dusty* 15)
    (fire *dusty* "the natives"))
-> advance Dusty
-> fire Dusty
"Dusty fires at the natives."

* (advance *dusty* 15)
"Dusty advances 15 metres."

* *tracing*
#<ASPECT tracing, unwoven>

* (handler-case (with-aspects (*tracing*)
                  (take-cover *dusty*)
                  (error "The natives broke through."))
    (error (condition) (princ-to-string condition)))
-> take-cover Dusty
"The natives broke through."

* *tracing*
#<ASPECT tracing, unwoven>
```

Inside the form, every order was traced; after it, the same order wasn't, and the aspect reports itself unwoven.  The second form traced one order and then signalled an error, which `handler-case` caught outside it, and the aspect was unwoven anyway, on the way out, by the `unwind-protect`.

The aspects are unwoven in the reverse of the order they were woven, from the list built with `push`, which matters when aspects interact, as the last exercise of the chapter shows.  The `dolist` pushes each aspect only after weaving it succeeds, so an aspect whose weaving fails isn't unwoven, which would signal a second error from inside the cleanup.

<ul class="pager">
  <li class="previous"><a href="/book/2-22-14-checking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-22-16-drill/">Next &raquo;</a><li>
</ul>
