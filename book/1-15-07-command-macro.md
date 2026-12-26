<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-15-00-text-adventure/">A Simple Text Adventure</a></li>
  <li class="active">Defining Commands with a Macro</li>
</ol>

## Exercise 1.15.7

# Defining Commands with a Macro

Instead of a clause in a `cond`, each command can be a function, stored under its name in a hash table, `*commands*`.  `do-command` looks up the first word and applies the function to the rest of the words.  Writing each of those functions by hand would still be repetitive, so a macro, `defcommand`, writes them for you, in the style of Exercises 1.11.13 to 1.11.18.  Add `*commands*` to Variables, add a new section, Commands, just before The Game Loop, with the macro and the basic commands, and replace `do-command` with the new, shorter version.

### In the File

```lisp
;;; Variables

(defparameter *commands* (make-hash-table :test 'equalp))

;;; Commands

(defmacro defcommand (name lambda-list &body body)
  (let* ((word (string-downcase (symbol-name name)))
         (usage (format nil "~A~{ <~(~A~)>~}" word lambda-list))
         (extra (gensym "EXTRA")))
    `(setf (gethash ,word *commands*)
           (lambda (&optional ,@lambda-list &rest ,extra)
             (declare (ignore ,extra))
             (if (and ,@lambda-list)
                 (progn ,@body)
                 (say "Try: ~A~%" ,usage))))))

(defun command-names ()
  (let ((names '()))
    (maphash (lambda (name function)
               (declare (ignore function))
               (push name names))
             *commands*)
    (sort names #'string<)))

(defcommand go (direction)
  (go-direction direction))

(defcommand look ()
  (look))

(defcommand examine (thing)
  (examine thing))

(defcommand status ()
  (status))

(defcommand help ()
  (say "You can: ~{~A~^, ~}, quit.~%" (command-names)))

;;; The Game Loop

(defun do-command (words)
  (let ((command (gethash (first words) *commands*)))
    (if command
        (apply command (rest words))
        (say "I don't know how to ~{~A~^ ~}.~%" words))))
```

### What You Should See

```lisp
* (load "drop.lisp")
T

* (in-package :drop)
#<PACKAGE "DROP">

* (macroexpand-1 '(defcommand examine (thing) (examine thing)))
(SETF (GETHASH "examine" *COMMANDS*)
        (LAMBDA (&OPTIONAL THING &REST #:EXTRA637)
          (DECLARE (IGNORE #:EXTRA637))
          (IF (AND THING)
              (PROGN (EXAMINE THING))
              (SAY "Try: ~A~%" "examine <thing>"))))
T

* (do-command '("help"))
You can: examine, go, help, look, status, quit.
NIL

* (do-command '("look"))

== Landing Zone ==
A scorched crater, still smoking where your drop capsule came
down.  Sergeant Okafor's capsule lies split open beside yours.
Exits: north, east.
You see: medkit.
NIL

* (do-command '("go" "north" "quickly"))

== The Ridge ==
A bare spine of rock above the plain, with a clear view of
the sky.  If the shuttle comes down anywhere, it'll be here.
Exits: south.
NIL

* (do-command '("dance"))
I don't know how to dance.
NIL

* (do-command '("examine"))
Try: examine <thing>
NIL

* (do-command '("examine" "rifle"))
Your rifle.  It's charged, and it's loud.
NIL
```

`defcommand` takes a name, a lambda list and a body, like `defun`, and expands into a `setf` form that stores a function in `*commands*`.  The name becomes a lowercase string, the word the player types; the lambda list becomes the parameters of an anonymous function, all `&optional`, so a missing word is simply `NIL`; and a `&rest` parameter, named with a gensym from Exercise 1.11.18, soaks up any extra words, so that `go north quickly` doesn't signal an error; the number on the gensym in the expansion will be different for you.  The `ignore` declaration tells the compiler that the extra words are ignored on purpose.  The command's name is only used for its symbol name, so it doesn't matter that `go` is also the name of a Common Lisp operator.

The macro also takes care of missing words.  `(and ,@lambda-list)` is true only when every parameter has a word, so a command's body never sees a `NIL` where it expects one; with no parameters, `(and)` is always true.  When a word is missing, the player is told how to use the command instead.  The macro writes that message, too, from the lambda list; the `~(` and `~)` directives turn whatever is between them into lower case.  You've written the check once, and every command you ever define will have it.

A hash table holds one entry for each key, so redefining a command at the REPL replaces the old one instead of adding a duplicate.  You can fix a command and try it straight away, without loading the file again.

The new `do-command` has no idea what any command does.  It finds the function and calls it with `apply`, and the `help` command lists every command there is, straight from `*commands*`, sorted by `command-names`.  From now on, adding a command means writing a `defcommand` form, and nothing else has to change.

You won't often need a defining macro of your own, because `defun` and `defparameter` already do most of what you'll want, and the Style Guide in Exercise 1.1.7 saves them for new kinds of object.  `defcommand` is worth having because a command is a new kind of thing, which Lisp doesn't know about: it has a name that players type, words that it needs, and help for when they're missing, and you can look it up, replace it, and list it with all the others.  In Part Two, you'll learn to make a new kind of thing like this a full part of the language, and in Chapter 2.16, your second Midterm, you'll do that for a whole game.

### Your Own Game

Move your own game's commands into `defcommand` forms, and check them with your `help` command.  Try each one with a word missing, too, and with too many.  While you're at it, add a command or two of your own, such as a shorter way to move, or a command that tells the player what time it is in your world.

<ul class="pager">
  <li class="previous"><a href="/book/1-15-06-looking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-15-08-items/">Next &raquo;</a><li>
</ul>
