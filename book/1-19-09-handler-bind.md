<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-conditions/">Conditions and Error Handling</a></li>
  <li class="active">HANDLER-BIND</li>
</ol>

## Exercise 1.19.9

# HANDLER-BIND

`handler-case` unwinds your program first, and asks questions later.  `handler-bind` does it the other way around.  Its handlers are functions, and they're called at the very moment that the condition is signalled, while the program is still stopped at the problem, with everything it was doing intact.

To see the difference, you need something that shows when the unwinding happens, and `unwind-protect` does that nicely.

### In the REPL

```lisp
(defun cross-creek ()
  (unwind-protect (progn
                    (format t "Crossing.~%")
                    (error "The log is rotten."))
    (format t "Back on the bank.~%")))

(handler-case (cross-creek)
  (error (condition)
    (format t "Handler: ~A~%" condition)
    :safe))

(block trip
  (handler-bind ((error (lambda (condition)
                          (format t "Handler: ~A~%" condition)
                          (return-from trip :safe))))
    (cross-creek)))

(handler-bind ((error (lambda (condition)
                        (format t "Handler: ~A~%" condition)
                        :safe)))
  (cross-creek))
```

### What You Should See

```lisp
* (defun cross-creek ()
    (unwind-protect (progn
                      (format t "Crossing.~%")
                      (error "The log is rotten."))
      (format t "Back on the bank.~%")))
CROSS-CREEK

* (handler-case (cross-creek)
    (error (condition)
      (format t "Handler: ~A~%" condition)
      :safe))
Crossing.
Back on the bank.
Handler: The log is rotten.
:SAFE

* (block trip
    (handler-bind ((error (lambda (condition)
                            (format t "Handler: ~A~%" condition)
                            (return-from trip :safe))))
      (cross-creek)))
Crossing.
Handler: The log is rotten.
Back on the bank.
:SAFE

* (handler-bind ((error (lambda (condition)
                          (format t "Handler: ~A~%" condition)
                          :safe)))
    (cross-creek))
Crossing.
Handler: The log is rotten.
;; Error (SIMPLE-ERROR): The log is rotten.
Back on the bank.
```

Compare the first two calls.  They print the same three lines and return the same value, but in a different order.  With `handler-case`, you're back on the bank before the handler runs.  With `handler-bind`, the handler runs while you're still out on the log, and you only go back to the bank when it calls `return-from`.

`handler-bind` takes a list of bindings, like `let`, but each one pairs a condition type with a function of one argument.  When a condition is signalled, Lisp looks for a handler that matches its type, and calls it with the condition.

The third call is the one to study.  Its handler returns `:SAFE`, and it makes no difference at all.  A handler that returns normally has *declined* to handle the condition, whatever it returns, so Lisp keeps looking for another one, and when it can't find any, `error` takes you to the debugger.  To handle a condition, a handler has to transfer control somewhere else, the way the second one did with `return-from`.

That may seem like more work for the same result, and if leaving is all you want to do, it is, so use `handler-case`.  The next four exercises show you what you can do when you don't have to leave.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-08-unwind-protect/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-10-watching/">Next &raquo;</a><li>
</ul>
