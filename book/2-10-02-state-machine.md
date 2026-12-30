<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-cooperative/">Cooperative Programming</a></li>
  <li class="active">A State Machine by Hand</li>
</ol>

## Exercise 2.10.2

# A State Machine by Hand

The simplest way for a closure to remember its place is to keep it in a variable.  You divide the work into numbered steps, store the number of the step to run next, and choose the step with `case` on every call.  A function organized like this is a *state machine*, and compilers for languages with coroutines often turn them into exactly that.

Here's the launch of the *Sheffield*, the starship in *Variable Star*, in three steps, and then in a version that counts down from any number.

### In the REPL

```lisp
(defun make-launch ()
  "Return a closure that carries out the next step of the launch on each call."
  (let ((next-step 0))
    (lambda ()
      (case next-step
        (0 (setf next-step 1) :seal-the-locks)
        (1 (setf next-step 2) :start-the-drive)
        (2 (setf next-step 3) :liftoff)
        (t :already-gone)))))

(let ((launch (make-launch)))
  (loop repeat 4 collect (funcall launch)))

(defun make-countdown (n)
  "Return a closure that seals the locks, counts down from N, and lifts off."
  (let ((next-step :seal))
    (lambda ()
      (ecase next-step
        (:seal (setf next-step (if (plusp n) :count :liftoff))
         :seal-the-locks)
        (:count (prog1 n
                  (decf n)
                  (when (zerop n) (setf next-step :liftoff))))
        (:liftoff (setf next-step :gone)
         :liftoff)
        (:gone :already-gone)))))

(let ((countdown (make-countdown 3)))
  (loop repeat 6 collect (funcall countdown)))

(let ((countdown (make-countdown 0)))
  (loop repeat 3 collect (funcall countdown)))
```

### What You Should See

```lisp
* (defun make-launch ()
    "Return a closure that carries out the next step of the launch on each call."
    (let ((next-step 0))
      (lambda ()
        (case next-step
          (0 (setf next-step 1) :seal-the-locks)
          (1 (setf next-step 2) :start-the-drive)
          (2 (setf next-step 3) :liftoff)
          (t :already-gone)))))
MAKE-LAUNCH

* (let ((launch (make-launch)))
    (loop repeat 4 collect (funcall launch)))
(:SEAL-THE-LOCKS :START-THE-DRIVE :LIFTOFF :ALREADY-GONE)

* (defun make-countdown (n)
    "Return a closure that seals the locks, counts down from N, and lifts off."
    (let ((next-step :seal))
      (lambda ()
        (ecase next-step
          (:seal (setf next-step (if (plusp n) :count :liftoff))
           :seal-the-locks)
          (:count (prog1 n
                    (decf n)
                    (when (zerop n) (setf next-step :liftoff))))
          (:liftoff (setf next-step :gone)
           :liftoff)
          (:gone :already-gone)))))
MAKE-COUNTDOWN

* (let ((countdown (make-countdown 3)))
    (loop repeat 6 collect (funcall countdown)))
(:SEAL-THE-LOCKS 3 2 1 :LIFTOFF :ALREADY-GONE)

* (let ((countdown (make-countdown 0)))
    (loop repeat 3 collect (funcall countdown)))
(:SEAL-THE-LOCKS :LIFTOFF :ALREADY-GONE)
```

`make-launch` works, and it's still easy to read.  Between any two calls, you can do whatever else you like, and the launch waits at the step it had reached.

`make-countdown` does what three lines of ordinary Lisp would do: seal the locks, a `dotimes` for the count, and lift off.  To make it stop inside the loop, though, you have to take the loop apart: its test appears twice, once on the way in and once at the end of each turn, its variable has moved out to the surrounding `let`, and every branch has to say which step comes next.  Forget one of them, and the machine gets stuck, or skips a step.  Nothing about the countdown itself is difficult, only the bookkeeping, and bookkeeping is a job for a macro.  Before you can write one, you need a more regular way to say what comes next than a set of names you invent for each function.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-01-what-is/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-03-continuations/">Next &raquo;</a><li>
</ul>
