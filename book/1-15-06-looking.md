<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-15-00-text-adventure/">A Simple Text Adventure</a></li>
  <li class="active">Looking and Examining</li>
</ol>

## Exercise 1.15.6

# Looking and Examining

A place is more interesting with things in it.  Each item gets a description in `*items*`, which never changes, and a place in `*item-places*`, which changes whenever the player picks an item up or puts it down; an item the player is carrying is at the place `:player`.  `look` describes the player's location and lists the items there, and `examine` describes an item.  Add the two variables, and the forms that put each item in its place, to the Variables section, the new functions to the end of The World, and replace `do-command`.

### In the File

```lisp
;;; Variables

(defparameter *items*
  '(("medkit" . "A sealed field medkit, enough to patch up one trooper.")
    ("flare" . "A signal flare.  Fired into an open sky, it tells the shuttle
where to land.")
    ("rifle" . "Your rifle.  It's charged, and it's loud.")))

(defparameter *item-places* (make-hash-table :test 'equalp))

(setf (gethash "medkit" *item-places*) :landing-zone)

(setf (gethash "flare" *item-places*) :canyon)

(setf (gethash "rifle" *item-places*) :player)

;;; The World

(defun items-at (place)
  (let ((found '()))
    (maphash (lambda (item item-place)
               (when (eq item-place place)
                 (push item found)))
             *item-places*)
    (sort found #'string<)))

(defun examine (thing)
  (let ((place (gethash thing *item-places*)))
    (if (or (eq place :player)
            (eq place (getf *player* :location)))
        (say "~A~%" (cdr (assoc thing *items* :test #'string-equal)))
        (say "You don't see any ~A here.~%" thing))))

(defun look ()
  (let ((here (getf *player* :location)))
    (describe-location here)
    (let ((items (items-at here)))
      (when items
        (say "You see: ~{~A~^, ~}.~%" items)))))

;;; The Game Loop

(defun do-command (words)
  (let ((verb (first words)))
    (cond ((string-equal verb "go") (go-direction (second words)))
          ((string-equal verb "status") (status))
          ((string-equal verb "look") (look))
          ((string-equal verb "examine") (examine (second words)))
          (t (say "I don't know how to ~{~A~^ ~}.~%" words)))))
```

### What You Should See

```lisp
* (load "drop.lisp")
T

* (in-package :drop)
#<PACKAGE "DROP">

* (look)

== Landing Zone ==
A scorched crater, still smoking where your drop capsule came
down.  Sergeant Okafor's capsule lies split open beside yours.
Exits: north, east.
You see: medkit.
NIL

* (examine "medkit")
A sealed field medkit, enough to patch up one trooper.
NIL

* (examine "flare")
You don't see any flare here.
NIL

* (examine "Rifle")
Your rifle.  It's charged, and it's loud.
NIL

* (go-direction "east")

== Dry Canyon ==
Steep red walls close in on either side.  The ground is
churned with the tracks of many legs.
Exits: west, east.
NIL

* (look)

== Dry Canyon ==
Steep red walls close in on either side.  The ground is
churned with the tracks of many legs.
Exits: west, east.
You see: flare.
NIL

* (do-command '("examine"))
You don't see any NIL here.
NIL
```

`*items*` is a quoted alist, like `*locations*`, because it's short and it never changes.  `*item-places*` is a hash table, because the game will change it and look things up in it on nearly every turn.  Its keys are all strings, and the player might type them in any case, so its test is `equalp`, as in Exercise 1.14.5; that's why `(examine "Rifle")` works.  The rifle starts out at `:player`, so the player begins with it.

`items-at` collects the items at a place by walking through the table with `maphash`, and pushing the name of each item that's there.  A hash table keeps its entries in no particular order, so `items-at` sorts the names before it returns them, as you did in Exercise 1.14.9.  `look` uses it to add a line to the location's description, but only when there are items to list.  `examine` finds where an item is, and describes it only if it's in the player's location or carried by the player.  The flare is in the canyon, so it can't be examined from the landing zone; but after walking east, `look` shows it.

The last form is a counterexample.  With nothing to examine, `(second words)` is `NIL`, and the game cheerfully tells the player about something called `NIL`.  A player should never see that, whatever they type.

You could add a check to `examine`, but then `go` needs one, and so will every other command that expects a word.  `do-command` has a similar problem: every new command needs another clause, and every clause has to pick its own arguments out of `words`.  That repetition is exactly what macros are for.

### Your Own Game

Put a few items in your own world, each with a description and a starting place, and give your player something to begin with.  Walk around with your `look` and `examine` until every description reads well.

<ul class="pager">
  <li class="previous"><a href="/book/1-15-05-movement/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-15-07-command-macro/">Next &raquo;</a><li>
</ul>
