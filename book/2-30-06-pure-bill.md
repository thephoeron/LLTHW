<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-30-00-review/">Term Project: Part Two in Review</a></li>
  <li class="active">A Pure Watch Bill</li>
</ol>

## Exercise 2.30.6

# A Pure Watch Bill


The crew are objects, with state that changes as the day goes on.  The watch bill itself is better as a value: a plan that's made, compared, checked and changed by making a new one, never by altering the old, so that the plan you checked is still the plan you have, as Chapter 2.4 argued.  FSet's maps are that kind of value.  A map from each watch and station, a list like `(first bridge)`, to the name of the trooper who stands it is a watch bill; `fset:with` returns a new map with one more entry, sharing everything else with the old one, and `fset:lookup` reads an entry.  The functions in this file take a bill and return a bill or an answer, and change nothing.

The day has six watches, from the first watch, which starts at 2000, through the middle and morning watches, the forenoon and afternoon watches, to the dog watch, and two stations, each with the qualification it needs.

Create `bill.lisp`:

```lisp
(in-package :watch-bill)

(defparameter *watches* '(first middle morning forenoon afternoon dog)
  "The day's six watches, in order.")

(defparameter *watch-hours* 4
  "The length of a watch, in hours.")

(defparameter *stations* '((bridge :pilot) (engines :engineer))
  "Each station, and the qualification it needs.")

(defun station-needs (station)
  "Return the qualification STATION needs."
  (second (assoc station *stations*)))

(defun empty-bill ()
  "Return a watch bill with nobody on it."
  (fset:empty-map))

(defun assign (bill watch station person)
  "Return a new watch bill like BILL, with PERSON at STATION for WATCH."
  (fset:with bill (list watch station) person))

(defun on-duty (bill watch station)
  "Return who is at STATION for WATCH in BILL, or NIL."
  (values (fset:lookup bill (list watch station))))

(defun bill-list (bill)
  "Return BILL as a list of (watch station person), in the order of the watches and stations."
  (loop for watch in *watches*
        nconc (loop for (station) in *stations*
                    for person = (on-duty bill watch station)
                    when person
                      collect (list watch station person))))

(defun duties (bill person)
  "Return the (watch station) pairs PERSON stands in BILL, in order."
  (loop for (watch station who) in (bill-list bill)
        when (eq who person)
          collect (list watch station)))
```

Add the component `bill` to `watch-bill.asd`, after `crew`.

Add to the exports in `package.lisp`:

```lisp
#:*watch-hours* #:*stations* #:station-needs #:empty-bill #:assign #:on-duty #:bill-list #:duties
```

### In the REPL

```lisp
(ql:quickload "watch-bill" :silent t)

(in-package :watch-bill)

(defparameter *draft* (assign (assign (empty-bill) 'first 'bridge 'carmen) 'first 'engines 'ace))

(bill-list *draft*)

(defparameter *revised* (assign *draft* 'middle 'bridge 'carmen))

(bill-list *revised*)

(bill-list *draft*)

(duties *revised* 'carmen)

(on-duty *revised* 'dog 'bridge)

(fset:size *revised*)
```

### What You Should See

```lisp
* (ql:quickload "watch-bill" :silent t)
("watch-bill")

* (in-package :watch-bill)
#<PACKAGE "WATCH-BILL">

* (defparameter *draft* (assign (assign (empty-bill) 'first 'bridge 'carmen) 'first 'engines 'ace))
*DRAFT*

* (bill-list *draft*)
((FIRST BRIDGE CARMEN) (FIRST ENGINES ACE))

* (defparameter *revised* (assign *draft* 'middle 'bridge 'carmen))
*REVISED*

* (bill-list *revised*)
((FIRST BRIDGE CARMEN) (FIRST ENGINES ACE) (MIDDLE BRIDGE CARMEN))

* (bill-list *draft*)
((FIRST BRIDGE CARMEN) (FIRST ENGINES ACE))

* (duties *revised* 'carmen)
((FIRST BRIDGE) (MIDDLE BRIDGE))

* (on-duty *revised* 'dog 'bridge)
NIL

* (fset:size *revised*)
3
```

The draft has Carmen on the bridge and Ace at the engines for the first watch.  Adding Carmen to the middle watch made a revised bill, and the draft is still exactly what it was: two bills, sharing their common entries, and neither changed by the other.  Carmen's duties in the revised bill are two watches in a row, which the rules of Challenge Two will forbid; nobody is on the bridge for the dog watch yet, and the revised bill has three entries.

Keys are lists, `(first bridge)`, and FSet compares them by their contents, not by identity, so a list typed in later finds the same entry, which a hash table with an `eql` test wouldn't.

### Your Own Schedule

Write your schedule's plan as an immutable value, with functions to make an empty one, add an assignment, look one up, and list it in order, and none that change a plan in place.

<ul class="pager">
  <li class="previous"><a href="/book/2-30-05-crew/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-30-07-saving/">Next &raquo;</a><li>
</ul>
