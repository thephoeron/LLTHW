<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-10-00-closures/">Closures</a></li>
  <li class="active">Closures and Objects</li>
</ol>

## Exercise 1.10.11

# Closures and Objects

A closure is a function with private state, and an object is state with operations, so it shouldn't surprise you that each can do the other's job.  A common way to make an object from a closure is *message passing*: the closure takes a message, usually a keyword, as its first argument, and does something different for each one.  This exercise uses `case`, which compares a value against a list of keys and runs the clause that matches, with `t` catching everything else; you'll learn it properly in Chapter 1.15.

### In the REPL

```lisp
(defun make-ship (name)
  (let ((fuel 100))
    (lambda (message &optional amount)
      (case message
        (:name name)
        (:fuel fuel)
        (:burn (decf fuel amount))
        (:refuel (setf fuel 100))
        (t (error "The ~A doesn't understand ~S." name message))))))

(defparameter *rock* (make-ship "Rolling Stone"))

(funcall *rock* :name)

(funcall *rock* :burn 30)

(funcall *rock* :fuel)

(funcall *rock* :refuel)

(funcall *rock* :dance)
```

### What You Should See

```lisp
* (defun make-ship (name)
    (let ((fuel 100))
      (lambda (message &optional amount)
        (case message
          (:name name)
          (:fuel fuel)
          (:burn (decf fuel amount))
          (:refuel (setf fuel 100))
          (t (error "The ~A doesn't understand ~S." name message))))))
MAKE-SHIP

* (defparameter *rock* (make-ship "Rolling Stone"))
*ROCK*

* (funcall *rock* :name)
"Rolling Stone"

* (funcall *rock* :burn 30)
70

* (funcall *rock* :fuel)
70

* (funcall *rock* :refuel)
100

* (funcall *rock* :dance)
;; Error (SIMPLE-ERROR): The Rolling Stone doesn't understand :DANCE.
```

`make-ship` binds `name` and `fuel` and returns a single closure that understands four messages.  `*rock*` is the *Rolling Stone*: ask it its name or its fuel, tell it to burn some fuel or to refuel, and it answers from its own private bindings.  A message it doesn't understand falls through to the `t` clause and signals an error.

This is a real object in the ways that matter most: it has state that only its operations can reach, and an interface of messages.  What it lacks is everything else an object system gives you: classes that describe many objects at once, inheritance, and a way to add operations without rewriting the closure.  The funcallable instances of Exercise 1.9.16 come at the same idea from the other side, as objects that are also functions, and the Object System in Chapter 2.3 provides the rest.

<ul class="pager">
  <li class="previous"><a href="/book/1-10-10-defun-closures/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-10-12-partial-application/">Next &raquo;</a><li>
</ul>
