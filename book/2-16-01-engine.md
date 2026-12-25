<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-16-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">From Game to Engine</li>
</ol>

## Exercise 2.16.1

# From Game to Engine


Your game from Chapter 1.15 is a program: its rooms, its items and its people are written into the code, so changing the game means changing the program, and a second game means a second program, much of it a copy of the first.  An *engine* separates the two.  It's a program that knows what rooms, items, people and commands are in general, and how to play any game made of them; a *game* is data, a *script* that says which rooms, items and people this particular game has, and how they're connected.  Writing a new game then means writing a new script.

The idea is old, and it's what made text adventures a genre: Infocom wrote its games for a virtual machine, so that one engine could run them all on dozens of computers.  This chapter's engine is written in CLOS, and its scripts are plain text in Lisp syntax, which Lisp can read as data, and check, before a game starts.

Here's the difference in miniature: a room hard-coded as a function, as in Chapter 1.15, and the same room as data that one general function describes.

### In the REPL

```lisp
(defun describe-workshop ()
  "Describe the workshop: one function for one room."
  (format nil "WORKSHOP~%Benches and tools.~%Exits: south."))

(describe-workshop)

(defparameter *rooms*
  '((workshop "Benches and tools." (south))
    (corridor "A dim corridor." (north east south)))
  "Rooms as data: a name, a description and a list of exits.")

(defun describe-room (name)
  "Describe the room called NAME, whatever it is, from *ROOMS*."
  (destructuring-bind (description exits) (rest (assoc name *rooms*))
    (format nil "~:@(~A~)~%~A~%Exits: ~{~(~A~)~^, ~}." name description exits)))

(describe-room 'workshop)

(describe-room 'corridor)
```

### What You Should See

```lisp
* (defun describe-workshop ()
    "Describe the workshop: one function for one room."
    (format nil "WORKSHOP~%Benches and tools.~%Exits: south."))
DESCRIBE-WORKSHOP

* (describe-workshop)
"WORKSHOP
Benches and tools.
Exits: south."

* (defparameter *rooms*
    '((workshop "Benches and tools." (south))
      (corridor "A dim corridor." (north east south)))
    "Rooms as data: a name, a description and a list of exits.")
*ROOMS*

* (defun describe-room (name)
    "Describe the room called NAME, whatever it is, from *ROOMS*."
    (destructuring-bind (description exits) (rest (assoc name *rooms*))
      (format nil "~:@(~A~)~%~A~%Exits: ~{~(~A~)~^, ~}." name description exits)))
DESCRIBE-ROOM

* (describe-room 'workshop)
"WORKSHOP
Benches and tools.
Exits: south."

* (describe-room 'corridor)
"CORRIDOR
A dim corridor.
Exits: north, east, south."
```

The two descriptions of the workshop are the same, but only the second function can describe the corridor too, or any room added to `*rooms*`, without a new function.  That's the whole idea of an engine, and the rest of the chapter scales it up: every kind of thing in a game, every command, and every behaviour, described once in general by the engine, and filled in by a script.

My game for this chapter is set in the warrens of Luna, after the novel this chapter's epigraph comes from, with a story of its own.  You play a computer technician, who must reach the Authority's computer before the Warden's men catch you; there's a locked door, a pass card, a guard on patrol who might be befriended, and a computer that has been waiting for someone to talk to.  The engine will be in `engine.lisp`, and the game in `luna.game`, a script.

### Your Own Game

Decide which game you'll build on the engine.  The natural choice is your game from Chapter 1.15, moved off its hard-coded rooms and onto a script, and improved with what the engine adds: characters who act on their own, events, puzzles, and saved games.  If you'd rather start something new, sketch its map now, as a list of rooms and the exits between them, with the items and people in each; you'll write it as a script in Exercise 2.16.10.

<ul class="pager">
  <li class="previous"><a href="/book/2-16-00-improved-text-adventure-engine/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-02-first-class/">Next &raquo;</a><li>
</ul>
