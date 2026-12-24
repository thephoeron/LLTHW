<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-02-00-imperative/">Imperative Programming</a></li>
  <li class="active">Commands and State</li>
</ol>

## Exercise 2.2.1

# Commands and State


An imperative program is a sequence of commands, and each command changes something: the value of a variable, the contents of a list, a line on the screen.  The collection of everything that can change is the program's *state*, and running the program means moving the state from one configuration to the next, one command at a time.

You've been giving commands since Chapter 1.1: `setf` assigns a value to a variable, and `format` with `t` writes to the screen.  `progn` makes one command out of several, run in order, and returns the value of the last.  A function that does its work by changing state, rather than by returning a value, is often called a *procedure*, a word that comes from the imperative languages of the 1950s and 60s.

Here is the ledger that Mike, the computer that keeps the Lunar Authority's accounts in Heinlein's novel, might keep for a small account: one variable for the balance, and two procedures that change it.

### In the REPL

```lisp
(defvar *balance* 0
  "The account's balance, in Hong Kong Luna dollars.")

(defun deposit (amount)
  "Add AMOUNT to *BALANCE*, and return the new balance."
  (setf *balance* (+ *balance* amount)))

(defun withdraw (amount)
  "Take AMOUNT from *BALANCE*, and return the new balance."
  (setf *balance* (- *balance* amount)))

(deposit 100)

(deposit 100)

(withdraw 30)

(progn
  (deposit 50)
  (withdraw 20)
  (format t "~&Balance: ~D~%" *balance*)
  *balance*)

*balance*
```

### What You Should See

```lisp
* (defvar *balance* 0
    "The account's balance, in Hong Kong Luna dollars.")
*BALANCE*

* (defun deposit (amount)
    "Add AMOUNT to *BALANCE*, and return the new balance."
    (setf *balance* (+ *balance* amount)))
DEPOSIT

* (defun withdraw (amount)
    "Take AMOUNT from *BALANCE*, and return the new balance."
    (setf *balance* (- *balance* amount)))
WITHDRAW

* (deposit 100)
100

* (deposit 100)
200

* (withdraw 30)
170

* (progn
    (deposit 50)
    (withdraw 20)
    (format t "~&Balance: ~D~%" *balance*)
    *balance*)
Balance: 200
200

* *balance*
200
```

`deposit` gives two different answers to the same argument, because its answer depends on the state it found, and each call leaves the state different for the next one.  That's the defining property of a procedure, and the first thing to notice about imperative code: you can't tell what a call will do by looking at the call.  You need to know everything that has happened before it.

The `progn` runs its four commands in order: two changes, a line printed, and the balance as its value.  The order is the whole meaning of the program.  Swap the deposit and the withdrawal and the result is the same, because addition and subtraction commute, but put the `format` first and it prints the old balance.  In an imperative frame, the order of commands is part of what you have to get right, and part of what you have to read when you look for a bug.

`*balance*` keeps every change, and it'll still be 200 when you come back to it in an hour.  That's the power of state, and its price.  The rest of this chapter looks at the tools Common Lisp gives you for changing it, and then at a frame in which changing it is the whole idea.

<ul class="pager">
  <li class="previous"><a href="/book/2-02-00-imperative/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-02-02-places/">Next &raquo;</a><li>
</ul>
