<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-15-00-text-adventure/">A Simple Text Adventure</a></li>
  <li class="active">The Game Loop</li>
</ol>

## Exercise 1.15.2

# The Game Loop

A text adventure is a loop: print a prompt, read what the player types, do it, and go round again until the player quits.  Before the game can understand anything, it has to break each line into words, and `split-string` from Exercise 1.3.10 does most of the work.  This exercise lays out the whole file in sections, with a comment heading each one, and you should replace everything in `drop.lisp` with the file below.  The package comes first, because every name after it belongs there.  Variables go next, because the compiler needs to know that a variable is special before it compiles a function that uses it; functions come before the functions that call them, so that SBCL doesn't warn about undefined functions each time you load the file.

### In the File

```lisp
;;; Package

(defpackage :drop
  (:use :cl)
  (:export #:play))

(in-package :drop)

;;; Variables

(defparameter *title* "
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
")

;;; Input and Output

(defun title-screen ()
  (write-string *title* *query-io*)
  (finish-output *query-io*))

(defun split-string (string delimiter)
  (let ((end (position delimiter string)))
    (if end
        (cons (subseq string 0 end)
              (split-string (subseq string (1+ end)) delimiter))
        (list string))))

(defun split-words (line)
  (remove "" (split-string line #\Space) :test #'string=))

(defun say (control &rest arguments)
  (apply #'format *query-io* control arguments))

(defun ask (question)
  (say "~A " question)
  (finish-output *query-io*)
  (read-line *query-io*))

(defun read-command ()
  (split-words (ask ">")))

;;; The Game Loop

(defun start-game ()
  (title-screen))

(defun do-command (words)
  (say "I don't know how to ~{~A~^ ~}.~%" words))

(defun end-turn ()
  nil)

(defun game-over ()
  nil)

(defun play ()
  (start-game)
  (loop
    (let ((words (read-command)))
      (when (and words (string-equal (first words) "quit"))
        (return :quit))
      (when words
        (do-command words)
        (end-turn))
      (let ((ending (game-over)))
        (when ending
          (return ending))))))
```

### What You Should See

```lisp
* (load "drop.lisp")
T

* (in-package :drop)
#<PACKAGE "DROP">

* (split-words "  go   north ")
("go" "north")

* (do-command '("dance" "a" "jig"))
I don't know how to dance a jig.
NIL

* (play)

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
> dance a jig
I don't know how to dance a jig.
> 
> quit
:QUIT
```

`split-words` splits a line at each space and removes the empty strings that extra spaces leave behind.  `say` is a tiny helper: it passes its arguments on to `format` with `apply`, from Exercise 1.9.6, so that the rest of the game doesn't have to mention `*query-io*` again and again.  `ask` prompts and reads a line, like `prompt` in Exercise 1.3.14, and `read-command` uses it to read a list of words.

`play` is the loop itself.  It uses `loop` in its simplest form, which repeats its body forever, until a `return` leaves it, as in Exercise 1.11.2.  An empty line does nothing, `quit` returns `:QUIT`, and anything else goes to `do-command`, which for now only admits that it doesn't know how.  `start-game`, `end-turn` and `game-over` don't do much yet either: they're *stubs*, placeholders that later exercises will replace.  Writing the loop first, with stubs for the parts that don't exist yet, means you can run the game from the very start, and test each part as you add it.

In the transcript, the words after each `>` are the player's typing, which the terminal shows as you type it.  The game's state lives in global variables, so to start over after you've played, load the file again.

### Your Own Game

Lay out your own file the same way, with your own title screen in it, and make sure your game loop runs: you should be able to type a few commands, get told that your game doesn't understand them yet, and quit.

<ul class="pager">
  <li class="previous"><a href="/book/1-15-01-title-screens/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-15-03-story/">Next &raquo;</a><li>
</ul>
