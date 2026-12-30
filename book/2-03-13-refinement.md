<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-03-00-structured/">Structured Programming</a></li>
  <li class="active">Stepwise Refinement</li>
</ol>

## Exercise 2.3.13

# Stepwise Refinement


Structured programming is also a way of writing programs, not only of reading them.  In 1971, Niklaus Wirth described it in "Program Development by Stepwise Refinement" (*Communications of the ACM* 14(4)): start by writing the whole program as one step, in words; then refine that step into a few smaller ones; then refine each of those, until every step is something the language can do directly.  Each refinement is a sequence, a selection or an iteration of smaller steps, so the program comes out structured because it was built that way.

In Lisp, each step becomes a function, and you write the functions from the top down, before the functions they call exist.  Here's Dora's pre-flight check, refined three levels deep.  The ship is a property list.

Create `preflight.lisp`:

```lisp
;;;; preflight.lisp -- Dora's pre-flight check, refined from the top down

(defun preflight (ship)
  "Return T if SHIP is ready to fly, after reporting on every check."
  (let ((results (list (check-fuel ship) (check-hull ship) (check-crew ship))))
    (every #'identity results)))

(defun check-fuel (ship)
  "Report on SHIP's fuel, and return T if there's enough for a jump."
  (report-check "Fuel" (>= (getf ship :fuel) (fuel-needed ship))))

(defun check-hull (ship)
  "Report on SHIP's hull, and return T if every section holds pressure."
  (report-check "Hull" (every (lambda (pressure) (>= pressure 95))
                        (getf ship :sections))))

(defun check-crew (ship)
  "Report on SHIP's crew, and return T if a pilot is aboard."
  (report-check "Crew" (member :pilot (getf ship :crew))))

(defun fuel-needed (ship)
  "Return the fuel SHIP needs for a jump: ten tonnes per thousand tonnes of mass."
  (ceiling (getf ship :mass) 100))

(defun report-check (check passed)
  "Print the result of CHECK, and return T if it PASSED."
  (format t "~&~A: ~:[failed~;ready~].~%" check passed)
  (and passed t))
```

### In the REPL

```lisp
(load "preflight.lisp")

(preflight '(:fuel 55 :mass 4800 :sections (101 99 98) :crew (:pilot :engineer)))

(preflight '(:fuel 30 :mass 4800 :sections (101 80 98) :crew (:engineer)))

(fuel-needed '(:mass 4800))
```

### What You Should See

```lisp
* (load "preflight.lisp")
T

* (preflight '(:fuel 55 :mass 4800 :sections (101 99 98) :crew (:pilot :engineer)))
Fuel: ready.
Hull: ready.
Crew: ready.
T

* (preflight '(:fuel 30 :mass 4800 :sections (101 80 98) :crew (:engineer)))
Fuel: failed.
Hull: failed.
Crew: failed.
NIL

* (fuel-needed '(:mass 4800))
48
0
```

The file reads in the order it was written.  The first function is the whole program in one line of thought: check three things, and report whether they all passed.  The next three refine each check into a test, and the last two are the details the checks needed.  `preflight` calls functions that weren't defined yet when it was written, which Lisp allows, because a call is resolved when it runs, and when the whole file is loaded, SBCL doesn't warn about them, since they're all defined by the end.  The last function is called `report-check`, not `report`, because in SBCL, `cl-user` uses the package of SBCL's profiler, which already has a function called `report`, and defining it again would break that package's lock.

`preflight` builds the list of results before testing it, so that every check reports even after one has failed, which is what a pre-flight checklist is for.  Written with `and`, it would stop at the first failure, and the second ship's crew would never be checked.  That's a decision made at the top level, in the step that owns it, and none of the lower steps had to know about it.  That's the strength of refining step by step: each decision lives at the level where it makes sense, and you can test each level on its own, as the last form tests `fuel-needed`.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-12-invariants/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-14-bohm-jacopini/">Next &raquo;</a><li>
</ul>
