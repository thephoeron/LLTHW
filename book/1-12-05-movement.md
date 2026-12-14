<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-12-00-text-adventure/">A Simple Text Adventure</a></li>
  <li class="active">Movement in the Game World</li>
</ol>

## Exercise 1.12.5

# Movement in the Game World

Now the player can move.  Moving means looking up the direction the player typed in the exits of their location, and if there's an exit that way, changing their location and describing the new place.  This exercise also gives `do-command` its first commands.  Add `go-direction` to the end of The World, and replace `do-command`.

### In the File

```lisp
;;; The World

(defun go-direction (direction)
  (let* ((here (getf *player* :location))
         (exit (assoc direction (location-info here :exits)
                      :test #'string-equal)))
    (if exit
        (progn
          (setf (getf *player* :location) (cdr exit))
          (describe-location (cdr exit)))
        (say "You can't go that way.~%"))))

;;; The Game Loop

(defun do-command (words)
  (let ((verb (first words)))
    (if (string-equal verb "go")
        (go-direction (second words))
        (if (string-equal verb "status")
            (status)
            (say "I don't know how to ~{~A~^ ~}.~%" words)))))
```

### What You Should See

```lisp
* (load "drop.lisp")
T

* (go-direction "east")

== Dry Canyon ==
Steep red walls close in on either side.  The ground is
churned with the tracks of many legs.
Exits: west, east.
NIL

* (go-direction "up")
You can't go that way.
NIL

* (do-command '("go" "east"))

== Tunnel Mouth ==
A ragged hole in the canyon floor breathes warm, sour air.
Lind's beacon last called from somewhere below.
Exits: west, down.
NIL

* (do-command '("status"))
Trooper: health 3 of 3.
NIL

* (getf *player* :location)
:TUNNEL-MOUTH
```

`go-direction` finds the exit with `assoc` and `:test #'string-equal`, which compares strings without caring about case, so `East` works as well as `east`; you learned about `:test` in Chapter 1.5.  If there's an exit, `(setf (getf *player* :location) ...)` moves the player, and `describe-location` shows where they've arrived.  `assoc` returns `NIL` when there's no exit that way, and the player is told so.

`do-command` now checks the first word.  If it's `go`, the second word is the direction; if it's `status`, the player's status is printed; and anything else still gets the old answer.  Each extra command adds another `if` inside the last one.  Two commands are manageable, but you can already see where this is heading, and the next exercise makes it worse before Exercise 1.12.7 makes it better.  Chapter 1.15 will teach you `cond`, which flattens a chain like this, but even `cond` would leave all the commands tangled together in one function.

`go-direction` returns whatever `describe-location` or `say` returns, which is `NIL`; that's the `NIL` after each call at the REPL, and inside the game nobody sees it.  The transcript calls `go-direction` directly, as well as through `do-command`.  Being able to call each part of the game at the REPL, without playing through the whole game to reach it, is one of the best reasons to write a game in Lisp.

### Your Own Game

Add movement to your own game, and walk around your whole map from the REPL with your `go-direction`.  If any exit leads somewhere unexpected, fix it in your world's data now, while it's easy to find.

<ul class="pager">
  <li class="previous"><a href="/book/1-12-04-world/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-12-06-looking/">Next &raquo;</a><li>
</ul>
