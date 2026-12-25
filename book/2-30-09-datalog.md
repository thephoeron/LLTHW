<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-30-00-review/">Term Project: Part Two in Review</a></li>
  <li class="active">Rules in Datalog</li>
</ol>

## Exercise 2.30.9

# Rules in Datalog


This is the first exercise of Challenge Two, Reasoning About Duty.  Who can stand a station is a question of rules: a trooper can stand a station if the station needs a skill they're qualified in, if they're senior enough for it, and if they aren't too tired.  Rules like that are logic programming's home ground, and Chapter 2.13's Datalog engine, adopted into the project as `datalog`, answers them.

`crew-facts` writes what's true of the crew now as Datalog facts, lists like `(qualified jelal :engineer)`, `(senior-enough rico bridge)` and `(tired ace)`: Lisp code that writes logic, from the objects of Challenge One.  `*duty-rules*` holds the one rule, with a negated literal, `(not (tired ?person))`, which your engine evaluates after the facts about who's tired are settled, as stratification requires.  `standing-candidates` builds a database from the facts, evaluates the rule, and asks it who can stand a station.  Two parameters shape the facts: `*fatigue-limit*`, the hours on watch after which a trooper is too tired to stand another, and `*minimum-ranks*`, which no station has yet; Challenge Three's standing orders will set both.

The rule's symbols, `can-stand`, `?person` and the rest, are read in the project's package and compared by your engine with `eq`, and its `not` is Common Lisp's own symbol, in both packages, which is how your engine recognizes a negation.

Create `rules.lisp`:

```lisp
(in-package :watch-bill)

(defparameter *fatigue-limit* 8
  "The hours on watch in a day after which a crew member is too tired to stand another.")

(defparameter *minimum-ranks* '()
  "Each station that has a minimum rank, and that rank.")

(defparameter *duty-rules*
  '(((can-stand ?person ?station)
     (needs ?station ?skill) (qualified ?person ?skill) (senior-enough ?person ?station)
     (not (tired ?person))))
  "The Datalog rules that say who can stand which station.")

(defun crew-facts ()
  "Return the Datalog facts about the crew and the stations, as they are now."
  (append (loop for (station skill) in *stations*
                collect (list 'needs station skill))
          (loop for member in *crew*
                append (loop for skill in (qualifications member)
                             collect (list 'qualified (name member) skill))
                append (loop for (station) in *stations*
                             when (rank<= (or (cdr (assoc station *minimum-ranks*)) 'private) (rank-of member))
                               collect (list 'senior-enough (name member) station))
                when (>= (hours member) *fatigue-limit*)
                  collect (list 'tired (name member)))))

(defun duty-database ()
  "Return a Datalog database of the crew's facts, with every conclusion of *DUTY-RULES*."
  (let ((database (datalog:make-database)))
    (dolist (fact (crew-facts))
      (datalog:add-fact fact database))
    (datalog:evaluate *duty-rules* database)))

(defun standing-candidates (station)
  "Return the names of the crew who can stand STATION now, in alphabetical order."
  (mapcar #'second (datalog:query (list 'can-stand '?person station) (duty-database))))
```

Add the component `rules` to `watch-bill.asd`, after `roster`.

Add to the exports in `package.lisp`:

```lisp
#:*fatigue-limit* #:*minimum-ranks* #:crew-facts #:standing-candidates
```

### In the REPL

```lisp
(ql:quickload "watch-bill" :silent t)

(in-package :watch-bill)

(load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))

(length (crew-facts))

(subseq (crew-facts) 0 5)

(standing-candidates 'bridge)

(standing-candidates 'engines)

(setf (hours (find-crew 'carmen)) 8)

(standing-candidates 'bridge)

(let ((*minimum-ranks* '((bridge . corporal))))
  (standing-candidates 'bridge))
```

### What You Should See

```lisp
* (ql:quickload "watch-bill" :silent t)
("watch-bill")

* (in-package :watch-bill)
#<PACKAGE "WATCH-BILL">

* (load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))
T

* (length (crew-facts))
29

* (subseq (crew-facts) 0 5)
((NEEDS BRIDGE :PILOT) (NEEDS ENGINES :ENGINEER) (QUALIFIED RASCZAK :PILOT)
 (QUALIFIED RASCZAK :GUNNER) (SENIOR-ENOUGH RASCZAK BRIDGE))

* (standing-candidates 'bridge)
(CARMEN RASCZAK RICO)

* (standing-candidates 'engines)
(ACE FLORES JELAL SHUJUMI)

* (setf (hours (find-crew 'carmen)) 8)
8

* (standing-candidates 'bridge)
(RASCZAK RICO)

* (let ((*minimum-ranks* '((bridge . corporal))))
    (standing-candidates 'bridge))
(RASCZAK)
```

The crew and the stations come to 29 facts: two about what the stations need, thirteen qualifications, and fourteen statements of who's senior enough for which station, which, with no minimum ranks, is everyone for both.  The pilots can stand the bridge and the engineers the engines, alphabetically, as `query` sorts its answers.  Once Carmen has stood eight hours, the fact `(tired carmen)` is among the facts, and the negation in the rule takes her off the bridge; with a minimum rank of corporal for the bridge as well, only Lieutenant Rasczak is left.

The facts are built fresh for every question, from the crew as they are, so the answers follow every change to a trooper, at a cost Exercise 2.30.18 will measure.

### Your Own Schedule

Write your schedule's rules in Datalog: the facts your people and duties give, and a rule, with at least one negation, for who can take which duty.

<ul class="pager">
  <li class="previous"><a href="/book/2-30-08-roster/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-30-10-one-watch/">Next &raquo;</a><li>
</ul>
