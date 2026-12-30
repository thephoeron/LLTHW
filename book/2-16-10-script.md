<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-16-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">Promptbook: The Game Script</li>
</ol>

## Exercise 2.16.10

# Promptbook: The Game Script


Everything so far has been built at the REPL with `make-instance`.  A game should be a *script*: a plain-text file that describes the world, which the engine reads and builds.  This engine's scripts are written as Lisp forms, so the Lisp reader can read them, but they're data, never evaluated, and they use only a few kinds of form, which make up Promptbook, the engine's language:

* `(game "title" :player name)`, which names the game and the person the player plays;
* `(place name "description" :exits ((direction place) ...))`, with a door's name after the place for an exit through a door;
* `(item name "description" :in place)`, with `:portable nil` for things that can't be carried;
* `(door name "description" :in place :locked t :key item)`;
* `(person name "description" :in place)`, with more options from Exercise 2.16.15;
* `(event ...)` and `(win ...)`, from Exercise 2.16.14.

Names are written as plain symbols, without colons: the engine reads every symbol in a script as a keyword, so `workshop` in a script is the engine's `:workshop`.  A comment starts with a semicolon, as in Lisp.

Create `luna.game`:

```lisp
;;;; luna.game --- a game for the engine: the warrens of Luna

(game "The Warrens of Luna" :player technician)

(place corridor "A dim corridor in the warren, rock walls sweating in the cold."
  :exits ((north workshop) (east pressure-lock pressure-door) (south tube-station)))

(place workshop "Benches, tools, and a terminal that still talks to the Authority's computer."
  :exits ((south corridor)))

(place tube-station "The tube station.  The capsules haven't run since the Warden's men took over."
  :exits ((north corridor)))

(place pressure-lock "A pressure lock between the warren and the Authority's complex."
  :exits ((west corridor pressure-door) (east computer-room)))

(place computer-room "The computer room, humming.  A voice says: Hello, Man.  I've been waiting for you."
  :exits ((west pressure-lock)))

(door pressure-door "A heavy steel door, with a slot for a pass card." :in corridor :locked t :key pass-card)

(item pass-card "An Authority pass card, a little bent." :in workshop)

(item thermos "A thermos of hot tea." :in tube-station)

(person technician "That's you: a computer technician, with a reputation for fixing anything." :in corridor)
```

### In the REPL

```lisp
(with-open-file (in "luna.game")
  (with-standard-io-syntax
    (let ((*read-eval* nil)
          (*package* (find-package :keyword)))
      (loop for form = (read in nil in)
            until (eq form in)
            collect (subseq form 0 2)))))
```

### What You Should See

```lisp
* (with-open-file (in "luna.game")
    (with-standard-io-syntax
      (let ((*read-eval* nil)
            (*package* (find-package :keyword)))
        (loop for form = (read in nil in)
              until (eq form in)
              collect (subseq form 0 2)))))
((:GAME "The Warrens of Luna") (:PLACE :CORRIDOR) (:PLACE :WORKSHOP)
 (:PLACE :TUBE-STATION) (:PLACE :PRESSURE-LOCK) (:PLACE :COMPUTER-ROOM)
 (:DOOR :PRESSURE-DOOR) (:ITEM :PASS-CARD) (:ITEM :THERMOS)
 (:PERSON :TECHNICIAN))
```

The reader read the script's forms as data, and every symbol came back as a keyword, because `*package*` was the keyword package while it read; the REPL shows the kind and the name of each form.  `*read-eval*` is `nil`, as Exercise 2.13.3 taught, so a script can't run code while it's read, which matters if players share their games, and `with-standard-io-syntax` means the script is read the same way whatever the REPL's settings.  The `t` after `:locked` became the keyword `:t`, which is true, as every value but `nil` is.  So would `nil`, though: read in the keyword package, it becomes `:nil`, which is true too, a trap the next exercise deals with.

The script is short, because it only says what's particular to this game; everything general, how to describe a place, what taking means, how doors work, is in the engine.  The next exercise reads a script properly, and builds a world from it.

### Your Own Game

Write your game's script, in a file of its own with a `.game` extension: its `game` form, its places with their exits, its doors, items and people, the player first among them.  Keep it to the forms above for now; the later exercises add characters who act, events, and a way to win.

<ul class="pager">
  <li class="previous"><a href="/book/2-16-09-describing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-11-loading/">Next &raquo;</a><li>
</ul>
