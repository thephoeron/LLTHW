<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-16-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">Commands as Objects</li>
</ol>

## Exercise 2.16.4

# Commands as Objects


A command is the last of the engine's concepts to become first-class.  It has data, its name, its synonyms and a line of help, and it has behaviour, what it does when the player types it, so it should be an object that can also be called like a function.  CLOS has exactly that: a *funcallable instance*, an object whose class has the metaclass `funcallable-standard-class`, from the MOP of Chapter 2.5, and which has a function, set with `set-funcallable-instance-function`, that runs when the object is called.  Closer to MOP gives these their portable names.

So a command is an instance of `command`, with slots like any other object, which `funcall` and `apply` accept as they would a function.  `make-command` makes one, gives it its function, and registers it under its name and each of its synonyms.  A game can define its own subclass of `command`, with more slots, and pass it to `make-command`.

Add to the end of `engine.lisp`:

```lisp
(defvar *commands* (make-hash-table)
  "The commands, by name and by each synonym.")

(defclass command ()
  ((name :initarg :name :reader name :documentation "The command's name, a keyword.")
   (synonyms :initarg :synonyms :initform '() :reader synonyms :documentation "Other words for it.")
   (help :initarg :help :initform "" :reader help :documentation "One line saying what it does."))
  (:metaclass closer-mop:funcallable-standard-class)
  (:documentation "A command the player can type, which can be called like a function."))

(defmethod print-object ((command command) stream)
  (print-unreadable-object (command stream :type t)
    (princ (name command) stream)))

(defun make-command (name synonyms help function &optional (class 'command))
  "Make a command of CLASS called NAME, also known by SYNONYMS, that calls FUNCTION; register and return it."
  (let ((command (make-instance class :name name :synonyms synonyms :help help)))
    (closer-mop:set-funcallable-instance-function command function)
    (dolist (word (cons name synonyms) command)
      (setf (gethash word *commands*) command))))

(defun find-command (word)
  "Return the command for WORD, or NIL."
  (gethash word *commands*))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "engine.lisp")

(make-command :shout '(:yell) "Shout something."
              (lambda (&rest words) (format nil "You shout ~{~(~A~)~^ ~}!" words)))

(find-command :yell)

(funcall (find-command :shout) :hello :luna)

(apply (find-command :yell) '(:free :luna))

(list (functionp (find-command :shout)) (help (find-command :shout)) (synonyms (find-command :shout)))

(class-of (class-of (find-command :shout)))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "engine.lisp")
T

* (make-command :shout '(:yell) "Shout something."
                (lambda (&rest words) (format nil "You shout ~{~(~A~)~^ ~}!" words)))
#<COMMAND SHOUT>

* (find-command :yell)
#<COMMAND SHOUT>
T

* (funcall (find-command :shout) :hello :luna)
"You shout hello luna!"

* (apply (find-command :yell) '(:free :luna))
"You shout free luna!"

* (list (functionp (find-command :shout)) (help (find-command :shout)) (synonyms (find-command :shout)))
(T "Shout something." (:YELL))

* (class-of (class-of (find-command :shout)))
#<STANDARD-CLASS SB-MOP:FUNCALLABLE-STANDARD-CLASS>
```

The command was found by its synonym as well as its name, and called with `funcall` and `apply` like any function, which `functionp` confirms it is, while it also has a help line and synonyms, like any object.  Its class's class, its metaclass, is `funcallable-standard-class`, which is what makes it both.

Chapter 1.15's commands were only functions, so the engine couldn't ask one for its help, or list its synonyms, or let a game define a new kind of command with more information, all of which this one can.  The next exercise builds the parser that turns what the player types into a call of one of these commands.

### Your Own Game

Write down the commands your game needs beyond the usual ones, looking, moving, taking and dropping, which the engine will provide.  For each, note its name, any synonyms a player might type instead, and a line of help.

<ul class="pager">
  <li class="previous"><a href="/book/2-16-03-hierarchy/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-05-parser/">Next &raquo;</a><li>
</ul>
