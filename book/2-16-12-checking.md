<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-16-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">Checking a Script</li>
</ol>

## Exercise 2.16.12

# Checking a Script


Before the engine builds a world, it should check the whole script, and report every problem at once, in the script's terms.  `script-problems` collects them as strings.  It checks the form of each line: a known kind, a keyword name, a description string, and no name defined twice.  And it checks the references between forms, which no single form can check alone: that every thing is in a place or person the script defines, that every exit leads to a place and goes through a door, if it names one, and that a door's key is an item, and that the game's player is a person.  `check-script` signals one error listing them all.

Scripts written as files are data, checked when they're read.  The chapter's language also lets you write a game in Lisp source, with the `game` macro, which takes the same forms, unquoted, and runs the same checks *at macroexpansion time*, so a game with a broken reference doesn't compile.  Its expansion builds the world from the forms, quoted, as data; and since forms written in source are read in your package, not as keywords, the macro converts every symbol in them to a keyword first.

Add to the end of `script.lisp`:

```lisp
(defparameter *script-kinds* '(:game :place :item :door :person :event :win)
  "The kinds of form a game script may contain.")

(defparameter *thing-kinds* '(:place :item :door :person)
  "The kinds of form in a game script that define things.")

(defun script-problems (forms)
  "Return a list of strings describing what's wrong with the game script FORMS, empty if nothing is."
  (let ((problems '())
        (kinds (make-hash-table)))
    (flet ((problem (control &rest arguments)
             (push (apply #'format nil control arguments) problems)))
      (dolist (form forms)
        (cond ((not (and (consp form) (member (first form) *script-kinds*)))
               (problem "~S isn't a game script form." form))
              ((member (first form) *thing-kinds*)
               (destructuring-bind (kind &optional name description &rest options) form
                 (declare (ignore options))
                 (cond ((not (keywordp name)) (problem "A ~(~A~) form has no name." kind))
                       ((gethash name kinds) (problem "~(~A~) is defined twice." name))
                       (t (setf (gethash name kinds) kind)))
                 (unless (stringp description)
                   (problem "~(~A~) has no description." name))))))
      (dolist (form forms)
        (when (and (consp form) (member (first form) *thing-kinds*))
          (destructuring-bind (kind name description &key in exits key &allow-other-keys) form
            (declare (ignore description))
            (when (and in (not (gethash in kinds)))
              (problem "~(~A~) is in ~(~A~), which isn't defined." name in))
            (when (and (eq kind :door) (not (eq (gethash key kinds) :item)))
              (problem "The key of ~(~A~), ~(~A~), isn't an item." name key))
            (dolist (exit exits)
              (destructuring-bind (direction destination &optional door) exit
                (unless (eq (gethash destination kinds) :place)
                  (problem "The exit ~(~A~) from ~(~A~) leads to ~(~A~), which isn't a place."
                           direction name destination))
                (when (and door (not (eq (gethash door kinds) :door)))
                  (problem "The exit ~(~A~) from ~(~A~) goes through ~(~A~), which isn't a door."
                           direction name door)))))))
      (let ((game (find :game forms :key (lambda (form) (and (consp form) (first form))))))
        (cond ((null game) (problem "There's no game form."))
              ((not (eq (gethash (getf (cddr game) :player) kinds) :person))
               (problem "The player, ~(~A~), isn't a person." (getf (cddr game) :player))))))
    (nreverse problems)))

(defun check-script (forms)
  "Signal an error listing the problems in the game script FORMS, if there are any, and return FORMS if not."
  (let ((problems (script-problems forms)))
    (when problems
      (error "The game script has ~D problem~:P:~{~%  ~A~}" (length problems) problems))
    forms))

(defun keywordize (tree)
  "Return TREE with every symbol in it, except NIL, replaced by the keyword with the same name."
  (cond ((null tree) nil)
        ((symbolp tree) (intern (symbol-name tree) :keyword))
        ((consp tree) (cons (keywordize (car tree)) (keywordize (cdr tree))))
        (t tree)))

(defmacro game (&body forms)
  "Build the world of the game described by FORMS, written in the game script language, and return its title.
Refuse, at macroexpansion time, a game whose script has problems."
  (let ((script (keywordize forms)))
    (check-script script)
    `(build-world ',script)))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "engine.lisp")

(load "script.lisp")

(script-problems (read-script "luna.game"))

(build-world (check-script (read-script "luna.game")))

(check-script '((:game "Broken" :player :hero)
                (:place :hall "A hall." :exits ((:north :garden) (:east :cellar :trapdoor)))
                (:item :lamp "A lamp." :in :attic)
                (:door :cellar "A door." :in :hall :key :lamp)
                (:item :lamp "Another lamp.")
                (:weather :rain)))

(macroexpand-1 '(game
                  (game "Tiny" :player you)
                  (place room "A room." :exits ((north hall)))
                  (person you "You." :in room)))

(game
  (game "Tiny" :player you)
  (place hut "A hut." :exits ())
  (item lamp "A lamp." :in hut)
  (person you "You." :in hut))

(contents (find-thing :hut))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "engine.lisp")
T

* (load "script.lisp")
T

* (script-problems (read-script "luna.game"))
NIL

* (build-world (check-script (read-script "luna.game")))
"The Warrens of Luna"

* (check-script '((:game "Broken" :player :hero)
                  (:place :hall "A hall." :exits ((:north :garden) (:east :cellar :trapdoor)))
                  (:item :lamp "A lamp." :in :attic)
                  (:door :cellar "A door." :in :hall :key :lamp)
                  (:item :lamp "Another lamp.")
                  (:weather :rain)))
;; Error (SIMPLE-ERROR): The game script has 7 problems: lamp is defined twice. (:WEATHER :RAIN) isn't a game script form. The exit north from hall leads to garden, which isn't a place. The exit east from hall leads to cellar, which isn't a place. The exit east from hall goes through trapdoor, which isn't a door. lamp is in attic, which isn't defined. The player, hero, isn't a person.

* (macroexpand-1 '(game
                    (game "Tiny" :player you)
                    (place room "A room." :exits ((north hall)))
                    (person you "You." :in room)))
;; Error (SIMPLE-ERROR): The game script has 1 problem: The exit north from room leads to hall, which isn't a place.

* (game
    (game "Tiny" :player you)
    (place hut "A hut." :exits ())
    (item lamp "A lamp." :in hut)
    (person you "You." :in hut))
"Tiny"

* (contents (find-thing :hut))
(#<ITEM LAMP> #<PLAYER YOU>)
```

The Luna script has no problems, and builds as before.  The broken script has seven, all reported at once, each in the script's own words, from the lamp defined twice to a player who isn't a person, including an exit that leads to `cellar`, which is a door, not a place; and none of them would have been caught by `build-world`'s `destructuring-bind`.  The `game` form with an exit to a place that doesn't exist was refused while the macro expanded, and the correct one built its world, with its symbols turned into keywords, which `find-thing` found.

Writing the checks once, in `script-problems`, and calling them from both `check-script` and the `game` macro, means a game gets the same checks whether it's written as a script or in Lisp source; the only difference is when they run.  That's the pattern of every language in Part Two, applied to the engine's own language.

### Your Own Game

Run `script-problems` on your script, and fix whatever it finds.  Then break the script on purpose, with an exit to a place that doesn't exist and a thing in a place that isn't defined, and check that both are reported; put it right again afterwards.

<ul class="pager">
  <li class="previous"><a href="/book/2-16-11-loading/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-13-puzzles/">Next &raquo;</a><li>
</ul>
