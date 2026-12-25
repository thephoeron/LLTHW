<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-22-00-aspect-oriented/">Aspect-Oriented Programming</a></li>
  <li class="active">An Aspect in Its Own File</li>
</ol>

## Exercise 2.22.4

# An Aspect in Its Own File


An aspect belongs in a file of its own, so that the program's main code can be read without it and the aspect can be loaded, or not, as a unit: a debugging build loads the logging aspect, and a production build doesn't, with no change to the drill.  For that to work, the aspect also needs a way out: a function that removes every method it added, so that it can be switched off in a running image without restarting.

`find-method` finds a method by its generic function, qualifiers and specializers, and `remove-method` takes it away, from Chapter 2.21.  The aspect's file defines its methods, and a function that finds and removes each of them.

Create `logging.lisp`:

```lisp
;;;; logging.lisp --- the logging aspect: every order given to a trooper is logged

(defvar *log* '()
  "Every order given, newest first.")

(defmethod advance :after ((trooper trooper) metres)
  (push (list :advance (name trooper) metres) *log*))

(defmethod take-cover :after ((trooper trooper))
  (push (list :take-cover (name trooper)) *log*))

(defmethod fire :after ((trooper trooper) target)
  (push (list :fire (name trooper) target) *log*))

(defun remove-logging ()
  "Remove the logging aspect's methods, and return how many were removed."
  (loop for (function . specializers) in (list (list #'advance 'trooper t)
                                               (list #'take-cover 'trooper)
                                               (list #'fire 'trooper t))
        for method = (find-method function '(:after) (mapcar #'find-class specializers) nil)
        when method
          count (progn (remove-method function method) t)))
```

### In the REPL

```lisp
(load "drill.lisp")

(load "logging.lisp")

(defparameter *ace* (make-instance 'trooper :name "Ace"))

(advance *ace* 20)

(fire *ace* "the bugs")

(reverse *log*)

(remove-logging)

(fire *ace* "the bugs")

(length *log*)

(remove-logging)
```

### What You Should See

```lisp
* (load "drill.lisp")
T

* (load "logging.lisp")
T

* (defparameter *ace* (make-instance 'trooper :name "Ace"))
*ACE*

* (advance *ace* 20)
"Ace advances 20 metres."

* (fire *ace* "the bugs")
"Ace fires at the bugs."

* (reverse *log*)
((:ADVANCE "Ace" 20) (:FIRE "Ace" "the bugs"))

* (remove-logging)
3

* (fire *ace* "the bugs")
"Ace fires at the bugs."

* (length *log*)
2

* (remove-logging)
0
```

With the aspect loaded, Ace's orders were logged; after `remove-logging` took its three methods away, his next order wasn't, and the log still held only the two from before.  Calling it again removed nothing, since the methods were already gone, and `find-method`, given `nil` as its fourth argument, returns `nil` instead of signalling an error when there's no method to find.

`remove-logging` has to name every method it removes, with its specializers, which repeats what the `defmethod` forms already said: a second list to keep in step with the first, the kind of duplication that goes wrong.  An aspect that recorded its own methods as it added them could remove them without being told, which is what Exercise 2.22.9 does.

<ul class="pager">
  <li class="previous"><a href="/book/2-22-03-around/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-22-05-cl-advice/">Next &raquo;</a><li>
</ul>
