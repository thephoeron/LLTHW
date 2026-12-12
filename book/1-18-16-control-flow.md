<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Control Flow</li>
</ol>

## Exercise 1.18.16

# Control Flow

Drivers end an iteration when they run out, but you'll often want to end it yourself, or skip part of the body.  `while` and `until` you know from `loop`.  Iterate adds `leave`, which ends the iteration with a value; `finish`, which ends it and still runs the `finally` code; and `next-iteration`, which skips the rest of the body and goes straight on to the next iteration.  You've already met `terminate`, in Exercise 1.18.5.

### In the REPL

```lisp
(iter (for name in '(mike jill ben duke))
      (while (member name '(mike jill ben)))
      (collect name))

(iter (for name in '(mike jill ben))
      (when (eq name 'jill)
        (leave :found-jill))
      (finally (print :finally-ran)))

(iter (for name in '(mike jill ben))
      (when (eq name 'ben)
        (finish))
      (collect name into seen)
      (finally (print :finally-ran)
               (return seen)))

(iter (for name in '(mike duke jill))
      (when (eq name 'duke)
        (next-iteration))
      (collect name))

(iter (for group in '((mike jill) (ben duke) (anne)))
      (dolist (name group)
        (when (eq name 'duke)
          (return :found-duke)))
      (collect group))

(iter (for group in '((mike jill) (ben duke) (anne)))
      (dolist (name group)
        (when (eq name 'duke)
          (leave :found-duke)))
      (collect group))
```

### What You Should See

```lisp
* (iter (for name in '(mike jill ben duke))
        (while (member name '(mike jill ben)))
        (collect name))
(MIKE JILL BEN)

* (iter (for name in '(mike jill ben))
        (when (eq name 'jill)
          (leave :found-jill))
        (finally (print :finally-ran)))
:FOUND-JILL

* (iter (for name in '(mike jill ben))
        (when (eq name 'ben)
          (finish))
        (collect name into seen)
        (finally (print :finally-ran)
                 (return seen)))

:FINALLY-RAN 
(MIKE JILL)

* (iter (for name in '(mike duke jill))
        (when (eq name 'duke)
          (next-iteration))
        (collect name))
(MIKE JILL)

* (iter (for group in '((mike jill) (ben duke) (anne)))
        (dolist (name group)
          (when (eq name 'duke)
            (return :found-duke)))
        (collect group))
((MIKE JILL) (BEN DUKE) (ANNE))

* (iter (for group in '((mike jill) (ben duke) (anne)))
        (dolist (name group)
          (when (eq name 'duke)
            (leave :found-duke)))
        (collect group))
:FOUND-DUKE
```

`while` ends the iteration as soon as its test is false; `until` is the same with the test turned around.  Like a driver, a `while` takes effect where you put it, so here `DUKE` is never collected: the test fails before the `collect` is reached.  Iterate's manual defines `while` as a test that calls `finish`, which you'll meet in a moment, so the `finally` code still runs after it.

`leave` and `finish` both end the iteration early, but they treat the `finally` code differently, and that's the difference to remember.  `leave` returns its value at once, and `finally` never runs, which is why `:FINALLY-RAN` isn't printed in the second form.  `finish` ends the iteration the same way a driver running out would: the `finally` code runs, and the `iter` returns whatever it would have returned anyway.  In the third form, `finally` prints its message and returns the names seen before `BEN`.

`next-iteration` is Iterate's version of the `continue` statement that many other languages have.  It skips everything after it in the body, but not the rest of the iteration: the drivers step and the iteration goes on, so `DUKE` is skipped and `JILL` is still collected.

You saw in Exercise 1.18.2 that an ordinary `return` also leaves an `iter`, because `iter` wraps its body in a `block` named `NIL`.  So why have `leave`?  The last two forms show the answer.  `return` leaves the *nearest* `block` named `NIL`, and `dolist` makes one of its own, as you learned in Exercise 1.17.6.  In the first of the two forms, `return` only leaves the `dolist`, and the `iter` carries on and collects every group.  `leave` always leaves the `iter` itself, wherever it's written in the body, so the second form stops at Duke.  When you nest one `iter` inside another, you'll want to choose which one to leave, too, and that's the subject of Exercise 1.18.18.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-15-boolean-tests/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-17-code-placement/">Next &raquo;</a><li>
</ul>
