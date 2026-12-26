<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-02-00-imperative/">Imperative Programming</a></li>
  <li class="active">State Machines</li>
</ol>

## Exercise 2.2.9

# State Machines


A *state machine* is a program whose structure is a set of states and the rules for moving from one to the next.  At each step, the machine is in exactly one state, it looks at its next input, and it moves to whichever state the rules say.  Traffic lights, vending machines, network protocols and the lexers of most compilers are state machines, and they're one of the few places where `go` is the clearest way to write the code: one tag for each state, and a `go` for each transition.

Here's the coin box at the lunch counter that Mike runs.  A lunch costs 25, and the machine takes coins one at a time until they cover the price, then serves the lunch and gives change; if the coins run out first, it gives back what was paid.

### In the REPL

```lisp
(defun lunch-counter (coins &optional (price 25))
  "Take COINS one at a time until they pay for a lunch at PRICE.  Return
the change and the coins that weren't needed."
  (let ((paid 0))
    (tagbody
     waiting
       (when (null coins) (go refund))
       (incf paid (pop coins))
       (if (>= paid price) (go served) (go waiting))
     served
       (format t "~&Lunch served, ~D paid.~%" paid)
       (return-from lunch-counter (values (- paid price) coins))
     refund
       (format t "~&Not enough: ~D of ~D.  Refunded.~%" paid price)
       (return-from lunch-counter (values paid '())))))

(lunch-counter '(10 10 5))

(lunch-counter '(10 10 10 5))

(lunch-counter '(5 5))

(lunch-counter '(25 10) 20)
```

### What You Should See

```lisp
* (defun lunch-counter (coins &optional (price 25))
    "Take COINS one at a time until they pay for a lunch at PRICE.  Return
the change and the coins that weren't needed."
    (let ((paid 0))
      (tagbody
       waiting
         (when (null coins) (go refund))
         (incf paid (pop coins))
         (if (>= paid price) (go served) (go waiting))
       served
         (format t "~&Lunch served, ~D paid.~%" paid)
         (return-from lunch-counter (values (- paid price) coins))
       refund
         (format t "~&Not enough: ~D of ~D.  Refunded.~%" paid price)
         (return-from lunch-counter (values paid '())))))
LUNCH-COUNTER

* (lunch-counter '(10 10 5))
Lunch served, 25 paid.
0
NIL

* (lunch-counter '(10 10 10 5))
Lunch served, 30 paid.
5
(5)

* (lunch-counter '(5 5))
Not enough: 10 of 25.  Refunded.
10
NIL

* (lunch-counter '(25 10) 20)
Lunch served, 25 paid.
5
(10)
```

There are three states, `waiting`, `served` and `refund`, and each transition is a `go`.  `waiting` takes a coin and either jumps to itself, when the lunch isn't paid for yet, or to `served`, when it is; when there are no coins left, it jumps to `refund`.  The two final states return from the function, so they never fall through into each other.

Read the code as a diagram, one tag for each state and one arrow for each `go`, and you have the machine.  That's the point of writing it this way: the structure of the program matches the structure of the problem, and adding a state, say one that asks whether you want tea with that, means adding a tag and the `go`s that lead to it.

The same machine could be a `loop` with a variable that holds the state and a `case` on it, and for a machine that a program builds at run time, that's how you'd have to write it, because `go` can only jump to tags written in the source.  For a machine fixed in the source code, the tags are the states, and nothing else is needed to keep track of which one you're in.

<ul class="pager">
  <li class="previous"><a href="/book/2-02-08-loops/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-02-10-prog/">Next &raquo;</a><li>
</ul>
