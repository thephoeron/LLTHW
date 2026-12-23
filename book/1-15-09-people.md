<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-15-00-text-adventure/">A Simple Text Adventure</a></li>
  <li class="active">Non-Player Characters</li>
</ol>

## Exercise 1.15.9

# Non-Player Characters

*Non-player characters*, or NPCs, are the other people in the game.  Each one needs some private state---where they are, and what they'll say next---which makes them a perfect fit for the closures of Chapter 1.10.  `make-person` returns a closure that understands messages, like the ship in Exercise 1.10.11.  Add a new section, People, just after Input and Output, for the people and the functions that find them; add `talk` to the end of Commands; and replace `look` and the medkit's use.

### In the File

```lisp
;;; People

(defun make-person (name place lines)
  (lambda (message &optional argument)
    (case message
      (:name name)
      (:place place)
      (:move (setf place argument))
      (:lines (setf lines argument))
      (:talk (let ((line (first lines)))
               (when (rest lines)
                 (setf lines (rest lines)))
               line)))))

(defparameter *people*
  (list (make-person "Okafor" :landing-zone
                     '("Lind's beacon went quiet near a tunnel, east of here."
                       "Bugs come at you fast.  Keep your rifle handy, and fire first."
                       "Go on, trooper.  I'll hold the landing zone."))
        (make-person "Lind" :chamber
                     '("You came.  My leg's torn up... tell me you brought a medkit."))))

(defun find-person (name)
  (dolist (person *people*)
    (when (string-equal (funcall person :name) name)
      (return person))))

(defun people-at (place)
  (let ((found '()))
    (dolist (person *people*)
      (when (eq (funcall person :place) place)
        (push (funcall person :name) found)))
    (reverse found)))

;;; The World

(defun look ()
  (let ((here (getf *player* :location)))
    (describe-location here)
    (let ((items (items-at here))
          (people (people-at here))
          (with-you (people-at :player)))
      (when items
        (say "You see: ~{~A~^, ~}.~%" items))
      (when people
        (say "Here: ~{~A~^, ~}.~%" people))
      (when with-you
        (say "With you: ~{~A~^, ~}.~%" with-you)))))

;;; Commands

(define-command talk (name)
  (let ((person (find-person name)))
    (if (and person
             (member (funcall person :place)
                     (list :player (getf *player* :location))))
        (say "~A says, \"~A\"~%" (funcall person :name) (funcall person :talk))
        (say "There's nobody called ~A here.~%" name))))

(add-use "medkit"
         (lambda ()
           (let ((lind (find-person "Lind")))
             (if (eq (funcall lind :place) (getf *player* :location))
                 (progn
                   (setf (cdr (assoc "medkit" *item-places* :test #'string-equal))
                         :used)
                   (funcall lind :move :player)
                   (funcall lind :lines
                            '("Thanks.  Now get us out of here."
                              "The ridge, north of the landing zone.  Fire the flare there."))
                   (say "You seal Lind's wound.  She gets to her feet, leaning on you.~%"))
                 (say "You aren't hurt badly enough to waste it.  Save it for Lind.~%")))))
```

### What You Should See

```lisp
* (load "drop.lisp")
T

* (do-command '("look"))

== Landing Zone ==
A scorched crater, still smoking where your drop capsule came
down.  Sergeant Okafor's capsule lies split open beside yours.
Exits: north, east.
You see: medkit.
Here: Okafor.
NIL

* (do-command '("talk" "okafor"))
Okafor says, "Lind's beacon went quiet near a tunnel, east of here."
NIL

* (do-command '("talk" "okafor"))
Okafor says, "Bugs come at you fast.  Keep your rifle handy, and fire first."
NIL

* (do-command '("talk" "okafor"))
Okafor says, "Go on, trooper.  I'll hold the landing zone."
NIL

* (do-command '("talk" "okafor"))
Okafor says, "Go on, trooper.  I'll hold the landing zone."
NIL

* (do-command '("talk" "lind"))
There's nobody called lind here.
NIL

* (do-command '("take" "medkit"))
You take the medkit.
NIL

* (setf (getf *player* :location) :chamber)
:CHAMBER

* (do-command '("talk" "lind"))
Lind says, "You came.  My leg's torn up... tell me you brought a medkit."
NIL

* (do-command '("use" "medkit"))
You seal Lind's wound.  She gets to her feet, leaning on you.
NIL

* (do-command '("look"))

== Hive Chamber ==
A vaulted chamber walled with waxy cells.  The floor is
scored where something heavy was dragged in.
Exits: west.
With you: Lind.
NIL

* (do-command '("talk" "lind"))
Lind says, "Thanks.  Now get us out of here."
NIL
```

`make-person` closes over its three parameters: a name, a place and a list of lines.  The closure answers five messages with `case`, which Exercise 1.10.11 introduced and Chapter 1.13 covered properly.  Each `:talk` returns the first line and moves on to the next, except that the last line stays, so Okafor repeats her final words as often as you talk to her.  `:move` and `:lines` change the closure's private bindings, and nothing else in the game can reach them.

`find-person` returns the person with a given name, using `return` to leave its `dolist` early, and `people-at` lists the names of the people at a place, the same way `items-at` lists items.  The new `look` adds lines for the people at the player's location and the people travelling with the player.  Talking to Lind from the landing zone doesn't work, because she isn't there.

The medkit's new use is where the rescue happens.  If Lind is in the player's location, the medkit is used up, by moving it to the place `:used`, where no one will ever find it; Lind moves to `:player`, so she goes wherever the player goes without any extra code; and she gets new lines to say.  The transcript cheats a little to show it: rather than walking all the way to the hive chamber, it sets the player's location directly with `setf`---a handy trick when you're testing a game at the REPL.

### Your Own Game

Create the characters of your own story with your `make-person`, and give each one at least two lines, so talking to them more than once is worthwhile.  Decide whether any of them should change after something the player does, and how their lines will show it.

<ul class="pager">
  <li class="previous"><a href="/book/1-15-08-items/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-15-10-enemies/">Next &raquo;</a><li>
</ul>
