<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-22-00-aspect-oriented/">Aspect-Oriented Programming</a></li>
  <li class="active">Cross-Cutting Concerns</li>
</ol>

## Exercise 2.22.1

# Cross-Cutting Concerns


Here's a platoon's drill, written the obvious way.  Each order is a function, and the platoon wants a log of every order given, so each function writes to the log as well as doing its job.  It works, and it has two problems that grow with the program.  The logging *tangles* each function's real work, two lines of drill, with a line that has nothing to do with drill; and it *scatters* the logging concern across every function, so a change to how logging works, a timestamp, a different log, means changing every one of them, and a new order written without the logging line is a silent gap in the record.

A concern like this, which cuts across the program's natural division into functions, is a *cross-cutting concern*.  Logging is the classic example; so are permission checks, timing, caching, transactions and retries.  Aspect-oriented programming is about writing each of them once.

### In the REPL

```lisp
(defvar *log* '()
  "Every order given, newest first.")

(defun advance (trooper metres)
  "Order TROOPER to advance METRES, and return where they are now."
  (push (list :advance trooper metres) *log*)
  (format nil "~A advances ~D metres." trooper metres))

(defun take-cover (trooper)
  "Order TROOPER to take cover."
  (push (list :take-cover trooper) *log*)
  (format nil "~A takes cover." trooper))

(defun fire (trooper target)
  "Order TROOPER to fire at TARGET."
  (format nil "~A fires at ~A." trooper target))

(list (advance "Rico" 50) (take-cover "Ace") (fire "Flores" "the bugs"))

(reverse *log*)
```

### What You Should See

```lisp
* (defvar *log* '()
    "Every order given, newest first.")
*LOG*

* (defun advance (trooper metres)
    "Order TROOPER to advance METRES, and return where they are now."
    (push (list :advance trooper metres) *log*)
    (format nil "~A advances ~D metres." trooper metres))
ADVANCE

* (defun take-cover (trooper)
    "Order TROOPER to take cover."
    (push (list :take-cover trooper) *log*)
    (format nil "~A takes cover." trooper))
TAKE-COVER

* (defun fire (trooper target)
    "Order TROOPER to fire at TARGET."
    (format nil "~A fires at ~A." trooper target))
FIRE

* (list (advance "Rico" 50) (take-cover "Ace") (fire "Flores" "the bugs"))
("Rico advances 50 metres." "Ace takes cover." "Flores fires at the bugs.")

* (reverse *log*)
((:ADVANCE "Rico" 50) (:TAKE-COVER "Ace"))
```

Three orders were given, and two were logged: `fire` was written without the line that logs, and nothing noticed.  The log is only as complete as the discipline of everyone who writes an order, which is exactly the kind of thing a program should take care of itself.

What's wanted is a way to say, once and separately, "log every order", and have it apply to every order, including ones written later.  Doing that needs two things the functions above don't have: a way to add behaviour to a function from outside it, and a way to name the set of functions it should be added to.  The rest of the chapter builds both.

<ul class="pager">
  <li class="previous"><a href="/book/2-22-00-aspect-oriented/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-22-02-advice-methods/">Next &raquo;</a><li>
</ul>
