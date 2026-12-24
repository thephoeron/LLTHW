<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">Auto-Save</li>
</ol>

## Extra Credit Exercise 2.15.24

# Auto-Save


Players forget to save.  An *auto-save* saves the game after every move, but writing a file on every turn would slow the game down, so the saving should happen in the background, in a thread of its own, from Chapter 2.9.  The engine's after-turn hook puts a copy of the game's state on a queue, which is fast, and a saver thread takes states off the queue and writes them; if several are waiting, only the newest matters, so it writes that one and skips the rest.

The state is copied as data, with `game-state`, before it goes on the queue, so the saver never touches the live world, which the game thread goes on changing.

### In the REPL

```lisp
(ql:quickload '("closer-mop" "bordeaux-threads" "lparallel") :silent t)

(load "engine.lisp")

(load "script.lisp")

(defvar *saves* (lparallel.queue:make-queue)
  "Game states waiting to be saved.")

(defvar *saves-written* 0
  "How many times the saver has written the file.")

(defun queue-save ()
  "Put a copy of the game's state on the queue for the saver."
  (lparallel.queue:push-queue (game-state) *saves*))

(defun saver (path)
  "Save the newest state from *SAVES* to PATH, over and over, until :STOP arrives."
  (loop for state = (lparallel.queue:pop-queue *saves*)
        until (eq state :stop)
        do (loop for (next waiting) = (multiple-value-list (lparallel.queue:peek-queue *saves*))
                 while (and waiting (not (eq next :stop)))
                 do (setf state (lparallel.queue:pop-queue *saves*)))
           (with-open-file (out path :direction :output :if-exists :supersede)
             (with-standard-io-syntax (print state out)))
           (incf *saves-written*)))

(build-world (check-script (read-script "luna.game")))

(setf *after-turn* (append *after-turn* '(queue-save)))

(defparameter *saver* (bt:make-thread (lambda () (saver "autosave.game")) :name "saver"))

(with-output-to-string (*standard-output*)
  (play-through '("north" "take pass-card" "south" "use pass-card on pressure-door")))

(lparallel.queue:push-queue :stop *saves*)

(bt:join-thread *saver*)

(<= 1 *saves-written* 4)

(build-world (check-script (read-script "luna.game")))

(load-game "autosave.game")

(list *turn* (location (find-thing :pass-card)) (locked-p (find-thing :pressure-door)))
```

### What You Should See

```lisp
* (ql:quickload '("closer-mop" "bordeaux-threads" "lparallel") :silent t)
("closer-mop" "bordeaux-threads" "lparallel")

* (load "engine.lisp")
T

* (load "script.lisp")
T

* (defvar *saves* (lparallel.queue:make-queue)
    "Game states waiting to be saved.")
*SAVES*

* (defvar *saves-written* 0
    "How many times the saver has written the file.")
*SAVES-WRITTEN*

* (defun queue-save ()
    "Put a copy of the game's state on the queue for the saver."
    (lparallel.queue:push-queue (game-state) *saves*))
QUEUE-SAVE

* (defun saver (path)
    "Save the newest state from *SAVES* to PATH, over and over, until :STOP arrives."
    (loop for state = (lparallel.queue:pop-queue *saves*)
          until (eq state :stop)
          do (loop for (next waiting) = (multiple-value-list (lparallel.queue:peek-queue *saves*))
                   while (and waiting (not (eq next :stop)))
                   do (setf state (lparallel.queue:pop-queue *saves*)))
             (with-open-file (out path :direction :output :if-exists :supersede)
               (with-standard-io-syntax (print state out)))
             (incf *saves-written*)))
SAVER

* (build-world (check-script (read-script "luna.game")))
"The Warrens of Luna"

* (setf *after-turn* (append *after-turn* '(queue-save)))
(RUN-EVENTS NPC-TURNS CHECK-GOAL QUEUE-SAVE)

* (defparameter *saver* (bt:make-thread (lambda () (saver "autosave.game")) :name "saver"))
*SAVER*

* (with-output-to-string (*standard-output*)
    (play-through '("north" "take pass-card" "south" "use pass-card on pressure-door")))
"> north
WORKSHOP
Benches, tools, and a terminal that still talks to the Authority's computer.
You see the pass-card, the terminal.
Exits: south.
Somewhere in the warren, a siren starts and stops.
> take pass-card
Taken.
> south
CORRIDOR
A dim corridor in the warren, rock walls sweating in the cold.
You see the pressure-door.
Exits: north, east, south.
The guard walks in.
> use pass-card on pressure-door
You unlock the pressure-door.
The guard walks south.
"

* (lparallel.queue:push-queue :stop *saves*)

* (bt:join-thread *saver*)
NIL

* (<= 1 *saves-written* 4)
T

* (build-world (check-script (read-script "luna.game")))
"The Warrens of Luna"

* (load-game "autosave.game")
CORRIDOR
A dim corridor in the warren, rock walls sweating in the cold.
You see the pressure-door.
Exits: north, east, south.
4

* (list *turn* (location (find-thing :pass-card)) (locked-p (find-thing :pressure-door)))
(4 :TECHNICIAN NIL)
```

Four turns were played, and each put a state on the queue; the saver wrote between one and four of them, depending on how quickly it ran compared with the game, since it skips states that have been overtaken, which is why the transcript only checks the range.  Loading the auto-save in a fresh world restored the last turn: the card with the technician, and the pressure door unlocked.  The play-through's own output was captured in a string and thrown away, to keep the transcript short.

Skipping stops at a `:stop`, without taking it from the queue, so the newest state before the `:stop` is always written, and the saver ends when it reaches the `:stop` itself.  `peek-queue` returns two values, the item at the front of the queue and whether there was one, which the `loop` destructures with `multiple-value-list`.  Auto-saving into a single file can still lose the last turn if the program is killed while the file is being written; a careful version writes a new file and renames it over the old one, which most file systems do in one step.

### Your Own Game

Add auto-saving to your game, and play a few turns.  Then quit, load the auto-save in a fresh world, and check that you're where you left off.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-23-accounts/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-00-constraint/">Next &raquo;</a><li>
</ul>
