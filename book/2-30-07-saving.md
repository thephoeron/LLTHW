<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-30-00-review/">Term Project: Part Two in Review</a></li>
  <li class="active">Saving the Ship</li>
</ol>

## Exercise 2.30.7

# Saving the Ship


A watch bill planned on one day is wanted on the next, and so is the crew, with their ranks and hours.  Chapter 2.12 stored Lisp objects with cl-store, which writes almost any Lisp object to a file, including CLOS instances, by their class and slots, and lists and other structures, and reads them back as new objects with the same contents.  It stores FSet's maps too, since they're made of structures cl-store knows.  `save-ship` stores the crew and a bill together, in one list, and `restore-ship` reads them back, puts the crew aboard, and returns the bill.

Restoring a trooper sets their slots, so it goes through the logged metaclass, and the log records the restoration, which is what a ship's log should do.

Create `store.lisp`:

```lisp
(in-package :watch-bill)

(defun save-ship (path bill)
  "Store the crew and BILL in the file PATH, and return PATH."
  (cl-store:store (list *crew* bill) path)
  path)

(defun restore-ship (path)
  "Restore the crew stored in the file PATH into *CREW*, and return the watch bill stored with them."
  (destructuring-bind (crew bill) (cl-store:restore path)
    (setf *crew* crew)
    bill))
```

Add the component `store` to `watch-bill.asd`, after `bill`.

Add to the exports in `package.lisp`:

```lisp
#:save-ship #:restore-ship
```

### In the REPL

```lisp
(ql:quickload "watch-bill" :silent t)

(in-package :watch-bill)

(load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))

(setf (hours (find-crew 'jelal)) 4)

(defparameter *ship-file* (asdf:system-relative-pathname "watch-bill" "rodger-young.store"))

(save-ship *ship-file* (assign (empty-bill) 'first 'engines 'jelal))

(discharge-all)

*crew*

(bill-list (restore-ship *ship-file*))

*crew*

(hours (find-crew 'jelal))

(length *changes*)
```

### What You Should See

```lisp
* (ql:quickload "watch-bill" :silent t)
("watch-bill")

* (in-package :watch-bill)
#<PACKAGE "WATCH-BILL">

* (load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))
T

* (setf (hours (find-crew 'jelal)) 4)
4

* (defparameter *ship-file* (asdf:system-relative-pathname "watch-bill" "rodger-young.store"))
*SHIP-FILE*

* (save-ship *ship-file* (assign (empty-bill) 'first 'engines 'jelal))
#P"/home/you/common-lisp/watch-bill/rodger-young.store"

* (discharge-all)
NIL

* *crew*
NIL

* (bill-list (restore-ship *ship-file*))
((FIRST ENGINES JELAL))

* *crew*
(#<CREW-MEMBER lieutenant rasczak> #<CREW-MEMBER sergeant jelal>
 #<CREW-MEMBER corporal carmen> #<CREW-MEMBER corporal ace>
 #<CREW-MEMBER lance-corporal shujumi> #<CREW-MEMBER private rico>
 #<CREW-MEMBER private flores>)

* (hours (find-crew 'jelal))
4

* (length *changes*)
28
```

The crew went into the file with a bill, and after `discharge-all` emptied the ship, restoring the file brought back all seven troopers, Jelal's four hours included, and the bill with him at the engines for the first watch.  The log, emptied by `discharge-all`, recorded the 28 slots the restoration set, four for each trooper.

The restored troopers are new objects, equal in every slot to the ones that were stored, and not the same objects: anything that held on to an old trooper still holds the old one.  That's the trade a file always makes, and the reason the program finds troopers by name, with `find-crew`, rather than keeping them.

### Your Own Schedule

Store your people and a plan together, and restore them in a fresh state.  Check that every slot came back, and that your log recorded the restoration.

<ul class="pager">
  <li class="previous"><a href="/book/2-30-06-pure-bill/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-30-08-roster/">Next &raquo;</a><li>
</ul>
