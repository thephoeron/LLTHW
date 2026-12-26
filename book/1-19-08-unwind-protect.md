<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-conditions/">Conditions and Error Handling</a></li>
  <li class="active">UNWIND-PROTECT</li>
</ol>

## Exercise 1.19.8

# UNWIND-PROTECT

When an error unwinds your program, it drops whatever it was doing.  Sometimes that leaves a mess: a file that's still open, or a setting that nobody put back.  `unwind-protect` evaluates one form, the *protected form*, and then makes sure that the forms after it, the *cleanup forms*, are evaluated however the first one ended.

### In the REPL

```lisp
(defun with-campfire (action)
  (unwind-protect (funcall action)
    (format t "Fire out.~%")))

(with-campfire (lambda () :morning))

(block watch
  (with-campfire (lambda () (return-from watch :left-early))))

(handler-case (with-campfire (lambda () (error "Stobor!")))
  (error (condition)
    (format nil "Handled: ~A" condition)))

(with-campfire (lambda () (error "Stobor!")))

(handler-case (unwind-protect :camp-packed
                (error "The bucket leaks.")
                (format t "Fire out.~%"))
  (error (condition)
    (format nil "Handled: ~A" condition)))
```

### What You Should See

```lisp
* (defun with-campfire (action)
    (unwind-protect (funcall action)
      (format t "Fire out.~%")))
WITH-CAMPFIRE

* (with-campfire (lambda () :morning))
Fire out.
:MORNING

* (block watch
    (with-campfire (lambda () (return-from watch :left-early))))
Fire out.
:LEFT-EARLY

* (handler-case (with-campfire (lambda () (error "Stobor!")))
    (error (condition)
      (format nil "Handled: ~A" condition)))
Fire out.
"Handled: Stobor!"

* (with-campfire (lambda () (error "Stobor!")))
;; Error (SIMPLE-ERROR): Stobor!
Fire out.

* (handler-case (unwind-protect :camp-packed
                  (error "The bucket leaks.")
                  (format t "Fire out.~%"))
    (error (condition)
      (format nil "Handled: ~A" condition)))
"Handled: The bucket leaks."
```

The fire went out every time you called `with-campfire`: when its action finished normally, when it left early with `return-from`, and when it signalled an error.  `unwind-protect` returns the value of the protected form, not of the cleanup forms, which is why the first call returns `:MORNING`.

It doesn't *handle* anything, though.  In the fourth call, nobody caught the error, so you landed in the debugger as usual.  Watch closely when you try it: the fire is still burning while you're in the debugger, because your program hasn't been unwound yet.  It's put out when you choose `ABORT`.

The last form is the counterexample.  The cleanup forms aren't protected from each other.  When the first one signals an error, the ones after it are skipped, and the fire is left burning.  Keep your cleanup forms short and simple, and if one of them can fail, put it last, or give it an `unwind-protect` of its own.

You've been relying on this for a long time without knowing it.  `with-open-file`, from Exercise 1.2.16, promises to close your file for you, whatever happens while it's open, and implementations typically keep that promise with `unwind-protect`.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-07-asking-conditions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-09-handler-bind/">Next &raquo;</a><li>
</ul>
