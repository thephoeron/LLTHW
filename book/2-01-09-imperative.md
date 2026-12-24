<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Imperative Programming</li>
</ol>

## Exercise 2.1.9

# Imperative Programming


This exercise starts a tour of the paradigms that Part Two explores, one exercise each, with a small working example and the chapter where you'll meet it in full.  The first is the oldest: *imperative programming*, where a program is a sequence of commands, and each command changes the state of the machine.  It's how the hardware works, so it's where programming began, and it's still the frame most programmers think in first.

Common Lisp has everything an imperative program needs: variables you can assign with `setf`, places you can change with `incf` and `decf`, and even `tagbody` and `go`, which jump to a label, like the `GOTO` of early languages.  Here is a small stockroom, updated in place, one command at a time.

### In the REPL

```lisp
(defparameter *stock* (list (cons 'flour 10) (cons 'eggs 24) (cons 'milk 6)))

(defun take-stock (item amount)
  "Take AMOUNT of ITEM out of *STOCK*, and return what's left."
  (decf (cdr (assoc item *stock*)) amount))

(take-stock 'eggs 6)

(take-stock 'eggs 6)

*stock*

(let ((day 0))
  (tagbody
   next-day
     (incf day)
     (take-stock 'milk 2)
     (when (plusp (cdr (assoc 'milk *stock*)))
       (go next-day)))
  day)

*stock*
```

### What You Should See

```lisp
* (defparameter *stock* (list (cons 'flour 10) (cons 'eggs 24) (cons 'milk 6)))
*STOCK*

* (defun take-stock (item amount)
    "Take AMOUNT of ITEM out of *STOCK*, and return what's left."
    (decf (cdr (assoc item *stock*)) amount))
TAKE-STOCK

* (take-stock 'eggs 6)
18

* (take-stock 'eggs 6)
12

* *stock*
((FLOUR . 10) (EGGS . 12) (MILK . 6))

* (let ((day 0))
    (tagbody
     next-day
       (incf day)
       (take-stock 'milk 2)
       (when (plusp (cdr (assoc 'milk *stock*)))
         (go next-day)))
    day)
3

* *stock*
((FLOUR . 10) (EGGS . 12) (MILK . 0))
```

Calling `take-stock` twice with the same arguments gives two different answers, because each call changes `*stock*`, and the second call sees what the first one left.  That's the defining feature of the imperative frame: to know what a call will do, you need to know what has happened before it.  The `tagbody` loop makes the order of commands just as explicit: increment the day, take the milk, and jump back to the label while there's any left, which takes three days.

Imperative code is often the most direct way to say what should happen, and the fastest, because it does exactly what the machine does.  Its cost is that every piece of state is something you have to keep in your head while you read.  Chapter 2.2 covers imperative programming in full: assignment and places, the special forms that give you control over the order of evaluation, and what goes wrong when two pieces of code share state they both change.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-08-domain-languages/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-10-structured/">Next &raquo;</a><li>
</ul>
