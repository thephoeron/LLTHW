<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-04-00-pure-functional/">Pure Functional Programming</a></li>
  <li class="active">Threading State by Hand</li>
</ol>

## Extra Credit Exercise 2.4.21

# Threading State by Hand


Some computations need state: a random number generator, a counter, a position in some input.  The pure frame can't change a variable, so it passes the state along instead.  Each step takes the current state as an argument and returns its result *and* the new state, and the next step takes that new state.  Nothing is changed; each state is a new value, and old ones can be kept and reused, as with the persistent structures in this chapter.

Here's a random number generator written that way, a *linear congruential generator*, which computes each state from the last by multiplying, adding and taking a remainder.  The constants are the ones Donald Knuth chose for MMIX, his model computer, with arithmetic modulo 2 to the 64th.

### In the REPL

```lisp
(defun next-random (state)
  "Return a number from 0 below 100 and the generator's next STATE."
  (let ((new (mod (+ (* state 6364136223846793005) 1442695040888963407)
                  (expt 2 64))))
    (values (mod (ash new -33) 100) new)))

(defun roll-three (state)
  "Return three random numbers from STATE, and the state after them."
  (multiple-value-bind (a state) (next-random state)
    (multiple-value-bind (b state) (next-random state)
      (multiple-value-bind (c state) (next-random state)
        (values (list a b c) state)))))

(roll-three 42)

(roll-three 42)

(multiple-value-bind (first-three state) (roll-three 42)
  (list first-three (roll-three state)))

(defun roll-many (n state)
  "Return N random numbers from STATE, and the state after them."
  (if (zerop n)
      (values '() state)
      (multiple-value-bind (number state) (next-random state)
        (multiple-value-bind (numbers state) (roll-many (1- n) state)
          (values (cons number numbers) state)))))

(roll-many 6 42)
```

### What You Should See

```lisp
* (defun next-random (state)
    "Return a number from 0 below 100 and the generator's next STATE."
    (let ((new (mod (+ (* state 6364136223846793005) 1442695040888963407)
                    (expt 2 64))))
      (values (mod (ash new -33) 100) new)))
NEXT-RANDOM

* (defun roll-three (state)
    "Return three random numbers from STATE, and the state after them."
    (multiple-value-bind (a state) (next-random state)
      (multiple-value-bind (b state) (next-random state)
        (multiple-value-bind (c state) (next-random state)
          (values (list a b c) state)))))
ROLL-THREE

* (roll-three 42)
(34 26 38)
7615522811268512075

* (roll-three 42)
(34 26 38)
7615522811268512075

* (multiple-value-bind (first-three state) (roll-three 42)
    (list first-three (roll-three state)))
((34 26 38) (3 94 56))

* (defun roll-many (n state)
    "Return N random numbers from STATE, and the state after them."
    (if (zerop n)
        (values '() state)
        (multiple-value-bind (number state) (next-random state)
          (multiple-value-bind (numbers state) (roll-many (1- n) state)
            (values (cons number numbers) state)))))
ROLL-MANY

* (roll-many 6 42)
(34 26 38 3 94 56)
483838003013946848
```

`roll-three` gives the same three numbers every time it's given the state 42, which makes it pure, and easy to test: a test that needs "random" data can choose its seed and know what it'll get.  To get new numbers, you pass on the state that came back, and the third form shows the next three after the first three.

The cost is plain in `roll-three`: three nested `multiple-value-bind`s to take each step's result and state apart and pass the state to the next, and `roll-many` has the same plumbing in a recursion.  Every function that uses random numbers has to take a state and return one, and every caller has to pass it along, even when it doesn't care about random numbers itself.  Get one step wrong, by passing an old state twice, and you get the same "random" number twice, with no error.

The plumbing is always the same, though: take a state, do a step, pass the new state on.  Chapter 2.8 captures that pattern once, as a *State monad* made of closures, so that a computation can be written as a sequence of steps and the passing of state is done for it.  It's still pure underneath, as this exercise is, but the code reads like the imperative version from Chapter 2.2.

<ul class="pager">
  <li class="previous"><a href="/book/2-04-20-memoization/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-05-00-clos/">Next &raquo;</a><li>
</ul>
