<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-coroutines/">Coroutines</a></li>
  <li class="active">Continuations with cl-cont</li>
</ol>

## Extra Credit Exercise 2.10.23

# Continuations with cl-cont

The `cl-cont` library, by Slava Akhmechet, turns ordinary code into continuation-passing style with a macro, as this chapter does, but it isn't a language of coroutines.  It gives you the continuation itself.  `cl-cont:let/cc`, inside of code wrapped in `cl-cont:with-call/cc`, binds a variable to a function that stands for the rest of the computation, and then leaves it to you to decide what to do with it.  `cl-cont:defun/cc` defines a function that can do the same, and that other converted code can call.

A `yield` is one of the things that you can make from it: store the continuation, and return a value.

### In the REPL

```lisp
(ql:quickload "cl-cont" :silent t)

(defvar *rest* nil
  "The continuation of the last PAUSE.")

(cl-cont:defun/cc pause (value)
  "Stop with VALUE, and keep the rest of the computation in *REST*."
  (cl-cont:let/cc k
    (setf *rest* k)
    value))

(cl-cont:with-call/cc
  (dolist (deck '(alpha bravo))
    (pause deck))
  :no-more-decks)

(list (funcall *rest* nil) (funcall *rest* nil))

(cl-cont:with-call/cc
  (loop for deck in '(alpha bravo charlie)
        collect (list deck (pause deck))))

(progn (funcall *rest* 100) (funcall *rest* 80) (funcall *rest* 120))

(cl-cont:with-call/cc
  (let ((answer (pause :question)))
    (list :you-said answer)))

(let ((rest *rest*))
  (list (funcall rest :yes) (funcall rest :no)))

(cl-cont:with-call/cc
  (unwind-protect (pause :drive-on)
    (format t "~&Drive off.~%"))
  :watch-over)

(cl-cont:with-call/cc
  (mapc (lambda (deck) (pause deck)) '(alpha bravo))
  :mapc-is-done)
```

### What You Should See

```lisp
* (ql:quickload "cl-cont" :silent t)
("cl-cont")

* (defvar *rest* nil
    "The continuation of the last PAUSE.")
*REST*

* (cl-cont:defun/cc pause (value)
    "Stop with VALUE, and keep the rest of the computation in *REST*."
    (cl-cont:let/cc k
      (setf *rest* k)
      value))
PAUSE

* (cl-cont:with-call/cc
    (dolist (deck '(alpha bravo))
      (pause deck))
    :no-more-decks)
ALPHA

* (list (funcall *rest* nil) (funcall *rest* nil))
(BRAVO :NO-MORE-DECKS)

* (cl-cont:with-call/cc
    (loop for deck in '(alpha bravo charlie)
          collect (list deck (pause deck))))
ALPHA

* (progn (funcall *rest* 100) (funcall *rest* 80) (funcall *rest* 120))
((ALPHA 100) (BRAVO 80) (CHARLIE 120))

* (cl-cont:with-call/cc
    (let ((answer (pause :question)))
      (list :you-said answer)))
:QUESTION

* (let ((rest *rest*))
    (list (funcall rest :yes) (funcall rest :no)))
((:YOU-SAID :YES) (:YOU-SAID :NO))

* (cl-cont:with-call/cc
    (unwind-protect (pause :drive-on)
      (format t "~&Drive off.~%"))
    :watch-over)
Drive off.
:WATCH-OVER

* (cl-cont:with-call/cc
    (mapc (lambda (deck) (pause deck)) '(alpha bravo))
    :mapc-is-done)
:MAPC-IS-DONE
```

`pause` does the job of `yield`, and it's an ordinary function as far as the rest of your code can tell, as long as everything between it and `with-call/cc` has been converted too.  `cl-cont` covers more of the language than the macro in this chapter, by expanding the macros and handling the special operators that are left, and it even manages a `loop` with `collect`.

The fourth and fifth forms do something that no coroutine in this chapter can.  The same continuation is called twice, and the code after the `pause` runs twice, with a different answer each time.  The coroutines you wrote are *one-shot*: each continuation is used once, and replaced by the next one.  A continuation that you can call again lets you go back to a point in a program and try something else from there, which is one way to write the backtracking search of Chapter 2.14.

In the last two forms, there's no error, and no coroutine either.  `cl-cont` doesn't convert `unwind-protect`, or a function that it hasn't been told about, such as `mapc`, and leaves them to run in the normal way.  The drive is switched off right away, before anyone has called the continuation, both decks go by without a stop, and the whole form carries on to its end as though `pause` weren't there.  That's a reasonable choice for a library that aims to cover as much code as it can.  This chapter's macro made the other choice, in Exercise 2.10.9, and you can now see what the refusals were for.

You will come back to continuations in Chapter 2.23, where you write an interpreter that hands them to its programs.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-22-channels/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-00-interactive/">Next &raquo;</a><li>
</ul>
