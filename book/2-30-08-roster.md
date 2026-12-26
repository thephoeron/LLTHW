<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-30-00-review/">Term Project: Part Two in Review</a></li>
  <li class="active">Capstone: The Roster</li>
</ol>

## Exercise 2.30.8

# Capstone: The Roster


This is the capstone of Challenge One.  From here to the end of the Challenge, there's no code to copy: only a goal, and the checks your code has to pass.

The goal is a function called `qualified-crew`, in a new file called `roster.lisp` that comes right after `store` in `watch-bill.asd`.  It takes a station, and a keyword argument, `:minimum-rank`, which defaults to `private`, and returns the names of the troopers who can be put at that station:

* each holds the qualification the station needs, by `station-needs`;
* each is of the minimum rank or above, by `rank<=`;
* they're listed highest rank first, and alphabetically by name among those of the same rank;
* a station the ship doesn't have has nobody qualified for it;
* and `*crew*` is left exactly as it was, in its own order, since listing the crew doesn't reorder it.

You have all the tools you need: the types and `rank<=` from Exercise 2.30.3, the crew and its accessors from Exercise 2.30.5, and `station-needs` from Exercise 2.30.6, with `remove-if-not` and `sort`.  Remember that `sort` is destructive, which the last check catches.

The checks go in a file called `checks.lisp`, in the project's directory, which isn't one of the system's components either.  It starts with this chapter's `run-checks`, the same as Chapter 1.30's.  The new file starts with only its `in-package` form, so that the system still loads.

Create `roster.lisp`:

```lisp
(in-package :watch-bill)
```

Add the component `roster` to `watch-bill.asd`, after `store`.

Add to the exports in `package.lisp`:

```lisp
#:qualified-crew
```

Create `checks.lisp`:

```lisp
;;;; checks.lisp --- the checks for the Term Project's capstones

(in-package :watch-bill)

(defun run-checks (checks)
  "Evaluate each check's form and compare its value with the answer expected, using EQUAL.  Return the checks that failed, or NIL."
  (loop for (form . expected) in checks
        for actual = (eval form)
        unless (equal actual expected)
          collect (list form :expected expected :got actual)))

(defparameter *roster-checks*
  '(((qualified-crew 'bridge) . (rasczak carmen rico))
    ((qualified-crew 'engines) . (jelal ace shujumi flores))
    ((qualified-crew 'bridge :minimum-rank 'corporal) . (rasczak carmen))
    ((qualified-crew 'engines :minimum-rank 'sergeant) . (jelal))
    ((qualified-crew 'galley) . nil)
    ((let ((*stations* '((armory :gunner))))
       (qualified-crew 'armory))
     . (rasczak jelal rico))
    ((progn (setf (rank-of (find-crew 'flores)) 'corporal)
            (prog1 (qualified-crew 'engines)
              (setf (rank-of (find-crew 'flores)) 'private)))
     . (jelal ace flores shujumi))
    ((progn (qualified-crew 'engines)
            (mapcar #'name *crew*))
     . (rasczak jelal carmen ace shujumi rico flores))))
```

### In the REPL

```lisp
(ql:quickload "watch-bill" :silent t)

(in-package :watch-bill)

(load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))

(load (asdf:system-relative-pathname "watch-bill" "checks.lisp"))

(run-checks *roster-checks*)

(qualified-crew 'bridge :minimum-rank 'lance-corporal)
```

### What You Should See

Before you've written `qualified-crew`, the checks stop at the first one:

```lisp
* (ql:quickload "watch-bill" :silent t)
("watch-bill")

* (in-package :watch-bill)
#<PACKAGE "WATCH-BILL">

* (load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))
T

* (load (asdf:system-relative-pathname "watch-bill" "checks.lisp"))
T

* (run-checks *roster-checks*)
;; Error (UNDEFINED-FUNCTION): The function WATCH-BILL:QUALIFIED-CREW is undefined.

* (qualified-crew 'bridge :minimum-rank 'lance-corporal)
;; Error (UNDEFINED-FUNCTION): The function WATCH-BILL:QUALIFIED-CREW is undefined.
```

When your `qualified-crew` is finished, in a fresh Lisp session, you should see this:

```lisp
* (ql:quickload "watch-bill" :silent t)
("watch-bill")

* (in-package :watch-bill)
#<PACKAGE "WATCH-BILL">

* (load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))
T

* (load (asdf:system-relative-pathname "watch-bill" "checks.lisp"))
T

* (run-checks *roster-checks*)
NIL

* (qualified-crew 'bridge :minimum-rank 'lance-corporal)
(RASCZAK CARMEN)
```

`NIL` means every check passed, and the last form lists the pilots of lance corporal or above.  If yours doesn't match, read each failing check's `:expected` and `:got`.  The usual mistakes are sorting by rank the wrong way round, comparing names as symbols rather than as strings, forgetting the tie-break by name, which the check that promotes Flores catches, and sorting `*crew*` itself, which the last check catches: `sort` is allowed to rearrange the list it's given, and `remove-if-not` may return its argument, or share its tail, so copy before you sort.

### Your Own Schedule

Write a capstone of your own for your schedule's roster: describe the goal in a sentence or two, write at least five checks for it, including one that would catch a mistake you think you're likely to make, and then write the function until `run-checks` returns `NIL`.

<ul class="pager">
  <li class="previous"><a href="/book/2-30-07-saving/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-30-09-datalog/">Next &raquo;</a><li>
</ul>
