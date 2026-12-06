<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-12-00-text-adventure/">A Simple Text Adventure</a></li>
  <li class="active">Looking and Examining</li>
</ol>

## Exercise 1.12.6

# Looking and Examining

A place is more interesting with things in it.  Each item gets a description in `*items*`, which never changes, and a place in `*item-places*`, which changes whenever the player picks an item up or puts it down; an item the player is carrying is at the place `:player`.  `look` describes the player's location and lists the items there, and `examine` describes an item.  Add the two variables to the Variables section, the new functions to the end of The World, and replace `do-command`.

### In the File

```lisp
;;; Variables

(defparameter *items*
  '(("medkit" . "A sealed field medkit, enough to patch up one trooper.")
    ("flare" . "A signal flare.  Fired into an open sky, it tells the shuttle
where to land.")
    ("rifle" . "Your rifle.  It's charged, and it's loud.")))

(defparameter *item-places*
  (list (cons "medkit" :landing-zone)
        (cons "flare" :canyon)
        (cons "rifle" :player)))

;;; The World

(defun items-at (place)
  (let ((found '()))
    (dolist (entry *item-places*)
      (when (eq (cdr entry) place)
        (push (car entry) found)))
    (reverse found)))

(defun examine (thing)
  (let ((place (cdr (assoc thing *item-places* :test #'string-equal))))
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
    (if (string-equal verb "go")
        (go-direction (second words))
        (if (string-equal verb "status")
            (status)
            (if (string-equal verb "look")
                (look)
                (if (string-equal verb "examine")
                    (examine (second words))
                    (say "I don't know how to ~{~A~^ ~}.~%" words)))))))
```

### What You Should See

```lisp
* (load "drop.lisp")
T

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
```

`*items*` is quoted, like `*locations*`, because it never changes.  `*item-places*`, though, is built with `list` and `cons`, because the game will change it: modifying a quoted list is undefined behaviour, but a list made by `list` and `cons` is yours to change.  The rifle starts out at `:player`, so the player begins with it.

`items-at` collects the items at a place by walking through `*item-places*` with `dolist`, pushing the name of each item that's there, and reversing the result so that the items come out in their original order.  `look` uses it to add a line to the location's description, but only when there are items to list.  `examine` finds where an item is, and describes it only if it's in the player's location or carried by the player.  The flare is in the canyon, so it can't be examined from the landing zone; but after walking east, `look` shows it.

`do-command` now has four nested `if` forms, and the actual work of each command is lost among them.  Every new command makes the chain longer and deeper, and every command has to pick its own arguments out of `words`.  That repetition is exactly what macros are for.

### Your Own Game

Put a few items in your own world, each with a description and a starting place, and give your player something to begin with.  Walk around with your `look` and `examine` until every description reads well.

<ul class="pager">
  <li class="previous"><a href="/book/1-12-05-movement/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-12-07-command-macro/">Next &raquo;</a><li>
</ul>
