<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-cooperative/">Cooperative Programming</a></li>
  <li class="active">What Survives a Yield</li>
</ol>

## Exercise 2.10.15

# What Survives a Yield

You have two kinds of coroutine that you can resume in the same way, but they don't treat the world around them in the same way.  Lexical variables belong to the coroutine in both kinds, and are always there when it's resumed.  What's left are the things that Common Lisp ties to the stack: the bindings of special variables, and the cleanup forms of `unwind-protect`.

Here's a special variable, read by the same code in both kinds of coroutine, with a different binding around each `resume`.

### In the REPL

```lisp
(load "threaded.lisp")

(defvar *on-watch* :solomon)

(let ((compiled (coroutine ()
                  (loop (yield *on-watch*))))
      (threaded (threaded-coroutine (lambda (value)
                                      (declare (ignore value))
                                      (loop (yield *on-watch*))))))
  (prog1 (list (list (resume compiled) (resume threaded))
               (let ((*on-watch* :hideo))
                 (list (resume compiled) (resume threaded))))
    (close-coroutine threaded)))

(let ((own-binding (threaded-coroutine
                    (lambda (value)
                      (declare (ignore value))
                      (let ((*on-watch* :london))
                        (yield *on-watch*)
                        *on-watch*)))))
  (list (resume own-binding) *on-watch* (resume own-binding)))

(defun drive-watch ()
  "Return a coroutine that holds the drive open while it yields."
  (threaded-coroutine
   (lambda (value)
     (declare (ignore value))
     (format t "~&Drive on.~%")
     (unwind-protect (progn (yield :first-hour) (yield :second-hour))
       (format t "~&Drive off.~%")))))

(let ((watch (drive-watch)))
  (list (resume watch) (resume watch) (resume watch) watch))

(let ((watch (drive-watch)))
  (list (resume watch) (close-coroutine watch)))

(defun fuel-used (in)
  "Return a coroutine that yields the numbers in the stream IN, one at a time."
  (coroutine ()
    (loop
      (let ((number (read in nil)))
        (unless number (return))
        (yield number)))))

(with-input-from-string (in "120 35 7")
  (reduce #'+ (collect-values (fuel-used in))))
```

### What You Should See

```lisp
* (load "threaded.lisp")
T

* (defvar *on-watch* :solomon)
*ON-WATCH*

* (let ((compiled (coroutine ()
                    (loop (yield *on-watch*))))
        (threaded (threaded-coroutine (lambda (value)
                                        (declare (ignore value))
                                        (loop (yield *on-watch*))))))
    (prog1 (list (list (resume compiled) (resume threaded))
                 (let ((*on-watch* :hideo))
                   (list (resume compiled) (resume threaded))))
      (close-coroutine threaded)))
((:SOLOMON :SOLOMON) (:HIDEO :SOLOMON))

* (let ((own-binding (threaded-coroutine
                      (lambda (value)
                        (declare (ignore value))
                        (let ((*on-watch* :london))
                          (yield *on-watch*)
                          *on-watch*)))))
    (list (resume own-binding) *on-watch* (resume own-binding)))
(:LONDON :SOLOMON :LONDON)

* (defun drive-watch ()
    "Return a coroutine that holds the drive open while it yields."
    (threaded-coroutine
     (lambda (value)
       (declare (ignore value))
       (format t "~&Drive on.~%")
       (unwind-protect (progn (yield :first-hour) (yield :second-hour))
         (format t "~&Drive off.~%")))))
DRIVE-WATCH

* (let ((watch (drive-watch)))
    (list (resume watch) (resume watch) (resume watch) watch))
Drive on.
Drive off.
(:FIRST-HOUR :SECOND-HOUR NIL #<THREADED-COROUTINE DONE>)

* (let ((watch (drive-watch)))
    (list (resume watch) (close-coroutine watch)))
Drive on.
Drive off.
(:FIRST-HOUR #<THREADED-COROUTINE DONE>)

* (defun fuel-used (in)
    "Return a coroutine that yields the numbers in the stream IN, one at a time."
    (coroutine ()
      (loop
        (let ((number (read in nil)))
          (unless number (return))
          (yield number)))))
FUEL-USED

* (with-input-from-string (in "120 35 7")
    (reduce #'+ (collect-values (fuel-used in))))
162
```

The compiled coroutine runs on your thread, as part of the call to `resume`, so it sees whichever binding is in effect when it's resumed: `:solomon` the first time, and `:hideo` the second.  The threaded one runs on a thread of its own, which has never heard of your `let`, as in Exercise 2.9.8, and sees the global value both times.  Neither of these is wrong, but the same body gives you a different answer in each.

A binding that the coroutine makes for itself is the other way around.  On a thread, it stays with the thread, and is still there after the `yield`, without anyone else seeing it.  In a compiled coroutine, it would be undone at the first `yield`, which is why Fermata refuses it.

The drive is switched off once in both of its watches, when the coroutine finishes, or when you close it.  It would never be switched off if you forgot to do either, since a suspended thread doesn't unwind its stack.  In ordinary code, `unwind-protect` makes a promise that doesn't depend on anyone remembering anything, and inside of a coroutine, it can't.

This is the usual cure for that, and for the closed file at the end of Exercise 2.10.9.  `fuel-used` doesn't open anything.  It takes a stream, and the code that opened the stream is the code that resumes the coroutine, so the stream is there for as long as it's needed, and closed exactly when `with-input-from-string` always closes it.  Anything that has to be released belongs outside of the coroutine, in a function that stays on the stack the whole time.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-14-threads/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-16-delegation/">Next &raquo;</a><li>
</ul>
