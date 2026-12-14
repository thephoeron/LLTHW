<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-12-00-text-adventure/">A Simple Text Adventure</a></li>
  <li class="active">Defining Commands with a Macro</li>
</ol>

## Exercise 1.12.7

# Defining Commands with a Macro

Instead of a chain of `if` forms, each command can be a function, stored under its name in an alist, `*commands*`.  `do-command` looks up the first word and applies the function to the rest of the words.  Writing each of those functions by hand would still be repetitive, so a macro, `define-command`, writes them for you, in the style of Exercises 1.11.13 to 1.11.18.  Add `*commands*` to Variables, add a new section, Commands, just before The Game Loop, with the macro and the basic commands, and replace `do-command` with the new, shorter version.

### In the File

```lisp
;;; Variables

(defparameter *commands* '())

;;; Commands

(defun add-command (name function)
  (setf *commands*
        (cons (cons name function)
              (remove name *commands* :key #'car :test #'string-equal))))

(defmacro define-command (name lambda-list &body body)
  (let ((extra (gensym "EXTRA")))
    `(add-command ,(string-downcase (symbol-name name))
                  (lambda (&optional ,@lambda-list &rest ,extra)
                    (declare (ignore ,extra))
                    ,@body))))

(define-command go (direction)
  (go-direction direction))

(define-command look ()
  (look))

(define-command examine (thing)
  (examine thing))

(define-command status ()
  (status))

(define-command help ()
  (say "You can: ~{~A~^, ~}, quit.~%" (reverse (mapcar #'car *commands*))))

;;; The Game Loop

(defun do-command (words)
  (let ((command (cdr (assoc (first words) *commands* :test #'string-equal))))
    (if command
        (apply command (rest words))
        (say "I don't know how to ~{~A~^ ~}.~%" words))))
```

### What You Should See

```lisp
* (load "drop.lisp")
T

* (macroexpand-1 '(define-command examine (thing) (examine thing)))
(ADD-COMMAND "examine"
             (LAMBDA (&OPTIONAL THING &REST #:EXTRA362)
               (DECLARE (IGNORE #:EXTRA362))
               (EXAMINE THING)))
T

* (do-command '("help"))
You can: go, look, examine, status, help, quit.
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
```

`define-command` takes a name, a lambda list and a body, like `defun`, and expands into a call to `add-command`.  The name becomes a lowercase string, the word the player types; the lambda list becomes the parameters of an anonymous function, all `&optional`, so a missing word is simply `NIL`; and a `&rest` parameter, named with a gensym from Exercise 1.11.18, soaks up any extra words, so that `go north quickly` doesn't signal an error; the number on the gensym in the expansion will be different for you.  The `ignore` declaration tells the compiler that the extra words are ignored on purpose.  The command's name is only used for its symbol name, so it doesn't matter that `go` is also the name of a Common Lisp operator.

`add-command` puts the new command at the front of `*commands*`, after removing any old command with the same name, so loading the file again, or redefining a single command at the REPL, replaces the command instead of adding a duplicate.

The new `do-command` has no idea what any command does.  It finds the function and calls it with `apply`, and the `help` command lists every command there is, straight from `*commands*`.  From now on, adding a command means writing a `define-command` form, and nothing else has to change.  Try `(do-command '("examine"))`, with nothing to examine: the command receives `NIL`, and doesn't handle it gracefully.  Making every command cope with missing words is good practice for your own game.

### Your Own Game

Move your own game's commands into `define-command` forms, and check them with your `help` command.  While you're at it, add a command or two of your own, such as a shorter way to move, or a command that tells the player what time it is in your world.

<ul class="pager">
  <li class="previous"><a href="/book/1-12-06-looking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-12-08-items/">Next &raquo;</a><li>
</ul>
