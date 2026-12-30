<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-cooperative/">Cooperative Programming</a></li>
  <li class="active">The Trampoline</li>
</ol>

## Exercise 2.10.8

# The Trampoline

There's a flaw in the `loop` from the last exercise.  At the end of each turn, it calls `turn` again, as a tail call, and if the turn has no `yield` in it, nothing ever returns.  At its default settings, SBCL compiles a tail call into a jump, so you wouldn't notice.  As Exercise 1.11.8 pointed out, though, the Standard doesn't require it, and SBCL itself stops doing it when you ask for the best debugging information, since a jump leaves no trace of the call on the stack for you to look at.

This coroutine looks for the next number divisible by both 1,021 and 4,099, and goes around its loop millions of times before it yields one.

### In the REPL

```lisp
(load "coroutines.lisp")

(defparameter *search*
  '(coroutine ()
    (let ((n 0))
      (loop
        (setq n (1+ n))
        (when (zerop (mod n (* 1021 4099)))
          (yield n))))))

(defun search-with-debug (level)
  "Compile the search with the debug quality LEVEL, and return its first number."
  (let ((make-search (compile nil `(lambda ()
                                     (declare (optimize (debug ,level)))
                                     ,*search*))))
    (handler-case (resume (funcall make-search))
      (storage-condition () :out-of-stack))))

(list (search-with-debug 1) (search-with-debug 3))
```

### What You Should See

```lisp
* (load "coroutines.lisp")
T

* (defparameter *search*
    '(coroutine ()
      (let ((n 0))
        (loop
          (setq n (1+ n))
          (when (zerop (mod n (* 1021 4099)))
            (yield n))))))
*SEARCH*

* (defun search-with-debug (level)
    "Compile the search with the debug quality LEVEL, and return its first number."
    (let ((make-search (compile nil `(lambda ()
                                       (declare (optimize (debug ,level)))
                                       ,*search*))))
      (handler-case (resume (funcall make-search))
        (storage-condition () :out-of-stack))))
SEARCH-WITH-DEBUG

* (list (search-with-debug 1) (search-with-debug 3))
(4185079 :OUT-OF-STACK)
```

With `(debug 1)`, the search finds 4,185,079.  With `(debug 3)`, every turn of the loop leaves a frame on the stack, and the stack runs out long before four million of them.  SBCL also prints a warning about its *control stack guard page* when that happens, which isn't shown here.  Code that only works at some compiler settings, or on some implementations, isn't correct code, so the loop needs a way to go around that doesn't depend on tail calls.

The answer is an old one, called a *trampoline*.  Instead of calling the next turn, a turn returns it, as a closure, and the function that called it calls whatever comes back, again and again, until it gets a value instead.  Each turn has returned before the next one starts, so the stack never gets any deeper.

`resume` is the function to do it.  It can already tell the two cases apart: `suspend` and `finish` both change the coroutine's state, so if it's still `:running` when a call returns, what came back is the next turn.  In `coroutines.lisp`, replace the method for `resume` and the method for `loop`:

```lisp
(defmethod resume ((coroutine coroutine) &optional value)
  "Call the continuation that COROUTINE stored when it stopped, and then every
closure that comes back, until the coroutine stops again."
  (check-suspended coroutine)
  (setf (coroutine-state coroutine) :running)
  (unwind-protect
       (let ((result (funcall (coroutine-continuation coroutine) value)))
         (loop while (eq (coroutine-state coroutine) :running)
               do (setf result (funcall result)))
         result)
    (when (eq (coroutine-state coroutine) :running)
      (setf (coroutine-state coroutine) :done))))

(defmethod convert-form ((operator (eql 'loop)) form k)
  "Convert a simple LOOP into a local function that returns itself, to be called
again by RESUME."
  (let ((turn (gensym "TURN")) (ignored (gensym "IGNORED")))
    (share-continuation
     k (lambda (k)
         (let ((*blocks* (acons nil k *blocks*)))
           `(labels ((,turn ()
                       ,(convert-body (rest form)
                                      `(lambda (,ignored)
                                         (declare (ignore ,ignored))
                                         #',turn))))
              (,turn)))))))
```

### In the REPL

```lisp
(load "coroutines.lisp")

(defparameter *search*
  '(coroutine ()
    (let ((n 0))
      (loop
        (setq n (1+ n))
        (when (zerop (mod n (* 1021 4099)))
          (yield n))))))

(defun search-with-debug (level)
  "Compile the search with the debug quality LEVEL, and return its first number."
  (let ((make-search (compile nil `(lambda ()
                                     (declare (optimize (debug ,level)))
                                     ,*search*))))
    (handler-case (resume (funcall make-search))
      (storage-condition () :out-of-stack))))

(list (search-with-debug 1) (search-with-debug 3))

(let ((giver (coroutine () (yield #'1+) :done)))
  (funcall (resume giver) 41))
```

### What You Should See

```lisp
* (load "coroutines.lisp")
T

* (defparameter *search*
    '(coroutine ()
      (let ((n 0))
        (loop
          (setq n (1+ n))
          (when (zerop (mod n (* 1021 4099)))
            (yield n))))))
*SEARCH*

* (defun search-with-debug (level)
    "Compile the search with the debug quality LEVEL, and return its first number."
    (let ((make-search (compile nil `(lambda ()
                                       (declare (optimize (debug ,level)))
                                       ,*search*))))
      (handler-case (resume (funcall make-search))
        (storage-condition () :out-of-stack))))
SEARCH-WITH-DEBUG

* (list (search-with-debug 1) (search-with-debug 3))
(4185079 4185079)

* (let ((giver (coroutine () (yield #'1+) :done)))
    (funcall (resume giver) 41))
42
```

Both searches find the number now.  The only change in the macro is that a turn ends with `#'turn` where it used to have `(turn)`, and the loop that was hidden in the stack is now the `loop` in `resume`.

The last form checks the case that could have gone wrong.  The coroutine yields a function, and `resume` returns it to you instead of calling it, because by then the state is `:suspended`.  If `resume` had looked at the value, and called anything that was a function, no coroutine could ever yield one.

Trampolines will come up once more in this chapter, in Exercise 2.10.19, where what bounces is a whole coroutine.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-07-branches-loops/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-09-checking/">Next &raquo;</a><li>
</ul>
