<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">A State Monad Made of Closures</li>
</ol>

## Exercise 2.8.17

# A State Monad Made of Closures


Exercise 2.4.21 threaded a random number generator's state through a computation by hand, and found the plumbing tedious.  A *state monad* is the plumbing, written once.  A *state action* is a function that takes a state and returns a result and a new state, as two values.  `unit` makes an action that returns a value and leaves the state alone; `bind` runs one action and feeds its result to a function that chooses the next action, passing the new state along; `get-state` and `put-state` read and replace the state; and `run-state` runs an action from an initial state.  None of them changes anything: each new state is a new value, as in Chapter 2.4.

Here they are, in a file of their own so that the next exercise can use them too.

Create `state.lisp`:

```lisp
;;;; state.lisp -- a state monad made of closures

(defun unit (value)
  "Return an action that returns VALUE and leaves the state unchanged."
  (lambda (state) (values value state)))

(defun bind (action next)
  "Return an action that runs ACTION, then the action NEXT returns for its result."
  (lambda (state)
    (multiple-value-bind (result new-state) (funcall action state)
      (funcall (funcall next result) new-state))))

(defun get-state ()
  "Return an action whose result is the current state."
  (lambda (state) (values state state)))

(defun put-state (new-state)
  "Return an action that replaces the state with NEW-STATE."
  (lambda (state) (declare (ignore state)) (values nil new-state)))

(defun run-state (action state)
  "Run ACTION from STATE, and return its result and the final state."
  (funcall action state))
```

Then number Baslim's lessons with a counter that's never assigned.

### In the REPL

```lisp
(load "state.lisp")

(defun next-number ()
  "Return an action that returns the counter and increments it."
  (bind (get-state)
        (lambda (n) (bind (put-state (1+ n))
                          (lambda (ignored) (declare (ignore ignored)) (unit n))))))

(defun number-all (items)
  "Return an action that pairs each of ITEMS with the next number from the counter."
  (if (null items)
      (unit '())
      (bind (next-number)
            (lambda (n)
              (bind (number-all (rest items))
                    (lambda (numbered) (unit (cons (list n (first items)) numbered))))))))

(run-state (number-all '("count" "listen" "remember")) 1)

(run-state (number-all '("lie" "survive")) 4)

(ql:quickload "series" :silent t)

(let ((counter (series:generator (series:scan-range :from 1))))
  (mapcar (lambda (item) (list (series:next-in counter) item)) '("count" "listen" "remember")))
```

### What You Should See

```lisp
* (load "state.lisp")
T

* (defun next-number ()
    "Return an action that returns the counter and increments it."
    (bind (get-state)
          (lambda (n) (bind (put-state (1+ n))
                            (lambda (ignored) (declare (ignore ignored)) (unit n))))))
NEXT-NUMBER

* (defun number-all (items)
    "Return an action that pairs each of ITEMS with the next number from the counter."
    (if (null items)
        (unit '())
        (bind (next-number)
              (lambda (n)
                (bind (number-all (rest items))
                      (lambda (numbered) (unit (cons (list n (first items)) numbered))))))))
NUMBER-ALL

* (run-state (number-all '("count" "listen" "remember")) 1)
((1 "count") (2 "listen") (3 "remember"))
4

* (run-state (number-all '("lie" "survive")) 4)
((4 "lie") (5 "survive"))
6

* (ql:quickload "series" :silent t)
("series")

* (let ((counter (series:generator (series:scan-range :from 1))))
    (mapcar (lambda (item) (list (series:next-in counter) item)) '("count" "listen" "remember")))
((1 "count") (2 "listen") (3 "remember"))
```

`number-all` pairs each lesson with a number, 1, 2 and 3, and returns the final state, 4, as its second value, which the second call takes up where the first left off.  Nothing was assigned: the counter was threaded from action to action by `bind`, and each step's state is a new integer.  `run-state` is the only place the state goes in or comes out, which is what makes the whole computation pure from the outside.

The last form does the same job with a Series generator, in two lines, by changing the generator each time `next-in` is called.  It's shorter, and it's imperative: the generator is different after each call, and running the `mapcar` again would start where it stopped, not at 1.

That's the trade between the two.  The state monad keeps purity, and pays for it in plumbing, all those `bind`s and `lambda`s, which languages like Haskell hide with special syntax.  The generator is direct, and pays for it in state that can be seen changing.  The next exercise looks at a way to have something of both.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-16-closures/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-18-st/">Next &raquo;</a><li>
</ul>
