<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-06-00-cli-deployment/">Command-Line Utilities and Deployment</a></li>
  <li class="active">A Suite of Command-Line Utilities</li>
</ol>

## Project 3.6.2

# A Suite of Command-Line Utilities

<!-- Every Linux transcript below was replayed on 2026-12-31 with SBCL 2.7.0 and the 2026-12-26 Quicklisp dist, on Ubuntu 24.04, as an ordinary user, each stage against a snapshot of the project as it stands at the end of that stage, with an empty ASDF cache.  The compressed build in Stage 6 used SBCL 2.7.0 built from source with --with-sb-core-compression.  The Windows build in Stage 7 was made and run with SBCL 2.7.0 for Windows under Wine 9.0, which is not the same as Windows itself: TODO(verify) on Windows.  The systemd unit was checked with systemd-analyze, but no service manager could run in the workspace: running camp watch under systemd, launchd and WinSW is TODO(verify), and so are the GitHub Actions workflow, signing on macOS and Windows, everything in Stage 8, and the Homebrew formula and Scoop manifest.  Object addresses, times, and the dots that Quicklisp prints while it loads, will be different on your computer. -->

In *Tunnel in the Sky*, a class of students goes through a gate to another planet for a survival test, and the gate doesn't open again to bring them home.  They have to make a camp, and then a town, and keep track of who's there, what they have to eat, and how long it will last.  In this Project, you'll write the toolkit that keeps those records, `camp`: one program, with a command for each job, as `git` has, for the roster, the stores and the log of the camp's days, and one that runs as a service, watching the stores and warning when one runs low.

The records themselves are the smaller part.  Most of this Project is about what makes a program good to use from a shell, by people and by other programs: its arguments and options, where its output goes, what its exit codes mean, how it behaves in a pipe, how it runs in the background, and how it gets onto other people's computers, as a single file, and through their package managers.

### Requirements

* The camp's toolkit, `camp`: one program with subcommands, for the roster of the camp's members, the stores and how many days they'll last, and a log of the camp's days
* The conventions of a good command-line program: arguments and options as other programs take them, `--help` and `--version`, data on standard output and messages on standard error, exit codes that a script can rely on, settings from the environment and a configuration file, and reading from standard input in a pipe
* One subcommand, `camp watch`, that runs as a service: it keeps running in the background, logs what it does, answers on a local socket, and stops cleanly when it's told to
* The core tested without a terminal, and the command line tested by running the program
* Delivered as standalone binaries for Linux, macOS and Windows, small and quick to start, and installable through each platform's package manager

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp, and LispWorks 8.1 for Stage 8.
* Open source: **clingon** (BSD 2-Clause), for the command line; **UIOP** (MIT), for the environment, files and exiting; **com.inuoe.jzon** (MIT), for JSON; **Deploy** (zlib), for the binaries; **log4cl** (Apache 2.0), for the service's log; **bordeaux-threads** (MIT) and **usocket** (MIT), for the service; **FiveAM** (BSD), for the tests.  On Linux, also **jq**, for Stage 4, and the Debian packaging tools, `dpkg-deb` and `lintian`, for Stage 9.
* Commercial: **LispWorks** 8.1 with **LispWorks Delivery**, in its HobbyistDV, Professional or Enterprise edition.
* Each platform's service manager: **systemd** on Linux, **launchd** on macOS, and the **Service Control Manager** on Windows, through **WinSW** (MIT).

Every Lisp library is in Quicklisp.  You'll keep the project in `~/quicklisp/local-projects/camp/`.

### Building It

#### Stage 1: The Core

Before there's a command line, there are the records it keeps.  The core is three classes, a camp, its members, its stores and the entries in its log, with functions that change them, conditions for what they refuse, and two functions that save them to a file and load them back.  Nothing in it knows about a command line, so all of it can be tested from the REPL, or by FiveAM, without starting a program at all.

##### In the File

Make a folder called `camp` in `~/quicklisp/local-projects/`, with folders called `src` and `tests` inside it, and create `camp.asd`:

```lisp
;;;; camp.asd

(asdf:defsystem "camp"
  :description "The camp's toolkit: a roster, the stores, and a log."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("uiop")
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "records"))))
  :in-order-to ((test-op (test-op "camp/tests"))))

(asdf:defsystem "camp/tests"
  :description "Tests for the camp's records."
  :depends-on ("camp" "fiveam")
  :components ((:module "tests"
                :components ((:file "records"))))
  :perform (test-op (op c)
             ;; Signal an error if a test fails, so that a script, or CI,
             ;; sees a failure as a non-zero exit code.
             (unless (uiop:symbol-call :fiveam :run! :camp)
               (error "Some of camp's tests failed."))))
```

The test system's `perform` signals an error when a test fails.  FiveAM's `run!` only returns false, which `asdf:test-system` ignores, so without the error, a script or a CI service that runs the tests couldn't tell that one had failed.

Create `src/package.lisp`:

```lisp
;;;; src/package.lisp

(defpackage #:camp
  (:use #:cl)
  (:export #:camp #:make-camp #:camp-day #:camp-members #:camp-stores
           #:camp-entries
           #:member-name #:member-role
           #:store-name #:store-quantity #:store-unit #:store-per-head
           #:entry-day #:entry-text
           #:camp-error #:unknown-member #:member-exists #:unknown-store
           #:short-of-store
           #:add-member #:remove-member #:headcount
           #:stock #:draw #:find-store #:daily-use #:days-left
           #:add-entry #:next-day
           #:default-file #:save-camp #:load-camp))
```

Create `src/records.lisp`:

```lisp
;;;; src/records.lisp

(in-package #:camp)

;;; The camp's records know nothing about a command line.  Every
;;; function takes and returns Lisp data, and every refusal is a
;;; condition, which the command line turns into a message and an exit
;;; code.

(defclass camp-member ()
  ((name :initarg :name
         :reader member-name
         :documentation "The member's name, as the roster shows it.")
   (role :initarg :role
         :initform nil
         :reader member-role
         :documentation "What the member does in the camp, or NIL."))
  (:documentation "A member of the camp."))

(defclass store ()
  ((name :initarg :name
         :reader store-name
         :documentation "What the store holds, such as \"flour\".")
   (quantity :initarg :quantity
             :initform 0
             :accessor store-quantity
             :documentation "How much is left, in the store's unit.")
   (unit :initarg :unit
         :reader store-unit
         :documentation "The unit that the store is counted in, such as \"kg\".")
   (per-head :initarg :per-head
             :reader store-per-head
             :documentation "How much each member uses in a day."))
  (:documentation "One of the camp's stores."))

(defclass entry ()
  ((day :initarg :day
        :reader entry-day
        :documentation "The camp's day when the entry was written.")
   (text :initarg :text
         :reader entry-text
         :documentation "What happened."))
  (:documentation "An entry in the camp's log."))

(defclass camp ()
  ((day :initarg :day
        :initform 1
        :accessor camp-day
        :documentation "The number of the camp's current day, from 1.")
   (members :initform '()
            :accessor camp-members
            :documentation "The members, in the order they joined.")
   (stores :initform '()
           :accessor camp-stores
           :documentation "The stores, in the order they were stocked.")
   (entries :initform '()
            :accessor camp-entries
            :documentation "The log, oldest entry first."))
  (:documentation "The camp's records."))

(defun make-camp ()
  "Return a camp with nobody in it, on its first day."
  (make-instance 'camp))

(define-condition camp-error (error)
  ()
  (:documentation "Something the camp's records won't allow."))

(define-condition unknown-member (camp-error)
  ((name :initarg :name :reader error-name))
  (:report (lambda (condition stream)
             (format stream "Nobody called ~A is on the roster."
                     (error-name condition))))
  (:documentation "A name that isn't on the roster."))

(define-condition member-exists (camp-error)
  ((name :initarg :name :reader error-name))
  (:report (lambda (condition stream)
             (format stream "~A is already on the roster."
                     (error-name condition))))
  (:documentation "A name that's on the roster already."))

(define-condition unknown-store (camp-error)
  ((name :initarg :name :reader error-name))
  (:report (lambda (condition stream)
             (format stream "The camp has no store of ~A."
                     (error-name condition))))
  (:documentation "A store that the camp doesn't have."))

(define-condition short-of-store (camp-error)
  ((store :initarg :store :reader error-store)
   (wanted :initarg :wanted :reader error-wanted))
  (:report (lambda (condition stream)
             (let ((store (error-store condition)))
               (format stream "Only ~A ~A of ~A is left, not ~A."
                       (amount (store-quantity store)) (store-unit store)
                       (store-name store) (amount (error-wanted condition))))))
  (:documentation "Drawing more from a store than it holds."))

(defun amount (number)
  "Return NUMBER as a string: an integer as it is, anything else to one
decimal place."
  (if (integerp number)
      (princ-to-string number)
      (format nil "~,1F" number)))

;;; The roster.

(defun find-member (camp name)
  "Return the member of CAMP called NAME, or NIL."
  (find name (camp-members camp) :key #'member-name :test #'string-equal))

(defun add-member (camp name &key role)
  "Add a member called NAME to CAMP's roster, and return the member."
  (when (find-member camp name)
    (error 'member-exists :name name))
  (let ((member (make-instance 'camp-member :name name :role role)))
    (setf (camp-members camp) (append (camp-members camp) (list member)))
    member))

(defun remove-member (camp name)
  "Remove the member called NAME from CAMP's roster, and return the member."
  (let ((member (find-member camp name)))
    (unless member
      (error 'unknown-member :name name))
    (setf (camp-members camp) (remove member (camp-members camp)))
    member))

(defun headcount (camp)
  "Return how many members CAMP has."
  (length (camp-members camp)))

;;; The stores.

(defun find-store (camp name &optional (errorp t))
  "Return CAMP's store of NAME.  If there's none, signal UNKNOWN-STORE, or
return NIL if ERRORP is false."
  (or (find name (camp-stores camp) :key #'store-name :test #'string-equal)
      (and errorp (error 'unknown-store :name name))))

(defun stock (camp name quantity &key unit per-head)
  "Add QUANTITY to CAMP's store of NAME, and return the store.  A new store
needs its UNIT, and how much each member uses in a day, PER-HEAD."
  (check-type quantity (real (0)))
  (let ((store (find-store camp name nil)))
    (cond (store
           (incf (store-quantity store) quantity))
          ((and unit per-head)
           (setf store (make-instance 'store :name name :quantity quantity
                                             :unit unit :per-head per-head))
           (setf (camp-stores camp) (append (camp-stores camp) (list store))))
          (t
           (error "A new store needs its unit and its daily use per head.")))
    store))

(defun draw (camp name quantity)
  "Take QUANTITY from CAMP's store of NAME, and return what's left."
  (check-type quantity (real (0)))
  (let ((store (find-store camp name)))
    (when (> quantity (store-quantity store))
      (error 'short-of-store :store store :wanted quantity))
    (decf (store-quantity store) quantity)))

(defun daily-use (camp store)
  "Return how much of STORE the whole of CAMP uses in a day."
  (* (store-per-head store) (headcount camp)))

(defun days-left (camp store)
  "Return how many whole days STORE will last CAMP, or NIL if nobody uses it."
  (let ((use (daily-use camp store)))
    (if (zerop use)
        nil
        (values (floor (store-quantity store) use)))))

;;; The log, and the passing of days.

(defun add-entry (camp text)
  "Add TEXT to CAMP's log, under the current day, and return the entry."
  (let ((entry (make-instance 'entry :day (camp-day camp) :text text)))
    (setf (camp-entries camp) (append (camp-entries camp) (list entry)))
    entry))

(defun next-day (camp)
  "End CAMP's day: each store gives up a day's use, as far as it can, and
the day advances.  Return a list of the stores that ran out."
  (let ((ran-out '()))
    (dolist (store (camp-stores camp))
      (let ((use (daily-use camp store)))
        (when (plusp use)
          (if (>= (store-quantity store) use)
              (decf (store-quantity store) use)
              (progn (setf (store-quantity store) 0)
                     (push store ran-out))))))
    (incf (camp-day camp))
    (nreverse ran-out)))

;;; Storage: readable Lisp data, as in Chapter 2.13.

(defun default-file ()
  "Return where the camp's records are kept unless something says otherwise."
  (uiop:xdg-data-home "camp/camp.sexp"))

(defun save-camp (camp pathname)
  "Write CAMP to the file at PATHNAME, creating its directory if necessary,
and return PATHNAME."
  (ensure-directories-exist pathname)
  (with-open-file (out pathname :direction :output :if-exists :supersede
                                :external-format :utf-8)
    (with-standard-io-syntax
      (let ((*print-pretty* t))
        (print (list :camp
                     :day (camp-day camp)
                     :members (loop for member in (camp-members camp)
                                    collect (list :name (member-name member)
                                                  :role (member-role member)))
                     :stores (loop for store in (camp-stores camp)
                                   collect (list :name (store-name store)
                                                 :quantity (store-quantity store)
                                                 :unit (store-unit store)
                                                 :per-head (store-per-head store)))
                     :entries (loop for entry in (camp-entries camp)
                                    collect (list :day (entry-day entry)
                                                  :text (entry-text entry))))
               out))))
  pathname)

(defun load-camp (pathname)
  "Read a camp from the file at PATHNAME, or return a new one if there's no
such file."
  (if (not (probe-file pathname))
      (make-camp)
      (with-open-file (in pathname :external-format :utf-8)
        (with-standard-io-syntax
          (let* ((*read-eval* nil)
                 (data (read in)))
            (unless (and (consp data) (eq (first data) :camp))
              (error "~A doesn't hold a camp's records." pathname))
            (destructuring-bind (&key day members stores entries) (rest data)
              (let ((camp (make-instance 'camp :day day)))
                (setf (camp-members camp)
                      (loop for plist in members
                            collect (apply #'make-instance 'camp-member plist))
                      (camp-stores camp)
                      (loop for plist in stores
                            collect (apply #'make-instance 'store plist))
                      (camp-entries camp)
                      (loop for plist in entries
                            collect (apply #'make-instance 'entry plist)))
                camp)))))))
```

A store knows how much each member uses in a day, so how long it lasts depends on how many members there are: thirty kilograms of flour, at half a kilogram a head, lasts twenty days for three people, and fifteen for four.  Quantities are rationals, as the twins' masses were in Chapter 3.5, so a day's use never leaves a store off by a fraction.  The class for a member is called `camp-member`, not `member`, since `member` is a Common Lisp function, and `cl:member` is a symbol that the package can't define a class for.

`default-file` uses UIOP's `xdg-data-home`, which follows the XDG Base Directory conventions, so on Linux the records go in `~/.local/share/camp/`, unless `XDG_DATA_HOME` says otherwise; on Windows, UIOP puts them in the user's `AppData\Local` folder.

Create `tests/records.lisp`:

```lisp
;;;; tests/records.lisp

(defpackage #:camp/tests
  (:use #:cl #:fiveam #:camp))

(in-package #:camp/tests)

(def-suite :camp :description "The camp's records.")

(in-suite :camp)

(defun stocked-camp ()
  "Return a camp of three, with 30 kg of flour at half a kilogram each a day."
  (let ((camp (make-camp)))
    (add-member camp "Rod Walker" :role "captain")
    (add-member camp "Jack")
    (add-member camp "Caroline Mshiyeni")
    (stock camp "flour" 30 :unit "kg" :per-head 1/2)
    camp))

(test roster
  "Members join and leave by name, whatever its case."
  (let ((camp (stocked-camp)))
    (is (= 3 (headcount camp)))
    (signals member-exists (add-member camp "jack"))
    (remove-member camp "JACK")
    (is (= 2 (headcount camp)))
    (signals unknown-member (remove-member camp "Jack"))))

(test stores
  "Stocking adds to a store, and drawing takes from it."
  (let ((camp (stocked-camp)))
    (stock camp "flour" 6)
    (is (= 36 (store-quantity (find-store camp "flour"))))
    (is (= 31 (draw camp "flour" 5)))
    (signals short-of-store (draw camp "flour" 40))
    (signals unknown-store (draw camp "salt" 1))))

(test days-left
  "A store lasts its quantity divided by the camp's daily use."
  (let* ((camp (stocked-camp))
         (flour (find-store camp "flour")))
    (is (= 3/2 (daily-use camp flour)))
    (is (= 20 (days-left camp flour)))
    (stock camp "rope" 10 :unit "m" :per-head 0)
    (is (null (days-left camp (find-store camp "rope"))))))

(test next-day
  "A day uses each store, and reports those that run out."
  (let ((camp (stocked-camp)))
    (stock camp "salt" 1 :unit "kg" :per-head 1)
    (is (equal '("salt") (mapcar #'store-name (next-day camp))))
    (is (= 2 (camp-day camp)))
    (is (= 57/2 (store-quantity (find-store camp "flour"))))))

(test messages
  "Refusals explain themselves."
  (is (string= "Only 30 kg of flour is left, not 40."
               (handler-case (draw (stocked-camp) "flour" 40)
                 (camp-error (condition) (princ-to-string condition))))))

(test round-trip
  "Saved records read back the same, and reading can't run code."
  (let ((file (merge-pathnames "camp-test/camp.sexp" (uiop:temporary-directory)))
        (camp (stocked-camp)))
    (add-entry camp "Made camp by the stream.")
    (unwind-protect
         (progn
           (save-camp camp file)
           (let ((again (load-camp file)))
             (is (equal (mapcar #'member-name (camp-members camp))
                        (mapcar #'member-name (camp-members again))))
             (is (equal "captain" (member-role (first (camp-members again)))))
             (is (= 30 (store-quantity (find-store again "flour"))))
             (is (equal "Made camp by the stream."
                        (entry-text (first (camp-entries again))))))
           (with-open-file (out file :direction :output :if-exists :supersede)
             (write-string "(:camp :day #.(error \"boom\"))" out))
           (signals reader-error (load-camp file)))
      (uiop:delete-directory-tree (merge-pathnames "camp-test/"
                                                   (uiop:temporary-directory))
                                  :validate t))))
```

##### In the REPL

```lisp
(ql:quickload "camp")

(in-package :camp)

(defparameter *camp* (make-camp))

(add-member *camp* "Rod Walker" :role "captain")

(add-member *camp* "Jack")

(add-member *camp* "Caroline Mshiyeni")

(add-member *camp* "jack")

(headcount *camp*)

(stock *camp* "flour" 30 :unit "kg" :per-head 1/2)

(days-left *camp* (find-store *camp* "flour"))

(draw *camp* "flour" 40)

(next-day *camp*)

(camp-day *camp*)

(store-quantity (find-store *camp* "flour"))

(add-entry *camp* "Made camp by the stream.")

(save-camp *camp* #p"/home/you/camp-test.sexp")
```

Then, in your shell:

```
$ cat /home/you/camp-test.sexp
```

And back in the REPL:

```lisp
(mapcar #'member-name (camp-members (load-camp #p"/home/you/camp-test.sexp")))

(ql:quickload "camp/tests")

(asdf:test-system "camp")
```

##### What You Should See

```
* (ql:quickload "camp")
To load "camp":
  Load 1 ASDF system:
    camp
; Loading "camp"
[package camp].
("camp")

* (in-package :camp)
#<PACKAGE "CAMP">

* (defparameter *camp* (make-camp))
*CAMP*

* (add-member *camp* "Rod Walker" :role "captain")
#<CAMP-MEMBER {120408DCE3}>

* (add-member *camp* "Jack")
#<CAMP-MEMBER {120408E0E3}>

* (add-member *camp* "Caroline Mshiyeni")
#<CAMP-MEMBER {120408E113}>

* (add-member *camp* "jack")
;; Error (MEMBER-EXISTS): jack is already on the roster.

* (headcount *camp*)
3

* (stock *camp* "flour" 30 :unit "kg" :per-head 1/2)
#<STORE {1204137203}>

* (days-left *camp* (find-store *camp* "flour"))
20

* (draw *camp* "flour" 40)
;; Error (SHORT-OF-STORE): Only 30 kg of flour is left, not 40.

* (next-day *camp*)
NIL

* (camp-day *camp*)
2

* (store-quantity (find-store *camp* "flour"))
57/2

* (add-entry *camp* "Made camp by the stream.")
#<ENTRY {12041E5D83}>

* (save-camp *camp* #p"/home/you/camp-test.sexp")
#P"/home/you/camp-test.sexp"
```

```
$ cat /home/you/camp-test.sexp

(:CAMP :DAY 2 :MEMBERS
 ((:NAME "Rod Walker" :ROLE "captain") (:NAME "Jack" :ROLE NIL)
  (:NAME "Caroline Mshiyeni" :ROLE NIL))
 :STORES ((:NAME "flour" :QUANTITY 57/2 :UNIT "kg" :PER-HEAD 1/2)) :ENTRIES
 ((:DAY 2 :TEXT "Made camp by the stream."))) 
```

```
* (mapcar #'member-name (camp-members (load-camp #p"/home/you/camp-test.sexp")))
("Rod Walker" "Jack" "Caroline Mshiyeni")

* (ql:quickload "camp/tests")
To load "camp/tests":
  Load 1 ASDF system:
    camp/tests
; Loading "camp/tests"
[package alexandria]..............................
[package alexandria-2]............................
[package net.didierverna.asdf-flv]................
[package trivial-backtrace].......................
[package it.bese.fiveam]..........................
[package camp/tests].
("camp/tests")

* (asdf:test-system "camp")

Running test suite CAMP
 Running test ROSTER ....
 Running test STORES ....
 Running test DAYS-LEFT ...
 Running test NEXT-DAY ...
 Running test MESSAGES .
 Running test ROUND-TRIP .....
 Did 20 checks.
    Pass: 20 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

#### Stage 2: Useful Command-Line Interfaces

A program that runs in a shell has an interface even before it has any options, and it's made of four things that every shell, every script and every other program relies on:

* **Three streams.**  A program reads its input from *standard input*, writes its results to *standard output*, and writes everything else, its errors, warnings and progress, to *standard error*.  A pipe, such as `camp log | grep stream`, connects one program's standard output to the next one's standard input, and leaves standard error on the terminal; so a program that writes a warning to standard output breaks every pipe that it's in.  In Lisp, these are `*standard-input*`, `*standard-output*` and `*error-output*`.
* **An exit code.**  Every program ends with a number from 0 to 255: 0 for success, anything else for failure.  The shell keeps it in `$?`, and `if`, `&&` and `||` decide what to do next by it, so a script can only tell whether a program failed by its exit code, never by its messages.  Some exit codes have conventional meanings: BSD's `sysexits.h` defines 64 for a command line that's wrong, 65 for input that isn't valid, 69 for a service that isn't available, 74 for an I/O error and 78 for a configuration that's wrong, and many programs follow it.  In Lisp, `uiop:quit` ends the program with an exit code.
* **The environment.**  Every program inherits a list of variables from whatever started it, such as `HOME` and `PATH`, which `uiop:getenv` reads.  Settings that change from one computer to the next, or that a script wants to set for one run, belong there.
* **Signals.**  The operating system, or another program, can interrupt a program with a signal: `SIGINT` when you press Ctrl-C, `SIGTERM` when a service manager stops it, `SIGHUP` when a daemon should read its configuration again, and `SIGPIPE` when the program at the other end of its pipe goes away.  Stage 4 and Stage 5 handle them.

None of this needs a library, and the smallest way to see it is a script.  `sbcl --script` runs a file of Lisp and exits, with no banner and no REPL, which is the closest that a Lisp program gets to a shell script.

##### In the File

Make a folder called `scripts` in `camp`, and create `scripts/tally.lisp`:

```lisp
;;;; tally.lisp
;;;;
;;;; Reads lines of a good and a quantity, separated by a tab, from
;;;; standard input, and prints the total of each good.  Run it with:
;;;;   sbcl --script tally.lisp < counts.tsv

(require "asdf")                        ; for UIOP

(defun parse-line (line)
  "Return the good and the quantity on LINE as two values, or NIL if LINE
isn't a good and a whole number separated by a tab."
  (let ((tab (position #\Tab line)))
    (when tab
      (let ((quantity (ignore-errors (parse-integer line :start (1+ tab)))))
        (when quantity
          (values (subseq line 0 tab) quantity))))))

(defun tally (input)
  "Read INPUT to its end, and return a list of each good and its total, in
the order the goods first appear, and the number of lines skipped."
  (let ((totals '())
        (skipped 0))
    (loop for line = (read-line input nil)
          for number from 1
          while line
          do (multiple-value-bind (good quantity) (parse-line line)
               (if good
                   (let ((total (assoc good totals :test #'string=)))
                     (if total
                         (incf (cdr total) quantity)
                         (push (cons good quantity) totals)))
                   (progn
                     ;; A message for the person, not data: standard error.
                     (format *error-output* "tally: line ~D: not a good and a ~
                                             number: ~S~%" number line)
                     (incf skipped)))))
    (values (nreverse totals) skipped)))

(let ((unit (or (uiop:getenv "TALLY_UNIT") "")))
  (multiple-value-bind (totals skipped) (tally *standard-input*)
    (loop for (good . total) in totals
          do (format t "~A~C~D~@[ ~A~]~%" good #\Tab total
                     (and (string/= unit "") unit)))
    ;; 0 for success; 65 is EX_DATAERR, for input that was wrong.
    (uiop:quit (if (zerop skipped) 0 65))))
```

And a file of counts to try it on, `scripts/counts.tsv`, with a tab between each good and its number, and one line that's wrong:

```
flour	10
salt	2
flour	5
flour five
rope	30
```

##### On the Command Line

From `~/quicklisp/local-projects/camp/scripts`:

```
$ cat counts.tsv
$ sbcl --script tally.lisp < counts.tsv; echo "exit code: $?"
$ sbcl --script tally.lisp < counts.tsv 2> /dev/null
$ TALLY_UNIT=kg sbcl --script tally.lisp < counts.tsv 2> /dev/null | sort
$ grep -v five counts.tsv | sbcl --script tally.lisp; echo "exit code: $?"
```

##### What You Should See

```
$ cat counts.tsv
flour	10
salt	2
flour	5
flour five
rope	30

$ sbcl --script tally.lisp < counts.tsv; echo "exit code: $?"
tally: line 4: not a good and a number: "flour five"
flour	15
salt	2
rope	30
exit code: 65

$ sbcl --script tally.lisp < counts.tsv 2> /dev/null
flour	15
salt	2
rope	30

$ TALLY_UNIT=kg sbcl --script tally.lisp < counts.tsv 2> /dev/null | sort
flour	15 kg
rope	30 kg
salt	2 kg

$ grep -v five counts.tsv | sbcl --script tally.lisp; echo "exit code: $?"
flour	15
salt	2
rope	30
exit code: 0
```

The message about line 4 comes first, although the script prints it after reading the line: standard error isn't buffered, and standard output is, until the script ends.  The exit code is 65, since one line of input wasn't valid, and a script that runs `tally` can tell; when the bad line is left out, it's 0.  With `2> /dev/null`, the message is thrown away and only the data is left, which is what a pipe into `sort` sees.  And `TALLY_UNIT` changes what `tally` prints, without an option.

#### Stage 3: Parsing Arguments

A program with commands of its own needs a parser for its command line, and Quicklisp has several, which the Case Study compares.  `camp` uses clingon, which was built for programs with subcommands: each command is an object, with its options, its arguments, its handler and its subcommands, and clingon parses the command line into the most specific command, generates its help, and handles the common mistakes, a missing argument, an unknown command or an option without its value, with a message and exit code 64.

##### In the File

Change `camp.asd`, so that `camp` depends on clingon, has a file for its command line, and builds a program:

```lisp
;;;; camp.asd

(asdf:defsystem "camp"
  :description "The camp's toolkit: a roster, the stores, and a log."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("uiop" "clingon")
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "records")
                             (:file "cli"))))
  :build-operation "program-op"
  :build-pathname "bin/camp"
  :entry-point "camp/cli:main"
  :in-order-to ((test-op (test-op "camp/tests"))))

(asdf:defsystem "camp/tests"
  :description "Tests for the camp's records and its command line."
  :depends-on ("camp" "fiveam")
  :serial t
  :components ((:module "tests"
                :components ((:file "records")
                             (:file "cli"))))
  :perform (test-op (op c)
             ;; Signal an error if a test fails, so that a script, or CI,
             ;; sees a failure as a non-zero exit code.
             (unless (uiop:symbol-call :fiveam :run! :camp)
               (error "Some of camp's tests failed."))))
```

`:build-operation "program-op"` tells ASDF that making this system means saving a program, with `:entry-point` as its main function and `:build-pathname` as its name, relative to the system's folder.  On SBCL, ASDF does that with `save-lisp-and-die`: the program is SBCL's runtime with the whole Lisp image appended to it.

Create `src/cli.lisp`:

```lisp
;;;; src/cli.lisp

(defpackage #:camp/cli
  (:use #:cl #:camp)
  (:export #:main #:top-level/command))

(in-package #:camp/cli)

;;; Exit codes.  0 is success; 1 is a refusal from the camp's records;
;;; the rest come from BSD's sysexits.h, which many Unix programs follow,
;;; and which clingon uses too, for usage errors.

(defconstant +exit-refused+ 1 "The records refused what was asked.")
(defconstant +exit-usage+ 64 "The command line was wrong (EX_USAGE).")
(defconstant +exit-data+ 65 "An argument or an input wasn't valid (EX_DATAERR).")
(defconstant +exit-io+ 74 "A file couldn't be read or written (EX_IOERR).")
(defconstant +exit-config+ 78 "The configuration file was wrong (EX_CONFIG).")

(defun fail (code control &rest arguments)
  "Print a message made from CONTROL and ARGUMENTS on standard error, and
exit with CODE."
  (format *error-output* "~&camp: ~?~%" control arguments)
  (finish-output *error-output*)
  (clingon:exit code))

;;; Settings come from four places, each overriding the one before:
;;; camp's defaults, the configuration file, the environment, and the
;;; command line.  The configuration file supplies an option's initial
;;; value; clingon takes care of the environment and the command line.

(defvar *config* '()
  "The settings from the configuration file, as a property list.")

(defun config-file ()
  "Return where camp's configuration file is."
  (uiop:xdg-config-home "camp/config.sexp"))

(defun read-config (&optional (file (config-file)))
  "Return the settings in FILE as a property list, or NIL if there's no
such file."
  (when (probe-file file)
    (handler-case
        (with-open-file (in file :external-format :utf-8)
          (with-standard-io-syntax
            (let ((*read-eval* nil))
              (let ((settings (read in)))
                (unless (and (listp settings) (evenp (length settings)))
                  (error "it isn't a property list"))
                settings))))
      (end-of-file ()
        (fail +exit-config+ "~A: it ends in the middle of a form"
              (uiop:native-namestring file)))
      (error (condition)
        (fail +exit-config+ "~A: ~A" (uiop:native-namestring file) condition)))))

(defun setting (key default)
  "Return the setting KEY from the configuration file, or DEFAULT."
  (getf *config* key default))

;;; Reading numbers that people type.

(defun parse-quantity (text)
  "Return the positive number in TEXT, such as \"12\", \"0.5\" or \"1/2\", as a
rational, or exit with a message if there isn't one."
  (let ((number (ignore-errors
                 (with-standard-io-syntax
                   (let ((*read-eval* nil))
                     (read-from-string text))))))
    (if (and (realp number) (plusp number))
        (rational number)
        (fail +exit-data+ "not a quantity: ~S" text))))

(defun shown (number)
  "Return NUMBER as a person reads it: an integer as it is, anything else
to one decimal place."
  (if (integerp number)
      (princ-to-string number)
      (format nil "~,1F" number)))

;;; Loading and saving.

(defun camp-file (command)
  "Return the pathname of the records that COMMAND works on."
  (uiop:parse-native-namestring (clingon:getopt command :file)))

(defun call-with-camp (command function &key save)
  "Load the records that COMMAND works on, and call FUNCTION with them.
Save them afterwards if SAVE is true.  A refusal from the records becomes
a message, and exit code 1."
  (let* ((file (camp-file command))
         (camp (handler-case (load-camp file)
                 (error (condition)
                   (fail +exit-data+ "can't read ~A: ~A"
                         (uiop:native-namestring file) condition)))))
    (handler-case (funcall function camp)
      (camp-error (condition)
        (fail +exit-refused+ "~A" condition)))
    (when save
      (handler-case (save-camp camp file)
        (file-error ()
          (fail +exit-io+ "can't write ~A" (uiop:native-namestring file)))))))

;;; Output.  Each listing is a list of rows, and each row a property
;;; list of Lisp values, so that one function can print any of them.

(defun cell (value)
  "Return VALUE as text for a person: nothing for NIL, and a number as SHOWN
writes it."
  (typecase value
    (null "")
    (real (shown value))
    (t (princ-to-string value))))

(defun emit (command rows)
  "Print ROWS, a list of property lists, for COMMAND, one row to a line,
with their values in aligned columns."
  (declare (ignore command))
  (let* ((cells (loop for row in rows
                      collect (loop for (nil value) on row by #'cddr
                                    collect (cell value))))
         (widths (reduce (lambda (widths line)
                           (mapcar #'max widths (mapcar #'length line)))
                         cells
                         :initial-value (make-list (length (first cells))
                                                   :initial-element 0))))
    (dolist (line cells)
      (write-line
       (string-right-trim " "
                          (format nil "~{~A~^  ~}"
                                  (append (mapcar (lambda (cell width)
                                                    (format nil "~VA" width cell))
                                                  (butlast line) (butlast widths))
                                          (last line))))))))

;;; The roster.

(defun roster/handler (command)
  "Print the roster."
  (call-with-camp command
    (lambda (camp)
      (emit command
            (loop for member in (camp-members camp)
                  collect (list :name (member-name member)
                                :role (member-role member)))))))

(defun roster-add/command ()
  "Return the command that adds a member to the roster."
  (clingon:make-command
   :name "add"
   :description "add a member to the roster"
   :options (list (clingon:make-option :string
                                       :description "what the member does"
                                       :short-name #\r
                                       :long-name "role"
                                       :key :role))
   :arguments (list (clingon:make-argument :name "name"
                                           :description "the member's name"
                                           :key :name
                                           :required t))
   :handler (lambda (command)
              (call-with-camp command
                (lambda (camp)
                  (add-member camp (clingon:getopt command :name)
                              :role (clingon:getopt command :role)))
                :save t))))

(defun roster-remove/command ()
  "Return the command that removes a member from the roster."
  (clingon:make-command
   :name "remove"
   :description "remove a member from the roster"
   :arguments (list (clingon:make-argument :name "name"
                                           :description "the member's name"
                                           :key :name
                                           :required t))
   :handler (lambda (command)
              (call-with-camp command
                (lambda (camp)
                  (remove-member camp (clingon:getopt command :name)))
                :save t))))

(defun roster/command ()
  "Return the roster command, with its sub-commands."
  (clingon:make-command
   :name "roster"
   :description "show or change the camp's roster"
   :handler #'roster/handler
   :sub-commands (list (roster-add/command) (roster-remove/command))))

;;; The stores.

(defun stores/handler (command)
  "Print the stores, with how many days each will last."
  (call-with-camp command
    (lambda (camp)
      (emit command
            (loop for store in (camp-stores camp)
                  collect (list :store (store-name store)
                                :quantity (store-quantity store)
                                :unit (store-unit store)
                                :days-left (days-left camp store)))))))

(defun stores-add/command ()
  "Return the command that stocks a store."
  (clingon:make-command
   :name "add"
   :description "add to a store, or stock a new one"
   :options (list (clingon:make-option :string
                                       :description "the unit of a new store"
                                       :short-name #\u
                                       :long-name "unit"
                                       :key :unit)
                  (clingon:make-option :string
                                       :description "a new store's daily use per member"
                                       :short-name #\p
                                       :long-name "per-head"
                                       :key :per-head))
   :arguments (list (clingon:make-argument :name "store"
                                           :description "what the store holds"
                                           :key :store
                                           :required t)
                    (clingon:make-argument :name "quantity"
                                           :description "how much to add"
                                           :key :quantity
                                           :required t))
   :handler (lambda (command)
              (let ((quantity (parse-quantity (clingon:getopt command :quantity)))
                    (per-head (let ((text (clingon:getopt command :per-head)))
                                (and text (parse-quantity text))))
                    (unit (clingon:getopt command :unit))
                    (name (clingon:getopt command :store)))
                (call-with-camp command
                  (lambda (camp)
                    (unless (or (find-store camp name nil) (and unit per-head))
                      (fail +exit-usage+ "a new store needs --unit and --per-head"))
                    (stock camp name quantity :unit unit :per-head per-head))
                  :save t)))))

(defun stores-draw/command ()
  "Return the command that takes from a store."
  (clingon:make-command
   :name "draw"
   :description "take something from a store"
   :arguments (list (clingon:make-argument :name "store"
                                           :description "the store to take from"
                                           :key :store
                                           :required t)
                    (clingon:make-argument :name "quantity"
                                           :description "how much to take"
                                           :key :quantity
                                           :required t))
   :handler (lambda (command)
              (let ((quantity (parse-quantity (clingon:getopt command :quantity))))
                (call-with-camp command
                  (lambda (camp)
                    (draw camp (clingon:getopt command :store) quantity))
                  :save t)))))

(defun stores/command ()
  "Return the stores command, with its sub-commands."
  (clingon:make-command
   :name "stores"
   :description "show or change the camp's stores"
   :handler #'stores/handler
   :sub-commands (list (stores-add/command) (stores-draw/command))))

;;; The day, and the log.

(defun day/command ()
  "Return the command that ends the camp's day."
  (clingon:make-command
   :name "day"
   :description "end the day: use a day's share of every store"
   :handler (lambda (command)
              (call-with-camp command
                (lambda (camp)
                  (dolist (store (next-day camp))
                    (add-entry camp (format nil "Ran out of ~A." (store-name store)))
                    (format *error-output* "camp: ran out of ~A~%" (store-name store)))
                  (format t "~D~%" (camp-day camp)))
                :save t))))

(defun log/handler (command)
  "Print the log."
  (call-with-camp command
    (lambda (camp)
      (emit command
            (loop for entry in (camp-entries camp)
                  collect (list :day (entry-day entry)
                                :text (entry-text entry)))))))

(defun log-add/handler (command)
  "Add the command's arguments to the log, as one entry."
  (let ((text (format nil "~{~A~^ ~}" (clingon:command-arguments command))))
    (when (string= text "")
      (fail +exit-usage+ "nothing to add to the log"))
    (call-with-camp command
      (lambda (camp) (add-entry camp text))
      :save t)))

(defun log-add/command ()
  "Return the command that adds an entry to the log."
  (clingon:make-command
   :name "add"
   :description "add an entry to the log"
   :usage "TEXT ..."
   :handler #'log-add/handler))

(defun log/command ()
  "Return the log command, with its sub-command."
  (clingon:make-command
   :name "log"
   :description "show or add to the camp's log"
   :handler #'log/handler
   :sub-commands (list (log-add/command))))

;;; The program.

(defun top-level/command ()
  "Return camp's top-level command."
  (clingon:make-command
   :name "camp"
   :version "0.1.0"
   :description "the camp's toolkit: a roster, the stores, and a log"
   :authors '("The reader of Learn Lisp The Hard Way")
   :license "MIT"
   :options (list (clingon:make-option
                   :string
                   :description "the file of the camp's records"
                   :short-name #\f
                   :long-name "file"
                   :env-vars '("CAMP_FILE")
                   :initial-value (setting :file (uiop:native-namestring (default-file)))
                   :key :file))
   :handler (lambda (command)
              (clingon:print-usage command *standard-output*))
   :sub-commands (list (roster/command) (stores/command) (day/command)
                       (log/command))))

(defun check-command-line (arguments)
  "Parse ARGUMENTS with a throwaway copy of camp's command, and exit with
EX_USAGE if clingon finds an unknown option or a value that an option can't
take, where clingon's RUN would exit with 1, camp's code for a refusal.
Every other problem is left for RUN to report.  Parsing prints the
version for --version, so its output goes nowhere."
  (handler-case (let ((*standard-output* (make-broadcast-stream)))
                  (clingon:parse-command-line (top-level/command) arguments))
    ((or clingon:unknown-option clingon:option-derive-error) (condition)
      (fail +exit-usage+ "~A" condition))
    (error ()
      nil)))

(defun main ()
  "The program's entry point."
  (setf *config* (read-config))
  (let ((arguments (uiop:command-line-arguments)))
    (check-command-line arguments)
    (clingon:run (top-level/command) arguments)))
```

Each command is made by a function, such as `roster/command`, as clingon's own documentation does, and each handler loads the records, works on them, and saves them, through `call-with-camp`, which turns a refusal from the core into a message on standard error and exit code 1.  Everything else that can go wrong has its own exit code, from `sysexits.h`, and each one is a constant with a docstring, which the Extra Credit Project puts in camp's man page.

`--file` is a *global* option: it belongs to the top-level command, so it comes before the command that it applies to, as `git -C` does.  A handler finds it with `clingon:getopt`, which looks in the command and then in each of its parents.  Its value comes from four places, each overriding the one before: camp's default, the configuration file, the `CAMP_FILE` variable, and the command line.  clingon takes care of the last two, with `:env-vars`, and `main` takes care of the configuration file, by reading it before the commands are made, so that it can set each option's initial value.  The configuration file is Lisp data, a property list such as `(:file "/srv/camp.sexp")`, read with `*read-eval*` bound to `nil`, as the records are.

`check-command-line` is there because of one inconsistency in clingon.  `clingon:run` handles most mistakes on the command line with exit code 64, but an unknown option, or a value that an option can't take, falls through to its handler for any other error, which exits with 1, camp's code for a refusal.  So `main` parses the command line once with a throwaway copy of the commands, and exits with 64 itself when one of those two conditions is signalled.  Parsing isn't free of side effects, it turns out: it prints the version for `--version`, so that output is thrown away.

Create `tests/cli.lisp`:

```lisp
;;;; tests/cli.lisp
;;;;
;;;; These tests run the program itself, as a user's script would, so
;;;; build it first, with (asdf:make "camp").

(in-package #:camp/tests)

(in-suite :camp)

(defparameter *program*
  (asdf:system-relative-pathname "camp" #-(or win32 windows) "bin/camp"
                                        #+(or win32 windows) "bin/camp.exe")
  "The built program.")

(defun camp (file &rest arguments)
  "Run camp on the records in FILE with ARGUMENTS, and return its standard
output, its standard error and its exit code, as three values."
  (multiple-value-bind (output error-output code)
      (uiop:run-program (list* "env" (format nil "CAMP_FILE=~A"
                                             (uiop:native-namestring file))
                               (uiop:native-namestring *program*)
                               arguments)
                        :output :string
                        :error-output :string
                        :ignore-error-status t)
    (values output error-output code)))

(defmacro with-camp-file ((file) &body body)
  "Run BODY with FILE bound to the pathname of records that don't exist
yet, and delete them afterwards."
  `(let ((,file (merge-pathnames "camp-cli-test/camp.sexp"
                                 (uiop:temporary-directory))))
     (unwind-protect (progn ,@body)
       (uiop:delete-directory-tree (merge-pathnames "camp-cli-test/"
                                                    (uiop:temporary-directory))
                                   :validate t :if-does-not-exist :ignore))))

(test program-built
  "The program has been built."
  (is-true (probe-file *program*)))

(test command-line
  "Data goes to standard output, messages to standard error, and each kind
of failure has its own exit code."
  (with-camp-file (file)
    (is (= 0 (nth-value 2 (camp file "roster" "add" "Jack"))))
    (multiple-value-bind (output error-output code) (camp file "roster")
      (is (string= (format nil "Jack~%") output))
      (is (string= "" error-output))
      (is (= 0 code)))
    (multiple-value-bind (output error-output code) (camp file "roster" "add" "jack")
      (is (string= "" output))
      (is (string= (format nil "camp: jack is already on the roster.~%") error-output))
      (is (= 1 code)))
    (is (= 65 (nth-value 2 (camp file "stores" "add" "salt" "lots"
                                 "--unit" "kg" "--per-head" "1"))))
    (is (= 64 (nth-value 2 (camp file "stores" "draw"))))
    (is (= 64 (nth-value 2 (camp file "rostr"))))))
```

These tests run the program itself, with `uiop:run-program`, exactly as a user's script would, and check its standard output, its standard error and its exit code separately.  They need the program to be built first.

##### On the Command Line

From `~/quicklisp/local-projects/camp`, build the program, then try it:

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "camp")' --eval '(asdf:make "camp")'
$ bin/camp --help
$ bin/camp roster add "Rod Walker" --role captain
$ bin/camp roster add Jack
$ bin/camp roster add "Caroline Mshiyeni"
$ bin/camp roster
$ bin/camp roster add jack; echo "exit code: $?"
$ bin/camp stores add flour 30 --unit kg --per-head 1/2
$ bin/camp stores add salt 2 --unit kg --per-head 0.1
$ bin/camp stores add salt lots; echo "exit code: $?"
$ bin/camp stores add rope 30; echo "exit code: $?"
$ bin/camp stores
$ bin/camp day
$ bin/camp log add Made camp by the stream.
$ bin/camp log
$ bin/camp rostr; echo "exit code: $?"
$ bin/camp roster --bogus; echo "exit code: $?"
$ bin/camp stores draw flour; echo "exit code: $?"
$ ls ~/.local/share/camp/
$ CAMP_FILE=/tmp/practice.sexp bin/camp roster add Grant
$ bin/camp --file /tmp/practice.sexp roster
$ mkdir -p ~/.config/camp && echo '(:file "/tmp/practice.sexp")' > ~/.config/camp/config.sexp
$ bin/camp roster
$ echo '(:file' > ~/.config/camp/config.sexp; bin/camp roster; echo "exit code: $?"
$ rm ~/.config/camp/config.sexp /tmp/practice.sexp
$ sbcl --noinform --non-interactive --eval '(ql:quickload "camp/tests" :silent t)' --eval '(asdf:test-system "camp")'
```

##### What You Should See

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "camp")' --eval '(asdf:make "camp")'
To load "camp":
  Load 1 ASDF system:
    camp
; Loading "camp"
[package split-sequence]..........................
[package bobbin]..................................
[package alexandria]..............................
[package alexandria-2]............................
[package cl-reexport].............................
[package with-user-abort].........................
[package clingon.utils]...........................
[package clingon.conditions]......................
[package clingon.options].........................
[package clingon.command].........................
[package clingon].................................
[package camp]....................................
[package camp/cli].

$ bin/camp --help
NAME:
  camp - the camp's toolkit: a roster, the stores, and a log

USAGE:
  camp [global-options] [<command>] [command-options] [arguments ...]

OPTIONS:
      --help          display usage information and exit
      --version       display version and exit
  -f, --file <VALUE>  the file of the camp's records [default:
                      /home/you/.local/share/camp/camp.sexp] [env: $CAMP_FILE]

COMMANDS:
  roster  show or change the camp's roster
  stores  show or change the camp's stores
  day     end the day: use a day's share of every store
  log     show or add to the camp's log

AUTHORS:
  The reader of Learn Lisp The Hard Way

LICENSE:
  MIT
```

`asdf:make` saves the program, and exits, so it's run from the shell, not from a REPL that you want to keep.  The help comes from clingon, from the descriptions of each command and option.

```
$ bin/camp roster add "Rod Walker" --role captain

$ bin/camp roster add Jack

$ bin/camp roster add "Caroline Mshiyeni"

$ bin/camp roster
Rod Walker         captain
Jack
Caroline Mshiyeni

$ bin/camp roster add jack; echo "exit code: $?"
camp: jack is already on the roster.
exit code: 1

$ bin/camp stores add flour 30 --unit kg --per-head 1/2

$ bin/camp stores add salt 2 --unit kg --per-head 0.1

$ bin/camp stores add salt lots; echo "exit code: $?"
camp: not a quantity: "lots"
exit code: 65

$ bin/camp stores add rope 30; echo "exit code: $?"
camp: a new store needs --unit and --per-head
exit code: 64

$ bin/camp stores
flour  30  kg  20
salt   2   kg  6

$ bin/camp day
2

$ bin/camp log add Made camp by the stream.

$ bin/camp log
2  Made camp by the stream.

$ bin/camp rostr; echo "exit code: $?"
'rostr' is not a recognized command.

The most similar command is

    roster

See 'camp --help' for a list of available commands.
exit code: 64

$ bin/camp roster --bogus; echo "exit code: $?"
camp: Unknown option --bogus of kind LONG
exit code: 64

$ bin/camp stores draw flour; echo "exit code: $?"
Required argument 'quantity' not provided.
See 'camp stores draw --help' for more details.
exit code: 64

$ ls ~/.local/share/camp/
camp.sexp

$ CAMP_FILE=/tmp/practice.sexp bin/camp roster add Grant

$ bin/camp --file /tmp/practice.sexp roster
Grant

$ mkdir -p ~/.config/camp && echo '(:file "/tmp/practice.sexp")' > ~/.config/camp/config.sexp

$ bin/camp roster
Grant

$ echo '(:file' > ~/.config/camp/config.sexp; bin/camp roster; echo "exit code: $?"
camp: /home/you/.config/camp/config.sexp: it ends in the middle of a form
exit code: 78

$ rm ~/.config/camp/config.sexp /tmp/practice.sexp
```

Every mistake has a message on standard error and an exit code, and every success is silent unless it was asked for data.  That silence is a convention too: `add` and `draw` print nothing, so that a script can chain them with `&&` and only see output when something goes wrong.  The last test of the configuration file shows exit code 78, for a configuration file that isn't complete.

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "camp/tests" :silent t)' --eval '(asdf:test-system "camp")'

Running test suite CAMP
 Running test ROSTER ....
 Running test STORES ....
 Running test DAYS-LEFT ...
 Running test NEXT-DAY ...
 Running test MESSAGES .
 Running test ROUND-TRIP .....
 Running test PROGRAM-BUILT .
 Running test COMMAND-LINE ..........
 Did 31 checks.
    Pass: 31 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)
```

#### Stage 4: Pipes and Formats

A listing for people is aligned columns; a listing for another program should be something that it can parse without guessing where a column ends.  So `camp` takes a global option, `--format`, for its listings: `text`, as before, `json`, for anything that reads JSON, and `tsv`, a line for each row with a tab between its values, for `cut`, `awk` and `sort`.  And since a program in a pipe can also be at the receiving end, `camp log add -` reads entries from standard input, one to a line.

##### In the File

Change `camp.asd`'s `camp` system, to depend on com.inuoe.jzon:

```lisp
(asdf:defsystem "camp"
  :description "The camp's toolkit: a roster, the stores, and a log."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("uiop" "clingon" "com.inuoe.jzon")
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "records")
                             (:file "cli"))))
  :build-operation "program-op"
  :build-pathname "bin/camp"
  :entry-point "camp/cli:main"
  :in-order-to ((test-op (test-op "camp/tests"))))
```

In `src/cli.lisp`, add `json-value`, after `cell`:

```lisp
(defun json-value (value)
  "Return VALUE as com.inuoe.jzon writes it: NIL as null, and a number that
isn't an integer as a float."
  (typecase value
    (null 'null)
    (integer value)
    (real (float value 1d0))
    (t value)))
```

Change `emit`, and move its old body into a new function, `emit-text`:

```lisp
(defun emit (command rows)
  "Print ROWS, a list of property lists, in the format that COMMAND's
--format option asks for: aligned columns for people, or JSON, or lines of
tab-separated values, for other programs."
  (ecase (clingon:getopt command :format)
    (:text (emit-text rows))
    (:json (com.inuoe.jzon:stringify
            (coerce (loop for row in rows
                          collect (let ((object (make-hash-table :test #'equal)))
                                    (loop for (key value) on row by #'cddr
                                          do (setf (gethash (string-downcase key) object)
                                                   (json-value value)))
                                    object))
                    'vector)
            :stream *standard-output* :pretty t)
           (terpri))
    (:tsv (dolist (row rows)
            (format t "~{~A~^~C~}~%"
                    (loop for (nil value . more) on row by #'cddr
                          collect (cell value)
                          when more collect #\Tab))))))

(defun emit-text (rows)
  "Print ROWS, a list of property lists, one row to a line, with their
values in aligned columns."
  (let* ((cells (loop for row in rows
                      collect (loop for (nil value) on row by #'cddr
                                    collect (cell value))))
         (widths (reduce (lambda (widths line)
                           (mapcar #'max widths (mapcar #'length line)))
                         cells
                         :initial-value (make-list (length (first cells))
                                                   :initial-element 0))))
    (dolist (line cells)
      (write-line
       (string-right-trim " "
                          (format nil "~{~A~^  ~}"
                                  (append (mapcar (lambda (cell width)
                                                    (format nil "~VA" width cell))
                                                  (butlast line) (butlast widths))
                                          (last line))))))))
```

Change `log-add/handler`, and the usage in `log-add/command`:

```lisp
(defun log-add/handler (command)
  "Add the command's arguments to the log, as one entry; or, if the only
argument is -, add each line of standard input as an entry of its own."
  (let* ((arguments (clingon:command-arguments command))
         (texts (if (equal arguments '("-"))
                    (loop for line = (read-line *standard-input* nil)
                          while line
                          unless (string= (string-trim " " line) "")
                            collect line)
                    (list (format nil "~{~A~^ ~}" arguments)))))
    (when (or (null texts) (equal texts '("")))
      (fail +exit-usage+ "nothing to add to the log"))
    (call-with-camp command
      (lambda (camp)
        (dolist (text texts)
          (add-entry camp text)))
      :save t)))

(defun log-add/command ()
  "Return the command that adds an entry to the log."
  (clingon:make-command
   :name "add"
   :description "add an entry to the log"
   :usage "TEXT ... | -"
   :handler #'log-add/handler))
```

Add `--format` to `top-level/command`:

```lisp
(defun top-level/command ()
  "Return camp's top-level command."
  (clingon:make-command
   :name "camp"
   :version "0.1.0"
   :description "the camp's toolkit: a roster, the stores, and a log"
   :authors '("The reader of Learn Lisp The Hard Way")
   :license "MIT"
   :options (list (clingon:make-option
                   :string
                   :description "the file of the camp's records"
                   :short-name #\f
                   :long-name "file"
                   :env-vars '("CAMP_FILE")
                   :initial-value (setting :file (uiop:native-namestring (default-file)))
                   :key :file)
                  (clingon:make-option
                   :enum
                   :description "how to print listings"
                   :long-name "format"
                   :items '(("text" . :text) ("json" . :json) ("tsv" . :tsv))
                   :env-vars '("CAMP_FORMAT")
                   :initial-value (setting :format "text")
                   :key :format))
   :handler (lambda (command)
              (clingon:print-usage command *standard-output*))
   :sub-commands (list (roster/command) (stores/command) (day/command)
                       (log/command))))
```

And change `main`:

```lisp
(defun main ()
  "The program's entry point."
  ;; When the program reading camp's output goes away, as head does
  ;; after its first lines, die quietly, as programs written in C do,
  ;; instead of reporting an error about standard output.
  #+(and sbcl unix) (sb-sys:enable-interrupt sb-unix:sigpipe :default)
  (setf *config* (read-config))
  (let ((arguments (uiop:command-line-arguments)))
    (check-command-line arguments)
    (clingon:run (top-level/command) arguments)))
```

`--format` is an *enum* option: clingon maps each word that it accepts to a value, here a keyword, and refuses any other word, which `check-command-line` turns into exit code 64.  JSON has no rationals, so `json-value` turns them into floats, and `nil` into JSON's `null`; com.inuoe.jzon would otherwise write `nil` as `false`.

The change to `main` is about the other end of a pipe.  When `head` has read the lines that it wants, it exits, and the next time `camp` writes to the pipe, the operating system sends it `SIGPIPE`.  A program written in C dies of that signal, silently, which is what a pipe expects.  SBCL ignores `SIGPIPE`, so the write fails instead, with an error about standard output, which clingon prints, and the user sees a message about a broken pipe that has nothing to do with them.  `sb-sys:enable-interrupt` with `:default` restores the operating system's own handling, on Unix, where the signal exists.

##### On the Command Line

From `~/quicklisp/local-projects/camp`, with the records from Stage 3 removed, `rm ~/.local/share/camp/camp.sexp`:

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "camp" :silent t)' --eval '(asdf:make "camp")' > /dev/null
$ bin/camp roster add "Rod Walker" --role captain && bin/camp roster add Jack && bin/camp roster add "Caroline Mshiyeni"
$ bin/camp stores add flour 30 --unit kg --per-head 1/2 && bin/camp stores add salt 2 --unit kg --per-head 0.1
$ bin/camp --format json stores
$ bin/camp --format json stores | jq -r '.[] | select(."days-left" < 10) | .store'
$ bin/camp --format tsv roster | cut -f1 | sort
$ CAMP_FORMAT=tsv bin/camp stores | awk -F '\t' '{ print $1 ": " $4 " days" }'
$ printf 'Found the stream.\n\nBuilt a lean-to.\n' | bin/camp log add -
$ bin/camp log
$ bin/camp --format xml stores; echo "exit code: $?"
$ seq 500 | sed 's/.*/Gathered firewood./' | bin/camp log add -
$ bin/camp log | head -n 3; echo "camp's exit code: ${PIPESTATUS[0]}"
```

##### What You Should See

```
$ bin/camp --format json stores
[
  {
    "store": "flour",
    "quantity": 30,
    "unit": "kg",
    "days-left": 20
  },
  {
    "store": "salt",
    "quantity": 2,
    "unit": "kg",
    "days-left": 6
  }
]

$ bin/camp --format json stores | jq -r '.[] | select(."days-left" < 10) | .store'
salt

$ bin/camp --format tsv roster | cut -f1 | sort
Caroline Mshiyeni
Jack
Rod Walker

$ CAMP_FORMAT=tsv bin/camp stores | awk -F '\t' '{ print $1 ": " $4 " days" }'
flour: 20 days
salt: 6 days

$ printf 'Found the stream.\n\nBuilt a lean-to.\n' | bin/camp log add -

$ bin/camp log
1  Found the stream.
1  Built a lean-to.

$ bin/camp --format xml stores; echo "exit code: $?"
camp: Invalid choice: must be one of (text json tsv)
exit code: 64

$ seq 500 | sed 's/.*/Gathered firewood./' | bin/camp log add -

$ bin/camp log | head -n 3; echo "camp's exit code: ${PIPESTATUS[0]}"
1  Found the stream.
1  Built a lean-to.
1  Gathered firewood.
camp's exit code: 141
```

`camp`'s exit code in the last pipe is 141, which is how a shell reports a program that a signal ended: 128 and the signal's number, 13 for `SIGPIPE`.  That's what `cat` or `grep` would report too.

#### Stage 5: Running as a Service

A service is a program that keeps running, without a terminal, until something tells it to stop.  Old Unix daemons had to put themselves in the background, by forking twice and closing their terminal; modern service managers, systemd on Linux, launchd on macOS, and the Service Control Manager on Windows, start a program in the background themselves, keep its output in a log, restart it when it fails, and stop it with a signal.  So a modern service stays in the foreground, writes its log to standard error, and does three things well: its work, answering whoever asks how it's doing, and stopping cleanly.

`camp watch` checks the stores every so often, and warns in its log about any that will run out within a few days.  It answers on a local socket, `127.0.0.1:4747`, with the camp's status, as a line of JSON, which a new command, `camp status`, asks for.  It reads its configuration again when it receives `SIGHUP`, and it stops cleanly, closing its socket and finishing its log, when it receives `SIGTERM` or `SIGINT`.

##### In the File

Change `camp.asd`'s `camp` system:

```lisp
(asdf:defsystem "camp"
  :description "The camp's toolkit: a roster, the stores, and a log."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("uiop" "clingon" "com.inuoe.jzon" "bordeaux-threads" "usocket"
               "log4cl")
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "records")
                             (:file "cli")
                             (:file "watch"))))
  :build-operation "program-op"
  :build-pathname "bin/camp"
  :entry-point "camp/cli:main"
  :in-order-to ((test-op (test-op "camp/tests"))))
```

Create `src/watch.lisp`:

```lisp
;;;; src/watch.lisp

(in-package #:camp/cli)

;;; camp watch is a service: it runs until it's told to stop, in the
;;; foreground, and leaves the background to whatever starts it, which
;;; is systemd, launchd or Windows' service manager.  Every so often it
;;; checks the stores, and warns in its log about any that are running
;;; low; and it answers on a local socket, with the camp's status, as
;;; JSON, for camp status and anything else that wants to know.

(defvar *stop* nil
  "True once the service has been told to stop.")

(defvar *reload* nil
  "True once the service has been told to read its configuration again.")

(defun handle-signals ()
  "Arrange for SIGTERM and SIGINT to stop the service, and SIGHUP to make it
read its configuration again.  Each handler only sets a flag, which the
service's own loop looks at, since a signal can arrive in the middle of
anything.  Windows has none of these signals; there, Ctrl-C stops camp
watch at once, and a service manager stops it as Stage 7 describes."
  #+(and sbcl unix)
  (progn
    (sb-sys:enable-interrupt sb-unix:sigterm
                             (lambda (&rest arguments)
                               (declare (ignore arguments))
                               (setf *stop* t)))
    (sb-sys:enable-interrupt sb-unix:sigint
                             (lambda (&rest arguments)
                               (declare (ignore arguments))
                               (setf *stop* t)))
    (sb-sys:enable-interrupt sb-unix:sighup
                             (lambda (&rest arguments)
                               (declare (ignore arguments))
                               (setf *reload* t))))
  #-(and sbcl unix)
  nil)

(defun status (camp low-days)
  "Return CAMP's status, as a hash table for com.inuoe.jzon, with the stores
that will last fewer than LOW-DAYS days under \"low\"."
  (let ((status (make-hash-table :test #'equal)))
    (setf (gethash "day" status) (camp-day camp)
          (gethash "members" status) (headcount camp)
          (gethash "stores" status)
          (coerce (loop for store in (camp-stores camp)
                        collect (let ((entry (make-hash-table :test #'equal)))
                                  (setf (gethash "store" entry) (store-name store)
                                        (gethash "days-left" entry)
                                        (json-value (days-left camp store)))
                                  entry))
                  'vector)
          (gethash "low" status)
          (coerce (loop for store in (camp-stores camp)
                        for days = (days-left camp store)
                        when (and days (< days low-days))
                          collect (store-name store))
                  'vector))
    status))

(defun serve-status (socket file low-days)
  "Answer each connection to SOCKET with the status of the records in FILE,
as one line of JSON, until the service is told to stop.  LOW-DAYS is a
function that returns the current threshold for a low store."
  (loop until *stop*
        do (when (usocket:wait-for-input socket :timeout 0.5 :ready-only t)
             (let ((connection (usocket:socket-accept socket)))
               (unwind-protect
                    (let ((stream (usocket:socket-stream connection)))
                      (handler-case
                          (progn
                            (com.inuoe.jzon:stringify
                             (status (load-camp file) (funcall low-days))
                             :stream stream)
                            (terpri stream)
                            (finish-output stream))
                        (error (condition)
                          (log:error "Couldn't answer a status request: ~A"
                                     condition))))
                 (usocket:socket-close connection))))))

(defun check-stores (file low-days warned)
  "Read the records in FILE, and warn about each store that will last fewer
than LOW-DAYS days, unless WARNED, a hash table from each store's name to
the days left when it was last warned about, says that nothing's changed."
  (handler-case
      (let ((camp (load-camp file)))
        (dolist (store (camp-stores camp))
          (let ((days (days-left camp store)))
            (cond ((and days (< days low-days))
                   (unless (eql days (gethash (store-name store) warned))
                     (log:warn "~A will last ~D day~:P." (store-name store) days)
                     (setf (gethash (store-name store) warned) days)))
                  (t
                   (remhash (store-name store) warned))))))
    (error (condition)
      (log:error "Couldn't read ~A: ~A" (uiop:native-namestring file) condition))))

(defun watch/handler (command)
  "Run the service until it's told to stop."
  (let* ((file (camp-file command))
         (port (clingon:getopt command :port))
         (interval (clingon:getopt command :interval))
         (low-days (clingon:getopt command :low-days))
         (warned (make-hash-table :test #'equal))
         (socket (handler-case (usocket:socket-listen "127.0.0.1" port
                                                      :reuse-address t)
                   (error (condition)
                     (fail +exit-io+ "can't listen on port ~D: ~A" port condition))))
         (server nil))
    ;; A service's log goes to standard error, and only there, where
    ;; systemd, launchd and a terminal all find it; systemd adds the time
    ;; to each line.  log4cl starts with an appender of its own, which
    ;; writes to standard output, so that goes first.
    (log4cl:remove-all-appenders log4cl:*root-logger*)
    (log:config :info :stream *error-output* :immediate-flush :pattern "%p %m%n")
    (setf *stop* nil
          *reload* nil)
    (handle-signals)
    (setf server (bt2:make-thread
                  (lambda () (serve-status socket file (lambda () low-days)))
                  :name "camp status"))
    (log:info "Watching ~A every ~D second~:P; status on 127.0.0.1:~D."
              (uiop:native-namestring file) interval port)
    (unwind-protect
         (loop with next = 0
               until *stop*
               do (when *reload*
                    (setf *reload* nil
                          *config* (read-config)
                          interval (setting :interval interval)
                          low-days (setting :low-days low-days))
                    (log:info "Read the configuration again: every ~D second~:P, ~
                               warning under ~D day~:P."
                              interval low-days)
                    (setf next 0))
                  (when (>= (get-universal-time) next)
                    (check-stores file low-days warned)
                    (setf next (+ (get-universal-time) interval)))
                  (sleep 0.2))
      (setf *stop* t)
      (bt2:join-thread server)
      (usocket:socket-close socket)
      (log:info "Stopped."))))

(defun watch/command ()
  "Return the command that runs camp as a service."
  (clingon:make-command
   :name "watch"
   :description "run as a service: watch the stores, and answer status requests"
   :options (list (clingon:make-option
                   :integer
                   :description "the local port to answer status requests on"
                   :long-name "port"
                   :env-vars '("CAMP_PORT")
                   :initial-value (setting :port 4747)
                   :key :port)
                  (clingon:make-option
                   :integer
                   :description "seconds between checks of the stores"
                   :long-name "interval"
                   :initial-value (setting :interval 60)
                   :key :interval)
                  (clingon:make-option
                   :integer
                   :description "warn about stores that will last fewer days than this"
                   :long-name "low-days"
                   :initial-value (setting :low-days 3)
                   :key :low-days))
   :handler #'watch/handler))

(defun status/command ()
  "Return the command that asks a running service for the camp's status."
  (clingon:make-command
   :name "status"
   :description "ask camp watch for the camp's status"
   :options (list (clingon:make-option
                   :integer
                   :description "the port that camp watch answers on"
                   :long-name "port"
                   :env-vars '("CAMP_PORT")
                   :initial-value (setting :port 4747)
                   :key :port))
   :handler (lambda (command)
              (let ((port (clingon:getopt command :port)))
                (handler-case
                    (usocket:with-client-socket (socket stream "127.0.0.1" port)
                      (write-line (read-line stream)))
                  (usocket:socket-error ()
                    (fail +exit-unavailable+ "camp watch isn't answering on port ~D"
                          port)))))))
```

In `src/cli.lisp`, add a constant for the new exit code, after `+exit-data+`:

```lisp
(defconstant +exit-unavailable+ 69 "A service wasn't available (EX_UNAVAILABLE).")
```

And add the two new commands to `top-level/command`'s subcommands:

```lisp
(defun top-level/command ()
  "Return camp's top-level command."
  (clingon:make-command
   :name "camp"
   :version "0.1.0"
   :description "the camp's toolkit: a roster, the stores, and a log"
   :authors '("The reader of Learn Lisp The Hard Way")
   :license "MIT"
   :options (list (clingon:make-option
                   :string
                   :description "the file of the camp's records"
                   :short-name #\f
                   :long-name "file"
                   :env-vars '("CAMP_FILE")
                   :initial-value (setting :file (uiop:native-namestring (default-file)))
                   :key :file)
                  (clingon:make-option
                   :enum
                   :description "how to print listings"
                   :long-name "format"
                   :items '(("text" . :text) ("json" . :json) ("tsv" . :tsv))
                   :env-vars '("CAMP_FORMAT")
                   :initial-value (setting :format "text")
                   :key :format))
   :handler (lambda (command)
              (clingon:print-usage command *standard-output*))
   :sub-commands (list (roster/command) (stores/command) (day/command)
                       (log/command) (watch/command) (status/command))))
```

A signal can arrive at any moment, in the middle of anything, so each handler only sets a flag, and the service's own loop, which wakes five times a second, looks at the flags between checks.  Doing real work in a signal handler, such as reading a file or writing a log, risks doing it in the middle of something else that the program was doing.  The status socket is served by a thread of its own, which waits for a connection for half a second at a time, so that it notices the flag too; when the loop ends, `unwind-protect` makes sure that the thread is joined and the socket closed, whatever ended it.

log4cl starts with an appender of its own, on standard output, so `watch/handler` removes it before adding one on standard error; otherwise every line of the log would appear twice, once on each stream.  The pattern `%p %m%n` is the level and the message, with no time, since systemd and launchd add their own.

##### On the Command Line

From `~/quicklisp/local-projects/camp`.  The service would normally run in a terminal of its own, or under a service manager; here it runs in the background, with its log in a file:

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "camp" :silent t)' --eval '(asdf:make "camp")' > /dev/null
$ bin/camp roster add "Rod Walker" --role captain && bin/camp roster add Jack && bin/camp roster add "Caroline Mshiyeni"
$ bin/camp stores add flour 30 --unit kg --per-head 1/2 && bin/camp stores add salt 2 --unit kg --per-head 0.1
$ bin/camp watch --interval 5 --low-days 7 > /dev/null 2> watch.log & echo $! > watch.pid
$ sleep 2; bin/camp status
$ bin/camp status | jq -r '.low[]'
$ mkdir -p ~/.config/camp && echo '(:low-days 25)' > ~/.config/camp/config.sexp
$ kill -HUP $(cat watch.pid); sleep 6
$ kill -TERM $(cat watch.pid); sleep 1; bin/camp status; echo "exit code: $?"
$ cat watch.log
$ rm watch.log watch.pid ~/.config/camp/config.sexp
```

##### What You Should See

```
$ bin/camp watch --interval 5 --low-days 7 > /dev/null 2> watch.log & echo $! > watch.pid

$ sleep 2; bin/camp status
{"day":1,"members":3,"stores":[{"store":"flour","days-left":20},{"store":"salt","days-left":6}],"low":["salt"]}

$ bin/camp status | jq -r '.low[]'
salt

$ mkdir -p ~/.config/camp && echo '(:low-days 25)' > ~/.config/camp/config.sexp

$ kill -HUP $(cat watch.pid); sleep 6

$ kill -TERM $(cat watch.pid); sleep 1; bin/camp status; echo "exit code: $?"
camp: camp watch isn't answering on port 4747
exit code: 69

$ cat watch.log
INFO Watching /home/you/.local/share/camp/camp.sexp every 5 seconds; status on 127.0.0.1:4747.
WARN salt will last 6 days.
INFO Read the configuration again: every 5 seconds, warning under 25 days.
WARN flour will last 20 days.
INFO Stopped.

$ rm watch.log watch.pid ~/.config/camp/config.sexp
```

The service warned about the salt, which will last 6 days, fewer than the 7 that `--low-days` set; then, after `SIGHUP`, it read the configuration again, which raised the threshold to 25 days, and checked the stores at once, so it warned about the flour too.  `SIGTERM` stopped it, cleanly: its last line is its own, and `camp status` finds nothing to ask, so it exits with 69, `EX_UNAVAILABLE`.

##### Under systemd and launchd

Create `service/camp-watch.service`, a systemd unit for your own user, which needs no administrator:

```ini
# camp-watch.service: camp watch as a systemd user service.
# Copy it to ~/.config/systemd/user/, then run:
#   systemctl --user daemon-reload
#   systemctl --user enable --now camp-watch

[Unit]
Description=camp watch: the camp's stores and status
Documentation=man:camp(1)

[Service]
# %h is your home directory; camp watch stays in the foreground, and
# systemd keeps it in the background.
ExecStart=%h/.local/bin/camp watch
ExecReload=/bin/kill -HUP $MAINPID
Restart=on-failure

[Install]
WantedBy=default.target
```

And `service/org.example.camp.watch.plist`, a launchd agent for macOS:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<!-- camp watch as a launchd agent.  Copy it to ~/Library/LaunchAgents/,
     change /Users/you to your home folder, then run:
       launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/org.example.camp.watch.plist -->
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>org.example.camp.watch</string>
  <key>ProgramArguments</key>
  <array>
    <string>/Users/you/.local/bin/camp</string>
    <string>watch</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <dict>
    <key>SuccessfulExit</key>
    <false/>
  </dict>
  <key>StandardErrorPath</key>
  <string>/Users/you/Library/Logs/camp-watch.log</string>
</dict>
</plist>
```

Both run `camp watch` from `~/.local/bin`, where Stage 6 installs the program.  systemd sends `SIGTERM` to stop a service, and `ExecReload` sends `SIGHUP` when you run `systemctl --user reload camp-watch`; launchd sends `SIGTERM` too.  `Restart=on-failure` and launchd's `KeepAlive` with `SuccessfulExit` set to false start it again if it fails, but not if it was stopped.  With systemd, `journalctl --user -u camp-watch` shows its log, with a time on each line; with launchd, the log goes to the file that `StandardErrorPath` names.

`systemd-analyze verify --user` reads the unit without starting it, and its only complaint is that `man camp` doesn't exist yet, which the Extra Credit Project fixes.

<!-- TODO(verify): run camp watch under systemd as a user service (enable, reload, stop, journalctl), and under launchd on macOS (launchctl bootstrap, bootout, the log file). -->

#### Stage 6: Standalone Binaries with Deploy

The program from Stage 3 works, but it isn't ready to give to anyone.  It was saved with everything that was loaded when it was built, including ASDF, which, when the program starts, still knows where your Quicklisp is; and if `camp` used a foreign library, through CFFI, it would look for it where it was when the program was built.  Deploy, which Chapter 3.4 used for the flight planner, takes care of both: it gathers every foreign library that's been loaded into a folder beside the program, makes the program look for them there, and clears ASDF's knowledge of your computer before the image is saved.  It also has a mode for console programs, `deploy-console-op`, which keeps Deploy's own messages out of the program's output.

##### In the File

Change `camp.asd`, so that the program is a system of its own, `camp/app`, and the library, `camp`, can be loaded without Deploy, as Stage 8 needs.  The `camp` system loses its build options:

```lisp
(asdf:defsystem "camp"
  :description "The camp's toolkit: a roster, the stores, and a log."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("uiop" "clingon" "com.inuoe.jzon" "bordeaux-threads" "usocket"
               "log4cl")
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "records")
                             (:file "cli")
                             (:file "watch"))))
  :in-order-to ((test-op (test-op "camp/tests"))))
```

And `camp/app` goes after it, before `camp/tests`:

```lisp
(asdf:defsystem "camp/app"
  :description "camp as a program of its own, built with Deploy."
  :defsystem-depends-on ("deploy")
  :depends-on ("camp")
  :components ((:module "src"
                :components ((:file "deploy"))))
  :build-operation "deploy-console-op"
  :build-pathname "camp"
  :entry-point "camp/cli:main")
```

Create `src/deploy.lisp`:

```lisp
;;;; src/deploy.lisp

(in-package #:camp/cli)

;;; camp loads no foreign libraries of its own, so Deploy has nothing to
;;; copy beside it, except on Windows: there, Deploy expects SBCL to need
;;; libwinpthread-1.dll, as builds made with MinGW once did, but the
;;; official installer for SBCL 2.7.0 has no such file, so Deploy is told
;;; not to look for it, as in Chapter 3.4.

#+(and sbcl (or win32 windows))
(deploy:define-library deploy::libwinpthread :dont-deploy t)

;;; When the program starts, Deploy walks the whole heap to point the
;;; source locations of every definition at a sources/ folder beside the
;;; program, for the debugger.  camp doesn't ship its sources, and with
;;; Deploy of the 2026-12-26 Quicklisp dist, that walk crashes the
;;; program when it's started by its bare name, through PATH, from any
;;; folder but the root, as every installed program is.  So it's
;;; switched off, which also makes camp start sooner.

(deploy:remove-hook :boot 'deploy:transform-source-locations :disable t)
```

The second form there is a workaround for a bug, and the reason to test a program the way that its users will run it.  When a program built by Deploy starts, Deploy works out its folder from the name that it was started by, and, if that name has no folder in it, as when a shell finds `camp` through `PATH`, it uses the current folder instead.  Then it walks the whole heap, to point every definition's source location at a `sources/` folder beside the program; and with the Deploy in the 2026-12-26 Quicklisp dist, that walk crashed `camp`, with a memory fault, whenever it was started by its bare name from any folder but `/`, which is how every installed program is started.  Running `bin/camp` from the project's folder never showed it.  `camp` doesn't ship its sources, so it switches that boot hook off, with Deploy's own `remove-hook`; and as the table below shows, not walking the heap also makes it start six times sooner.

##### On the Command Line

From `~/quicklisp/local-projects/camp`:

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "camp/app" :silent t)' --eval '(asdf:make "camp/app")' 2>&1 | tail -n 12
$ du -h bin/*
$ time (for i in $(seq 100); do bin/camp --version > /dev/null; done)
$ mkdir -p ~/.local/bin && cp bin/camp ~/.local/bin/
$ cd ~ && PATH=~/.local/bin:$PATH camp --version
$ xz -9 -c bin/camp | wc -c
$ sbcl --noinform --non-interactive --eval '(ql:quickload "camp/tests" :silent t)' --eval '(asdf:test-system "camp")' 2>&1 | tail -n 4
```

##### What You Should See

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "camp/app" :silent t)' --eval '(asdf:make "camp/app")' 2>&1 | tail -n 12
   -> Will load the following foreign libs on boot:
      NIL
 ==> Deploying files to /home/you/quicklisp/local-projects/camp/bin/
   -> Running DEPLOY/DEPLOY:FOREIGN-LIBRARIES
   -> Running DEPLOY/DEPLOY:PATCH-SONAMES
 ==> Running build hooks.
   -> Running BUILD/DEPLOY::UIOP
   -> Running BUILD/DEPLOY:SOURCE-CHECKSUM
   -> Running BUILD/DEPLOY::FINALIZE-CLOS
   -> Running BUILD/DEPLOY:FOREIGN-LIBRARIES
   -> Running BUILD/DEPLOY:CLEAR-ASDF
 ==> Dumping image to /home/you/quicklisp/local-projects/camp/bin/camp

$ du -h bin/*
64M	bin/camp

$ time (for i in $(seq 100); do bin/camp --version > /dev/null; done)

real	0m0.448s
user	0m0.296s
sys	0m0.160s

$ mkdir -p ~/.local/bin && cp bin/camp ~/.local/bin/

$ cd ~ && PATH=~/.local/bin:$PATH camp --version
camp version 0.1.0

$ xz -9 -c bin/camp | wc -c
10538732

$ sbcl --noinform --non-interactive --eval '(ql:quickload "camp/tests" :silent t)' --eval '(asdf:test-system "camp")' 2>&1 | tail -n 4
    Pass: 31 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)
```

##### Size and Start-Up Time

SBCL can compress the image that it saves, with zstd, if it was built with `--with-sb-core-compression`, which the binaries from sbcl.org weren't.  Deploy compresses the image whenever SBCL can, so to compare the two, build SBCL from its source with that option, and build `camp/app` with it:

```
$ sbcl --noinform --non-interactive --eval '(print (find :sb-core-compression *features*))'

:SB-CORE-COMPRESSION 

$ sbcl --noinform --non-interactive --eval '(ql:quickload "camp/app" :silent t)' --eval '(asdf:make "camp/app")' > /dev/null 2>&1

$ du -h bin/*
16M	bin/camp
740K	bin/libzstd.so.1.5.5

$ time (for i in $(seq 100); do bin/camp --version > /dev/null; done)

real	0m6.474s
user	0m4.883s
sys	0m1.602s
```

| Build | Size | 100 starts |
|---|---|---|
| `program-op`, Stage 5 | 53 MB | 2.3 s |
| Deploy, before the workaround | 64 MB | 3.0 to 3.3 s |
| Deploy, uncompressed | 64 MB | 0.46 s |
| Deploy, compressed | 16 MB, and 740 KB for `libzstd` beside it | 6.0 to 6.5 s |
| Deploy, uncompressed, in an `xz` archive | 10.6 MB to download | 0.46 s, once unpacked |

A compressed image is a quarter of the size, and starts more than ten times more slowly, since every start decompresses the whole image before it runs anything.  For a command that a script might run hundreds of times, 65 milliseconds a start is too slow, while 5 milliseconds is as fast as most programs written in C.  And the download doesn't need the compressed image at all: an archive of the uncompressed program is smaller still, and costs nothing when the program starts.  So `camp` ships uncompressed, in a compressed archive or package, which is how Stage 9 packages it.

Deploy also copied `libzstd` beside the compressed program, since the runtime of an SBCL built with compression needs it.  Whether the program finds that copy on a computer without its own `libzstd` is worth checking before you ship a compressed build.

<!-- TODO(verify): run the compressed build on a computer without libzstd installed. -->

#### Stage 7: Building for Every Platform

An SBCL program only runs on the operating system and the processor that it was built on, so a Windows program has to be built on Windows, and a Mac program on a Mac.  The simplest way to build for all three, without owning all three, is a CI service.

##### On Windows

Build `camp` on Windows the same way, with SBCL for Windows and Quicklisp:

```
sbcl --non-interactive --eval "(ql:quickload \"camp/app\")" --eval "(asdf:make \"camp/app\")"
```

That makes `bin\camp.exe`, which works as it does on Linux; this is from SBCL for Windows under Wine, with the exit code of each command in brackets:

```
> camp.exe roster add "Rod Walker" --role captain
[exit 0]
> camp.exe roster add Jack
[exit 0]
> camp.exe roster
Rod Walker  captain
Jack
[exit 0]
> camp.exe roster add jack
camp: jack is already on the roster.
[exit 1]
> camp.exe stores add flour 30 --unit kg --per-head 1/2
[exit 0]
> camp.exe --format json stores
[
  {
    "store": "flour",
    "quantity": 30,
    "unit": "kg",
    "days-left": 30
  }
]
[exit 0]
```

The records are in `AppData\Local\camp\camp.sexp`, in your user's folder, where UIOP's `xdg-data-home` puts them on Windows.  Windows has none of the signals that `camp watch` handles, so `handle-signals` does nothing there, and `main` leaves `SIGPIPE` alone: Ctrl-C reaches SBCL as an interrupt, which clingon handles by unwinding, so `watch/handler`'s `unwind-protect` still closes the socket, and the program exits with 130.

<!-- TODO(verify): build and run camp on Windows itself, with PowerShell, where $LASTEXITCODE holds each exit code; and stop camp watch there with Ctrl-C. -->

##### In CI

Create `.github/workflows/build.yml`:

```yaml
# Builds camp on Linux, macOS and Windows, since an SBCL program only
# runs on the platform it was built on, and keeps each one as an
# artifact of the run.

name: build

on:
  push:
    tags: ["v*"]
  workflow_dispatch:

jobs:
  build:
    strategy:
      matrix:
        os: [ubuntu-latest, macos-latest, windows-latest]
    runs-on: ${{ matrix.os }}
    defaults:
      run:
        shell: bash
    steps:
      - uses: actions/checkout@v4

      - name: Install SBCL on Linux
        if: runner.os == 'Linux'
        run: sudo apt-get update && sudo apt-get install -y sbcl

      - name: Install SBCL on macOS
        if: runner.os == 'macOS'
        run: brew install sbcl

      - name: Install SBCL on Windows
        if: runner.os == 'Windows'
        run: |
          choco install sbcl -y
          echo "C:/Program Files/Steel Bank Common Lisp" >> "$GITHUB_PATH"

      - name: Install Quicklisp
        run: |
          curl -O https://beta.quicklisp.org/quicklisp.lisp
          sbcl --non-interactive --load quicklisp.lisp \
               --eval '(quicklisp-quickstart:install)'

      - name: Build camp
        run: |
          sbcl --non-interactive --load ~/quicklisp/setup.lisp \
               --eval '(asdf:load-asd (merge-pathnames "camp.asd" (uiop:getcwd)))' \
               --eval '(ql:quickload "camp")' \
               --eval '(asdf:make "camp/app")'

      - name: Test camp
        run: |
          sbcl --non-interactive --load ~/quicklisp/setup.lisp \
               --eval '(asdf:load-asd (merge-pathnames "camp.asd" (uiop:getcwd)))' \
               --eval '(ql:quickload "camp/tests")' \
               --eval '(asdf:test-system "camp")'

      - uses: actions/upload-artifact@v4
        with:
          name: camp-${{ runner.os }}
          path: bin/
```

Each job installs SBCL with the platform's own package manager, so the three builds use different versions of SBCL, whichever each one packages.  The tests run on all three, and the program tests find `bin/camp.exe` on Windows.  They call `env` to set `CAMP_FILE`, which Git for Windows provides in the runner's `bash`.

<!-- TODO(verify): run the workflow on GitHub; in particular the Chocolatey package for SBCL and its install folder, and whether the program tests find env on Windows. -->

##### A Windows Service

Windows' Service Control Manager doesn't run an ordinary program as a service: a service has to answer the manager's own messages, through the Windows API.  LispWorks can deliver a real service, as Stage 8 shows; with SBCL, the practical way is a *service wrapper*, a small program that answers the manager, and runs yours.  WinSW (MIT) is one, configured by an XML file beside it.  Create `service/camp-watch.xml`:

```xml
<!-- camp-watch.xml: camp watch as a Windows service, through WinSW.
     Put it beside camp.exe and a copy of WinSW renamed camp-watch.exe,
     then, from an administrator's prompt:
       camp-watch.exe install
       camp-watch.exe start -->
<service>
  <id>camp-watch</id>
  <name>camp watch</name>
  <description>Watches the camp's stores, and answers status requests.</description>
  <executable>%BASE%\camp.exe</executable>
  <arguments>watch</arguments>
  <!-- WinSW sends Ctrl+C to stop the service, and waits this long
       before it ends the process. -->
  <stoptimeout>15 sec</stoptimeout>
  <onfailure action="restart" delay="10 sec"/>
  <log mode="roll"/>
</service>
```

When the service is stopped, WinSW sends `camp.exe` a Ctrl-C first, which `camp watch` handles by unwinding and closing its socket, and only ends the process if it hasn't exited within `stoptimeout`.

<!-- TODO(verify): install and run camp watch as a service with WinSW 2.12, and check that it stops cleanly. -->

##### Signing

A program downloaded from the Internet that isn't signed meets resistance on both Windows and macOS: Windows' SmartScreen warns before it runs, and macOS's Gatekeeper refuses to run it at all, unless the user knows how to tell it otherwise.  On Windows, sign `camp.exe` with a code-signing certificate, using `signtool` from the Windows SDK:

```
signtool sign /fd SHA256 /tr http://timestamp.digicert.com /td SHA256 /a bin\camp.exe
```

On macOS, sign it with a Developer ID certificate, with the hardened runtime, which notarization requires, and send it to Apple's notary service:

```
codesign --sign "Developer ID Application: Your Name (TEAMID)" --options runtime \
         --entitlements packaging/macos/entitlements.plist --timestamp bin/camp
ditto -c -k bin/camp camp.zip
xcrun notarytool submit camp.zip --keychain-profile notary --wait
```

The hardened runtime forbids a program to write machine code into memory and run it, which SBCL does all the time, so `camp` has to ask for that with two entitlements, from Deploy's own `entitlements.plist`.  Create `packaging/macos/entitlements.plist`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<!-- What camp needs from macOS's hardened runtime, which notarization
     requires: SBCL writes machine code into memory as it runs, which
     the hardened runtime forbids unless the program asks for it.
     These are two of the entitlements in Deploy's own entitlements.plist. -->
<plist version="1.0">
<dict>
  <key>com.apple.security.cs.allow-jit</key><true/>
  <key>com.apple.security.cs.allow-unsigned-executable-memory</key><true/>
</dict>
</plist>
```

<!-- TODO(verify): sign and notarize camp on macOS, and sign camp.exe on Windows; the timestamp server is an example, and should be your certificate authority's. -->

#### Stage 8: Delivery in LispWorks

LispWorks Delivery makes a program from a running LispWorks, as `save-lisp-and-die` does, but first it *shakes the tree*: it removes everything that the program can't reach from its main function, more of it at each level from 0 to 5.  So a delivered program can be much smaller than a saved SBCL image.

<!-- TODO(verify): every step of this stage, with LispWorks 8.1.  It follows the Delivery User Guide, Chapter 2 and Section 5.2 (the :console keyword, which refers to save-image) and Chapter 7, and the LispWorks User Guide's entry for save-image.  clingon, com.inuoe.jzon, log4cl and usocket haven't been tried on LispWorks either. -->

##### In the File

Create `deliver-lispworks.lisp`, in `camp`:

```lisp
;;;; deliver-lispworks.lisp
;;;;
;;;; Delivers camp with LispWorks, from this folder, for example:
;;;;   lispworks-8-1-0-amd64-linux -build deliver-lispworks.lisp
;;;; with the delivery level in CAMP_LEVEL, from 0 (the default) to 5.

(in-package "CL-USER")

(load-all-patches)

(load (merge-pathnames "quicklisp/setup.lisp" (user-homedir-pathname)))

(ql:quickload "camp")

(let ((level (parse-integer (or (uiop:getenv "CAMP_LEVEL") "0")))
      (file (merge-pathnames #-win32 "bin/camp-lw" #+win32 "bin/camp-lw.exe"
                             (make-pathname :name nil :type nil
                                            :defaults *load-truename*))))
  (ensure-directories-exist file)
  ;; camp watch uses threads, so it needs multiprocessing; on Windows,
  ;; :console t makes a console program, which a shell waits for.
  (deliver 'camp/cli:main file level
           :multiprocessing t
           #+win32 :console #+win32 t))
```

It loads `camp`, not `camp/app`, since Deploy is only for SBCL and the other open-source implementations, and delivers `camp/cli:main` as the program's main function.  `:multiprocessing t` is needed for `camp watch`'s thread.  On Windows, `:console t` saves a console program, which a shell waits for, and whose standard streams are the console's, as they are for `bin\camp.exe`; without it, LispWorks saves a Windows program, which makes its own console window.

##### On the Command Line

From `camp`, deliver at level 0, which removes nothing, then at level 5, and compare the two with Deploy's program, by size and by start-up time, as in Stage 6.  On Linux:

```
lispworks-8-1-0-amd64-linux -build deliver-lispworks.lisp
CAMP_LEVEL=5 lispworks-8-1-0-amd64-linux -build deliver-lispworks.lisp
```

On Windows, with your LispWorks executable, such as `lw81.exe`, in place of `lispworks-8-1-0-amd64-linux`, and `set CAMP_LEVEL=5` before the second command.

Then run the tests against it, by copying it over `bin/camp`, and try `camp watch` with it, since a higher level may remove something that's only reached in a way that Delivery can't see, such as a function called by name.

<!-- TODO(verify): add the sizes and start-up times of camp delivered at levels 0 and 5 on each platform to the table in Example Implementation 3.6.3. -->

##### A Native Windows Service

LispWorks for Windows comes with an example of a program delivered as a real Windows service, which answers the Service Control Manager itself, with no wrapper.  Open its instructions with:

```lisp
(example-edit-file "delivery/ntservice/README.txt")
```

Following them, `camp watch` becomes the service's work, started when the manager starts the service, and stopped, cleanly, when the manager tells it to stop, by setting `*stop*`, as `SIGTERM` does on Unix.

<!-- TODO(verify): build camp watch as a Windows service from LispWorks' ntservice example, and describe the changes it needs here. -->

#### Stage 9: Packaging

A binary in a release on a website is a start; but people install and update their programs through package managers, `apt` on Debian and Ubuntu, Homebrew on macOS, and Scoop or winget on Windows, and a program that's in theirs is a program that they'll actually keep up to date.

##### In the File

A Debian package is a folder laid out as the files will be installed, with a `DEBIAN` folder holding its control file, packed with `dpkg-deb`.  Make a folder called `packaging/debian`, and create `packaging/debian/control`:

```
Package: camp
Version: 0.1.0-1
Architecture: amd64
Maintainer: The reader of Learn Lisp The Hard Way <you@example.org>
Section: utils
Priority: optional
Depends: libc6
Homepage: https://example.org/camp
Description: toolkit for a camp: its roster, its stores and its log
 camp keeps a camp's roster, its stores and how many days they'll last,
 and a log of its days, and can run as a service that watches the stores.
```

Create `packaging/debian/copyright`:

```
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: camp
Source: https://example.org/camp

Files: *
Copyright: 2026 The reader of Learn Lisp The Hard Way
License: MIT
 Permission is hereby granted, free of charge, to any person obtaining a
 copy of this software and associated documentation files (the "Software"),
 to deal in the Software without restriction, including without limitation
 the rights to use, copy, modify, merge, publish, distribute, sublicense,
 and/or sell copies of the Software, and to permit persons to whom the
 Software is furnished to do so, subject to the following conditions:
 .
 The above copyright notice and this permission notice shall be included
 in all copies or substantial portions of the Software.
 .
 THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.  IN NO EVENT SHALL
 THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
 FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER
 DEALINGS IN THE SOFTWARE.
```

Create `packaging/debian/changelog`:

```
camp (0.1.0-1) unstable; urgency=medium

  * First release.

 -- The reader of Learn Lisp The Hard Way <you@example.org>  Thu, 31 Dec 2026 12:00:00 -0500
```

And `packaging/debian/lintian-overrides`:

```
# An SBCL program is its runtime with the Lisp image appended, and
# strip would cut the image off, so camp's binary mustn't be stripped.
camp: unstripped-binary-or-object [usr/bin/camp]
```

The override matters.  Debian's tools strip debugging symbols from every program that they package, and `lintian`, Debian's checker for packages, complains about any program that hasn't been stripped; but an SBCL program is its runtime with the Lisp image appended to it, and `strip` would cut the image off, leaving a runtime with nothing to run.

##### On the Command Line

From `camp`, build the program, lay out the package, and build it:

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "camp/app" :silent t)' --eval '(asdf:make "camp/app")' > /dev/null
$ umask 022
$ du -h pkg/*.deb
$ lintian pkg/camp_0.1.0-1_amd64.deb
$ sudo apt-get install -y ./pkg/camp_0.1.0-1_amd64.deb 2>&1 | tail -n 2
$ cd ~ && camp --version
$ dpkg -L camp
$ tar -czf camp-0.1.0-linux-x86_64.tar.gz -C bin camp && sha256sum camp-0.1.0-linux-x86_64.tar.gz
```

##### What You Should See

```
$ umask 022
P=pkg/camp_0.1.0-1_amd64
mkdir -p $P/DEBIAN $P/usr/bin $P/usr/lib/systemd/user $P/usr/share/doc/camp \
         $P/usr/share/lintian/overrides
cp packaging/debian/control $P/DEBIAN/
install -m 755 bin/camp $P/usr/bin/
sed 's|%h/.local/bin/camp|/usr/bin/camp|' service/camp-watch.service \
    > $P/usr/lib/systemd/user/camp-watch.service
cp packaging/debian/copyright $P/usr/share/doc/camp/
gzip -9n -c packaging/debian/changelog > $P/usr/share/doc/camp/changelog.Debian.gz
cp packaging/debian/lintian-overrides $P/usr/share/lintian/overrides/camp
dpkg-deb --build --root-owner-group $P
dpkg-deb: building package 'camp' in 'pkg/camp_0.1.0-1_amd64.deb'.

$ du -h pkg/*.deb
12M	pkg/camp_0.1.0-1_amd64.deb

$ lintian pkg/camp_0.1.0-1_amd64.deb
W: camp: initial-upload-closes-no-bugs [usr/share/doc/camp/changelog.Debian.gz:1]
W: camp: no-manual-page [usr/bin/camp]

$ sudo apt-get install -y ./pkg/camp_0.1.0-1_amd64.deb 2>&1 | tail -n 2
Unpacking camp (0.1.0-1) ...
Setting up camp (0.1.0-1) ...

$ cd ~ && camp --version
camp version 0.1.0

$ dpkg -L camp
/.
/usr
/usr/bin
/usr/bin/camp
/usr/lib
/usr/lib/systemd
/usr/lib/systemd/user
/usr/lib/systemd/user/camp-watch.service
/usr/share
/usr/share/doc
/usr/share/doc/camp
/usr/share/doc/camp/changelog.Debian.gz
/usr/share/doc/camp/copyright
/usr/share/lintian
/usr/share/lintian/overrides
/usr/share/lintian/overrides/camp

$ tar -czf camp-0.1.0-linux-x86_64.tar.gz -C bin camp && sha256sum camp-0.1.0-linux-x86_64.tar.gz
add849ed5dfe045412fcb735476ea363a6133e741ba6273d8b1a5afe0219ca99  camp-0.1.0-linux-x86_64.tar.gz
```

`umask 022` makes sure that the folders and files are readable by everyone but writable only by their owner, as Debian requires; Ubuntu gives each user a `umask` of `002`, which `lintian` would complain about in every folder.  The package is 12 MB, since `dpkg-deb` compresses its contents with `xz` or `zstd`, and installs `camp` in `/usr/bin`, where it's on everyone's `PATH`, and the systemd unit where systemd looks for units that packages install for users.  `lintian`'s two warnings are expected: `initial-upload-closes-no-bugs` only matters for a package uploaded to Debian itself, whose first upload closes the bug that asked for it; and `no-manual-page` is the Extra Credit Project's job.

The tarball is what a GitHub release would offer, with its checksum, which the Homebrew formula needs.

##### Homebrew and Scoop

Homebrew installs a program from a *formula*, a small Ruby file in a *tap*, a Git repository of formulas, such as `you/homebrew-camp`.  Create `packaging/homebrew/camp.rb`:

```ruby
# camp.rb: a Homebrew formula for camp's macOS build, which installs the
# binary from the release, instead of building it.
class Camp < Formula
  desc "Camp's toolkit: a roster, the stores, and a log"
  homepage "https://example.org/camp"
  url "https://example.org/camp/releases/download/v0.1.0/camp-0.1.0-macos-arm64.tar.gz"
  sha256 "REPLACE-WITH-THE-SHA-256-OF-THE-TARBALL"
  license "MIT"

  def install
    bin.install "camp"
  end

  service do
    run [opt_bin/"camp", "watch"]
    keep_alive true
    log_path var/"log/camp-watch.log"
    error_log_path var/"log/camp-watch.log"
  end

  test do
    assert_match "camp version 0.1.0", shell_output("#{bin}/camp --version")
  end
end
```

With the formula in your tap, `brew install you/camp/camp` installs it, `brew test camp` runs its test, and `brew services start camp` runs `camp watch` under launchd, from the formula's `service` block, so the launchd agent in Stage 5 is only needed when `camp` isn't installed with Homebrew.

Scoop does the same on Windows, from a JSON *manifest* in a *bucket*, a Git repository of manifests.  Create `packaging/scoop/camp.json`:

```json
{
    "version": "0.1.0",
    "description": "The camp's toolkit: a roster, the stores, and a log",
    "homepage": "https://example.org/camp",
    "license": "MIT",
    "architecture": {
        "64bit": {
            "url": "https://example.org/camp/releases/download/v0.1.0/camp-0.1.0-windows-x86_64.zip",
            "hash": "REPLACE-WITH-THE-SHA-256-OF-THE-ZIP"
        }
    },
    "bin": "camp.exe"
}
```

With the manifest in your bucket, `scoop bucket add camp https://example.org/scoop-camp` and `scoop install camp` install it, and put `camp` on the user's `PATH`.

<!-- TODO(verify): the Homebrew formula on macOS, with brew install, brew test and brew services, and the Scoop manifest on Windows; the URLs and checksums are placeholders for a real release. -->

<ul class="pager">
  <li class="previous"><a href="/book/3-06-01-shipping-lisp-binaries/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-06-03-camps-toolkit/">Next &raquo;</a><li>
</ul>
