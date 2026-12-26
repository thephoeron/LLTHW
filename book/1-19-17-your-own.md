<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-conditions/">Conditions and Error Handling</a></li>
  <li class="active">Writing Your Own HANDLER-BIND</li>
</ol>

## Extra Credit Exercise 1.19.17

# Writing Your Own HANDLER-BIND

The condition system can seem like magic, as if only the people who write Lisp compilers could have made it.  You can write a small one yourself, though, out of things that you already know: a special variable, from Chapter 1.8; closures, from Chapter 1.10; and `block` and `return-from`, from Chapter 1.11.

### In the REPL

```lisp
(defvar *handlers* '())

(defun my-signal (condition)
  (loop for ((type function) . outer) on *handlers*
        when (typep condition type)
          do (let ((*handlers* outer))
               (funcall function condition))))

(defun my-error (condition)
  (my-signal condition)
  (format t "Nobody handled this: ~A~%" condition)
  :debugger)

(defun call-with-handler (type function thunk)
  (let ((*handlers* (cons (list type function) *handlers*)))
    (funcall thunk)))

(defmacro with-handler ((type function) &body body)
  `(call-with-handler ',type ,function (lambda () ,@body)))

(defparameter *rockfall*
  (make-condition 'simple-error :format-control "Rockfall!"))

(my-error *rockfall*)

(with-handler (error (lambda (condition)
                       (format t "Noticed: ~A~%" condition)))
  (my-error *rockfall*))

(block climb
  (with-handler (error (lambda (condition)
                         (format t "Noticed: ~A~%" condition)
                         (return-from climb :safe)))
    (my-error *rockfall*)))

(with-handler (warning (lambda (condition)
                         (format t "Noticed: ~A~%" condition)))
  (my-error *rockfall*))

(with-handler (integer (lambda (n)
                         (format t "Heard ~D knocks.~%" n)))
  (my-signal 3))
```

### What You Should See

```lisp
* (defvar *handlers* '())
*HANDLERS*

* (defun my-signal (condition)
    (loop for ((type function) . outer) on *handlers*
          when (typep condition type)
            do (let ((*handlers* outer))
                 (funcall function condition))))
MY-SIGNAL

* (defun my-error (condition)
    (my-signal condition)
    (format t "Nobody handled this: ~A~%" condition)
    :debugger)
MY-ERROR

* (defun call-with-handler (type function thunk)
    (let ((*handlers* (cons (list type function) *handlers*)))
      (funcall thunk)))
CALL-WITH-HANDLER

* (defmacro with-handler ((type function) &body body)
    `(call-with-handler ',type ,function (lambda () ,@body)))
WITH-HANDLER

* (defparameter *rockfall*
    (make-condition 'simple-error :format-control "Rockfall!"))
*ROCKFALL*

* (my-error *rockfall*)
Nobody handled this: Rockfall!
:DEBUGGER

* (with-handler (error (lambda (condition)
                         (format t "Noticed: ~A~%" condition)))
    (my-error *rockfall*))
Noticed: Rockfall!
Nobody handled this: Rockfall!
:DEBUGGER

* (block climb
    (with-handler (error (lambda (condition)
                           (format t "Noticed: ~A~%" condition)
                           (return-from climb :safe)))
      (my-error *rockfall*)))
Noticed: Rockfall!
:SAFE

* (with-handler (warning (lambda (condition)
                           (format t "Noticed: ~A~%" condition)))
    (my-error *rockfall*))
Nobody handled this: Rockfall!
:DEBUGGER

* (with-handler (integer (lambda (n)
                           (format t "Heard ~D knocks.~%" n)))
    (my-signal 3))
Heard 3 knocks.
NIL
```

`*handlers*` is a list of the handlers that are active right now, with the innermost first.  `call-with-handler` binds it to a longer list while it calls a function.  The binding of a special variable lasts exactly as long as the form that made it, however that form ends, so the handler disappears by itself when it's no longer needed.

`my-signal` walks down the list, and calls every handler whose type matches.  That's all that signalling is: an ordinary function call.  Nothing is unwound, and a handler that returns has declined, so the loop goes on to the next one.  While a handler runs, `*handlers*` is bound to the part of the list outside it, so a handler can't end up calling itself.  `my-error` does the same, and then does something drastic if it's still there afterwards.

To handle the condition, the handler inside `climb` leaves through `return-from`.  The unwinding is its choice, and it's a separate step from the signalling.  That's the whole secret of `handler-bind`, and once you have it, `handler-case` is only a macro that writes the `block` and the `return-from` for you.

The last form shows how little of this has to do with errors.  `my-signal` never asks for a condition, so you can signal a number.  The real one is more careful.

If you'd like to take it further, write a `my-handler-case` macro on top of this, and then try restarts.  They work in nearly the same way, with a second special variable, and a list of the ways out.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-16-error-or-value/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-00-debugging-testing/">Next &raquo;</a><li>
</ul>
