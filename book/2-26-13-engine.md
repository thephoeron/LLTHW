<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-26-00-tree-shaker/">Extra Credit: Write a Tree-Shaker</a></li>
  <li class="active">Shaking a Bigger Program</li>
</ol>

## Extra Credit Exercise 2.26.13

# Shaking a Bigger Program


Tally is a small program with one library it needs.  The text adventure engine of Chapter 2.15 is a bigger one, and a harder test: its commands are objects of a class defined with `closer-mop`'s metaclass, kept in a hash table and found by name at run time, its characters act through generic functions, and its world is data built from a script.  None of that is visible to a walk over compiled code, so this is the kind of program a tree-shaker breaks, if it's going to break anything.

The engine is defined in `common-lisp-user`, which the shaker always keeps, so all of its own functions survive; what gets shaken is the libraries it loaded, `closer-mop` and Quicklisp's and ASDF's, and the question is whether the engine needs anything from them at run time that the walk from `play` doesn't find.  The build builds the world from the game script before shaking, so the saved image starts with the game ready to play, and the top level plays it from standard input.

Create `warrens.lisp`:

```lisp
;;;; warrens.lisp --- the text adventure of Chapter 2.15, shaken into an image of its own

(load (merge-pathnames "quicklisp/setup.lisp" (user-homedir-pathname)))

(ql:quickload "closer-mop" :silent t)

(load "../engine/engine.lisp")

(load "../engine/script.lisp")

(build-world (check-script (read-script "../engine/luna.game")))

(require :sb-introspect)

(load "shaker.lisp")

(shaker:shake
  (:roots play)
  (:toplevel play)
  (:output "warrens.core"))
```

### In the REPL

```lisp
(load "builder.lisp")

(defparameter *build* (multiple-value-list (sbcl "" "--load" "warrens.lisp")))

(list (third *build*) (subseq (first *build*) 0 (position #\Newline (first *build*) :start 1)))

(megabytes "warrens.core")

(defparameter *played*
  (multiple-value-list
   (run-core "warrens.core"
             (format nil "~{~A~%~}" '("north" "use terminal" "take pass-card" "south"
                                      "use pass-card on pressure-door" "east" "east")))))

(list (third *played*) (second *played*))

(subseq (first *played*) (search "You made it" (first *played*)))
```

### What You Should See

```lisp
* (load "builder.lisp")
T

* (defparameter *build* (multiple-value-list (sbcl "" "--load" "warrens.lisp")))
*BUILD*

* (list (third *build*) (subseq (first *build*) 0 (position #\Newline (first *build*) :start 1)))
(0
 "93 functions reachable; 70 library packages; 1296 functions, 182 classes and 70 packages removed.")

* (megabytes "warrens.core")
39.3

* (defparameter *played*
    (multiple-value-list
     (run-core "warrens.core"
               (format nil "~{~A~%~}" '("north" "use terminal" "take pass-card" "south"
                                        "use pass-card on pressure-door" "east" "east")))))
*PLAYED*

* (list (third *played*) (second *played*))
(0 "")

* (subseq (first *played*) (search "You made it" (first *played*)))
"You made it.  The computer, and the revolution, are yours.
"
```

The build kept the engine and the world, removed the libraries' unreachable code, and saved an image; played from standard input, the shaken game was won, with nothing printed on standard error and exit code 0.  The walk from `play` found the engine's parser, and through it `uiop:split-string`, which the parser calls by name, so that survived the pruning of UIOP; the commands, being objects in a hash table, survived because the hash table did, as data held by a global variable in a kept package.

What would break is a command or a character that calls a library function only through a symbol computed at run time, or a method on a generic function the shaker removes methods from.  This engine has neither, which is luck as much as design; a tree-shaker's output has to be played through, like this one was, every time the program changes, since only running it shows what the walk missed.

<ul class="pager">
  <li class="previous"><a href="/book/2-26-12-packaging/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-26-14-commercial/">Next &raquo;</a><li>
</ul>
