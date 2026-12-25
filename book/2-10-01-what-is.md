<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-cooperative/">Cooperative Programming</a></li>
  <li class="active">What Is a Coroutine?</li>
</ol>

## Exercise 2.10.1

# What Is a Coroutine?

When one function calls another, the two of them aren't equals: the caller waits, the function runs from its first line to its last, and when it returns, everything it was keeping track of is gone.  Conway's observation was that the two could take turns instead, each of them stopping in the middle to let the other one run, and continuing from the same place when its turn came around again.  An ordinary function, or *subroutine*, is then only a special case, a coroutine that never stops before it's finished.

You *resume* a coroutine to make it run, and it *yields* when it stops, usually with a value for whoever resumed it.  An *asymmetric* coroutine always yields to the code that resumed it, so there's still a caller of a sort, while a *symmetric* one names the coroutine that runs next, and nobody is in charge.  A *stackless* coroutine can only yield from its own code, and a *stackful* one can also yield from inside any function that it calls.  You will have built every one of these by the end of this chapter.

Taking turns like this is what makes a program cooperative, and a coroutine isn't a thread.  A thread can be interrupted between any two steps, which is where the races of Exercise 2.9.3 come from, but a coroutine only ever stops at a `yield`, and only one of them runs at a time.

The nearest thing you already have is a closure that remembers its state, from Exercise 1.10.6.

### In the REPL

```lisp
(defun make-watch-counter ()
  "Return a closure that returns the number of the next watch on each call."
  (let ((watch 0))
    (lambda () (incf watch))))

(defparameter *next-watch* (make-watch-counter))

(list (funcall *next-watch*) (funcall *next-watch*) (funcall *next-watch*))

(defun stand-watch (relativist)
  "Say what RELATIVIST does, from the start of a watch to its end."
  (format t "~&~A takes over the drive.~%" relativist)
  (format t "~&~A hands it on.~%" relativist)
  relativist)

(progn (stand-watch "Solomon") (stand-watch "Hideo"))
```

### What You Should See

```lisp
* (defun make-watch-counter ()
    "Return a closure that returns the number of the next watch on each call."
    (let ((watch 0))
      (lambda () (incf watch))))
MAKE-WATCH-COUNTER

* (defparameter *next-watch* (make-watch-counter))
*NEXT-WATCH*

* (list (funcall *next-watch*) (funcall *next-watch*) (funcall *next-watch*))
(1 2 3)

* (defun stand-watch (relativist)
    "Say what RELATIVIST does, from the start of a watch to its end."
    (format t "~&~A takes over the drive.~%" relativist)
    (format t "~&~A hands it on.~%" relativist)
    relativist)
STAND-WATCH

* (progn (stand-watch "Solomon") (stand-watch "Hideo"))
Solomon takes over the drive.
Solomon hands it on.
Hideo takes over the drive.
Hideo hands it on.
"Hideo"
```

The counter remembers `watch` from one call to the next, but not where it was in its code, because there's only one place for it to be: every call starts at the top of the `lambda` and runs to the bottom.  That's enough for a counter, whose steps are all the same.

`stand-watch` has two different steps, and nothing can come between them.  Once you call it for Solomon, he takes over the drive and hands it on before Hideo's call begins, and there is no way for you to stop Solomon's watch in the middle, let Hideo do something, and then go back.  To do that, a function has to remember its place as well as its variables.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-00-cooperative/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-02-state-machine/">Next &raquo;</a><li>
</ul>
