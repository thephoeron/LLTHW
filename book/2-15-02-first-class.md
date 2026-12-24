<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">First-Class Concepts</li>
</ol>

## Exercise 2.15.2

# First-Class Concepts


In Chapter 1.15, `define-command` made new commands feel like part of the language, but behind it, a command was a function in a hash table, and a room was whatever your code said it was.  This engine goes all the way: every concept it has, a room, an item, a person, a door, even a command, is a *first-class object*, an instance of a class, with slots that describe it and methods that say what it does.  A game can extend the engine by defining subclasses and methods, and the engine can find, list, print, save and examine any of its concepts in the same ways.

Everything in the world starts from one class, `thing`, with a name, a description and a location, which is the name of the place or person it's in.  Names are keywords, such as `:pass-card`, so that the engine and its scripts agree on them whatever package they're read in.  Every thing is registered, under its name, in `*things*`, when it's made, by an `:after` method on `initialize-instance`, from Chapter 2.5, so that nothing can be made without being found.

Make a folder called `engine`, and start your Lisp there.

Create `engine.lisp`:

```lisp
;;;; engine.lisp --- a text adventure engine whose concepts are first-class objects

(defvar *things* (make-hash-table)
  "Everything in the game world, by name.")

(defclass thing ()
  ((name :initarg :name :reader name :documentation "The thing's name, a keyword.")
   (description :initarg :description :initform "Nothing special." :accessor description
                :documentation "What the player sees on examining it.")
   (location :initarg :location :initform nil :accessor location
             :documentation "The name of the place or person it's in, or NIL."))
  (:documentation "Anything in the game world."))

(defmethod initialize-instance :after ((thing thing) &key)
  (setf (gethash (name thing) *things*) thing))

(defmethod print-object ((thing thing) stream)
  (print-unreadable-object (thing stream :type t)
    (princ (name thing) stream)))

(defun find-thing (name)
  "Return the thing called NAME, or NIL."
  (gethash name *things*))

(defun contents (container)
  "Return the things whose location is CONTAINER's name, in alphabetical order."
  (sort (loop for thing being the hash-values of *things*
              when (eq (location thing) (name container)) collect thing)
        #'string< :key #'name))

(defun clear-world ()
  "Forget every thing."
  (clrhash *things*))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "engine.lisp")

(make-instance 'thing :name :corridor :description "A dim corridor in the warren.")

(make-instance 'thing :name :spanner :location :corridor)

(find-thing :spanner)

(contents (find-thing :corridor))

(description (find-thing :spanner))

(hash-table-count *things*)

(clear-world)

(find-thing :spanner)
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "engine.lisp")
T

* (make-instance 'thing :name :corridor :description "A dim corridor in the warren.")
#<THING CORRIDOR>

* (make-instance 'thing :name :spanner :location :corridor)
#<THING SPANNER>

* (find-thing :spanner)
#<THING SPANNER>
T

* (contents (find-thing :corridor))
(#<THING SPANNER>)

* (description (find-thing :spanner))
"Nothing special."

* (hash-table-count *things*)
2

* (clear-world)
#<HASH-TABLE :TEST EQL :COUNT 0 {120C4AC833}>

* (find-thing :spanner)
NIL
NIL
```

Making a thing registered it, so `find-thing` found the spanner by name, and `contents` found it in the corridor, because its location is the corridor's name.  The spanner has the default description, from the `:initform`.  `clear-world` forgets everything, which the engine does before it builds a world from a script.

Locations are names, not objects, for a reason that matters later: a name is plain data, which can be written to a saved game and read back, while a reference to an object only means something in the image that made it.  The Closer to MOP library, loaded at the start, isn't used yet; Exercise 2.15.4 needs it for commands.

### Your Own Game

Make the same few things for your own game at the REPL: a place, and an item in it, with names as keywords, and check that `contents` finds the item.  You'll write your game as a script later, so this is only practice with the engine's basic idea.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-01-engine/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-03-hierarchy/">Next &raquo;</a><li>
</ul>
