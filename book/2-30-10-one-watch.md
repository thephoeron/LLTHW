<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-30-00-review/">Term Project: Part Two in Review</a></li>
  <li class="active">One Watch by Constraints</li>
</ol>

## Exercise 2.30.10

# One Watch by Constraints


Rules say who *can* stand each station; a watch needs a choice of who *does*, one trooper for each station, all different.  That's a constraint problem, Chapter 2.16's subject, and Screamer, which that chapter used, solves it: each station gets a variable whose domain is its candidates, made with `a-member-ofv`; a constraint says that no two variables are equal, with `notv` and `equalv`, which compare any Lisp values; and `solution`, with `linear-force` trying each variable's values in order, finds values that satisfy them all.

Screamer's constraints can fail as soon as they're stated, when two variables each have only one value left and it's the same one, and a failure outside a nondeterministic context is an error.  So `schedule-watch` states its variables and constraints inside `one-value`, which runs its first form nondeterministically, and returns its second, `nil`, if that fails.  `:exclude` leaves troopers out, the ones who stood the watch before, say, which is how the next exercises will use it.

The project uses Screamer's functions by their package prefix, `screamer:`, without using its package, so its own `defun` is never shadowed.

Create `schedule.lisp`:

```lisp
(in-package :watch-bill)

(defun schedule-watch (&key exclude)
  "Return an alist of each station and a different candidate to stand it, leaving out the crew named in EXCLUDE, or NIL if there's no way to man them all."
  (let ((names (screamer:one-value
                (let ((variables (loop for (station) in *stations*
                                       collect (screamer:a-member-ofv
                                                (set-difference (standing-candidates station) exclude)))))
                  (loop for (a . others) on variables
                        do (dolist (b others)
                             (screamer:assert! (screamer:notv (screamer:equalv a b)))))
                  (screamer:solution variables (screamer:static-ordering #'screamer:linear-force)))
                nil)))
    (and names (mapcar (lambda (station name) (cons (first station) name)) *stations* names))))
```

Add the component `schedule` to `watch-bill.asd`, after `rules`.

Add to the exports in `package.lisp`:

```lisp
#:schedule-watch
```

### In the REPL

```lisp
(ql:quickload "watch-bill" :silent t)

(in-package :watch-bill)

(load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))

(schedule-watch)

(schedule-watch :exclude '(carmen ace))

(let ((*stations* '((bridge :pilot) (engines :engineer) (armory :gunner))))
  (schedule-watch))

(let ((*stations* '((bridge :pilot) (engines :engineer) (armory :gunner))))
  (schedule-watch :exclude '(jelal)))

(schedule-watch :exclude '(carmen rasczak rico))
```

### What You Should See

```lisp
* (ql:quickload "watch-bill" :silent t)
("watch-bill")

* (in-package :watch-bill)
#<PACKAGE "WATCH-BILL">

* (load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))
T

* (schedule-watch)
((BRIDGE . CARMEN) (ENGINES . ACE))

* (schedule-watch :exclude '(carmen ace))
((BRIDGE . RICO) (ENGINES . SHUJUMI))

* (let ((*stations* '((bridge :pilot) (engines :engineer) (armory :gunner))))
    (schedule-watch))
((BRIDGE . CARMEN) (ENGINES . ACE) (ARMORY . JELAL))

* (let ((*stations* '((bridge :pilot) (engines :engineer) (armory :gunner))))
    (schedule-watch :exclude '(jelal)))
((BRIDGE . RICO) (ENGINES . SHUJUMI) (ARMORY . RASCZAK))

* (schedule-watch :exclude '(carmen rasczak rico))
NIL
```

The first candidates alphabetically, Carmen and Ace, stand the first watch.  Leaving them out gave Rico and Shujumi, not Rasczak and Flores, the first of those left alphabetically: `set-difference` doesn't promise to keep its list's order, and the solver tries each domain in the order it's given, so which valid answer comes first depends on it.  With an armory as well, which needs a gunner, the solver put Carmen on the bridge, Ace at the engines and Jelal in the armory.  Without Jelal, it found Rico, Shujumi and Rasczak, three different troopers for three stations, though Rasczak and Rico are both pilots and gunners: the constraint kept the solver from putting one trooper in two places.  With every pilot left out, nobody can stand the bridge, and `schedule-watch` returned `NIL`, rather than an error.

### Your Own Schedule

Write the constraint problem for one slot of your schedule: a variable for each duty, its candidates from your rules, and the constraints your duties need, one person to a duty at least.

<ul class="pager">
  <li class="previous"><a href="/book/2-30-09-datalog/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-30-11-repairs/">Next &raquo;</a><li>
</ul>
