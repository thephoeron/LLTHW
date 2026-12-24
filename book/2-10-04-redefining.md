<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-interactive/">Interactive Programming</a></li>
  <li class="active">Redefining a Running Function</li>
</ol>

## Exercise 2.10.4

# Redefining a Running Function


The catapult throws every load at 2.4 km/s, which Prof says is wasteful for light loads and too slow for heavy ones.  The fix is a new `launch-speed`, and the catapult doesn't need to stop for it: its thread calls `launch`, which calls `launch-speed` by name each time, so the next load after the redefinition gets the new speed.

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(load "catapult.lisp")

(defparameter *catapult* (start-catapult))

(ship "wheat" 100)

(sleep 0.2)

(recent 1)

(defun launch-speed (cargo)
  "Return the speed, in km/s, to give CARGO: a little more for heavy loads."
  (if (> (mass cargo) 80) 2.5 2.4))

(ship "wheat" 100)

(ship "rice" 50)

(sleep 0.2)

(recent)

(stop-catapult *catapult*)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (load "catapult.lisp")
T

* (defparameter *catapult* (start-catapult))
*CATAPULT*

* (ship "wheat" 100)
"wheat"

* (sleep 0.2)
NIL

* (recent 1)
("wheat: 100 t at 2.4 km/s")

* (defun launch-speed (cargo)
    "Return the speed, in km/s, to give CARGO: a little more for heavy loads."
    (if (> (mass cargo) 80) 2.5 2.4))
LAUNCH-SPEED

* (ship "wheat" 100)
"wheat"

* (ship "rice" 50)
"rice"

* (sleep 0.2)
NIL

* (recent)
("wheat: 100 t at 2.4 km/s" "wheat: 100 t at 2.5 km/s" "rice: 50 t at 2.4 km/s")

* (stop-catapult *catapult*)
:STOPPED
```

The first load of wheat went at the old speed, the second at the new one, and the rice, which is light, at 2.4 km/s, as the new definition says.  The thread never stopped, and nothing else had to be reloaded.

A global function's name refers to its current definition, and a call through the name, which is what an ordinary call like `(launch-speed cargo)` is, looks it up each time it's made, in principle.  The Standard allows a compiler to make calls to functions defined in the same file faster by assuming they won't be redefined, but in practice SBCL and other implementations only do that when you ask, with an `inline` declaration, which Exercise 2.10.13 looks at.  So, in practice, redefining a function changes every later call to it, from every thread.

The redefinition is only in the image, though: `catapult.lisp` still has the old `launch-speed`, and if you loaded it again, the old speed would come back.  Exercise 2.10.18 deals with that.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-03-swank/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-05-old-code/">Next &raquo;</a><li>
</ul>
