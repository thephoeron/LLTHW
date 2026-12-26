<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-23-00-command-line-utility/">Command-Line Utilities</a></li>
  <li class="active">Your Text Adventure as a Command-Line Program</li>
</ol>

## Exercise 1.23.13

# Your Text Adventure as a Command-Line Program

At the end of Chapter 1.15, sharing your game meant sending a friend its folder, and telling them to install a Lisp and Quicklisp, load the system, and type `(drop:play)`.  Now you can send them a program instead.  The game already has a system and a package of its own, so it takes two more steps, which you already know: give it a Clingon command, and build it.

The game gets one option, `--name`, of the `:string` kind, which takes a value; if you give it, the game won't ask for your name.  It also gets an exit code that says how the game ended: `0` if you won or quit, and `1` if the bugs got you.  And it handles the end of its input: when you press Control-D, on Linux or macOS, or Control-Z and then Enter, on Windows, `read-line` reaches the end of the stream and signals `end-of-file`, which the handler catches to end the game politely.

### In the File

You'll work in the `drop` folder that you made in Exercise 1.15.12, in `~/quicklisp/local-projects/`.  In `drop.asd`, change the first system, the game's own, to add Clingon to its dependencies, a third file, and the options for building an executable.  Leave the test system from Exercise 1.20.16 where it is, below this one:

```lisp
(defsystem "drop"
  :description "Kerrow Drop, a text adventure."
  :version "1.0.0"
  :license "MIT"
  :author "Your Name <you@example.org>"
  :depends-on ("clingon")
  :serial t
  :components ((:file "packages")
               (:file "drop")
               (:file "main"))
  :in-order-to ((test-op (test-op "drop/tests")))
  :build-operation "program-op"
  :build-pathname "kerrow-drop"
  :entry-point "drop:main")
```

In `packages.lisp`, export `main`, too:

```lisp
(defpackage :drop
  (:use :cl)
  (:export #:play #:main))
```

In `drop.lisp`, add `*player-name*` to the Variables section, and in `start-game`, replace the form that asks for the player's name:

```lisp
;;; Variables

(defvar *player-name* nil)

;;; The Game Loop

(defun start-game ()
  (title-screen)
  (say "~%~A~%~%" *briefing*)
  (setf (getf *player* :name)
        (or *player-name* (ask "What's your name, trooper?")))
  (say "Good luck, ~A.~%" (getf *player* :name))
  (describe-location (getf *player* :location)))
```

Then create `main.lisp`:

```lisp
(in-package :drop)

(defun drop/options ()
  (list
   (clingon:make-option :string
                        :description "your trooper's name"
                        :short-name #\n
                        :long-name "name"
                        :key :name)))

(defun drop/handler (command)
  (setf *player-name* (clingon:getopt command :name))
  (let ((ending (handler-case (play)
                  (end-of-file ()
                    (say "~%Mission aborted.~%")
                    :quit))))
    (when (eq ending :lost)
      (clingon:exit 1))))

(defun drop/command ()
  (clingon:make-command
   :name "kerrow-drop"
   :description "drop onto Kerrow and bring Corporal Lind home"
   :version "1.0.0"
   :authors (list "Your Name <you@example.org>")
   :license "MIT"
   :options (drop/options)
   :handler #'drop/handler))

(defun main ()
  (clingon:run (drop/command)))
```

### On the Command Line

Build the game, copy it to your `cli` folder, and play it three times: once typing `status` and then `quit`; once typing `go east`, `go east`, `go down`, `go east`, `look`, and `look`; and once typing `status` and then pressing Control-D.  After each of the first two games, check its exit code with `echo $?`:

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "drop" :silent t)' --eval '(asdf:make "drop")'
$ cp ~/quicklisp/local-projects/drop/kerrow-drop .
$ ./kerrow-drop --help
$ ./kerrow-drop --name Don
$ echo $?
$ ./kerrow-drop -n Don
$ echo $?
$ ./kerrow-drop -n Don
```

### What You Should See

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "drop" :silent t)' --eval '(asdf:make "drop")'
$ cp ~/quicklisp/local-projects/drop/kerrow-drop .
$ ./kerrow-drop --help
NAME:
  kerrow-drop - drop onto Kerrow and bring Corporal Lind home

USAGE:
  kerrow-drop [options] [arguments ...]

OPTIONS:
      --help          display usage information and exit
      --version       display version and exit
  -n, --name <VALUE>  your trooper's name

AUTHORS:
  Your Name <you@example.org>

LICENSE:
  MIT

$ ./kerrow-drop --name Don

+--------------------------------------------------+
|   *        .          *          .        *      |
|        .        *          .         *       .  |
|                                                  |
|              K E R R O W   D R O P               |
|                                                  |
|     An original homage to Robert A. Heinlein     |
|                                                  |
|   .      *         .         *        .     *    |
+--------------------------------------------------+

Kerrow was a quiet mining world, until the bugs came up out of
the ground.  Two hours ago, Corporal Tamsin Lind's suit beacon went
silent near a hive entrance, and Sergeant Ruth Okafor volunteered the
two of you to bring her back.  Find Lind, patch her up, and get her to
the ridge, where a flare will bring the shuttle down.  And watch out
for bugs.

Good luck, Don.

== Landing Zone ==
A scorched crater, still smoking where your drop capsule came
down.  Sergeant Okafor's capsule lies split open beside yours.
Exits: north, east.
> status
Don: health 3 of 3.
> quit
$ echo $?
0
$ ./kerrow-drop -n Don
...
Exits: north, east.
> go east

== Dry Canyon ==
Steep red walls close in on either side.  The ground is
churned with the tracks of many legs.
Exits: west, east.
> go east

== Tunnel Mouth ==
A ragged hole in the canyon floor breathes warm, sour air.
Lind's beacon last called from somewhere below.
Exits: west, down.
> go down

== Tunnels ==
Narrow passages, slick with resin, branch off into the dark.
Your suit lamp barely reaches the walls.
Exits: up, east.
2 bugs here!  You take 2 hits.
> go east

== Hive Chamber ==
A vaulted chamber walled with waxy cells.  The floor is
scored where something heavy was dragged in.
Exits: west.
> look

== Hive Chamber ==
A vaulted chamber walled with waxy cells.  The floor is
scored where something heavy was dragged in.
Exits: west.
Here: Lind.
> look

== Hive Chamber ==
A vaulted chamber walled with waxy cells.  The floor is
scored where something heavy was dragged in.
Exits: west.
Here: Lind.
2 bugs here!  You take 2 hits.
The bugs close in.  Your mission ends here.
$ echo $?
1
$ ./kerrow-drop -n Don
...
> status
Don: health 3 of 3.
> 
Mission aborted.
```

The game runs exactly as it did in the REPL, from the title screen on, but it skips the question about your name, since you gave one on the command-line; the second and third games are cut short above, after the title and the briefing.  Each run starts from the state the game was in when the image was saved, before anyone played, so every game starts fresh: you no longer have to load the game again to start over, as you did in Chapter 1.15.

`clingon:getopt` returns `NIL` for an option you didn't give, so `(or *player-name* (ask ...))` asks only when it has to.  `*player-name*` is a global variable, set by the handler before the game starts, because `start-game` is called deep inside `play`, and the handler has no other way to reach it without changing every function in between.  The `:string` kind shows up in the help page as `<VALUE>`, the placeholder for the value the option takes.

The exit code turns your game into something other programs can use: a script could play it with a list of moves, as a test, and check whether it was won.  The third game shows why handling `end-of-file` matters.  Without the handler, `clingon:run` would report the error, and the player would see a message about a stream instead of the end of the game.

### Your Own Game

Give your own game's system a command with at least one option, and build it.  Choose exit codes for each of its endings, and send the executable to a friend who has the same operating system as you.

<ul class="pager">
  <li class="previous"><a href="/book/1-23-12-inside-executables/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-23-14-daemon/">Next &raquo;</a><li>
</ul>
