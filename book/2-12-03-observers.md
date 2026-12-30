<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-12-00-reactive/">Reactive Programming</a></li>
  <li class="active">Observers</li>
</ol>

## Exercise 2.12.3

# Observers


To have a value announce its changes, give it a list of functions to call when it changes, called *observers*, or *callbacks*, and a way to change it that calls them.  This is the *observer pattern*, and it's how most user-interface toolkits work: a button keeps a list of functions to call when it's pressed, and a text field a list of functions to call when its text changes.

Here, Minerva, the computer that runs Lazarus Long's house, keeps the crew count and the air as observed values, and an observer on each recomputes the days of air left.

### In the REPL

```lisp
(defun make-observed (value)
  "Return a closure that holds VALUE and observers of it: call it with :GET, :SET and a new value, or :OBSERVE and a function."
  (let ((observers '()))
    (lambda (operation &optional argument)
      (ecase operation
        (:get value)
        (:set (setf value argument)
              (dolist (observer observers argument)
                (funcall observer argument)))
        (:observe (push argument observers))))))

(defparameter *air* (make-observed 3000))

(defparameter *crew* (make-observed 4))

(defparameter *air-days* nil
  "How many days the air lasts, kept up to date by observers.")

(defun update-air-days (new-value)
  "Recompute *AIR-DAYS*, ignoring NEW-VALUE, which the observer is given."
  (declare (ignore new-value))
  (setf *air-days* (/ (funcall *air* :get) (* (funcall *crew* :get) 25))))

(funcall *air* :observe #'update-air-days)

(funcall *crew* :observe #'update-air-days)

(update-air-days nil)

(funcall *crew* :set 6)

*air-days*

(funcall *air* :set 2400)

*air-days*
```

### What You Should See

```lisp
* (defun make-observed (value)
    "Return a closure that holds VALUE and observers of it: call it with :GET, :SET and a new value, or :OBSERVE and a function."
    (let ((observers '()))
      (lambda (operation &optional argument)
        (ecase operation
          (:get value)
          (:set (setf value argument)
                (dolist (observer observers argument)
                  (funcall observer argument)))
          (:observe (push argument observers))))))
MAKE-OBSERVED

* (defparameter *air* (make-observed 3000))
*AIR*

* (defparameter *crew* (make-observed 4))
*CREW*

* (defparameter *air-days* nil
    "How many days the air lasts, kept up to date by observers.")
*AIR-DAYS*

* (defun update-air-days (new-value)
    "Recompute *AIR-DAYS*, ignoring NEW-VALUE, which the observer is given."
    (declare (ignore new-value))
    (setf *air-days* (/ (funcall *air* :get) (* (funcall *crew* :get) 25))))
UPDATE-AIR-DAYS

* (funcall *air* :observe #'update-air-days)
(#<FUNCTION UPDATE-AIR-DAYS>)

* (funcall *crew* :observe #'update-air-days)
(#<FUNCTION UPDATE-AIR-DAYS>)

* (update-air-days nil)
30

* (funcall *crew* :set 6)
6

* *air-days*
20

* (funcall *air* :set 2400)
2400

* *air-days*
16
```

Now `*air-days*` is right after every change, and it was recomputed only when something it depends on changed, not on every turn of a loop.  `make-observed` is a closure, from Chapter 1.10, that keeps the value and its observers private, and `ecase` picks the operation.

But look at what you had to write by hand: the list of values that `*air-days*` depends on appears twice, once in `update-air-days`'s formula and again in the two `:observe` calls, and nothing checks that they agree.  Add a reading to the formula and forget to observe it, and `*air-days*` will be wrong, silently, whenever that reading changes.  When observers update values that have observers of their own, the order in which everything runs depends on the order the observers were added, which no one can see from the code.  Programs built from observers alone tend to end in this tangle, which is sometimes called *callback hell*.  The next five exercises replace it with cells, which work out their dependencies themselves.

<ul class="pager">
  <li class="previous"><a href="/book/2-12-02-asking-again/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-12-04-cells/">Next &raquo;</a><li>
</ul>
