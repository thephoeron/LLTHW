<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-04-00-gui/">Cross-Platform Desktop Applications</a></li>
  <li class="active">A Native Interface Layer in Lisp</li>
</ol>

## Project 3.4.2

# A Native Interface Layer in Lisp

<!-- Every Linux transcript below was replayed on 2026-12-31 with SBCL 2.7.0 and the 2026-12-26 Quicklisp dist, on Ubuntu 24.04 with GTK 4.14, under Xvfb with the Openbox window manager; each stage against a snapshot of both projects as they stand at the end of that stage, with an empty ASDF cache.  The Windows transcript in Stage 4, and the Windows screenshots, come from SBCL 2.7.0 for Windows under Wine 9.0 on the same computer, which is not the same as Windows itself: TODO(verify) on Windows, and replace the screenshots with ones taken there.  Stage 5's Cocoa backend has been compiled on Linux, but never run: TODO(verify) on macOS.  Stage 8's CAPI version and Stage 9's LispWorks Delivery script haven't been run at all: TODO(verify) with LispWorks 8.1.  Object addresses, and the dots that Quicklisp prints while it loads, will be different on your computer. -->

In *Rocket Ship Galileo*, three boys and a physicist build a rocket and fly it to the Moon, and the trip has to be worked out before they go: how fast the Galileo has to leave the Earth, in which direction, and whether a burn on the way will be needed.  In this Project, you'll write the planner that works it out, with a window to type the plan into, a chart of the course from the Earth to the Moon, and the menus and dialogs that any desktop application has.  And you'll write the library that it's written with, Galileo, a small native interface layer in Lisp, with CAPI's architecture.

The planner is the smaller part.  Its core, the plan and its physics, knows nothing about windows, and its window is written once, against Galileo's front end, so that it runs unchanged on every backend.  Most of the work is in Galileo itself: a front end of CLOS classes, a protocol of generic functions that every backend implements, and four backends, one that draws nothing, for testing, and one each for GTK4, Win32 and Cocoa.  The Extra Credit Project adds a fifth, for a text terminal.

### Requirements

* The Galileo's flight planner: a flight plan, made of a launch speed, a launch angle and a burn, whose course from the Earth to the Moon the planner works out and draws
* A portable core, with no interface code in it, and tests that need no display
* An interface library, Galileo, with:
    * A front end of CLOS classes, in the spirit of CAPI's: an interface, which is a top-level window, labels, buttons, text fields, layouts that arrange them, a menu bar with menus and items, an output pane to draw in, and dialogs for messages and files
    * A backend protocol of generic functions, so that the front end never calls a platform directly
    * A backend for each platform, calling its own interface through CFFI: GTK4 on Linux, Win32 and GDI on Windows, and Cocoa through the Objective-C runtime on macOS
    * One drawing interface for the output pane, the same on every platform
* The planner's window written once, against the front end, and run unchanged on all three platforms
* Shipped as a standalone program for each platform

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp, and LispWorks 8.1 for Stages 8 and 9.  The core and the front end are portable Common Lisp; each backend is portable Lisp that calls one platform through CFFI.
* Open source: **CFFI** (MIT), for the backends, with **cffi-libffi** for the Cocoa backend, which also needs **libffi** (MIT), included with macOS; **bordeaux-threads** (MIT), for the event loop's thread; **float-features** (zlib), since GTK and AppKit raise floating-point exceptions that SBCL would otherwise trap; **trivial-main-thread** (zlib), for AppKit, which only runs in the main thread; **Deploy** (zlib), for the standalone programs; **FiveAM** (BSD), for the tests; and on Linux, the **GTK4** libraries (LGPL), version 4.10 or later, which your distribution packages, such as `libgtk-4-1` on Debian and Ubuntu.
* Each platform's own interface, with its documentation: **Win32** and **GDI**, documented by Microsoft; **AppKit** and the **Objective-C runtime**, documented by Apple; and **GTK4**, documented by the GNOME project.
* Commercial: **LispWorks** 8.1 with **CAPI**, for Stage 8, and its HobbyistDV, Professional or Enterprise edition for **LispWorks Delivery**, in Stage 9.

Every Lisp library is in Quicklisp.  You'll keep the two projects side by side in `~/quicklisp/local-projects/`, so that Quicklisp finds them: `galileo`, the library, and `flight-planner`, the application.

### Building It

#### Stage 1: The Core

Before there's any window, there's the problem the window is for.  The planner's core works out the Galileo's course from its flight plan, and everything about it can be tested at the REPL, without a display, which is the point: the parts of a desktop application that aren't the interface shouldn't need one.

The physics is the simplest that still gets the Galileo to the Moon.  The Earth sits at the origin, the Moon goes round it in a circle, and the Galileo, which weighs nothing next to either of them, is pulled toward each by its gravity, which falls off as the square of the distance between them.  Positions, velocities and accelerations are vectors, as in Exercise 1.27.12, kept as pairs of numbers, and the course is found by adding up change, as in Exercise 1.27.21, one minute at a time, with the *velocity Verlet* method: each step moves the Galileo by its velocity and half its acceleration, works out the acceleration at its new position, and then changes the velocity by the average of the old and new accelerations, which keeps a long course much more accurate than adding the acceleration and the velocity one after the other would.  The flight ends when the Galileo hits the Earth or the Moon, goes twice as far as the Moon, or has been going for ten days.

##### In the File

Make a folder called `flight-planner` in `~/quicklisp/local-projects/`, with folders called `src` and `tests` inside it, and create `flight-planner.asd`:

```lisp
;;;; flight-planner.asd

(asdf:defsystem "flight-planner"
  :description "The flight planner of the rocket ship Galileo."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "plan")
                             (:file "course")
                             (:file "files"))))
  :in-order-to ((test-op (test-op "flight-planner/tests"))))

(asdf:defsystem "flight-planner/tests"
  :description "Tests for the flight planner's core."
  :depends-on ("flight-planner" "fiveam")
  :components ((:module "tests"
                :components ((:file "core"))))
  :perform (test-op (op c)
             (uiop:symbol-call :fiveam :run! :flight-planner)))
```

Then the package, `src/package.lisp`:

```lisp
;;;; src/package.lisp

(defpackage #:flight-planner
  (:use #:cl)
  (:export #:flight-plan
           #:launch-speed
           #:launch-angle
           #:burn-time
           #:burn-speed
           #:+earth-radius+
           #:+moon-radius+
           #:+moon-distance+
           #:moon-position
           #:course
           #:course-points
           #:course-outcome
           #:course-duration
           #:closest-approach
           #:world-to-pane
           #:save-plan
           #:load-plan))
```

A flight plan is a CLOS class, as you'd expect from Chapter 2.5, with a launch speed in kilometres per second, an angle above the horizon in degrees, and a burn that changes the Galileo's speed by so many kilometres per second, so many hours into the flight.  Create `src/plan.lisp`:

```lisp
;;;; src/plan.lisp

(in-package #:flight-planner)

(defclass flight-plan ()
  ((launch-speed :initarg :launch-speed
                 :initform 10.9d0
                 :accessor launch-speed
                 :documentation "Speed at launch, in kilometres per second.")
   (launch-angle :initarg :launch-angle
                 :initform 0d0
                 :accessor launch-angle
                 :documentation "Angle of launch above the horizon, in degrees.")
   (burn-time :initarg :burn-time
              :initform 0d0
              :accessor burn-time
              :documentation "Hours after launch at which the rocket fires
again, or zero for no burn.")
   (burn-speed :initarg :burn-speed
               :initform 0d0
               :accessor burn-speed
               :documentation "Change in speed from the burn, in kilometres
per second; negative to slow down."))
  (:documentation "A plan for the Galileo's flight from the Earth to the Moon."))

(defmethod print-object ((plan flight-plan) stream)
  (print-unreadable-object (plan stream :type t)
    (format stream "~,2F km/s at ~,1F°"
            (launch-speed plan) (launch-angle plan))))
```

The physics is in `src/course.lisp`.  `world-to-pane` is the one function in the core that knows anything about drawing, and all it knows is how to map the plan's own coordinates, in kilometres, onto a rectangle of a given size, with the Earth in the middle and *y* going down the rectangle instead of up, as it does on almost every screen.  It doesn't know what draws the rectangle:

```lisp
;;;; src/course.lisp

(in-package #:flight-planner)

;;; The Earth sits at the origin, and the Moon goes round it in a
;;; circle.  Distances are in kilometres and times in seconds.

(defconstant +earth-radius+ 6371d0
  "The radius of the Earth, in kilometres.")

(defconstant +earth-mu+ 398600.4d0
  "The Earth's gravitational parameter, in cubic kilometres per second squared.")

(defconstant +moon-radius+ 1737.4d0
  "The radius of the Moon, in kilometres.")

(defconstant +moon-mu+ 4902.8d0
  "The Moon's gravitational parameter, in cubic kilometres per second squared.")

(defconstant +moon-distance+ 384400d0
  "The distance from the Earth to the Moon, in kilometres.")

(defconstant +moon-period+ (* 27.32d0 86400d0)
  "The time the Moon takes to go round the Earth, in seconds.")

(defconstant +moon-start-angle+ (* pi 0.75d0)
  "Where the Moon is when the Galileo launches, in radians from the x-axis.")

(defconstant +time-step+ 60d0
  "The time between two steps of the course, in seconds.")

(defconstant +longest-flight+ (* 10 86400d0)
  "How long to follow a course before giving up on it, in seconds.")

(defclass course ()
  ((points :initarg :points
           :reader course-points
           :documentation "The Galileo's positions, as a list of (X . Y)
conses, one for each minute of the flight.")
   (outcome :initarg :outcome
            :reader course-outcome
            :documentation "How the flight ends: :MOON, :EARTH, :ESCAPE,
or :TIME-OUT.")
   (duration :initarg :duration
             :reader course-duration
             :documentation "The length of the flight, in seconds."))
  (:documentation "The course that a flight plan leads to."))

(defun moon-position (time)
  "Return the Moon's position at TIME seconds after launch, as two values."
  (let ((angle (+ +moon-start-angle+ (/ (* 2 pi time) +moon-period+))))
    (values (* +moon-distance+ (cos angle))
            (* +moon-distance+ (sin angle)))))

(defun pull (mu dx dy)
  "Return the acceleration toward a body with gravitational parameter MU,
at an offset of DX and DY from it, as two values."
  (let* ((r2 (+ (* dx dx) (* dy dy)))
         (a (/ (- mu) (* r2 (sqrt r2)))))
    (values (* a dx) (* a dy))))

(defun acceleration (x y time)
  "Return the Galileo's acceleration at X and Y, TIME seconds after
launch, as two values."
  (multiple-value-bind (mx my) (moon-position time)
    (multiple-value-bind (ex ey) (pull +earth-mu+ x y)
      (multiple-value-bind (lx ly) (pull +moon-mu+ (- x mx) (- y my))
        (values (+ ex lx) (+ ey ly))))))

(defun launch-velocity (plan)
  "Return the Galileo's velocity at launch, as two values.  It launches
from the point of the Earth on the positive x-axis."
  (let ((angle (* (launch-angle plan) (/ pi 180))))
    (values (* (launch-speed plan) (sin angle))
            (* (launch-speed plan) (cos angle)))))

(defun burn (vx vy speed)
  "Return the velocity VX, VY changed by SPEED along its own direction."
  (let* ((v (sqrt (+ (* vx vx) (* vy vy))))
         (scale (/ (+ v speed) v)))
    (values (* vx scale) (* vy scale))))

(defun outcome (x y time)
  "Return how the flight ends if the Galileo is at X and Y at TIME, or NIL
if it goes on."
  (multiple-value-bind (mx my) (moon-position time)
    (cond ((< (sqrt (+ (* x x) (* y y))) +earth-radius+) :earth)
          ((< (sqrt (+ (expt (- x mx) 2) (expt (- y my) 2))) +moon-radius+) :moon)
          ((> (sqrt (+ (* x x) (* y y))) (* 2 +moon-distance+)) :escape)
          ((> time +longest-flight+) :time-out))))

(defun course (plan)
  "Follow the Galileo's course under PLAN, one minute at a time, with the
velocity Verlet method, and return it as a COURSE."
  (let ((x +earth-radius+) (y 0d0) (time 0d0)
        (burnedp (zerop (burn-time plan)))
        (points '()))
    (multiple-value-bind (vx vy) (launch-velocity plan)
      (multiple-value-bind (ax ay) (acceleration x y time)
        (loop
          (push (cons x y) points)
          (let ((end (and (plusp time) (outcome x y time))))
            (when end
              (return (make-instance 'course :points (nreverse points)
                                             :outcome end
                                             :duration time))))
          (when (and (not burnedp) (>= time (* 3600 (burn-time plan))))
            (setf (values vx vy) (burn vx vy (burn-speed plan))
                  burnedp t))
          (let ((h +time-step+))
            (incf x (+ (* vx h) (* 0.5d0 ax h h)))
            (incf y (+ (* vy h) (* 0.5d0 ay h h)))
            (incf time h)
            (multiple-value-bind (nx ny) (acceleration x y time)
              (incf vx (* 0.5d0 (+ ax nx) h))
              (incf vy (* 0.5d0 (+ ay ny) h))
              (setf ax nx ay ny))))))))

(defun closest-approach (course)
  "Return the Galileo's closest approach to the Moon's centre on COURSE,
in kilometres."
  (loop for (x . y) in (course-points course)
        for time from 0d0 by +time-step+
        minimize (multiple-value-bind (mx my) (moon-position time)
                   (sqrt (+ (expt (- x mx) 2) (expt (- y my) 2))))))

(defun world-to-pane (x y width height)
  "Map the point X, Y of the plan's own coordinates into a pane WIDTH by
HEIGHT pixels, with the Earth in the middle and the Moon's orbit inside
it, and return the pane's coordinates as two values, with Y going down."
  (let ((scale (/ (min width height) (* 2.2d0 +moon-distance+))))
    (values (+ (/ width 2) (* x scale))
            (- (/ height 2) (* y scale)))))
```

A plan is saved as readable Lisp data.  Reading it back is the one place where the planner reads something that somebody else may have written, so `load-plan` binds `*read-eval*` to `nil`, and a plan file can't run any code while it's read.  Create `src/files.lisp`:

```lisp
;;;; src/files.lisp

(in-package #:flight-planner)

;;; A flight plan is saved as a property list of readable Lisp data,
;;; and read back with *READ-EVAL* bound to NIL, so that a plan from
;;; somebody else can't run code when it's opened.

(defun save-plan (plan pathname)
  "Write PLAN to the file at PATHNAME, and return PATHNAME."
  (with-open-file (out pathname :direction :output
                                :if-exists :supersede
                                :external-format :utf-8)
    (with-standard-io-syntax
      (let ((*print-pretty* t))
        (print (list :flight-plan
                     :launch-speed (launch-speed plan)
                     :launch-angle (launch-angle plan)
                     :burn-time (burn-time plan)
                     :burn-speed (burn-speed plan))
               out))))
  pathname)

(defun load-plan (pathname)
  "Read a flight plan from the file at PATHNAME and return it."
  (with-open-file (in pathname :external-format :utf-8)
    (with-standard-io-syntax
      (let* ((*read-eval* nil)
             (*read-default-float-format* 'double-float)
             (data (read in)))
        (unless (and (consp data) (eq (first data) :flight-plan))
          (error "~A is not a flight plan." pathname))
        (destructuring-bind (&key launch-speed launch-angle burn-time burn-speed)
            (rest data)
          (make-instance 'flight-plan
                         :launch-speed (float launch-speed 1d0)
                         :launch-angle (float launch-angle 1d0)
                         :burn-time (float burn-time 1d0)
                         :burn-speed (float burn-speed 1d0)))))))
```

And the tests, in `tests/core.lisp`:

```lisp
;;;; tests/core.lisp

(defpackage #:flight-planner/tests
  (:use #:cl #:fiveam #:flight-planner))

(in-package #:flight-planner/tests)

(def-suite :flight-planner :description "The flight planner's core.")

(in-suite :flight-planner)

(test too-slow-falls-back
  "A launch below the speed the Moon needs falls back to the Earth."
  (is (eq :earth (course-outcome (course (make-instance 'flight-plan))))))

(test right-speed-reaches-the-moon
  "A launch at 11.12 kilometres per second reaches the Moon."
  (let ((course (course (make-instance 'flight-plan :launch-speed 11.12d0))))
    (is (eq :moon (course-outcome course)))
    (is (< 60 (/ (course-duration course) 3600) 70))))

(test burn-changes-the-course
  "A burn on the way changes where the course ends."
  (let ((plan (make-instance 'flight-plan :launch-speed 11.12d0
                                          :burn-time 20d0
                                          :burn-speed 0.2d0)))
    (is (not (eq :moon (course-outcome (course plan)))))))

(test earth-in-the-middle
  "The Earth's centre maps to the middle of the pane."
  (multiple-value-bind (x y) (world-to-pane 0d0 0d0 640 480)
    (is (= 320 x))
    (is (= 240 y))))

(test y-goes-down
  "Positive Y in the plan is up the pane."
  (multiple-value-bind (x y) (world-to-pane 0d0 +moon-distance+ 640 480)
    (declare (ignore x))
    (is (< y 240))))

(test plans-round-trip
  "A saved plan reads back the same."
  (let ((plan (make-instance 'flight-plan :launch-speed 11.12d0
                                          :launch-angle 2d0
                                          :burn-time 10d0
                                          :burn-speed -0.1d0))
        (file (uiop:tmpize-pathname #p"/tmp/plan.lisp")))
    (unwind-protect
         (let ((copy (load-plan (save-plan plan file))))
           (is (= (launch-speed plan) (launch-speed copy)))
           (is (= (launch-angle plan) (launch-angle copy)))
           (is (= (burn-time plan) (burn-time copy)))
           (is (= (burn-speed plan) (burn-speed copy))))
      (delete-file file))))

(test plans-cannot-run-code
  "Reading a plan never evaluates #. forms."
  (let ((file (uiop:tmpize-pathname #p"/tmp/plan.lisp")))
    (unwind-protect
         (progn
           (with-open-file (out file :direction :output :if-exists :supersede)
             (write-string "(:flight-plan :launch-speed #.(error \"boom\"))" out))
           (signals reader-error (load-plan file)))
      (delete-file file))))
```

##### In the REPL

Start a new Lisp, and try the core:

```lisp
(ql:quickload "flight-planner")

(in-package #:flight-planner)

(defparameter *plan* (make-instance 'flight-plan))

(course-outcome (course *plan*))

(setf (launch-speed *plan*) 11.12d0)

(let ((course (course *plan*)))
  (list (course-outcome course) (/ (course-duration course) 3600)))

(closest-approach (course (make-instance 'flight-plan :launch-speed 11.1d0)))

(world-to-pane +moon-distance+ 0d0 640 480)

(save-plan *plan* (merge-pathnames "moon.plan" (user-homedir-pathname)))

(load-plan (merge-pathnames "moon.plan" (user-homedir-pathname)))
```

##### What You Should See

```lisp
* (ql:quickload "flight-planner")
To load "flight-planner":
  Load 1 ASDF system:
    flight-planner
; Loading "flight-planner"
[package flight-planner]
("flight-planner")

* (in-package #:flight-planner)
#<PACKAGE "FLIGHT-PLANNER">

* (defparameter *plan* (make-instance 'flight-plan))
*PLAN*

* (course-outcome (course *plan*))
:EARTH

* (setf (launch-speed *plan*) 11.12d0)
11.12d0

* (let ((course (course *plan*)))
    (list (course-outcome course) (/ (course-duration course) 3600)))
(:MOON 64.68333333333334d0)

* (closest-approach (course (make-instance 'flight-plan :launch-speed 11.1d0)))
15931.861087327437d0

* (world-to-pane +moon-distance+ 0d0 640 480)
538.1818181818181d0
240.0d0

* (save-plan *plan* (merge-pathnames "moon.plan" (user-homedir-pathname)))
#P"/home/you/moon.plan"
```

The default plan falls back to the Earth, and 11.12 kilometres per second, a little under the Earth's escape velocity, reaches the Moon in a bit less than three days.  At 11.1, the Galileo misses by almost sixteen thousand kilometres.  The saved plan is a property list that any Lisp can read:

```
$ cat ~/moon.plan

(:FLIGHT-PLAN :LAUNCH-SPEED 11.12d0 :LAUNCH-ANGLE 0.0d0 :BURN-TIME 0.0d0
 :BURN-SPEED 0.0d0) 
```

```lisp
* (load-plan (merge-pathnames "moon.plan" (user-homedir-pathname)))
#<FLIGHT-PLAN 11.12 km/s at 0.0°>
```

Then run the tests:

```lisp
(asdf:test-system "flight-planner")
```

```lisp
* (asdf:test-system "flight-planner")

Running test suite FLIGHT-PLANNER
 Running test TOO-SLOW-FALLS-BACK .
 Running test RIGHT-SPEED-REACHES-THE-MOON ..
 Running test BURN-CHANGES-THE-COURSE .
 Running test EARTH-IN-THE-MIDDLE ..
 Running test Y-GOES-DOWN .
 Running test PLANS-ROUND-TRIP ....
 Running test PLANS-CANNOT-RUN-CODE .
 Did 12 checks.
    Pass: 12 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

#### Stage 2: The Front End and the Backend Protocol

Galileo's front end is a small set of CLOS classes, arranged the way CAPI arranges its own.  An `interface` is a top-level window; it holds a `layout`, such as a `row-layout` or a `column-layout`, which arranges other elements, layouts included; and the elements that show something are *panes*: a `label-pane`, a `push-button`, a `text-input-pane`, and an `output-pane` that the program draws in.  Every element remembers its own state in Lisp, such as a label's text or a button's callback, so that an interface can be made, and changed, before there's any window at all.

When an interface is displayed, each element gets a *native counterpart*, the platform's own widget, made by a backend.  The front end never calls a platform itself: it calls the generic functions of the backend protocol, and each backend defines methods on them, specialized on its own class.  That's what keeps the platforms apart, and it's also what makes it possible to test an interface without any platform, with a backend that only records what it's asked to do.

Two more decisions have to be made here, before any backend exists, because every platform has an opinion about them.  The first is threads.  Every platform has an *event loop*, which waits for the user to do something and then calls the code that answers, and every platform wants its widgets touched only from the thread that runs its loop, or from its main thread, as you saw in Chapter 2.9.  So Galileo runs the event loop in a thread of its own when you're working at the REPL, and `call-in-event-loop` passes a function to that thread, waits for it, and returns its values, so that the REPL can show an interface and change it, in the same way as a callback can.  The second is errors.  A callback is Lisp code called from the platform's own code, and an error mustn't unwind through code that wasn't written with that in mind, so `invoke-callback` reports an error and lets the event loop go on.

##### In the File

Make a folder called `galileo` in `~/quicklisp/local-projects/`, with folders called `src`, `backends` and `tests` inside it, and create `galileo.asd`:

```lisp
;;;; galileo.asd

(asdf:defsystem "galileo"
  :description "A small native interface layer for Common Lisp, after CAPI."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("bordeaux-threads")
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "protocol")
                             (:file "elements")
                             (:file "null-backend"))))
  :in-order-to ((test-op (test-op "galileo/tests"))))

(asdf:defsystem "galileo/tests"
  :description "Tests for Galileo's front end, on the null backend."
  :depends-on ("galileo" "fiveam")
  :components ((:module "tests"
                :components ((:file "front-end"))))
  :perform (test-op (op c)
             (uiop:symbol-call :fiveam :run! :galileo)))
```

Then `src/package.lisp`:

```lisp
;;;; src/package.lisp

(defpackage #:galileo
  (:use #:cl)
  (:export
   ;; The front end
   #:element #:element-name #:element-parent #:element-interface
   #:element-backend
   #:pane #:label-pane #:push-button #:text-input-pane #:output-pane
   #:pane-text #:pane-size #:redraw
   #:layout #:row-layout #:column-layout #:layout-description
   #:interface #:interface-title #:interface-layout
   #:display #:destroy #:call-in-event-loop #:run-application
   #:*backend*
   ;; Drawing in an output pane
   #:draw-line #:draw-circle
   ;; The backend protocol
   #:backend #:native #:create-native #:add-native-child
   #:show-native #:destroy-native #:native-text #:set-native-text
   #:native-size #:redraw-native
   #:start-event-loop #:run-event-loop #:stop-event-loop
   #:post-to-event-loop #:event-loop-running-p #:event-loop-thread
   #:invoke-callback #:element-destroyed #:display-pane #:element-children
   ;; The null backend
   #:null-backend #:backend-log #:press #:type-text))
```

The protocol comes first, in `src/protocol.lisp`, since everything else is written against it:

```lisp
;;;; src/protocol.lisp

(in-package #:galileo)

;;; The backend protocol.  The front end never calls a platform
;;; directly: it calls these generic functions, and each backend
;;; defines methods on them for its own class.  The first argument is
;;; always the backend, so that one Lisp image can hold several.

(defclass backend ()
  ((thread :initform nil
           :accessor event-loop-thread
           :documentation "The thread that the event loop runs in."))
  (:documentation "A platform's own interface, as seen by the front end."))

(defvar *backend* nil
  "The backend that new interfaces are displayed with.")

(defgeneric create-native (backend element)
  (:documentation "Create the platform's own counterpart of ELEMENT, and
return it.  Called in the event loop's thread, parents before children."))

(defgeneric add-native-child (backend parent child)
  (:documentation "Put CHILD's native counterpart inside PARENT's."))

(defgeneric show-native (backend interface)
  (:documentation "Show INTERFACE's window on the screen."))

(defgeneric destroy-native (backend interface)
  (:documentation "Close INTERFACE's window and free what it holds."))

(defgeneric native-text (backend pane)
  (:documentation "Return the text that PANE shows on the screen."))

(defgeneric set-native-text (backend pane text)
  (:documentation "Make PANE show TEXT on the screen."))

(defgeneric native-size (backend pane)
  (:documentation "Return PANE's width and height in pixels, as two values."))

(defgeneric redraw-native (backend pane)
  (:documentation "Ask the platform to draw output PANE again, soon."))

(defgeneric start-event-loop (backend)
  (:documentation "Start the platform's event loop in a thread of its own,
for working at the REPL, and return once it's running."))

(defgeneric run-event-loop (backend)
  (:documentation "Run the platform's event loop in this thread, and
return once it's stopped."))

(defgeneric stop-event-loop (backend)
  (:documentation "Make the event loop return."))

(defgeneric event-loop-running-p (backend)
  (:documentation "Return true if BACKEND's event loop is running.")
  (:method ((backend backend)) (not (null (event-loop-thread backend)))))

(defgeneric post-to-event-loop (backend function)
  (:documentation "Arrange for FUNCTION to be called with no arguments in
the event loop's thread, and return at once."))

;;; Drawing.  An output pane's display callback is called with a port,
;;; whose class belongs to the backend, and draws with these.

(defgeneric draw-line (port x1 y1 x2 y2)
  (:documentation "Draw a line from X1, Y1 to X2, Y2 on PORT."))

(defgeneric draw-circle (port x y radius)
  (:documentation "Draw a circle on PORT, centred at X, Y."))
```

Then the front end, in `src/elements.lisp`.  `pane-text` reads a pane's text from its slot until the pane is displayed, and from the screen afterwards, since the user may have typed in it.  `realize` makes the native counterparts, outside in, so that a parent's native counterpart always exists before its children's:

```lisp
;;;; src/elements.lisp

(in-package #:galileo)

;;; The front end.  Every element remembers its own state in Lisp, so
;;; it can be made and changed before there's any window, and its
;;; native counterpart is made from that state when it's displayed.

(defclass element ()
  ((name :initarg :name
         :initform nil
         :reader element-name
         :documentation "A symbol naming the element, for finding it again.")
   (parent :initform nil
           :accessor element-parent
           :documentation "The layout or interface that holds the element.")
   (native :initform nil
           :accessor native
           :documentation "The platform's own counterpart, once displayed.")
   (backend :initform nil
            :accessor element-backend
            :documentation "The backend that made the native counterpart."))
  (:documentation "Anything that can appear in an interface."))

(defclass pane (element)
  ()
  (:documentation "An element that shows something, and may be acted on."))

(defclass label-pane (pane)
  ((text :initarg :text
         :initform ""
         :documentation "The text of the label."))
  (:documentation "A line of text that the user can't change."))

(defclass push-button (pane)
  ((text :initarg :text
         :initform ""
         :documentation "The text on the button.")
   (callback :initarg :callback
             :initform nil
             :reader button-callback
             :documentation "A function of the button, called when it's pressed."))
  (:documentation "A button that does something when it's pressed."))

(defclass text-input-pane (pane)
  ((text :initarg :text
         :initform ""
         :documentation "The text in the field.")
   (width :initarg :width
          :initform 8
          :reader input-width
          :documentation "How many characters wide the field should be."))
  (:documentation "A field of one line, for the user to type in."))

(defclass output-pane (pane)
  ((display-callback :initarg :display-callback
                     :initform nil
                     :reader display-callback
                     :documentation "A function of the pane and a port, called
whenever the pane needs drawing.")
   (min-width :initarg :min-width
              :initform 200
              :reader min-width
              :documentation "The narrowest the pane may be, in pixels.")
   (min-height :initarg :min-height
               :initform 200
               :reader min-height
               :documentation "The shortest the pane may be, in pixels."))
  (:documentation "A pane that the program draws in."))

(defclass layout (element)
  ((description :initarg :description
                :initform '()
                :reader layout-description
                :documentation "The elements that the layout arranges, in order."))
  (:documentation "An element that arranges others."))

(defclass row-layout (layout)
  ()
  (:documentation "A layout that arranges its elements from left to right."))

(defclass column-layout (layout)
  ()
  (:documentation "A layout that arranges its elements from top to bottom."))

(defclass interface (element)
  ((title :initarg :title
          :initform "Untitled"
          :reader interface-title
          :documentation "The title of the window.")
   (width :initarg :width
          :initform 640
          :reader interface-width
          :documentation "The window's width when it's first shown.")
   (height :initarg :height
           :initform 480
           :reader interface-height
           :documentation "The window's height when it's first shown.")
   (layout :initarg :layout
           :initform nil
           :accessor interface-layout
           :documentation "The layout that fills the window."))
  (:documentation "A top-level window, and everything inside it."))

(defmethod initialize-instance :after ((layout layout) &key)
  (dolist (child (layout-description layout))
    (setf (element-parent child) layout)))

(defmethod (setf interface-layout) :after (layout (interface interface))
  (setf (element-parent layout) interface))

(defmethod initialize-instance :after ((interface interface) &key)
  (when (interface-layout interface)
    (setf (element-parent (interface-layout interface)) interface)))

(defun element-interface (element)
  "Return the interface that ELEMENT is part of."
  (loop for e = element then (element-parent e)
        while e
        when (typep e 'interface) return e))

(defun displayedp (element)
  "Return true if ELEMENT has a native counterpart."
  (not (null (native element))))

;;; Text.  Before it's displayed, a pane's text lives in its slot, and
;;; afterwards on the screen, where the user may change it.

(defgeneric pane-text (pane)
  (:documentation "Return the text that PANE shows."))

(defgeneric (setf pane-text) (text pane)
  (:documentation "Make PANE show TEXT."))

(defmethod pane-text ((pane pane))
  (if (displayedp pane)
      (let ((backend (element-backend pane)))
        (call-in-event-loop (lambda () (values (native-text backend pane)))
                            backend))
      (slot-value pane 'text)))

(defmethod (setf pane-text) (text (pane pane))
  (setf (slot-value pane 'text) text)
  (when (displayedp pane)
    (let ((backend (element-backend pane)))
      (call-in-event-loop (lambda () (set-native-text backend pane text))
                          backend)))
  text)

(defun pane-size (pane)
  "Return output PANE's width and height in pixels, as two values."
  (let ((backend (element-backend pane)))
    (call-in-event-loop (lambda () (native-size backend pane)) backend)))

(defun redraw (pane)
  "Ask for output PANE to be drawn again."
  (when (displayedp pane)
    (post-to-event-loop (element-backend pane)
                        (lambda () (redraw-native (element-backend pane) pane)))))

;;; Displaying an interface.

(defgeneric element-children (element)
  (:documentation "Return the elements directly inside ELEMENT.")
  (:method ((element element)) '())
  (:method ((layout layout)) (layout-description layout))
  (:method ((interface interface))
    (and (interface-layout interface) (list (interface-layout interface)))))

(defun realize (backend element)
  "Make native counterparts for ELEMENT and everything inside it."
  (setf (element-backend element) backend
        (native element) (create-native backend element))
  (dolist (child (element-children element))
    (realize backend child)
    (add-native-child backend element child)))

(defun call-in-event-loop (function &optional (backend *backend*))
  "Call FUNCTION in BACKEND's event loop, wait for it, and return its values.
Called from inside the event loop, FUNCTION is simply called."
  (if (eq (bt2:current-thread) (event-loop-thread backend))
      (funcall function)
      (let ((done (bt2:make-semaphore))
            (values '()))
        (post-to-event-loop backend
                            (lambda ()
                              (unwind-protect
                                   (setf values
                                         (multiple-value-list (funcall function)))
                                (bt2:signal-semaphore done))))
        (bt2:wait-on-semaphore done)
        (values-list values))))

(defun display (interface &optional (backend *backend*))
  "Show INTERFACE on the screen, starting BACKEND's event loop in a thread
of its own if it isn't running yet, and return INTERFACE."
  (unless (event-loop-running-p backend)
    (start-event-loop backend))
  (call-in-event-loop (lambda ()
                        (realize backend interface)
                        (show-native backend interface))
                      backend)
  interface)

(defun destroy (interface)
  "Close INTERFACE's window, and return no values."
  (let ((backend (element-backend interface)))
    (call-in-event-loop (lambda () (destroy-native backend interface)) backend)
    (values)))

(defun run-application (interface &optional (backend *backend*))
  "Show INTERFACE, and run BACKEND's event loop in this thread until the
window is closed.  This is how a standalone application starts."
  (post-to-event-loop backend (lambda ()
                                (realize backend interface)
                                (show-native backend interface)))
  (run-event-loop backend))

;;; Callbacks.  Backends call these when the user acts, in the event
;;; loop's thread.  An error mustn't unwind through the platform's own
;;; code, so it's reported here and the event loop goes on.

(defun invoke-callback (function &rest arguments)
  "Call FUNCTION with ARGUMENTS for a backend, reporting any error."
  (when function
    (handler-case (apply function arguments)
      (error (condition)
        (format *error-output* "~&Error in a callback: ~A~%" condition)))))

(defgeneric element-destroyed (backend interface)
  (:documentation "Called by BACKEND when INTERFACE's window has gone.")
  (:method ((backend backend) (interface interface))
    (labels ((forget (element)
               (setf (native element) nil)
               (mapc #'forget (element-children element))))
      (forget interface))))

(defun display-pane (pane port)
  "Draw output PANE on PORT, for a backend."
  (invoke-callback (display-callback pane) pane port))
```

The *null backend* keeps each native counterpart as a property list, records every call that the front end makes, and lets a test press a button or type into a field, just as a user would.  Its event loop is the thread that calls it, so everything happens at once.  Create `src/null-backend.lisp`:

```lisp
;;;; src/null-backend.lisp

(in-package #:galileo)

;;; The null backend draws nothing.  It keeps each native counterpart
;;; as a property list, records every call that the front end makes,
;;; and lets a test press buttons and type into fields, so that an
;;; interface can be tested without any platform at all.

(defclass null-backend (backend)
  ((log :initform '()
        :accessor backend-log
        :documentation "Every call to the backend, latest first."))
  (:documentation "A backend with no screen, for testing."))

(defclass null-port ()
  ((backend :initarg :backend
            :reader port-backend
            :documentation "The null backend that's recording."))
  (:documentation "A port that records drawing instead of doing it."))

(defun note (backend &rest call)
  "Record CALL in BACKEND's log."
  (push call (backend-log backend)))

(defmethod create-native ((backend null-backend) element)
  (note backend :create (class-name (class-of element)) (element-name element))
  (list :text (if (slot-exists-p element 'text) (slot-value element 'text) "")
        :children '()))

(defmethod add-native-child ((backend null-backend) parent child)
  (push child (getf (native parent) :children)))

(defmethod show-native ((backend null-backend) interface)
  (note backend :show (interface-title interface)))

(defmethod destroy-native ((backend null-backend) interface)
  (note backend :destroy (interface-title interface))
  (element-destroyed backend interface))

(defmethod native-text ((backend null-backend) pane)
  (getf (native pane) :text))

(defmethod set-native-text ((backend null-backend) pane text)
  (setf (getf (native pane) :text) text))

(defmethod native-size ((backend null-backend) pane)
  (values (min-width pane) (min-height pane)))

(defmethod redraw-native ((backend null-backend) pane)
  (display-pane pane (make-instance 'null-port :backend backend)))

(defmethod start-event-loop ((backend null-backend))
  (setf (event-loop-thread backend) (bt2:current-thread)))

(defmethod run-event-loop ((backend null-backend))
  (start-event-loop backend))

(defmethod stop-event-loop ((backend null-backend))
  (setf (event-loop-thread backend) nil))

(defmethod post-to-event-loop ((backend null-backend) function)
  (funcall function))

(defmethod draw-line ((port null-port) x1 y1 x2 y2)
  (note (port-backend port) :line x1 y1 x2 y2))

(defmethod draw-circle ((port null-port) x y radius)
  (note (port-backend port) :circle x y radius))

(defun press (button)
  "Press BUTTON, as the user would, and return no values."
  (invoke-callback (button-callback button) button)
  (values))

(defun type-text (pane text)
  "Type TEXT into PANE, replacing what's there, as the user would."
  (set-native-text (element-backend pane) pane text))
```

And the front end's tests, in `tests/front-end.lisp`:

```lisp
;;;; tests/front-end.lisp

(defpackage #:galileo/tests
  (:use #:cl #:fiveam #:galileo))

(in-package #:galileo/tests)

(def-suite :galileo :description "Galileo's front end, on the null backend.")

(in-suite :galileo)

(defun sample-interface (&optional callback)
  "Return an interface with a field, a button and a label."
  (make-instance 'interface
                 :title "Sample"
                 :layout (make-instance
                          'column-layout
                          :description
                          (list (make-instance 'text-input-pane :name 'field :text "1")
                                (make-instance 'push-button :name 'button
                                                            :text "Go"
                                                            :callback callback)
                                (make-instance 'label-pane :name 'label)))))

(defun find-element (interface name)
  "Return the element of INTERFACE named NAME."
  (labels ((walk (element)
             (if (eq (element-name element) name)
                 (return-from find-element element)
                 (mapc #'walk (element-children element)))))
    (walk interface)
    nil))

(test parents
  "Every element knows its interface."
  (let ((interface (sample-interface)))
    (is (eq interface (element-interface (find-element interface 'button))))))

(test display-creates-parents-first
  "Displaying an interface creates its natives, outside in, then shows it."
  (let* ((backend (make-instance 'null-backend))
         (interface (display (sample-interface) backend)))
    (declare (ignore interface))
    (is (equal '((:create interface nil)
                 (:create column-layout nil)
                 (:create text-input-pane field)
                 (:create push-button button)
                 (:create label-pane label)
                 (:show "Sample"))
               (reverse (backend-log backend))))))

(test text-before-and-after
  "A pane's text can be read and changed before and after it's displayed."
  (let* ((backend (make-instance 'null-backend))
         (interface (sample-interface))
         (field (find-element interface 'field)))
    (setf (pane-text field) "2")
    (display interface backend)
    (is (string= "2" (pane-text field)))
    (type-text field "3")
    (is (string= "3" (pane-text field)))))

(test pressing-calls-back
  "Pressing a button calls its callback, which can change other panes."
  (let* ((backend (make-instance 'null-backend))
         (interface (sample-interface
                     (lambda (button)
                       (let ((interface (element-interface button)))
                         (setf (pane-text (find-element interface 'label))
                               (pane-text (find-element interface 'field)))))))
         (label (find-element interface 'label)))
    (display interface backend)
    (type-text (find-element interface 'field) "Luna")
    (press (find-element interface 'button))
    (is (string= "Luna" (pane-text label)))))

(test errors-in-callbacks
  "An error in a callback is reported, and doesn't escape."
  (let* ((backend (make-instance 'null-backend))
         (interface (sample-interface (lambda (button)
                                        (declare (ignore button))
                                        (error "Out of fuel"))))
         (*error-output* (make-string-output-stream)))
    (display interface backend)
    (finishes (press (find-element interface 'button)))
    (is (search "Out of fuel" (get-output-stream-string *error-output*)))))

(test destroying-forgets-natives
  "After an interface is destroyed, none of its elements is displayed."
  (let* ((backend (make-instance 'null-backend))
         (interface (display (sample-interface) backend)))
    (destroy interface)
    (is (null (native (find-element interface 'label))))))
```

Now the planner's window, written against the front end.  There's no definer here, as there would be in CAPI: `planner-window` is an ordinary subclass of `interface`, and makes its panes and its layout when it's initialized.  `draw-chart` is the output pane's display callback; it draws with `draw-line` and `draw-circle` on whatever port it's given, through `world-to-pane`.  In the `flight-planner` folder, make a folder called `ui`, and create `ui/window.lisp`:

```lisp
;;;; ui/window.lisp

(defpackage #:flight-planner/ui
  (:use #:cl #:galileo #:flight-planner)
  (:export #:planner-window #:window-plan #:window-course
           #:speed-field #:angle-field #:burn-time-field #:burn-speed-field
           #:plot-button #:status-label #:chart
           #:plot-course #:start))

(in-package #:flight-planner/ui)

(defclass planner-window (interface)
  ((plan :initform (make-instance 'flight-plan)
         :accessor window-plan
         :documentation "The plan that the window shows.")
   (course :initform nil
           :accessor window-course
           :documentation "The course of the plan, once it's been plotted.")
   (speed-field :reader speed-field)
   (angle-field :reader angle-field)
   (burn-time-field :reader burn-time-field)
   (burn-speed-field :reader burn-speed-field)
   (plot-button :reader plot-button)
   (status :reader status-label)
   (chart :reader chart))
  (:default-initargs :title "The Galileo's Flight Planner" :width 900 :height 600)
  (:documentation "The flight planner's main window."))

(defun field (initial)
  "Return a text field holding the number INITIAL."
  (make-instance 'text-input-pane :text (format nil "~,3F" initial)))

(defun labelled (text pane)
  "Return a row of a label with TEXT, then PANE."
  (make-instance 'row-layout
                 :description (list (make-instance 'label-pane :text text) pane)))

(defmethod initialize-instance :after ((window planner-window) &key)
  (let ((plan (window-plan window)))
    (with-slots (speed-field angle-field burn-time-field burn-speed-field
                 plot-button status chart)
        window
      (setf speed-field (field (launch-speed plan))
            angle-field (field (launch-angle plan))
            burn-time-field (field (burn-time plan))
            burn-speed-field (field (burn-speed plan))
            plot-button (make-instance 'push-button :text "Plot Course"
                                                    :callback 'plot-course)
            status (make-instance 'label-pane :text "No course plotted yet.")
            chart (make-instance 'output-pane :display-callback 'draw-chart
                                              :min-width 500 :min-height 500))
      (setf (interface-layout window)
            (make-instance
             'row-layout
             :description
             (list (make-instance
                    'column-layout
                    :description
                    (list (labelled "Launch speed (km/s)" speed-field)
                          (labelled "Launch angle (°)" angle-field)
                          (labelled "Burn after (hours)" burn-time-field)
                          (labelled "Burn (km/s)" burn-speed-field)
                          plot-button
                          status))
                   chart))))))

(defun read-number (pane)
  "Return the number typed into PANE, or signal an error that names it."
  (let ((text (string-trim " " (pane-text pane))))
    (handler-case (let ((*read-default-float-format* 'double-float)
                        (*read-eval* nil))
                    (let ((number (read-from-string text)))
                      (check-type number real)
                      (float number 1d0)))
      (error ()
        (error "~S is not a number." text)))))

(defun describe-course (course)
  "Return a sentence about how COURSE ends."
  (format nil "~A after ~,1F hours."
          (ecase (course-outcome course)
            (:moon "Reaches the Moon")
            (:earth "Falls back to the Earth")
            (:escape "Misses the Moon and leaves")
            (:time-out "Still going"))
          (/ (course-duration course) 3600)))

(defun plot-course (button)
  "Read the plan from the window that BUTTON is in, plot its course, and
draw it."
  (let* ((window (element-interface button))
         (plan (window-plan window)))
    (handler-case
        (progn
          (setf (launch-speed plan) (read-number (speed-field window))
                (launch-angle plan) (read-number (angle-field window))
                (burn-time plan) (read-number (burn-time-field window))
                (burn-speed plan) (read-number (burn-speed-field window))
                (window-course window) (course plan)
                (pane-text (status-label window))
                (describe-course (window-course window)))
          (redraw (chart window)))
      (error (condition)
        (setf (pane-text (status-label window)) (princ-to-string condition))))))

(defun draw-chart (pane port)
  "Draw the Earth, the Moon's orbit and the course on output PANE."
  (multiple-value-bind (width height) (pane-size pane)
    (flet ((point (x y) (world-to-pane x y width height))
           (radius (r) (- (world-to-pane r 0d0 width height)
                          (world-to-pane 0d0 0d0 width height))))
      (multiple-value-bind (cx cy) (point 0d0 0d0)
        (draw-circle port cx cy (max 3 (radius +earth-radius+)))
        (draw-circle port cx cy (radius +moon-distance+)))
      (let ((course (window-course (element-interface pane))))
        (when course
          (loop for ((x1 . y1) (x2 . y2)) on (course-points course)
                while x2
                do (multiple-value-call #'draw-line port
                     (point x1 y1) (point x2 y2)))
          (multiple-value-bind (mx my)
              (moon-position (course-duration course))
            (multiple-value-bind (px py) (point mx my)
              (draw-circle port px py (max 3 (radius +moon-radius+))))))))))

(defun start ()
  "Show the flight planner, and run until its window is closed."
  (run-application (make-instance 'planner-window)))
```

Add two more systems to the end of `flight-planner.asd`:

```lisp
(asdf:defsystem "flight-planner/ui"
  :description "The flight planner's window, written once against Galileo."
  :depends-on ("flight-planner" "galileo")
  :components ((:module "ui"
                :components ((:file "window")))))

(asdf:defsystem "flight-planner/ui-tests"
  :description "Tests for the flight planner's window, on the null backend."
  :depends-on ("flight-planner/ui" "fiveam")
  :components ((:module "tests"
                :components ((:file "window"))))
  :perform (test-op (op c)
             (uiop:symbol-call :fiveam :run! :flight-planner/ui)))
```

And the window's tests, in `tests/window.lisp`:

```lisp
;;;; tests/window.lisp

(defpackage #:flight-planner/ui-tests
  (:use #:cl #:fiveam #:galileo #:flight-planner #:flight-planner/ui))

(in-package #:flight-planner/ui-tests)

(def-suite :flight-planner/ui
  :description "The flight planner's window, on the null backend.")

(in-suite :flight-planner/ui)

(defun displayed-window ()
  "Return a planner window displayed on a new null backend."
  (display (make-instance 'planner-window) (make-instance 'null-backend)))

(test plotting-reaches-the-moon
  "Typing in a speed and pressing Plot Course plots a course to the Moon."
  (let ((window (displayed-window)))
    (type-text (speed-field window) "11.12")
    (press (plot-button window))
    (is (eq :moon (course-outcome (window-course window))))
    (is (search "Reaches the Moon"
                (pane-text (status-label window))))))

(test plotting-draws-the-course
  "Plotting draws a line for each minute of the flight."
  (let ((window (displayed-window)))
    (type-text (speed-field window) "11.12")
    (press (plot-button window))
    (let ((log (backend-log (element-backend window))))
      (is (= (1- (length (course-points (window-course window))))
             (count :line log :key #'first)))
      (is (= 3 (count :circle log :key #'first))))))

(test bad-numbers-are-reported
  "A field that isn't a number is reported in the status line."
  (let ((window (displayed-window)))
    (type-text (angle-field window) "steep")
    (press (plot-button window))
    (is (null (window-course window)))
    (is (string= "\"steep\" is not a number."
                 (pane-text (status-label window))))))
```

##### In the REPL

Start a new Lisp, and make a small interface on the null backend, which you make Galileo's default by setting `*backend*`:

```lisp
(ql:quickload "galileo")

(in-package #:galileo)

(defparameter *backend* (make-instance 'null-backend))

(defparameter *greeting*
  (make-instance 'interface
                 :title "Greeting"
                 :layout (make-instance
                          'column-layout
                          :description
                          (list (make-instance 'label-pane :name 'label
                                                           :text "Hello")
                                (make-instance 'push-button
                                               :name 'button
                                               :text "Wave"
                                               :callback
                                               (lambda (button)
                                                 (declare (ignore button))
                                                 (print :waved)))))))

(display *greeting*)

(reverse (backend-log *backend*))

(press (second (layout-description (interface-layout *greeting*))))

(asdf:test-system "galileo")
```

##### What You Should See

```lisp
* (ql:quickload "galileo")
To load "galileo":
  Load 1 ASDF system:
    galileo
; Loading "galileo"
[package alexandria]..............................
[package alexandria-2]............................
[package global-vars].............................
[package trivial-garbage].........................
[package bordeaux-threads]........................
[package bt2].....................................
[package galileo]..
("galileo")

* (in-package #:galileo)
#<PACKAGE "GALILEO">

* (defparameter *backend* (make-instance 'null-backend))
*BACKEND*

* (defparameter *greeting*
    (make-instance 'interface
                   :title "Greeting"
                   :layout (make-instance
                            'column-layout
                            :description
                            (list (make-instance 'label-pane :name 'label
                                                             :text "Hello")
                                  (make-instance 'push-button
                                                 :name 'button
                                                 :text "Wave"
                                                 :callback
                                                 (lambda (button)
                                                   (declare (ignore button))
                                                   (print :waved)))))))
*GREETING*

* (display *greeting*)
#<INTERFACE {12022F4343}>

* (reverse (backend-log *backend*))
((:CREATE INTERFACE NIL) (:CREATE COLUMN-LAYOUT NIL) (:CREATE LABEL-PANE LABEL)
 (:CREATE PUSH-BUTTON BUTTON) (:SHOW "Greeting"))

* (press (second (layout-description (interface-layout *greeting*))))

:WAVED 

* (asdf:test-system "galileo")

Running test suite GALILEO
 Running test PARENTS .
 Running test DISPLAY-CREATES-PARENTS-FIRST .
 Running test TEXT-BEFORE-AND-AFTER ..
 Running test PRESSING-CALLS-BACK .
 Running test ERRORS-IN-CALLBACKS ..
 Running test DESTROYING-FORGETS-NATIVES .
 Did 8 checks.
    Pass: 8 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The log shows the order that `display` made the native counterparts in, outside in, then showing the window, and pressing the button called its callback, which printed `:waved`.  Now try the planner's window, on a null backend of its own:

```lisp
(ql:quickload "flight-planner/ui")

(in-package #:flight-planner/ui)

(defparameter *window* (display (make-instance 'planner-window)
                                (make-instance 'null-backend)))

(type-text (speed-field *window*) "11.12")

(press (plot-button *window*))

(pane-text (status-label *window*))

(let ((log (backend-log (element-backend *window*))))
  (list (count :circle log :key #'first)
        (count :line log :key #'first)))

(asdf:test-system "flight-planner/ui-tests")
```

```lisp
* (ql:quickload "flight-planner/ui")
To load "flight-planner/ui":
  Load 1 ASDF system:
    flight-planner/ui
; Loading "flight-planner/ui"
[package flight-planner]..........................
[package flight-planner/ui].
("flight-planner/ui")

* (in-package #:flight-planner/ui)
#<PACKAGE "FLIGHT-PLANNER/UI">

* (defparameter *window* (display (make-instance 'planner-window)
                                  (make-instance 'null-backend)))
*WINDOW*

* (type-text (speed-field *window*) "11.12")
"11.12"

* (press (plot-button *window*))

* (pane-text (status-label *window*))
"Reaches the Moon after 64.7 hours."

* (let ((log (backend-log (element-backend *window*))))
    (list (count :circle log :key #'first)
          (count :line log :key #'first)))
(3 3881)

* (asdf:test-system "flight-planner/ui-tests")

Running test suite FLIGHT-PLANNER/UI
 Running test PLOTTING-REACHES-THE-MOON ..
 Running test PLOTTING-DRAWS-THE-COURSE ..
 Running test BAD-NUMBERS-ARE-REPORTED ..
 Did 6 checks.
    Pass: 6 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The window plotted the course to the Moon, and drew it on the null backend, which recorded three circles, for the Earth, the Moon's orbit and the Moon, and 3,881 lines, one for each minute of the flight but the first: everything the planner does has been tested, and nothing has been put on a screen yet.

#### Stage 3: The GTK4 Backend

GTK4 is the toolkit of GNOME, and the nearest thing that Linux has to a native interface.  Its C interface is large, but the backend only needs a few dozen functions from it, each declared with `cffi:defcfun` just as GTK's documentation gives it.  GTK has its own idea of layout, a *box* that arranges its children in a row or a column, which matches Galileo's layouts closely enough that each layout can simply be a box, so GTK places every pane itself.

GTK calls back into Lisp through *signals*: a button emits `clicked` when it's pressed, and a window emits `destroy` when it's closed, and a program connects a function to each signal it wants to hear about, with a pointer of its own that GTK passes back.  A Lisp object can't be handed to C, since the garbage collector may move it, so the backend hands GTK a number instead, and keeps a table of the element that each number stands for.  The callbacks themselves are Lisp functions that C can call, defined with `cffi:defcallback`.

The event loop is GLib's *main loop*.  At the REPL, the backend runs it in a thread of its own, and `post-to-event-loop` adds a function to a queue and asks GLib, with `g_idle_add`, to call `run-posted` the next time it's idle, which is the one GLib function that it's safe to call from any thread.  In a standalone application, `run-event-loop` runs the main loop in the application's own thread instead, and stops it when the last window is closed.

GTK4 has an application object of its own, `GtkApplication`, which owns the event loop and the application's menus, and a GNOME application would use it; Galileo uses GLib's main loop directly instead, since it has to be started and stopped from the REPL, any number of times, in the same image.

##### In the File

Create `backends/gtk4.lisp`:

```lisp
;;;; backends/gtk4.lisp

(defpackage #:galileo/gtk4
  (:use #:cl #:galileo)
  (:export #:gtk4-backend))

(in-package #:galileo/gtk4)

;;; GTK4, through its C interface.  Only the functions that the backend
;;; needs are declared, each just as the GTK documentation gives it.

(cffi:define-foreign-library libgtk4
  (:unix (:or "libgtk-4.so.1" "libgtk-4.so"))
  (t (:default "libgtk-4")))

(cffi:use-foreign-library libgtk4)

(cffi:defcfun "gtk_init" :void)
(cffi:defcfun "g_main_loop_new" :pointer (context :pointer) (running :boolean))
(cffi:defcfun "g_main_loop_run" :void (loop :pointer))
(cffi:defcfun "g_main_loop_quit" :void (loop :pointer))
(cffi:defcfun "g_idle_add" :uint (function :pointer) (data :pointer))
(cffi:defcfun "g_signal_connect_data" :ulong
  (instance :pointer) (signal :string) (handler :pointer)
  (data :pointer) (destroy :pointer) (flags :int))

(cffi:defcfun "gtk_window_new" :pointer)
(cffi:defcfun "gtk_window_set_title" :void (window :pointer) (title :string))
(cffi:defcfun "gtk_window_set_default_size" :void
  (window :pointer) (width :int) (height :int))
(cffi:defcfun "gtk_window_set_child" :void (window :pointer) (child :pointer))
(cffi:defcfun "gtk_window_present" :void (window :pointer))
(cffi:defcfun "gtk_window_destroy" :void (window :pointer))

(cffi:defcfun "gtk_box_new" :pointer (orientation :int) (spacing :int))
(cffi:defcfun "gtk_box_append" :void (box :pointer) (child :pointer))
(cffi:defcfun "gtk_label_new" :pointer (text :string))
(cffi:defcfun "gtk_label_set_text" :void (label :pointer) (text :string))
(cffi:defcfun "gtk_label_get_text" :string (label :pointer))
(cffi:defcfun "gtk_label_set_xalign" :void (label :pointer) (xalign :float))
(cffi:defcfun "gtk_button_new_with_label" :pointer (text :string))
(cffi:defcfun "gtk_button_set_label" :void (button :pointer) (text :string))
(cffi:defcfun "gtk_button_get_label" :string (button :pointer))
(cffi:defcfun "gtk_entry_new" :pointer)
(cffi:defcfun "gtk_editable_get_text" :string (editable :pointer))
(cffi:defcfun "gtk_editable_set_text" :void (editable :pointer) (text :string))
(cffi:defcfun "gtk_editable_set_width_chars" :void (editable :pointer) (chars :int))
(cffi:defcfun "gtk_drawing_area_new" :pointer)
(cffi:defcfun "gtk_drawing_area_set_draw_func" :void
  (area :pointer) (function :pointer) (data :pointer) (destroy :pointer))
(cffi:defcfun "gtk_widget_set_size_request" :void
  (widget :pointer) (width :int) (height :int))
(cffi:defcfun "gtk_widget_set_hexpand" :void (widget :pointer) (expand :boolean))
(cffi:defcfun "gtk_widget_set_vexpand" :void (widget :pointer) (expand :boolean))
(cffi:defcfun "gtk_widget_set_margin_start" :void (widget :pointer) (margin :int))
(cffi:defcfun "gtk_widget_set_margin_end" :void (widget :pointer) (margin :int))
(cffi:defcfun "gtk_widget_set_margin_top" :void (widget :pointer) (margin :int))
(cffi:defcfun "gtk_widget_set_margin_bottom" :void (widget :pointer) (margin :int))
(cffi:defcfun "gtk_widget_get_width" :int (widget :pointer))
(cffi:defcfun "gtk_widget_get_height" :int (widget :pointer))
(cffi:defcfun "gtk_widget_queue_draw" :void (widget :pointer))

(cffi:defcfun "cairo_set_line_width" :void (cr :pointer) (width :double))
(cffi:defcfun "cairo_move_to" :void (cr :pointer) (x :double) (y :double))
(cffi:defcfun "cairo_line_to" :void (cr :pointer) (x :double) (y :double))
(cffi:defcfun "cairo_new_sub_path" :void (cr :pointer))
(cffi:defcfun "cairo_arc" :void
  (cr :pointer) (x :double) (y :double) (radius :double)
  (start :double) (end :double))
(cffi:defcfun "cairo_stroke" :void (cr :pointer))

(defconstant +horizontal+ 0 "GTK_ORIENTATION_HORIZONTAL.")
(defconstant +vertical+ 1 "GTK_ORIENTATION_VERTICAL.")

;;; GTK calls back into Lisp with a pointer of our choosing, which is
;;; the number of an element in this table, since a Lisp object can't
;;; be handed to C and may be moved by the garbage collector.

(defvar *elements* (make-hash-table)
  "The elements that GTK can call back about, by number.")

(defvar *next-number* 0
  "The number that the next element will be given.")

(defun element-pointer (element)
  "Remember ELEMENT, and return a pointer that stands for it."
  (let ((number (incf *next-number*)))
    (setf (gethash number *elements*) element)
    (cffi:make-pointer number)))

(defun pointer-element (pointer)
  "Return the element that POINTER stands for."
  (gethash (cffi:pointer-address pointer) *elements*))

(defun connect (widget signal callback element)
  "Call the Lisp CALLBACK when WIDGET emits SIGNAL about ELEMENT."
  (g-signal-connect-data widget signal (cffi:get-callback callback)
                         (element-pointer element) (cffi:null-pointer) 0))

(defclass gtk4-backend (backend)
  ((main-loop :initform nil
              :accessor main-loop
              :documentation "GLib's main loop, once it's made.")
   (posted :initform '()
           :accessor posted
           :documentation "Functions waiting to be called in the event loop.")
   (lock :initform (bt2:make-lock :name "GTK4 posted functions")
         :reader posted-lock
         :documentation "Guards POSTED, which other threads add to.")
   (windows :initform 0
            :accessor window-count
            :documentation "How many windows are open.")
   (quit-when-closed :initform nil
                     :accessor quit-when-closed
                     :documentation "True if the event loop should stop when
its last window is closed, as it should in a standalone application."))
  (:documentation "Galileo's backend for GTK4."))

(defclass gtk4-port ()
  ((cairo :initarg :cairo
          :reader cairo
          :documentation "The Cairo context that GTK draws the pane with."))
  (:documentation "A port that draws with Cairo."))

;;; Creating the native counterparts.

(defun set-margins (widget margin)
  "Leave MARGIN pixels round WIDGET."
  (gtk-widget-set-margin-start widget margin)
  (gtk-widget-set-margin-end widget margin)
  (gtk-widget-set-margin-top widget margin)
  (gtk-widget-set-margin-bottom widget margin))

(defmethod create-native ((backend gtk4-backend) (interface interface))
  (let ((window (gtk-window-new)))
    (gtk-window-set-title window (interface-title interface))
    (gtk-window-set-default-size window (interface-width interface)
                                 (interface-height interface))
    (connect window "destroy" 'window-destroyed interface)
    window))

(defmethod create-native ((backend gtk4-backend) (layout row-layout))
  (gtk-box-new +horizontal+ 8))

(defmethod create-native ((backend gtk4-backend) (layout column-layout))
  (gtk-box-new +vertical+ 8))

(defmethod create-native ((backend gtk4-backend) (pane label-pane))
  (let ((label (gtk-label-new (pane-text pane))))
    (gtk-label-set-xalign label 0.0)
    label))

(defmethod create-native ((backend gtk4-backend) (pane push-button))
  (let ((button (gtk-button-new-with-label (pane-text pane))))
    (connect button "clicked" 'button-clicked pane)
    button))

(defmethod create-native ((backend gtk4-backend) (pane text-input-pane))
  (let ((entry (gtk-entry-new)))
    (gtk-editable-set-text entry (pane-text pane))
    (gtk-editable-set-width-chars entry (input-width pane))
    entry))

(defmethod create-native ((backend gtk4-backend) (pane output-pane))
  (let ((area (gtk-drawing-area-new)))
    (gtk-widget-set-size-request area (min-width pane)
                                 (min-height pane))
    (gtk-widget-set-hexpand area t)
    (gtk-widget-set-vexpand area t)
    (gtk-drawing-area-set-draw-func area (cffi:get-callback 'draw-area)
                                    (element-pointer pane) (cffi:null-pointer))
    area))

(defmethod add-native-child ((backend gtk4-backend) (parent interface) child)
  (set-margins (native child) 12)
  (gtk-window-set-child (native parent) (native child)))

(defmethod add-native-child ((backend gtk4-backend) (parent layout) child)
  (gtk-box-append (native parent) (native child)))

(defmethod show-native ((backend gtk4-backend) interface)
  (incf (window-count backend))
  (gtk-window-present (native interface)))

(defmethod destroy-native ((backend gtk4-backend) interface)
  (gtk-window-destroy (native interface)))

;;; Text.

(defmethod native-text ((backend gtk4-backend) (pane label-pane))
  (gtk-label-get-text (native pane)))

(defmethod set-native-text ((backend gtk4-backend) (pane label-pane) text)
  (gtk-label-set-text (native pane) text))

(defmethod native-text ((backend gtk4-backend) (pane push-button))
  (gtk-button-get-label (native pane)))

(defmethod set-native-text ((backend gtk4-backend) (pane push-button) text)
  (gtk-button-set-label (native pane) text))

(defmethod native-text ((backend gtk4-backend) (pane text-input-pane))
  (gtk-editable-get-text (native pane)))

(defmethod set-native-text ((backend gtk4-backend) (pane text-input-pane) text)
  (gtk-editable-set-text (native pane) text))

;;; Drawing.

(defmethod native-size ((backend gtk4-backend) pane)
  (values (gtk-widget-get-width (native pane))
          (gtk-widget-get-height (native pane))))

(defmethod redraw-native ((backend gtk4-backend) pane)
  (gtk-widget-queue-draw (native pane)))

(defmethod draw-line ((port gtk4-port) x1 y1 x2 y2)
  (let ((cr (cairo port)))
    (cairo-move-to cr (float x1 1d0) (float y1 1d0))
    (cairo-line-to cr (float x2 1d0) (float y2 1d0))
    (cairo-stroke cr)))

(defmethod draw-circle ((port gtk4-port) x y radius)
  (let ((cr (cairo port)))
    (cairo-new-sub-path cr)
    (cairo-arc cr (float x 1d0) (float y 1d0) (float radius 1d0) 0d0 (* 2 pi))
    (cairo-stroke cr)))

;;; The callbacks that GTK calls.

(defvar *backend-of-callbacks* nil
  "The GTK4 backend whose event loop is running.")

(cffi:defcallback button-clicked :void ((button :pointer) (data :pointer))
  (declare (ignore button))
  (let ((pane (pointer-element data)))
    (invoke-callback (button-callback pane) pane)))

(cffi:defcallback window-destroyed :void ((window :pointer) (data :pointer))
  (declare (ignore window))
  (let ((backend *backend-of-callbacks*))
    (element-destroyed backend (pointer-element data))
    (when (and (zerop (decf (window-count backend)))
               (quit-when-closed backend))
      (stop-event-loop backend))))

(cffi:defcallback draw-area :void
    ((area :pointer) (cr :pointer) (width :int) (height :int) (data :pointer))
  (declare (ignore area width height))
  (cairo-set-line-width cr 1d0)
  (display-pane (pointer-element data) (make-instance 'gtk4-port :cairo cr)))

(cffi:defcallback run-posted :boolean ((data :pointer))
  (declare (ignore data))
  (let ((backend *backend-of-callbacks*))
    (loop for function = (bt2:with-lock-held ((posted-lock backend))
                           (pop (posted backend)))
          while function
          do (invoke-callback function)))
  nil)

;;; The event loop.

(defmethod post-to-event-loop ((backend gtk4-backend) function)
  (bt2:with-lock-held ((posted-lock backend))
    (setf (posted backend) (append (posted backend) (list function))))
  (g-idle-add (cffi:get-callback 'run-posted) (cffi:null-pointer))
  (values))

(defun run-main-loop (backend)
  "Initialize GTK, and run GLib's main loop in this thread until it's stopped."
  (float-features:with-float-traps-masked t
    (setf *backend-of-callbacks* backend
          (event-loop-thread backend) (bt2:current-thread))
    (gtk-init)
    (setf (main-loop backend) (g-main-loop-new (cffi:null-pointer) nil))
    (g-main-loop-run (main-loop backend))
    (setf (event-loop-thread backend) nil)))

(defmethod run-event-loop ((backend gtk4-backend))
  (setf (quit-when-closed backend) t)
  (run-main-loop backend))

(defmethod start-event-loop ((backend gtk4-backend))
  (let ((ready (bt2:make-semaphore)))
    (post-to-event-loop backend (lambda () (bt2:signal-semaphore ready)))
    (bt2:make-thread (lambda () (run-main-loop backend))
                     :name "GTK4 event loop")
    (bt2:wait-on-semaphore ready)))

(defmethod stop-event-loop ((backend gtk4-backend))
  (g-main-loop-quit (main-loop backend)))
```

`float-features:with-float-traps-masked` matters more than it looks.  SBCL traps floating-point exceptions, such as a division by zero, which C code expects to produce an infinity instead; GTK and Cairo do such things in the ordinary course of drawing, so the event loop runs with SBCL's traps masked.

Each platform needs its own backend, so the next step is a file that picks one for the platform that Galileo is loaded on, and makes it the default.  Create `backends/native.lisp`:

```lisp
;;;; backends/native.lisp

(in-package #:galileo)

;;; Choose the backend for the platform that Galileo is loaded on.

(setf *backend*
      #+(or linux bsd) (make-instance 'galileo/gtk4:gtk4-backend)
      #-(or linux bsd) (error "Galileo has no backend for this platform yet."))
```

Add the two systems to the end of `galileo.asd`.  `galileo/native` loads the GTK4 backend only on Linux and the BSDs, with one of ASDF's *feature expressions*:

```lisp
(asdf:defsystem "galileo/gtk4"
  :description "Galileo's backend for GTK4, on Linux and the BSDs."
  :depends-on ("galileo" "cffi" "float-features")
  :components ((:module "backends"
                :components ((:file "gtk4")))))

(asdf:defsystem "galileo/native"
  :description "Galileo with the backend for the platform it's loaded on."
  :depends-on ("galileo"
               (:feature (:or :linux :bsd) "galileo/gtk4"))
  :components ((:module "backends"
                :components ((:file "native")))))
```

The backends need a few more of the front end's names, such as `button-callback` and `interface-width`, so export them from `galileo`; change its `defpackage` to:

```lisp
;;;; src/package.lisp

(defpackage #:galileo
  (:use #:cl)
  (:export
   ;; The front end
   #:element #:element-name #:element-parent #:element-interface
   #:element-backend
   #:pane #:label-pane #:push-button #:text-input-pane #:output-pane
   #:button-callback #:input-width #:min-width #:min-height
   #:pane-text #:pane-size #:redraw
   #:layout #:row-layout #:column-layout #:layout-description
   #:interface #:interface-title #:interface-width #:interface-height
   #:interface-layout
   #:display #:destroy #:call-in-event-loop #:run-application
   #:*backend*
   ;; Drawing in an output pane
   #:draw-line #:draw-circle
   ;; The backend protocol
   #:backend #:native #:create-native #:add-native-child
   #:show-native #:destroy-native #:native-text #:set-native-text
   #:native-size #:redraw-native
   #:start-event-loop #:run-event-loop #:stop-event-loop
   #:post-to-event-loop #:event-loop-running-p #:event-loop-thread
   #:invoke-callback #:element-destroyed #:display-pane #:element-children
   ;; The null backend
   #:null-backend #:backend-log #:press #:type-text))
```

And add a system for the whole application to the end of `flight-planner.asd`, which loads the window with the native backend:

```lisp
(asdf:defsystem "flight-planner/app"
  :description "The flight planner, with the native backend for its platform."
  :depends-on ("flight-planner/ui" "galileo/native"))
```

##### In the REPL

Start a new Lisp on Linux, and show the planner's window:

```lisp
(ql:quickload "flight-planner/app")

galileo:*backend*

(in-package #:flight-planner/ui)

(defparameter *window* (display (make-instance 'planner-window)))

(pane-text (speed-field *window*))

(setf (pane-text (speed-field *window*)) "11.12")

(plot-course (plot-button *window*))

(pane-text (status-label *window*))

(pane-size (chart *window*))

(destroy *window*)

(native *window*)
```

##### What You Should See

```lisp
* (ql:quickload "flight-planner/app")
To load "flight-planner/app":
  Load 1 ASDF system:
    flight-planner/app
; Loading "flight-planner/app"
..................................................
[package flight-planner]..........................
[package alexandria]..............................
[package alexandria-2]............................
[package global-vars].............................
[package trivial-garbage].........................
[package bordeaux-threads]........................
[package bt2].....................................
[package galileo].................................
[package flight-planner/ui].......................
[package babel-encodings].........................
[package babel]...................................
..................................................
[package cffi-sys]................................
[package cffi-features]...........................
[package cffi]....................................
..................................................
[package trivial-indent]..........................
[package documentation-utils].....................
[package float-features]..........................
[package galileo/gtk4].....
("flight-planner/app")

* galileo:*backend*
#<GALILEO/GTK4:GTK4-BACKEND {12036CF1E3}>

* (in-package #:flight-planner/ui)
#<PACKAGE "FLIGHT-PLANNER/UI">

* (defparameter *window* (display (make-instance 'planner-window)))
*WINDOW*

* (pane-text (speed-field *window*))
"10.900"

* (setf (pane-text (speed-field *window*)) "11.12")
"11.12"

* (plot-course (plot-button *window*))

* (pane-text (status-label *window*))
"Reaches the Moon after 64.7 hours."

* (pane-size (chart *window*))
557
576

* (destroy *window*)

* (native *window*)
NIL
```

The window appears as soon as `display` returns, and stays responsive while you go on typing at the REPL, since its event loop runs in a thread of its own.  Setting the speed field's text changes what's on the screen, and plotting the course draws it in the chart.  On Linux, with GTK4, the window looks like this:

<picture>![The flight planner's window on Linux with GTK4: four labelled fields, with the launch speed set to 11.12, a Plot Course button, the status line "Reaches the Moon after 64.7 hours.", and a chart of the Moon's orbit as a large circle, with the course drawn from the Earth in its middle to the Moon on its left edge.](/static/img/3-04-02-gtk4.png)</picture>

#### Stage 4: The Win32 Backend

Win32 is the oldest interface in this chapter, and the lowest-level: Windows provides the controls, such as buttons, labels and edit fields, but nothing to arrange them, and every message, from a click on a button to a change in a window's size, arrives at a *window procedure*, a function of four arguments that the program registers for each *window class* it makes.  So the Win32 backend needs three things that the GTK4 backend didn't: window classes of its own, whose window procedures are Lisp callbacks; a hidden *message-only window*, to which other threads post a message when there's a function waiting, since a message to a window survives the nested loops that Windows runs while the user resizes a window or a dialog is open; and a layout engine, since Windows won't place anything.

The layout engine belongs in the front end, not the backend, since macOS won't place anything either.  It asks each pane for the size it would like, through a new generic function of the protocol, `native-preferred-size`, works out where each pane goes, and tells the backend, through another, `set-native-geometry`.  Each layout gives its children the length along it that they'd like, and shares whatever's left over among the children that expand, which in the planner is only the chart.

Two details of Windows matter for the look of the result.  By default, a program's controls are drawn as they were in Windows 95; they take on the style of the version of Windows they run on only if the program asks for version 6 of the *common controls*, which a program normally does with a *manifest* built into its executable.  A Lisp image has no such manifest, so the backend writes one to a temporary file and activates it, with an *activation context*, in the event loop's thread, before it makes any windows.  And the controls' font is the one that Windows uses for the text of its own message boxes, which the backend asks Windows for, rather than the old default font.

##### In the File

Add the layout engine to the front end, in `src/geometry.lisp`:

```lisp
;;;; src/geometry.lisp

(in-package #:galileo)

;;; Layout, for platforms whose windows don't arrange their own
;;; contents.  Win32 and Cocoa place every pane by hand, so the front
;;; end works out where each one goes, from the size that the backend
;;; says it would like, and tells the backend.  GTK arranges its own
;;; boxes, and never calls ARRANGE.

(defparameter *spacing* 8
  "The gap between two elements of a layout, in pixels.")

(defparameter *margin* 12
  "The gap between the edge of a window and its contents, in pixels.")

(defgeneric expandsp (element)
  (:documentation "Return true if ELEMENT should take up any space left over.")
  (:method ((element element)) nil)
  (:method ((pane output-pane)) t)
  (:method ((layout layout)) (some #'expandsp (layout-description layout))))

(defgeneric preferred-size (backend element)
  (:documentation "Return the width and height that ELEMENT would like, as
two values.")
  (:method (backend (pane pane))
    (native-preferred-size backend pane))
  (:method (backend (pane output-pane))
    (values (min-width pane) (min-height pane)))
  (:method (backend (layout row-layout))
    (let ((width 0) (height 0) (children (layout-description layout)))
      (dolist (child children)
        (multiple-value-bind (w h) (preferred-size backend child)
          (incf width w)
          (setf height (max height h))))
      (values (+ width (* *spacing* (max 0 (1- (length children))))) height)))
  (:method (backend (layout column-layout))
    (let ((width 0) (height 0) (children (layout-description layout)))
      (dolist (child children)
        (multiple-value-bind (w h) (preferred-size backend child)
          (setf width (max width w))
          (incf height h)))
      (values width (+ height (* *spacing* (max 0 (1- (length children)))))))))

(defun shares (backend children along available)
  "Return the length that each of CHILDREN gets ALONG the :WIDTH or :HEIGHT
of a layout AVAILABLE pixels long.  Each gets what it would like, and the
children that expand share whatever is left over."
  (let* ((wanted (mapcar (lambda (child)
                           (multiple-value-bind (w h) (preferred-size backend child)
                             (if (eq along :width) w h)))
                         children))
         (spare (- available (reduce #'+ wanted)
                   (* *spacing* (max 0 (1- (length children))))))
         (expanding (count-if #'expandsp children)))
    (mapcar (lambda (child length)
              (if (and (expandsp child) (plusp spare))
                  (+ length (floor spare expanding))
                  length))
            children wanted)))

(defgeneric arrange (backend element x y width height)
  (:documentation "Place ELEMENT, and everything inside it, in the
rectangle at X and Y, WIDTH by HEIGHT pixels.")
  (:method (backend (pane pane) x y width height)
    (set-native-geometry backend pane x y width height))
  (:method (backend (layout row-layout) x y width height)
    ;; Panes are centred on the row, and layouts fill its height.
    (let ((children (layout-description layout)))
      (loop for child in children
            for length in (shares backend children :width width)
            do (multiple-value-bind (w h) (preferred-size backend child)
                 (declare (ignore w))
                 (if (or (expandsp child) (typep child 'layout))
                     (arrange backend child x y length height)
                     (arrange backend child x (+ y (floor (- height h) 2)) length h)))
               (incf x (+ length *spacing*)))))
  (:method (backend (layout column-layout) x y width height)
    (let ((children (layout-description layout)))
      (loop for child in children
            for length in (shares backend children :height height)
            do (arrange backend child x y width length)
               (incf y (+ length *spacing*))))))

(defun arrange-interface (backend interface width height)
  "Place everything in INTERFACE, whose window's inside is WIDTH by HEIGHT."
  (when (interface-layout interface)
    (arrange backend (interface-layout interface) *margin* *margin*
             (max 0 (- width (* 2 *margin*)))
             (max 0 (- height (* 2 *margin*))))))
```

Add two generic functions to the end of `src/protocol.lisp`:

```lisp
;;; Geometry, for backends whose platform doesn't arrange panes itself.

(defgeneric native-preferred-size (backend pane)
  (:documentation "Return the width and height that PANE's native
counterpart would like to be, in pixels, as two values."))

(defgeneric set-native-geometry (backend pane x y width height)
  (:documentation "Move PANE's native counterpart to X and Y in its window,
and make it WIDTH by HEIGHT pixels."))
```

Add their methods to the end of `src/null-backend.lisp`, so that the layout engine can be tested too:

```lisp
(defmethod native-preferred-size ((backend null-backend) pane)
  (values (* 8 (length (native-text backend pane))) 20))

(defmethod set-native-geometry ((backend null-backend) pane x y width height)
  (setf (getf (native pane) :geometry) (list x y width height)))
```

And a test, to the end of `tests/front-end.lisp`:

```lisp
(test arranging
  "A column puts its children one under another, and the expanding child
gets the space that's left over."
  (let* ((backend (make-instance 'null-backend))
         (label (make-instance 'label-pane :text "Earth"))
         (chart (make-instance 'output-pane :min-width 100 :min-height 100))
         (interface (make-instance 'interface
                                   :layout (make-instance 'column-layout
                                                          :description (list label chart)))))
    (display interface backend)
    (arrange-interface backend interface 300 400)
    (is (equal '(12 12 276 20) (getf (native label) :geometry)))
    (is (equal '(12 40 276 348) (getf (native chart) :geometry)))))
```

Add `geometry` to the `galileo` system's components, after `elements`, and the new names to its exports:

```lisp
(asdf:defsystem "galileo"
  :description "A small native interface layer for Common Lisp, after CAPI."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("bordeaux-threads")
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "protocol")
                             (:file "elements")
                             (:file "geometry")
                             (:file "null-backend"))))
  :in-order-to ((test-op (test-op "galileo/tests"))))
```

```lisp
;;;; src/package.lisp

(defpackage #:galileo
  (:use #:cl)
  (:export
   ;; The front end
   #:element #:element-name #:element-parent #:element-interface
   #:element-backend
   #:pane #:label-pane #:push-button #:text-input-pane #:output-pane
   #:button-callback #:input-width #:min-width #:min-height
   #:pane-text #:pane-size #:redraw
   #:layout #:row-layout #:column-layout #:layout-description
   #:interface #:interface-title #:interface-width #:interface-height
   #:interface-layout
   #:display #:destroy #:call-in-event-loop #:run-application
   #:*backend*
   ;; Drawing in an output pane
   #:draw-line #:draw-circle
   ;; The backend protocol
   #:backend #:native #:create-native #:add-native-child
   #:show-native #:destroy-native #:native-text #:set-native-text
   #:native-size #:redraw-native
   #:start-event-loop #:run-event-loop #:stop-event-loop
   #:post-to-event-loop #:event-loop-running-p #:event-loop-thread
   #:native-preferred-size #:set-native-geometry #:arrange-interface
   #:invoke-callback #:element-destroyed #:display-pane #:element-children
   ;; The null backend
   #:null-backend #:backend-log #:press #:type-text))
```

Now the backend.  All of its strings are UTF-16, as the "wide" Win32 functions whose names end in `W` take them, through a CFFI type of its own, `wstring`.  Create `backends/win32.lisp`:

```lisp
;;;; backends/win32.lisp

(defpackage #:galileo/win32
  (:use #:cl #:galileo)
  (:export #:win32-backend))

(in-package #:galileo/win32)

;;; Win32, through user32.dll and gdi32.dll.  Every function that takes
;;; or returns text is the wide-character one, ending in W, so strings
;;; go to Windows as UTF-16.

(cffi:define-foreign-library user32 (:windows "user32.dll"))
(cffi:define-foreign-library gdi32 (:windows "gdi32.dll"))
(cffi:define-foreign-library kernel32 (:windows "kernel32.dll"))
(cffi:use-foreign-library user32)
(cffi:use-foreign-library gdi32)
(cffi:use-foreign-library kernel32)

(cffi:defctype wstring (:string :encoding :utf-16le)
  "A string, as the wide-character functions of Win32 take it.")

(cffi:defcstruct wndclassex
  (size :uint) (style :uint) (window-procedure :pointer)
  (class-extra :int) (window-extra :int) (instance :pointer)
  (icon :pointer) (cursor :pointer) (background :pointer)
  (menu-name :pointer) (class-name :pointer) (small-icon :pointer))

(cffi:defcstruct rect
  (left :long) (top :long) (right :long) (bottom :long))

(cffi:defcstruct size
  (cx :long) (cy :long))

(cffi:defcstruct paintstruct
  (dc :pointer) (erase :int) (paint (:struct rect))
  (restore :int) (update :int) (reserved :uint8 :count 32))

(cffi:defcstruct msg
  (window :pointer) (message :uint) (wparam :uintptr) (lparam :intptr)
  (time :uint32) (x :long) (y :long) (private :uint32))

(cffi:defcfun ("GetModuleHandleW" get-module-handle) :pointer (name :pointer))
(cffi:defcfun ("RegisterClassExW" register-class-ex) :uint16
  (class (:pointer (:struct wndclassex))))
(cffi:defcfun ("LoadCursorW" load-cursor) :pointer (instance :pointer) (name :pointer))
(cffi:defcfun ("CreateWindowExW" create-window-ex) :pointer
  (ex-style :uint32) (class-name wstring) (title wstring) (style :uint32)
  (x :int) (y :int) (width :int) (height :int)
  (parent :pointer) (menu :pointer) (instance :pointer) (param :pointer))
(cffi:defcfun ("DefWindowProcW" def-window-proc) :intptr
  (window :pointer) (message :uint) (wparam :uintptr) (lparam :intptr))
(cffi:defcfun ("ShowWindow" show-window) :boolean (window :pointer) (command :int))
(cffi:defcfun ("UpdateWindow" update-window) :boolean (window :pointer))
(cffi:defcfun ("DestroyWindow" destroy-window) :boolean (window :pointer))
(cffi:defcfun ("MoveWindow" move-window) :boolean
  (window :pointer) (x :int) (y :int) (width :int) (height :int) (repaint :boolean))
(cffi:defcfun ("GetClientRect" get-client-rect) :boolean
  (window :pointer) (rect (:pointer (:struct rect))))
(cffi:defcfun ("SetWindowTextW" set-window-text) :boolean
  (window :pointer) (text wstring))
(cffi:defcfun ("GetWindowTextLengthW" get-window-text-length) :int (window :pointer))
(cffi:defcfun ("GetWindowTextW" get-window-text) :int
  (window :pointer) (buffer :pointer) (length :int))
(cffi:defcfun ("SendMessageW" send-message) :intptr
  (window :pointer) (message :uint) (wparam :uintptr) (lparam :intptr))
(cffi:defcfun ("PostMessageW" post-message) :boolean
  (window :pointer) (message :uint) (wparam :uintptr) (lparam :intptr))
(cffi:defcfun ("GetMessageW" get-message) :int
  (msg (:pointer (:struct msg))) (window :pointer) (min :uint) (max :uint))
(cffi:defcfun ("TranslateMessage" translate-message) :boolean
  (msg (:pointer (:struct msg))))
(cffi:defcfun ("DispatchMessageW" dispatch-message) :intptr
  (msg (:pointer (:struct msg))))
(cffi:defcfun ("PostQuitMessage" post-quit-message) :void (code :int))
(cffi:defcfun ("InvalidateRect" invalidate-rect) :boolean
  (window :pointer) (rect :pointer) (erase :boolean))
(cffi:defcfun ("BeginPaint" begin-paint) :pointer
  (window :pointer) (paint (:pointer (:struct paintstruct))))
(cffi:defcfun ("EndPaint" end-paint) :boolean
  (window :pointer) (paint (:pointer (:struct paintstruct))))
(cffi:defcfun ("GetDC" get-dc) :pointer (window :pointer))
(cffi:defcfun ("ReleaseDC" release-dc) :int (window :pointer) (dc :pointer))

(cffi:defcfun ("SystemParametersInfoW" system-parameters-info) :boolean
  (action :uint) (parameter :uint) (data :pointer) (flags :uint))
(cffi:defcfun ("CreateFontIndirectW" create-font-indirect) :pointer (font :pointer))
(cffi:defcfun ("GetStockObject" get-stock-object) :pointer (object :int))
(cffi:defcfun ("SelectObject" select-object) :pointer (dc :pointer) (object :pointer))
(cffi:defcfun ("GetTextExtentPoint32W" get-text-extent-point) :boolean
  (dc :pointer) (text wstring) (length :int) (size (:pointer (:struct size))))
(cffi:defcfun ("MoveToEx" move-to-ex) :boolean
  (dc :pointer) (x :int) (y :int) (point :pointer))
(cffi:defcfun ("LineTo" line-to) :boolean (dc :pointer) (x :int) (y :int))
(cffi:defcfun ("Ellipse" ellipse) :boolean
  (dc :pointer) (left :int) (top :int) (right :int) (bottom :int))

(defconstant +ws-overlappedwindow+ #x00CF0000)
(defconstant +ws-clipchildren+ #x02000000)
(defconstant +ws-child+ #x40000000)
(defconstant +ws-visible+ #x10000000)
(defconstant +ws-tabstop+ #x00010000)
(defconstant +ws-ex-clientedge+ #x00000200)
(defconstant +es-autohscroll+ #x0080)
(defconstant +ss-leftnowordwrap+ #x000C)
(defconstant +cw-usedefault+ (- (expt 2 31)))
(defconstant +hwnd-message+ -3 "The parent of a message-only window.")
(defconstant +wm-destroy+ #x0002)
(defconstant +wm-size+ #x0005)
(defconstant +wm-paint+ #x000F)
(defconstant +wm-setfont+ #x0030)
(defconstant +wm-command+ #x0111)
(defconstant +wm-app+ #x8000)
(defconstant +bn-clicked+ 0)
(defconstant +sw-show+ 5)
(defconstant +idc-arrow+ 32512)
(defconstant +color-window+ 5)
(defconstant +color-3dface+ 15)
(defconstant +spi-getnonclientmetrics+ #x0029)
(defconstant +nonclientmetrics-size+ 504
  "The size of NONCLIENTMETRICSW, in bytes.")
(defconstant +message-font-offset+ 408
  "Where lfMessageFont starts in NONCLIENTMETRICSW, in bytes.")
(defconstant +icc-standard-classes+ #x4000)
(defconstant +null-brush+ 5)

;;; Windows calls back with a window handle, and every window that
;;; Galileo makes is remembered here, with the element that it's the
;;; native counterpart of.

(defvar *elements* (make-hash-table)
  "The element of each window that Galileo has made, by its address.")

(defun window-element (window)
  "Return the element whose native counterpart is WINDOW, or NIL."
  (gethash (cffi:pointer-address window) *elements*))

(defvar *backend-of-callbacks* nil
  "The Win32 backend whose event loop is running.")

(defclass win32-backend (backend)
  ((message-window :initform nil
                   :accessor message-window
                   :documentation "A hidden window that receives posted functions.")
   (posted :initform '()
           :accessor posted
           :documentation "Functions waiting to be called in the event loop.")
   (lock :initform (bt2:make-lock :name "Win32 posted functions")
         :reader posted-lock
         :documentation "Guards POSTED, which other threads add to.")
   (font :initform nil
         :accessor gui-font
         :documentation "The font that every control is drawn with.")
   (windows :initform 0
            :accessor window-count
            :documentation "How many top-level windows are open.")
   (quit-when-closed :initform nil
                     :accessor quit-when-closed
                     :documentation "True if the event loop should stop when
its last window is closed."))
  (:documentation "Galileo's backend for Win32."))

(defclass win32-port ()
  ((dc :initarg :dc
       :reader port-dc
       :documentation "The device context that the pane is painted with."))
  (:documentation "A port that draws with GDI."))

;;; Window classes.  A top-level window and an output pane are windows
;;; of classes of our own, whose window procedures are Lisp callbacks.
;;; Everything else is one of the controls that Windows provides.

(defun register-window-class (name procedure colour)
  "Register a window class called NAME, whose window procedure is the
callback PROCEDURE, and whose background is the system COLOUR.  Windows
copies the class name, so it can be freed."
  (cffi:with-foreign-object (class '(:struct wndclassex))
    (cffi:with-foreign-string (class-name name :encoding :utf-16le)
      (flet ((field (slot value)
               (setf (cffi:foreign-slot-value class '(:struct wndclassex) slot)
                     value)))
        (field 'size (cffi:foreign-type-size '(:struct wndclassex)))
        (field 'style 3)                ; CS_HREDRAW | CS_VREDRAW
        (field 'window-procedure (cffi:get-callback procedure))
        (field 'class-extra 0)
        (field 'window-extra 0)
        (field 'instance (get-module-handle (cffi:null-pointer)))
        (field 'icon (cffi:null-pointer))
        (field 'cursor (load-cursor (cffi:null-pointer)
                                    (cffi:make-pointer +idc-arrow+)))
        (field 'background (cffi:make-pointer (1+ colour)))
        (field 'menu-name (cffi:null-pointer))
        (field 'class-name class-name)
        (field 'small-icon (cffi:null-pointer)))
      (register-class-ex class))))

(defun create-control (pane class style &key (ex-style 0) (text ""))
  "Create a control of the window CLASS for PANE, inside its interface's
window, and remember it."
  (let ((window (create-window-ex ex-style class text
                                  (logior +ws-child+ +ws-visible+ style)
                                  0 0 0 0
                                  (native (element-interface pane))
                                  (cffi:null-pointer)
                                  (get-module-handle (cffi:null-pointer))
                                  (cffi:null-pointer))))
    (send-message window +wm-setfont+
                  (cffi:pointer-address (gui-font *backend-of-callbacks*)) 1)
    (setf (gethash (cffi:pointer-address window) *elements*) pane)
    window))

(defmethod create-native ((backend win32-backend) (interface interface))
  (let ((window (create-window-ex 0 "GalileoWindow" (interface-title interface)
                                  (logior +ws-overlappedwindow+ +ws-clipchildren+)
                                  +cw-usedefault+ +cw-usedefault+
                                  (interface-width interface)
                                  (interface-height interface)
                                  (cffi:null-pointer) (cffi:null-pointer)
                                  (get-module-handle (cffi:null-pointer))
                                  (cffi:null-pointer))))
    (setf (gethash (cffi:pointer-address window) *elements*) interface)
    window))

;;; A layout has no window of its own in Win32: the front end places
;;; its panes directly in the interface's window.

(defmethod create-native ((backend win32-backend) (layout layout))
  :layout)

(defmethod create-native ((backend win32-backend) (pane label-pane))
  (create-control pane "STATIC" +ss-leftnowordwrap+ :text (pane-text pane)))

(defmethod create-native ((backend win32-backend) (pane push-button))
  (create-control pane "BUTTON" +ws-tabstop+ :text (pane-text pane)))

(defmethod create-native ((backend win32-backend) (pane text-input-pane))
  (create-control pane "EDIT" (logior +ws-tabstop+ +es-autohscroll+)
                  :ex-style +ws-ex-clientedge+ :text (pane-text pane)))

(defmethod create-native ((backend win32-backend) (pane output-pane))
  (create-control pane "GalileoOutputPane" 0))

(defmethod add-native-child ((backend win32-backend) parent child)
  (declare (ignore parent child)))

(defmethod show-native ((backend win32-backend) interface)
  (incf (window-count backend))
  (layout-window backend interface)
  (show-window (native interface) +sw-show+)
  (update-window (native interface)))

(defmethod destroy-native ((backend win32-backend) interface)
  (destroy-window (native interface)))

(defun layout-window (backend interface)
  "Arrange INTERFACE's panes to fill its window as it is now."
  (cffi:with-foreign-object (rect '(:struct rect))
    (get-client-rect (native interface) rect)
    (cffi:with-foreign-slots ((right bottom) rect (:struct rect))
      (arrange-interface backend interface right bottom))))

;;; Text and sizes.

(defmethod native-text ((backend win32-backend) pane)
  (let ((length (get-window-text-length (native pane))))
    (cffi:with-foreign-object (buffer :uint16 (1+ length))
      (get-window-text (native pane) buffer (1+ length))
      (values (cffi:foreign-string-to-lisp buffer :encoding :utf-16le)))))

(defmethod set-native-text ((backend win32-backend) pane text)
  (set-window-text (native pane) text))

(defmethod set-native-text :after ((backend win32-backend) (pane label-pane) text)
  (declare (ignore text))
  ;; A label's new text may need more room than its old.
  (layout-window backend (element-interface pane)))

(defun text-size (backend window text)
  "Return the width and height of TEXT in the GUI font, as two values."
  (let ((dc (get-dc window)))
    (unwind-protect
         (cffi:with-foreign-object (size '(:struct size))
           (select-object dc (gui-font backend))
           (get-text-extent-point dc text (length text) size)
           (cffi:with-foreign-slots ((cx cy) size (:struct size))
             (values cx cy)))
      (release-dc window dc))))

(defmethod native-preferred-size ((backend win32-backend) (pane label-pane))
  (text-size backend (native pane) (pane-text pane)))

(defmethod native-preferred-size ((backend win32-backend) (pane push-button))
  (multiple-value-bind (width height)
      (text-size backend (native pane) (pane-text pane))
    (values (max 75 (+ width 24)) (max 23 (+ height 10)))))

(defmethod native-preferred-size ((backend win32-backend) (pane text-input-pane))
  (multiple-value-bind (width height) (text-size backend (native pane) "0")
    (values (+ 8 (* width (input-width pane))) (+ height 8))))

(defmethod set-native-geometry ((backend win32-backend) pane x y width height)
  (move-window (native pane) x y width height t))

(defmethod native-size ((backend win32-backend) pane)
  (cffi:with-foreign-object (rect '(:struct rect))
    (get-client-rect (native pane) rect)
    (cffi:with-foreign-slots ((right bottom) rect (:struct rect))
      (values right bottom))))

;;; Drawing.

(defmethod redraw-native ((backend win32-backend) pane)
  (invalidate-rect (native pane) (cffi:null-pointer) t))

(defmethod draw-line ((port win32-port) x1 y1 x2 y2)
  (move-to-ex (port-dc port) (round x1) (round y1) (cffi:null-pointer))
  (line-to (port-dc port) (round x2) (round y2)))

(defmethod draw-circle ((port win32-port) x y radius)
  (ellipse (port-dc port) (round (- x radius)) (round (- y radius))
           (round (+ x radius)) (round (+ y radius))))

(defun paint (window pane)
  "Paint output PANE, whose window is WINDOW, in answer to WM_PAINT."
  (cffi:with-foreign-object (paint '(:struct paintstruct))
    (let ((dc (begin-paint window paint)))
      (unwind-protect
           (progn
             (select-object dc (get-stock-object +null-brush+))
             (display-pane pane (make-instance 'win32-port :dc dc)))
        (end-paint window paint)))))

;;; The window procedures.

(cffi:defcallback (window-procedure :convention :stdcall) :intptr
    ((window :pointer) (message :uint) (wparam :uintptr) (lparam :intptr))
  (let ((backend *backend-of-callbacks*)
        (interface (window-element window)))
    (cond ((null interface))
          ((= message +wm-size+)
           (arrange-interface backend interface
                              (ldb (byte 16 0) lparam) (ldb (byte 16 16) lparam))
           (return-from window-procedure 0))
          ((and (= message +wm-command+)
                (= (ldb (byte 16 16) wparam) +bn-clicked+))
           (let ((pane (window-element (cffi:make-pointer lparam))))
             (when (typep pane 'push-button)
               (invoke-callback (button-callback pane) pane)
               (return-from window-procedure 0))))
          ((= message +wm-destroy+)
           (remhash (cffi:pointer-address window) *elements*)
           (element-destroyed backend interface)
           (when (and (zerop (decf (window-count backend)))
                      (quit-when-closed backend))
             (post-quit-message 0))
           (return-from window-procedure 0))))
  (def-window-proc window message wparam lparam))

(cffi:defcallback (output-pane-procedure :convention :stdcall) :intptr
    ((window :pointer) (message :uint) (wparam :uintptr) (lparam :intptr))
  (let ((pane (window-element window)))
    (if (and pane (= message +wm-paint+))
        (progn (paint window pane) 0)
        (def-window-proc window message wparam lparam))))

(cffi:defcallback (message-procedure :convention :stdcall) :intptr
    ((window :pointer) (message :uint) (wparam :uintptr) (lparam :intptr))
  (if (= message +wm-app+)
      (let ((backend *backend-of-callbacks*))
        (loop for function = (bt2:with-lock-held ((posted-lock backend))
                               (pop (posted backend)))
              while function
              do (invoke-callback function))
        0)
      (def-window-proc window message wparam lparam)))

;;; The event loop.

(defmethod post-to-event-loop ((backend win32-backend) function)
  (bt2:with-lock-held ((posted-lock backend))
    (setf (posted backend) (append (posted backend) (list function))))
  (when (message-window backend)
    (post-message (message-window backend) +wm-app+ 0 0))
  (values))

(cffi:defcstruct actctx
  (size :ulong) (flags :uint32) (source :pointer)
  (architecture :uint16) (language :uint16) (assembly-directory :pointer)
  (resource-name :pointer) (application-name :pointer) (module :pointer))

(cffi:defcstruct initcommoncontrolsex
  (size :uint32) (classes :uint32))

(cffi:defcfun ("CreateActCtxW" create-act-ctx) :pointer
  (context (:pointer (:struct actctx))))
(cffi:defcfun ("ActivateActCtx" activate-act-ctx) :boolean
  (context :pointer) (cookie :pointer))
(cffi:defcfun ("LoadLibraryW" load-library) :pointer (name wstring))
(cffi:defcfun ("GetProcAddress" get-proc-address) :pointer
  (module :pointer) (name :string))

(defparameter *common-controls-manifest*
  "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>
<assembly xmlns=\"urn:schemas-microsoft-com:asm.v1\" manifestVersion=\"1.0\">
  <dependency>
    <dependentAssembly>
      <assemblyIdentity type=\"win32\" name=\"Microsoft.Windows.Common-Controls\"
                        version=\"6.0.0.0\" processorArchitecture=\"*\"
                        publicKeyToken=\"6595b64144ccf1df\" language=\"*\"/>
    </dependentAssembly>
  </dependency>
</assembly>
"
  "A manifest that asks for version 6 of the common controls, which draw
themselves in the style of the version of Windows they run on.")

(defun enable-visual-styles ()
  "Make the controls that this thread creates draw in the current style of
Windows, as an application with the manifest above would, by activating
that manifest in this thread and loading the common controls that it
names.  Without it, they look as they did in Windows 95."
  (let ((file (merge-pathnames "galileo.manifest" (uiop:temporary-directory))))
    (with-open-file (out file :direction :output :if-exists :supersede
                              :external-format :utf-8)
      (write-string *common-controls-manifest* out))
    (cffi:with-foreign-object (context '(:struct actctx))
      (cffi:with-foreign-string (source (uiop:native-namestring file)
                                        :encoding :utf-16le)
        (loop for i below (cffi:foreign-type-size '(:struct actctx))
              do (setf (cffi:mem-aref context :uint8 i) 0))
        (setf (cffi:foreign-slot-value context '(:struct actctx) 'size)
              (cffi:foreign-type-size '(:struct actctx))
              (cffi:foreign-slot-value context '(:struct actctx) 'source)
              source)
        (let ((handle (create-act-ctx context)))
          (unless (= (cffi:pointer-address handle) (ldb (byte 64 0) -1))
            (cffi:with-foreign-object (cookie :uintptr)
              (activate-act-ctx handle cookie))))))
    (let ((init (get-proc-address (load-library "comctl32.dll")
                                  "InitCommonControlsEx")))
      (cffi:with-foreign-object (controls '(:struct initcommoncontrolsex))
        (setf (cffi:foreign-slot-value controls '(:struct initcommoncontrolsex) 'size)
              (cffi:foreign-type-size '(:struct initcommoncontrolsex))
              (cffi:foreign-slot-value controls '(:struct initcommoncontrolsex) 'classes)
              +icc-standard-classes+)
        (cffi:foreign-funcall-pointer init () :pointer controls :boolean)))))

(defun message-font ()
  "Return the font that Windows uses for the text of message boxes, which
is the font that its own applications use for their controls."
  (cffi:with-foreign-object (metrics :uint8 +nonclientmetrics-size+)
    (setf (cffi:mem-ref metrics :uint) +nonclientmetrics-size+)
    (system-parameters-info +spi-getnonclientmetrics+ +nonclientmetrics-size+
                            metrics 0)
    (create-font-indirect (cffi:inc-pointer metrics +message-font-offset+))))

(defun run-message-loop (backend)
  "Register Galileo's window classes, and run the message loop in this
thread until a WM_QUIT arrives."
  (setf *backend-of-callbacks* backend
        (event-loop-thread backend) (bt2:current-thread))
  (enable-visual-styles)
  (setf (gui-font backend) (message-font))
  (register-window-class "GalileoWindow" 'window-procedure +color-3dface+)
  (register-window-class "GalileoOutputPane" 'output-pane-procedure +color-window+)
  (register-window-class "GalileoMessages" 'message-procedure +color-window+)
  (setf (message-window backend)
        (create-window-ex 0 "GalileoMessages" "" 0 0 0 0 0
                          (cffi:make-pointer (ldb (byte 64 0) +hwnd-message+))
                          (cffi:null-pointer)
                          (get-module-handle (cffi:null-pointer))
                          (cffi:null-pointer)))
  (post-message (message-window backend) +wm-app+ 0 0)
  (cffi:with-foreign-object (msg '(:struct msg))
    (loop while (plusp (get-message msg (cffi:null-pointer) 0 0))
          do (translate-message msg)
             (dispatch-message msg)))
  (setf (event-loop-thread backend) nil
        (message-window backend) nil))

(defmethod run-event-loop ((backend win32-backend))
  (setf (quit-when-closed backend) t)
  (run-message-loop backend))

(defmethod start-event-loop ((backend win32-backend))
  (let ((ready (bt2:make-semaphore)))
    (post-to-event-loop backend (lambda () (bt2:signal-semaphore ready)))
    (bt2:make-thread (lambda () (run-message-loop backend))
                     :name "Win32 message loop")
    (bt2:wait-on-semaphore ready)))

(defmethod stop-event-loop ((backend win32-backend))
  (post-to-event-loop backend (lambda () (post-quit-message 0))))
```

Add the system to the end of `galileo.asd`, and the Win32 backend to `galileo/native`.  SBCL has `:win32` among its features on 64-bit Windows as well as 32-bit, as LispWorks does, while some other Lisps use `:windows`, so the feature expression tests for either:

```lisp
(asdf:defsystem "galileo/win32"
  :description "Galileo's backend for Win32, on Windows."
  :depends-on ("galileo" "cffi")
  :components ((:module "backends"
                :components ((:file "win32")))))
```

```lisp
(asdf:defsystem "galileo/native"
  :description "Galileo with the backend for the platform it's loaded on."
  :depends-on ("galileo"
               (:feature (:or :linux :bsd) "galileo/gtk4")
               (:feature (:or :win32 :windows) "galileo/win32"))
  :components ((:module "backends"
                :components ((:file "native")))))
```

And choose the Win32 backend on Windows, in `backends/native.lisp`:

```lisp
(setf *backend*
      #+(or linux bsd) (make-instance 'galileo/gtk4:gtk4-backend)
      #+(or win32 windows) (make-instance 'galileo/win32:win32-backend)
      #-(or linux bsd win32 windows)
      (error "Galileo has no backend for this platform yet."))
```

##### In the REPL

Start a new Lisp on Windows, with SBCL and Quicklisp, and try the same session as in Stage 3:

```lisp
(ql:quickload "flight-planner/app")

galileo:*backend*

(in-package #:flight-planner/ui)

(defparameter *window* (display (make-instance 'planner-window)))

(setf (pane-text (speed-field *window*)) "11.12")

(plot-course (plot-button *window*))

(pane-text (status-label *window*))

(pane-size (chart *window*))

(destroy *window*)
```

##### What You Should See

```lisp
* (ql:quickload "flight-planner/app")
To load "flight-planner/app":
  Load 1 ASDF system:
    flight-planner/app
; Loading "flight-planner/app"
..................................................
[package flight-planner]..........................
[package alexandria]..............................
[package alexandria-2]............................
[package global-vars].............................
[package trivial-garbage].........................
[package bordeaux-threads]........................
[package bt2].....................................
[package galileo].................................
[package flight-planner/ui].......................
[package babel-encodings].........................
[package babel]...................................
..................................................
[package cffi-sys]................................
[package cffi-features]...........................
[package cffi]....................................
..................................................
[package galileo/win32]........
("flight-planner/app")

* galileo:*backend*
#<GALILEO/WIN32:WIN32-BACKEND {110658F113}>

* (in-package #:flight-planner/ui)
#<PACKAGE "FLIGHT-PLANNER/UI">

* (defparameter *window* (display (make-instance 'planner-window)))
*WINDOW*

* (setf (pane-text (speed-field *window*)) "11.12")
"11.12"

* (plot-course (plot-button *window*))

* (pane-text (status-label *window*))
"Reaches the Moon after 64.7 hours."

* (pane-size (chart *window*))
674
542

* (destroy *window*)
```

The session is the same as on Linux, apart from the backend and the chart's size, which depends on the fonts.  The window looks like this, here under Wine, which runs Windows programs on Linux with its own implementation of Win32, and draws them in a style of its own:

<!-- TODO(verify): take this screenshot on Windows, with visual styles, and replace the one from Wine. -->

<picture>![The flight planner's window under Wine, with Win32's own controls: the same four labelled fields, Plot Course button and status line as on Linux, in a smaller font, and the same chart of the course to the Moon, on a white output pane.](/static/img/3-04-02-win32.png)</picture>

Then run the front end's tests, which include the layout engine's now:

```lisp
* (asdf:test-system "galileo")

Running test suite GALILEO
 Running test PARENTS .
 Running test DISPLAY-CREATES-PARENTS-FIRST .
 Running test TEXT-BEFORE-AND-AFTER ..
 Running test PRESSING-CALLS-BACK .
 Running test ERRORS-IN-CALLBACKS ..
 Running test DESTROYING-FORGETS-NATIVES .
 Running test ARRANGING ..
 Did 10 checks.
    Pass: 10 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

#### Stage 5: The Cocoa Backend

<!-- TODO(verify): every step of this stage on macOS.  The backend has been compiled with SBCL on Linux, which catches syntax and undefined names, but it has never been run. -->

Cocoa is the interface of macOS, and its widgets, from `NSWindow` to `NSButton`, are Objective-C objects in Apple's AppKit framework.  Objective-C sends a *message* to an object by calling one C function, `objc_msgSend`, with the object, a *selector* that names the method, and the method's own arguments, so a Lisp program can use any of AppKit through that one function, declared once for each combination of argument types that the program needs.  Some of AppKit's methods take or return small C structures by value, such as an `NSRect`; CFFI can pass those with cffi-libffi, which calls the function through libffi.

AppKit calls back into Lisp through methods of Objective-C classes, which a program can define at run time with the Objective-C runtime's own functions, `objc_allocateClassPair`, `class_addMethod` and `objc_registerClassPair`, with Lisp callbacks as the methods.  Galileo defines four: a content view for each window, which places the panes whenever the window changes size, since AppKit won't place them either; a view for output panes, which draws them; a delegate that hears when a window is closed; and a target for the actions of buttons, which also runs the functions posted to the event loop.

Two of the views are *flipped*.  AppKit puts the origin of a view at its bottom left, with *y* going up, as it is in mathematics, while every other platform in this chapter puts it at the top left, with *y* going down, as the front end and the planner expect.  A view whose `isFlipped` method returns true has its origin at the top left instead, so the difference never leaves the backend.

The last difference is the hardest.  AppKit only runs in a process's main thread, the one the program started in, which at a REPL is usually the thread that the REPL runs in.  trivial-main-thread can run a function in the main thread while your REPL moves to another, which SLIME and Sly arrange for you, so the backend starts AppKit's event loop with it.

##### In the File

Create `backends/cocoa.lisp`:

```lisp
;;;; backends/cocoa.lisp

(defpackage #:galileo/cocoa
  (:use #:cl #:galileo)
  (:export #:cocoa-backend))

(in-package #:galileo/cocoa)

;;; Cocoa, through the Objective-C runtime.  Every message to an object
;;; goes through objc_msgSend, which takes the receiver, the selector
;;; and the method's own arguments, and is declared here once for each
;;; combination of argument types that the backend needs.  Some of
;;; AppKit's methods take or return small structures, such as NSRect,
;;; which CFFI can pass by value with cffi-libffi.

(cffi:define-foreign-library objc (:darwin "/usr/lib/libobjc.A.dylib"))
(cffi:define-foreign-library appkit (:darwin (:framework "AppKit")))
(cffi:use-foreign-library objc)
(cffi:use-foreign-library appkit)

(cffi:defcstruct ns-point (x :double) (y :double))
(cffi:defcstruct ns-size (width :double) (height :double))
(cffi:defcstruct ns-rect (origin (:struct ns-point)) (size (:struct ns-size)))

(cffi:defcfun ("objc_getClass" objc-get-class) :pointer (name :string))
(cffi:defcfun ("sel_registerName" sel-register-name) :pointer (name :string))
(cffi:defcfun ("objc_allocateClassPair" allocate-class-pair) :pointer
  (superclass :pointer) (name :string) (extra :size))
(cffi:defcfun ("objc_registerClassPair" register-class-pair) :void (class :pointer))
(cffi:defcfun ("class_addMethod" class-add-method) :boolean
  (class :pointer) (selector :pointer) (implementation :pointer) (types :string))
(cffi:defcfun ("objc_autoreleasePoolPush" autorelease-pool-push) :pointer)
(cffi:defcfun ("objc_autoreleasePoolPop" autorelease-pool-pop) :void (pool :pointer))

(cffi:defcfun ("objc_msgSend" send) :pointer
  (receiver :pointer) (selector :pointer))
(cffi:defcfun ("objc_msgSend" send-object) :pointer
  (receiver :pointer) (selector :pointer) (object :pointer))
(cffi:defcfun ("objc_msgSend" send-string) :pointer
  (receiver :pointer) (selector :pointer) (string :string))
(cffi:defcfun ("objc_msgSend" send-integer) :pointer
  (receiver :pointer) (selector :pointer) (integer :long))
(cffi:defcfun ("objc_msgSend" send-boolean) :pointer
  (receiver :pointer) (selector :pointer) (boolean :boolean))
(cffi:defcfun ("objc_msgSend" send-rect) :pointer
  (receiver :pointer) (selector :pointer) (rect (:struct ns-rect)))
(cffi:defcfun ("objc_msgSend" send-size) :pointer
  (receiver :pointer) (selector :pointer) (size (:struct ns-size)))
(cffi:defcfun ("objc_msgSend" send-returning-string) :string
  (receiver :pointer) (selector :pointer))
(cffi:defcfun ("objc_msgSend" send-returning-size) (:struct ns-size)
  (receiver :pointer) (selector :pointer))
(cffi:defcfun ("objc_msgSend" send-selector-on-main-thread) :void
  (receiver :pointer) (selector :pointer) (action :pointer) (object :pointer)
  (wait :boolean))

(cffi:defcfun ("CGContextSetLineWidth" cg-set-line-width) :void
  (context :pointer) (width :double))
(cffi:defcfun ("CGContextMoveToPoint" cg-move-to-point) :void
  (context :pointer) (x :double) (y :double))
(cffi:defcfun ("CGContextAddLineToPoint" cg-add-line-to-point) :void
  (context :pointer) (x :double) (y :double))
(cffi:defcfun ("CGContextAddArc" cg-add-arc) :void
  (context :pointer) (x :double) (y :double) (radius :double)
  (start :double) (end :double) (clockwise :int))
(cffi:defcfun ("CGContextStrokePath" cg-stroke-path) :void (context :pointer))

(defun class-named (name)
  "Return the Objective-C class called NAME."
  (objc-get-class name))

(defun selector (name)
  "Return the selector called NAME."
  (sel-register-name name))

(defun ns-string (string)
  "Return a new NSString holding STRING."
  (send-string (class-named "NSString") (selector "stringWithUTF8String:") string))

(defun lisp-string (ns-string)
  "Return the Lisp string that NS-STRING holds."
  (send-returning-string ns-string (selector "UTF8String")))

(defun rect (x y width height)
  "Return a property list that CFFI converts to an NSRect."
  (list 'origin (list 'x (float x 1d0) 'y (float y 1d0))
        'size (list 'width (float width 1d0) 'height (float height 1d0))))

(defconstant +window-style+ (logior 1 2 4 8)
  "A window that's titled, closable, miniaturizable and resizable.")

;;; Galileo defines four classes of its own at run time: a content view
;;; for each window, which places its panes when it's resized; a view
;;; for output panes, which draws them; a delegate that hears when a
;;; window closes; and a target for the actions of controls, which
;;; also runs the functions posted to the event loop.  Their methods
;;; are Lisp callbacks.

(defvar *elements* (make-hash-table)
  "The element of each Objective-C object that Galileo has made, by address.")

(defun object-element (object)
  "Return the element whose native counterpart is OBJECT, or NIL."
  (gethash (cffi:pointer-address object) *elements*))

(defun remember (object element)
  "Remember that OBJECT is ELEMENT's native counterpart, and return OBJECT."
  (setf (gethash (cffi:pointer-address object) *elements*) element)
  object)

(defvar *backend-of-callbacks* nil
  "The Cocoa backend whose event loop is running.")

(defclass cocoa-backend (backend)
  ((target :initform nil
           :accessor target
           :documentation "The instance of GalileoTarget.")
   (delegate :initform nil
             :accessor delegate
             :documentation "The instance of GalileoWindowDelegate.")
   (posted :initform '()
           :accessor posted
           :documentation "Functions waiting to be called in the event loop.")
   (lock :initform (bt2:make-lock :name "Cocoa posted functions")
         :reader posted-lock
         :documentation "Guards POSTED, which other threads add to.")
   (windows :initform 0
            :accessor window-count
            :documentation "How many windows are open.")
   (quit-when-closed :initform nil
                     :accessor quit-when-closed
                     :documentation "True if the application should end when
its last window is closed."))
  (:documentation "Galileo's backend for Cocoa."))

(defclass cocoa-port ()
  ((context :initarg :context
            :reader port-context
            :documentation "The Core Graphics context that the view draws with."))
  (:documentation "A port that draws with Core Graphics."))

(defun send-super-size (object class width height)
  "Send setFrameSize: to OBJECT as an instance of CLASS's superclass."
  (cffi:with-foreign-object (super :pointer 2)
    (setf (cffi:mem-aref super :pointer 0) object
          (cffi:mem-aref super :pointer 1)
          (send (class-named class) (selector "superclass")))
    (cffi:foreign-funcall "objc_msgSendSuper"
                          :pointer super :pointer (selector "setFrameSize:")
                          (:struct ns-size) (list 'width width 'height height)
                          :void)))

;;; CFFI's callbacks can't take structures by value, but an NSSize is
;;; passed in the same two floating-point registers as two doubles, on
;;; both x86-64 and ARM64, so setFrameSize: is declared that way.  The
;;; rectangle that drawRect: is given isn't needed, so it's left out.

(cffi:defcallback content-set-frame-size :void
    ((self :pointer) (cmd :pointer) (width :double) (height :double))
  (declare (ignore cmd))
  (send-super-size self "GalileoContentView" width height)
  (let ((interface (object-element self)))
    (when interface
      (arrange-interface *backend-of-callbacks* interface
                         (round width) (round height)))))

(cffi:defcallback flipped :boolean ((self :pointer) (cmd :pointer))
  (declare (ignore self cmd))
  t)

(cffi:defcallback output-draw-rect :void ((self :pointer) (cmd :pointer))
  (declare (ignore cmd))
  (let ((pane (object-element self))
        (context (send (send (class-named "NSGraphicsContext")
                             (selector "currentContext"))
                       (selector "CGContext"))))
    (when pane
      (cg-set-line-width context 1d0)
      (display-pane pane (make-instance 'cocoa-port :context context)))))

(cffi:defcallback window-will-close :void
    ((self :pointer) (cmd :pointer) (notification :pointer))
  (declare (ignore self cmd))
  (let* ((backend *backend-of-callbacks*)
         (window (send notification (selector "object")))
         (interface (object-element window)))
    (when interface
      (remhash (cffi:pointer-address window) *elements*)
      (element-destroyed backend interface)
      (when (and (zerop (decf (window-count backend)))
                 (quit-when-closed backend))
        (send-object (send (class-named "NSApplication")
                           (selector "sharedApplication"))
                     (selector "terminate:") (cffi:null-pointer))))))

(cffi:defcallback target-action :void
    ((self :pointer) (cmd :pointer) (sender :pointer))
  (declare (ignore self cmd))
  (let ((pane (object-element sender)))
    (when (typep pane 'push-button)
      (invoke-callback (button-callback pane) pane))))

(cffi:defcallback target-run-posted :void
    ((self :pointer) (cmd :pointer) (object :pointer))
  (declare (ignore self cmd object))
  (let ((backend *backend-of-callbacks*))
    (loop for function = (bt2:with-lock-held ((posted-lock backend))
                           (pop (posted backend)))
          while function
          do (invoke-callback function))))

(defun define-class (name superclass methods)
  "Define the Objective-C class NAME as a subclass of SUPERCLASS, with
METHODS, a list of (selector callback type-encoding), and return it."
  (let ((class (allocate-class-pair (class-named superclass) name 0)))
    (loop for (selector callback types) in methods
          do (class-add-method class (selector selector)
                              (cffi:get-callback callback) types))
    (register-class-pair class)
    class))

(defun define-classes ()
  "Define Galileo's own Objective-C classes."
  (define-class "GalileoContentView" "NSView"
                '(("setFrameSize:" content-set-frame-size "v@:{CGSize=dd}")
                  ("isFlipped" flipped "c@:")))
  (define-class "GalileoOutputView" "NSView"
                '(("drawRect:" output-draw-rect "v@:{CGRect={CGPoint=dd}{CGSize=dd}}")
                  ("isFlipped" flipped "c@:")))
  (define-class "GalileoWindowDelegate" "NSObject"
                '(("windowWillClose:" window-will-close "v@:@")))
  (define-class "GalileoTarget" "NSObject"
                '(("galileoAction:" target-action "v@:@")
                  ("galileoRunPosted:" target-run-posted "v@:@"))))

(defun new (class)
  "Return a new instance of the Objective-C CLASS, named by a string."
  (send (send (class-named class) (selector "alloc")) (selector "init")))

;;; Creating the native counterparts.  A layout is no view at all: the
;;; front end places its panes in the window's content view.

(defmethod create-native ((backend cocoa-backend) (interface interface))
  (let ((window (new "NSWindow"))
        (content (new "GalileoContentView")))
    (send-integer window (selector "setStyleMask:") +window-style+)
    (send-boolean window (selector "setReleasedWhenClosed:") nil)
    (send-object window (selector "setTitle:") (ns-string (interface-title interface)))
    (remember content interface)
    (send-object window (selector "setContentView:") content)
    (send-size window (selector "setContentSize:")
               (list 'width (float (interface-width interface) 1d0)
                     'height (float (interface-height interface) 1d0)))
    (send-object window (selector "setDelegate:") (delegate backend))
    (remember window interface)))

(defmethod create-native ((backend cocoa-backend) (layout layout))
  :layout)

(defun add-to-window (pane view)
  "Put VIEW into the content view of PANE's window, and remember it."
  (send-object (send (native (element-interface pane)) (selector "contentView"))
               (selector "addSubview:") view)
  (remember view pane))

(defmethod create-native ((backend cocoa-backend) (pane label-pane))
  (add-to-window pane (send-object (class-named "NSTextField")
                                   (selector "labelWithString:")
                                   (ns-string (pane-text pane)))))

(defmethod create-native ((backend cocoa-backend) (pane push-button))
  (let ((button (send-object (class-named "NSButton")
                             (selector "buttonWithTitle:target:action:")
                             (ns-string (pane-text pane)))))
    (send-object button (selector "setTarget:") (target backend))
    (send-object button (selector "setAction:") (selector "galileoAction:"))
    (add-to-window pane button)))

(defmethod create-native ((backend cocoa-backend) (pane text-input-pane))
  (add-to-window pane (send-object (class-named "NSTextField")
                                   (selector "textFieldWithString:")
                                   (ns-string (pane-text pane)))))

(defmethod create-native ((backend cocoa-backend) (pane output-pane))
  (add-to-window pane (new "GalileoOutputView")))

(defmethod add-native-child ((backend cocoa-backend) parent child)
  (declare (ignore parent child)))

(defmethod show-native ((backend cocoa-backend) interface)
  (incf (window-count backend))
  (send-object (native interface) (selector "makeKeyAndOrderFront:") (cffi:null-pointer))
  (send-boolean (send (class-named "NSApplication") (selector "sharedApplication"))
                (selector "activateIgnoringOtherApps:") t))

(defmethod destroy-native ((backend cocoa-backend) interface)
  (send (native interface) (selector "close")))

;;; Text and sizes.

(defmethod native-text ((backend cocoa-backend) pane)
  (lisp-string (send (native pane) (selector "stringValue"))))

(defmethod set-native-text ((backend cocoa-backend) pane text)
  (send-object (native pane) (selector "setStringValue:") (ns-string text)))

(defmethod set-native-text :after ((backend cocoa-backend) (pane label-pane) text)
  (declare (ignore text))
  (let ((content (send (native (element-interface pane)) (selector "contentView"))))
    (send-size content (selector "setFrameSize:")
               (send-returning-size content (selector "frameSize")))))

(defmethod native-preferred-size ((backend cocoa-backend) pane)
  (let ((size (send-returning-size (native pane) (selector "fittingSize"))))
    (values (ceiling (getf size 'width)) (ceiling (getf size 'height)))))

(defmethod native-preferred-size ((backend cocoa-backend) (pane text-input-pane))
  (multiple-value-bind (width height) (call-next-method)
    (declare (ignore width))
    (values (* 8 (input-width pane)) height)))

(defmethod set-native-geometry ((backend cocoa-backend) pane x y width height)
  (send-rect (native pane) (selector "setFrame:") (rect x y width height)))

(defmethod native-size ((backend cocoa-backend) pane)
  (let ((size (send-returning-size (native pane) (selector "frameSize"))))
    (values (round (getf size 'width)) (round (getf size 'height)))))

;;; Drawing.  The output view is flipped, so Y goes down, as it does on
;;; the other platforms.

(defmethod redraw-native ((backend cocoa-backend) pane)
  (send-boolean (native pane) (selector "setNeedsDisplay:") t))

(defmethod draw-line ((port cocoa-port) x1 y1 x2 y2)
  (let ((context (port-context port)))
    (cg-move-to-point context (float x1 1d0) (float y1 1d0))
    (cg-add-line-to-point context (float x2 1d0) (float y2 1d0))
    (cg-stroke-path context)))

(defmethod draw-circle ((port cocoa-port) x y radius)
  (let ((context (port-context port)))
    (cg-move-to-point context (float (+ x radius) 1d0) (float y 1d0))
    (cg-add-arc context (float x 1d0) (float y 1d0) (float radius 1d0)
                     0d0 (* 2 pi) 0)
    (cg-stroke-path context)))

;;; The event loop.  AppKit insists on running in the process's main
;;; thread, so the backend runs it there, with trivial-main-thread,
;;; and functions from other threads reach it by
;;; performSelectorOnMainThread:withObject:waitUntilDone:.

(defmethod post-to-event-loop ((backend cocoa-backend) function)
  (bt2:with-lock-held ((posted-lock backend))
    (setf (posted backend) (append (posted backend) (list function))))
  (when (target backend)
    (run-posted-soon backend))
  (values))

(defun run-application-loop (backend)
  "Set up AppKit in this thread, which must be the main thread, and run
the application until it's stopped."
  (float-features:with-float-traps-masked t
    (let ((pool (autorelease-pool-push))
          (application (send (class-named "NSApplication")
                             (selector "sharedApplication"))))
      (setf *backend-of-callbacks* backend
            (event-loop-thread backend) (bt2:current-thread))
      (unless (class-named "GalileoTarget")
        (define-classes))
      (setf (target backend) (new "GalileoTarget")
            (delegate backend) (new "GalileoWindowDelegate"))
      (send-integer application (selector "setActivationPolicy:") 0)
      (run-posted-soon backend)
      (send application (selector "run"))
      (autorelease-pool-pop pool)
      (setf (event-loop-thread backend) nil))))

(defun run-posted-soon (backend)
  "Ask for the functions posted to BACKEND to be run in the main thread."
  (send-selector-on-main-thread
   (target backend)
   (selector "performSelectorOnMainThread:withObject:waitUntilDone:")
   (selector "galileoRunPosted:")
   (cffi:null-pointer) nil))

(defmethod run-event-loop ((backend cocoa-backend))
  (setf (quit-when-closed backend) t)
  (run-application-loop backend))

(defmethod start-event-loop ((backend cocoa-backend))
  (let ((ready (bt2:make-semaphore)))
    (post-to-event-loop backend (lambda () (bt2:signal-semaphore ready)))
    (trivial-main-thread:call-in-main-thread
     (lambda () (run-application-loop backend)) :blocking nil)
    (bt2:wait-on-semaphore ready)))

(defmethod stop-event-loop ((backend cocoa-backend))
  (post-to-event-loop backend
                      (lambda ()
                        (send-object (send (class-named "NSApplication")
                                           (selector "sharedApplication"))
                                     (selector "stop:") (cffi:null-pointer)))))
```

`setFrameSize:` takes an `NSSize` by value, a structure of two doubles, and a CFFI callback can't take a structure.  On both of the processors that macOS runs on, x86-64 and ARM64, a structure of two doubles is passed in the same two floating-point registers as two separate doubles would be, so the callback is declared with two doubles instead, which is one of the few places in this chapter where you have to know how the processor passes arguments.

Add the system to the end of `galileo.asd`, and the Cocoa backend to `galileo/native`.  SBCL has `:bsd` among its features on macOS, as well as `:darwin`, so the GTK4 backend's feature expression has to leave macOS out:

```lisp
(asdf:defsystem "galileo/cocoa"
  :description "Galileo's backend for Cocoa, on macOS."
  :depends-on ("galileo" "cffi" "cffi-libffi" "float-features"
               "trivial-main-thread")
  :components ((:module "backends"
                :components ((:file "cocoa")))))
```

```lisp
(asdf:defsystem "galileo/native"
  :description "Galileo with the backend for the platform it's loaded on."
  :depends-on ("galileo"
               (:feature (:and (:or :linux :bsd) (:not :darwin)) "galileo/gtk4")
               (:feature (:or :win32 :windows) "galileo/win32")
               (:feature :darwin "galileo/cocoa"))
  :components ((:module "backends"
                :components ((:file "native")))))
```

And choose the Cocoa backend on macOS, in `backends/native.lisp`:

```lisp
(setf *backend*
      #+darwin (make-instance 'galileo/cocoa:cocoa-backend)
      #+(and (or linux bsd) (not darwin)) (make-instance 'galileo/gtk4:gtk4-backend)
      #+(or win32 windows) (make-instance 'galileo/win32:win32-backend)
      #-(or darwin linux bsd win32 windows)
      (error "Galileo has no backend for this platform yet."))
```

##### In the REPL

On macOS, in SLIME or Sly, the same session as in Stage 3 shows the planner with AppKit's own controls.

<!-- TODO(verify): replay Stage 3's session on macOS, add its transcript here, and take the screenshot. -->

#### Stage 6: Drawing the Same Everywhere

So far, the planner draws lines and circles in black, and the course with one line for every minute of the flight.  A chart that's easy to read needs more than that: colour, filled shapes, text, and a course drawn as one path, which every platform draws much faster than thousands of separate lines.  The new drawing functions come from what Cairo, GDI and Core Graphics have in common, and settle three ways in which they disagree.

* **Where text goes.**  Cairo and Graphics Ports put text on its *baseline*, the line that its letters sit on, while GDI, and AppKit in a flipped view, put it by the top left of its first character.  Galileo takes the top left, so the GTK4 backend moves down by the font's *ascent*, the height of its tallest letters above the baseline.
* **How colour is set.**  Cairo has one colour for both lines and fills, Core Graphics has one of each, and GDI draws lines with a *pen* and fills shapes with a *brush*, which have to be made, selected into the device context, and deleted afterwards.  Galileo has one colour, set with `set-colour`, and the Win32 port makes a pen and a brush of that colour when it first needs them, and deletes them when painting is done.
* **The background.**  A Win32 output pane is a window of a class whose background is white, while a GTK drawing area and an AppKit view have no background of their own.  Galileo's output panes are white on every platform, so the GTK4 and Cocoa backends paint the background before they call the display callback.

##### In the File

Add the new generic functions to `src/protocol.lisp`, after `draw-circle`:

```lisp
(defgeneric draw-lines (port points)
  (:documentation "Draw lines on PORT joining POINTS, a list of (X . Y)
conses, in order, as one path."))

(defgeneric fill-circle (port x y radius)
  (:documentation "Draw a filled circle on PORT, centred at X, Y."))

(defgeneric draw-text (port string x y)
  (:documentation "Draw STRING on PORT, with the top left of its first
character at X, Y."))

(defgeneric set-colour (port red green blue)
  (:documentation "Draw whatever's drawn next on PORT in the colour made of
RED, GREEN and BLUE, each a number from 0 to 1."))
```

Export them from `galileo`, by changing the line after `;; Drawing in an output pane` in its `defpackage`:

```lisp
   ;; Drawing in an output pane
   #:draw-line #:draw-circle #:draw-lines #:fill-circle #:draw-text
   #:set-colour
```

Add their methods to `src/null-backend.lisp`, after its method for `draw-circle`:

```lisp
(defmethod draw-lines ((port null-port) points)
  (note (port-backend port) :lines (length points)))

(defmethod fill-circle ((port null-port) x y radius)
  (note (port-backend port) :fill-circle x y radius))

(defmethod draw-text ((port null-port) string x y)
  (note (port-backend port) :text string x y))

(defmethod set-colour ((port null-port) red green blue)
  (note (port-backend port) :colour red green blue))
```

In `backends/gtk4.lisp`, add Cairo's functions after `cairo_stroke`:

```lisp
(cffi:defcfun "cairo_fill" :void (cr :pointer))
(cffi:defcfun "cairo_paint" :void (cr :pointer))
(cffi:defcfun "cairo_set_source_rgb" :void
  (cr :pointer) (red :double) (green :double) (blue :double))
(cffi:defcfun "cairo_set_font_size" :void (cr :pointer) (size :double))
(cffi:defcfun "cairo_show_text" :void (cr :pointer) (text :string))
(cffi:defcfun "cairo_font_extents" :void (cr :pointer) (extents :pointer))
```

Add the methods after the one for `draw-circle`:

```lisp
(defmethod draw-lines ((port gtk4-port) points)
  (let ((cr (cairo port)))
    (when points
      (cairo-move-to cr (float (car (first points)) 1d0)
                     (float (cdr (first points)) 1d0))
      (loop for (x . y) in (rest points)
            do (cairo-line-to cr (float x 1d0) (float y 1d0)))
      (cairo-stroke cr))))

(defmethod fill-circle ((port gtk4-port) x y radius)
  (let ((cr (cairo port)))
    (cairo-new-sub-path cr)
    (cairo-arc cr (float x 1d0) (float y 1d0) (float radius 1d0) 0d0 (* 2 pi))
    (cairo-fill cr)))

(defmethod draw-text ((port gtk4-port) string x y)
  ;; Cairo puts text on its baseline, so move down by the font's ascent,
  ;; the first of the five doubles in cairo_font_extents_t.
  (let ((cr (cairo port)))
    (cffi:with-foreign-object (extents :double 5)
      (cairo-font-extents cr extents)
      (cairo-move-to cr (float x 1d0)
                     (+ (float y 1d0) (cffi:mem-aref extents :double 0)))
      (cairo-show-text cr string))))

(defmethod set-colour ((port gtk4-port) red green blue)
  (cairo-set-source-rgb (cairo port)
                        (float red 1d0) (float green 1d0) (float blue 1d0)))
```

And paint the background in `draw-area`:

```lisp
(cffi:defcallback draw-area :void
    ((area :pointer) (cr :pointer) (width :int) (height :int) (data :pointer))
  (declare (ignore area width height))
  ;; A drawing area has no background of its own, so paint it white, as
  ;; an output pane is on the other platforms, and start in black.
  (cairo-set-source-rgb cr 1d0 1d0 1d0)
  (cairo-paint cr)
  (cairo-set-source-rgb cr 0d0 0d0 0d0)
  (cairo-set-line-width cr 1d0)
  (cairo-set-font-size cr 13d0)
  (display-pane (pointer-element data) (make-instance 'gtk4-port :cairo cr)))
```

In `backends/win32.lisp`, add GDI's functions after `Ellipse`, and two constants after `+null-brush+`:

```lisp
(cffi:defcfun ("Polyline" polyline) :boolean
  (dc :pointer) (points :pointer) (count :int))
(cffi:defcfun ("CreatePen" create-pen) :pointer
  (style :int) (width :int) (colour :uint32))
(cffi:defcfun ("CreateSolidBrush" create-solid-brush) :pointer (colour :uint32))
(cffi:defcfun ("DeleteObject" delete-object) :boolean (object :pointer))
(cffi:defcfun ("SetTextColor" set-text-color) :uint32 (dc :pointer) (colour :uint32))
(cffi:defcfun ("SetBkMode" set-bk-mode) :int (dc :pointer) (mode :int))
(cffi:defcfun ("TextOutW" text-out) :boolean
  (dc :pointer) (x :int) (y :int) (text wstring) (length :int))
```

```lisp
(defconstant +transparent+ 1)
(defconstant +black-pen+ 7)
```

Give the port its colour, pen and brush:

```lisp
(defclass win32-port ()
  ((dc :initarg :dc
       :reader port-dc
       :documentation "The device context that the pane is painted with.")
   (colour :initform 0
           :accessor port-colour
           :documentation "The colour to draw with, as a Win32 COLORREF.")
   (pen :initform nil
        :accessor port-pen
        :documentation "The pen of that colour, once it's been made.")
   (brush :initform nil
          :accessor port-brush
          :documentation "The brush of that colour, once it's been made."))
  (:documentation "A port that draws with GDI.  GDI draws lines with a pen
and fills shapes with a brush, so the port makes each of them when it's
first needed in a new colour, and deletes them when painting is done."))
```

Replace the methods for `draw-line` and `draw-circle` with these, which make the pen and brush they need:

```lisp
(defun release-tools (port)
  "Delete the pen and brush that PORT has made, if any."
  (when (port-pen port) (delete-object (port-pen port)))
  (when (port-brush port) (delete-object (port-brush port)))
  (setf (port-pen port) nil (port-brush port) nil))

(defun use-pen (port)
  "Select a pen of PORT's colour, and an empty brush, for drawing lines."
  (unless (port-pen port)
    (setf (port-pen port) (create-pen 0 1 (port-colour port))))
  (select-object (port-dc port) (port-pen port))
  (select-object (port-dc port) (get-stock-object +null-brush+)))

(defun use-brush (port)
  "Select a pen and a brush of PORT's colour, for filling shapes."
  (use-pen port)
  (unless (port-brush port)
    (setf (port-brush port) (create-solid-brush (port-colour port))))
  (select-object (port-dc port) (port-brush port)))

(defmethod set-colour ((port win32-port) red green blue)
  (flet ((byte-of (fraction) (round (* 255 fraction))))
    (let ((colour (logior (byte-of red)
                          (ash (byte-of green) 8)
                          (ash (byte-of blue) 16))))
      ;; The pen and brush are selected into the DC, so select stock
      ;; ones before deleting them.
      (select-object (port-dc port) (get-stock-object +null-brush+))
      (select-object (port-dc port) (get-stock-object +black-pen+))
      (release-tools port)
      (setf (port-colour port) colour)
      (set-text-color (port-dc port) colour))))

(defmethod draw-line ((port win32-port) x1 y1 x2 y2)
  (use-pen port)
  (move-to-ex (port-dc port) (round x1) (round y1) (cffi:null-pointer))
  (line-to (port-dc port) (round x2) (round y2)))

(defmethod draw-lines ((port win32-port) points)
  (use-pen port)
  (let ((count (length points)))
    (cffi:with-foreign-object (array :long (* 2 count))
      (loop for (x . y) in points
            for i from 0 by 2
            do (setf (cffi:mem-aref array :long i) (round x)
                     (cffi:mem-aref array :long (1+ i)) (round y)))
      (polyline (port-dc port) array count))))

(defmethod draw-circle ((port win32-port) x y radius)
  (use-pen port)
  (ellipse (port-dc port) (round (- x radius)) (round (- y radius))
           (round (+ x radius)) (round (+ y radius))))

(defmethod fill-circle ((port win32-port) x y radius)
  (use-brush port)
  (ellipse (port-dc port) (round (- x radius)) (round (- y radius))
           (round (+ x radius)) (round (+ y radius))))

(defmethod draw-text ((port win32-port) string x y)
  ;; GDI puts text by the top left of its first character already.
  (text-out (port-dc port) (round x) (round y) string (length string)))
```

And change `paint`, which now selects the font, draws text without a background of its own, and deletes the pen and brush at the end:

```lisp
(defun paint (window pane)
  "Paint output PANE, whose window is WINDOW, in answer to WM_PAINT."
  (cffi:with-foreign-object (paint '(:struct paintstruct))
    (let ((dc (begin-paint window paint)))
      (unwind-protect
           (let ((port (make-instance 'win32-port :dc dc)))
             (select-object dc (gui-font *backend-of-callbacks*))
             (set-bk-mode dc +transparent+)
             (unwind-protect (display-pane pane port)
               (select-object dc (get-stock-object +null-brush+))
               (select-object dc (get-stock-object +black-pen+))
               (release-tools port)))
        (end-paint window paint)))))
```

In `backends/cocoa.lisp`, add Core Graphics' and AppKit's functions after `CGContextStrokePath`:

```lisp
(cffi:defcfun ("CGContextFillPath" cg-fill-path) :void (context :pointer))
(cffi:defcfun ("CGContextFillRect" cg-fill-rect) :void
  (context :pointer) (rect (:struct ns-rect)))
(cffi:defcfun ("CGContextSetRGBStrokeColor" cg-set-stroke-colour) :void
  (context :pointer) (red :double) (green :double) (blue :double) (alpha :double))
(cffi:defcfun ("CGContextSetRGBFillColor" cg-set-fill-colour) :void
  (context :pointer) (red :double) (green :double) (blue :double) (alpha :double))
(cffi:defcfun ("objc_msgSend" send-draw-at-point) :void
  (receiver :pointer) (selector :pointer) (point (:struct ns-point))
  (attributes :pointer))
(cffi:defcfun ("objc_msgSend" send-colour) :pointer
  (receiver :pointer) (selector :pointer)
  (red :double) (green :double) (blue :double) (alpha :double))
(cffi:defcfun ("objc_msgSend" send-object-key) :pointer
  (receiver :pointer) (selector :pointer) (object :pointer) (key :pointer))
```

Give the port a colour:

```lisp
(defclass cocoa-port ()
  ((context :initarg :context
            :reader port-context
            :documentation "The Core Graphics context that the view draws with.")
   (colour :initform (list 0 0 0)
           :accessor port-colour
           :documentation "The colour to draw with, as a list of red, green
and blue."))
  (:documentation "A port that draws with Core Graphics, and AppKit for text."))
```

Paint the background in `output-draw-rect`:

```lisp
(cffi:defcallback output-draw-rect :void ((self :pointer) (cmd :pointer))
  (declare (ignore cmd))
  (let ((pane (object-element self))
        (context (send (send (class-named "NSGraphicsContext")
                             (selector "currentContext"))
                       (selector "CGContext"))))
    (when pane
      ;; A view has no background of its own, so paint it white, as an
      ;; output pane is on the other platforms, and start in black.
      (multiple-value-bind (width height) (native-size *backend-of-callbacks* pane)
        (cg-set-fill-colour context 1d0 1d0 1d0 1d0)
        (cg-fill-rect context (rect 0 0 width height)))
      (let ((port (make-instance 'cocoa-port :context context)))
        (set-colour port 0 0 0)
        (cg-set-line-width context 1d0)
        (display-pane pane port)))))
```

And replace the method for `draw-circle` with these:

```lisp
(defun add-circle (context x y radius)
  "Add a circle to CONTEXT's path."
  (cg-move-to-point context (float (+ x radius) 1d0) (float y 1d0))
  (cg-add-arc context (float x 1d0) (float y 1d0) (float radius 1d0)
              0d0 (* 2 pi) 0))

(defmethod draw-circle ((port cocoa-port) x y radius)
  (add-circle (port-context port) x y radius)
  (cg-stroke-path (port-context port)))

(defmethod fill-circle ((port cocoa-port) x y radius)
  (add-circle (port-context port) x y radius)
  (cg-fill-path (port-context port)))

(defmethod draw-lines ((port cocoa-port) points)
  (let ((context (port-context port)))
    (when points
      (cg-move-to-point context (float (car (first points)) 1d0)
                        (float (cdr (first points)) 1d0))
      (loop for (x . y) in (rest points)
            do (cg-add-line-to-point context (float x 1d0) (float y 1d0)))
      (cg-stroke-path context))))

(defmethod set-colour ((port cocoa-port) red green blue)
  (let ((r (float red 1d0)) (g (float green 1d0)) (b (float blue 1d0)))
    (setf (port-colour port) (list r g b))
    (cg-set-stroke-colour (port-context port) r g b 1d0)
    (cg-set-fill-colour (port-context port) r g b 1d0)))

(defmethod draw-text ((port cocoa-port) string x y)
  ;; In a flipped view, AppKit puts text by the top left of its first
  ;; character, which is what Galileo wants.
  (destructuring-bind (red green blue) (port-colour port)
    (let* ((colour (send-colour (class-named "NSColor")
                                (selector "colorWithSRGBRed:green:blue:alpha:")
                                red green blue 1d0))
           (key (cffi:mem-ref (cffi:foreign-symbol-pointer
                               "NSForegroundColorAttributeName")
                              :pointer))
           (attributes (send-object-key (class-named "NSDictionary")
                                        (selector "dictionaryWithObject:forKey:")
                                        colour key)))
      (send-draw-at-point (ns-string string) (selector "drawAtPoint:withAttributes:")
                          (list 'x (float x 1d0) 'y (float y 1d0))
                          attributes))))
```

Now the planner can draw a chart that's easier to read, with the Moon's orbit in grey, the Earth in blue, the course in orange, and labels.  In `ui/window.lisp`, replace `draw-chart` with:

```lisp
(defun draw-chart (pane port)
  "Draw the Earth, the Moon's orbit and the course on output PANE."
  (multiple-value-bind (width height) (pane-size pane)
    (flet ((point (x y) (world-to-pane x y width height))
           (radius (r) (- (world-to-pane r 0d0 width height)
                          (world-to-pane 0d0 0d0 width height))))
      (multiple-value-bind (cx cy) (point 0d0 0d0)
        (set-colour port 0.75 0.75 0.75)
        (draw-circle port cx cy (radius +moon-distance+))
        (set-colour port 0.15 0.35 0.75)
        (fill-circle port cx cy (max 4 (radius +earth-radius+)))
        (draw-text port "Earth" (+ cx 8) (+ cy 4)))
      (let ((course (window-course (element-interface pane))))
        (when course
          (set-colour port 0.85 0.4 0.1)
          (draw-lines port (mapcar (lambda (p)
                                     (multiple-value-call #'cons (point (car p) (cdr p))))
                                   (course-points course)))
          (multiple-value-bind (mx my)
              (moon-position (course-duration course))
            (multiple-value-bind (px py) (point mx my)
              (set-colour port 0.45 0.45 0.45)
              (fill-circle port px py (max 4 (radius +moon-radius+)))
              (draw-text port (format nil "Moon, ~,1F hours"
                                      (/ (course-duration course) 3600))
                         (+ px 8) (+ py 4)))))))))
```

And its test, in `tests/window.lisp`, with:

```lisp
(test plotting-draws-the-course
  "Plotting draws the course as one path through every minute of the flight,
the orbit, the Earth and the Moon."
  (let ((window (displayed-window)))
    (type-text (speed-field window) "11.12")
    (press (plot-button window))
    (let ((log (backend-log (element-backend window))))
      (is (equal (list :lines (length (course-points (window-course window))))
                 (find :lines log :key #'first)))
      (is (= 1 (count :circle log :key #'first)))
      (is (= 2 (count :fill-circle log :key #'first)))
      (is (equal '(:text "Moon, 64.7 hours")
                 (subseq (find :text log :key #'first) 0 2))))))
```

##### In the REPL

Start a new Lisp, and plot the course again:

```lisp
(ql:quickload "flight-planner/app")

(in-package #:flight-planner/ui)

(defparameter *window* (display (make-instance 'planner-window)))

(setf (pane-text (speed-field *window*)) "11.12")

(plot-course (plot-button *window*))

(destroy *window*)
```

##### What You Should See

```lisp
* (ql:quickload "flight-planner/app")
To load "flight-planner/app":
  Load 1 ASDF system:
    flight-planner/app
; Loading "flight-planner/app"
..................................................
[package flight-planner]..........................
[package alexandria]..............................
[package alexandria-2]............................
[package global-vars].............................
[package trivial-garbage].........................
[package bordeaux-threads]........................
[package bt2].....................................
[package galileo].................................
[package flight-planner/ui].......................
[package babel-encodings].........................
[package babel]...................................
..................................................
[package cffi-sys]................................
[package cffi-features]...........................
[package cffi]....................................
..................................................
[package trivial-indent]..........................
[package documentation-utils].....................
[package float-features]..........................
[package galileo/gtk4].....
("flight-planner/app")

* (in-package #:flight-planner/ui)
#<PACKAGE "FLIGHT-PLANNER/UI">

* (defparameter *window* (display (make-instance 'planner-window)))
*WINDOW*

* (setf (pane-text (speed-field *window*)) "11.12")
"11.12"

* (plot-course (plot-button *window*))

* (destroy *window*)
```

<picture>![The flight planner on Linux with GTK4, with the chart in colour: the Moon's orbit as a pale grey circle, the Earth as a small blue disc labelled "Earth" in the middle, the course in orange, and the Moon as a grey disc at its end, labelled "Moon, 64.7 hours".](/static/img/3-04-02-drawing-gtk4.png)</picture>

And under Wine:

<!-- TODO(verify): take this screenshot on Windows. -->

<picture>![The same chart in the Win32 backend under Wine: the grey orbit, the blue Earth, the orange course and the grey Moon, with the same labels, in Windows' message font.](/static/img/3-04-02-drawing-win32.png)</picture>

Run the window's tests:

```lisp
* (asdf:test-system "flight-planner/ui-tests")

Running test suite FLIGHT-PLANNER/UI
 Running test PLOTTING-REACHES-THE-MOON ..
 Running test PLOTTING-DRAWS-THE-COURSE ....
 Running test BAD-NUMBERS-ARE-REPORTED ..
 Did 8 checks.
    Pass: 8 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

#### Stage 7: Dialogs and Menus

Every desktop application has a menu bar, and a few dialogs that the platform provides: one to show a message, and one each to choose a file to open or to save.  These are where the platforms differ most, not only in how they look, but in how they work, and Galileo has to settle three disagreements in its front end.

* **Who owns the menu bar.**  On Windows and Linux, each window has its own menu bar, at the top of the window.  On a Mac, there's one menu bar, at the top of the screen, which belongs to the application, and whose first menu, named after the application, holds the About and Quit items, whichever menu a program might have put them in.  So a Galileo menu item can have a *role*, `:about` or `:quit`, which a backend uses to put it where its platform expects.
* **Keyboard shortcuts.**  An *accelerator* chooses a menu item from the keyboard: Control and a letter on Windows and Linux, and Command and the same letter on a Mac.  A Galileo menu item's accelerator is just the letter, and each backend adds its platform's own modifier, and shows it in the menu.
* **Whether a dialog waits.**  Win32's and AppKit's dialogs are *modal*: each runs an event loop of its own until the user answers, and then returns the answer.  GTK4's dialogs are asynchronous: they return at once, and call back when the user has answered.  An interface that's written for the first kind can't run on the second, but one that's written for the second can run on both, so `prompt-for-file` always gives its answer to a callback, even where the platform waited for it.

##### In the File

Add a slot for the menu bar to the `interface` class in `src/elements.lisp`:

```lisp
(defclass interface (element)
  ((title :initarg :title
          :initform "Untitled"
          :reader interface-title
          :documentation "The title of the window.")
   (width :initarg :width
          :initform 640
          :reader interface-width
          :documentation "The window's width when it's first shown.")
   (height :initarg :height
           :initform 480
           :reader interface-height
           :documentation "The window's height when it's first shown.")
   (layout :initarg :layout
           :initform nil
           :accessor interface-layout
           :documentation "The layout that fills the window.")
   (menu-bar-items :initarg :menu-bar-items
                   :initform '()
                   :accessor interface-menu-bar-items
                   :documentation "The menus of the window's menu bar, in order."))
  (:documentation "A top-level window, and everything inside it."))
```

And the menus, right after it:

```lisp
;;; Menus.  A menu item may have a role, which a backend uses to put it
;;; where its platform expects: on macOS, About and Quit belong in the
;;; application's own menu, whichever menu they were given in.

(defclass menu ()
  ((title :initarg :title
          :reader menu-title
          :documentation "The title of the menu, in the menu bar.")
   (items :initarg :items
          :initform '()
          :reader menu-items
          :documentation "The menu's items, in order."))
  (:documentation "A menu of the menu bar."))

(defclass menu-item ()
  ((title :initarg :title
          :reader menu-item-title
          :documentation "The text of the item.")
   (callback :initarg :callback
             :initform nil
             :reader menu-item-callback
             :documentation "A function of the interface, called when the
item is chosen.")
   (accelerator :initarg :accelerator
                :initform nil
                :reader menu-item-accelerator
                :documentation "A lower-case character that chooses the item
with Control, or Command on macOS, or NIL.")
   (role :initarg :role
         :initform nil
         :reader menu-item-role
         :documentation "NIL, or :ABOUT or :QUIT for the items that a
platform keeps in a place of its own."))
  (:documentation "An item of a menu."))

(defun choose-menu-item (item interface)
  "Call ITEM's callback for INTERFACE, for a backend."
  (invoke-callback (menu-item-callback item) interface))
```

Add the dialogs before the callbacks:

```lisp
;;; Dialogs.  Every platform shows these in a way of its own, and some
;;; return before the user has answered, so the answer always comes to
;;; a callback.

(defun display-message (interface message)
  "Show MESSAGE in a dialog over INTERFACE's window."
  (let ((backend (element-backend interface)))
    (call-in-event-loop
     (lambda () (native-display-message backend interface message))
     backend)))

(defun prompt-for-file (interface message callback &key (operation :open))
  "Ask the user for a file to :OPEN or :SAVE, with a dialog over INTERFACE's
window, and call CALLBACK with its pathname, or with NIL if the user
cancels."
  (let ((backend (element-backend interface)))
    (call-in-event-loop
     (lambda ()
       (native-prompt-for-file backend interface message operation
                               (lambda (namestring)
                                 (invoke-callback callback
                                                  (and namestring
                                                       (uiop:parse-native-namestring
                                                        namestring))))))
     backend)))
```

`prompt-for-file` turns the platform's native namestring into a pathname with UIOP, which you met in Chapter 1.12, so add it to the `galileo` system's dependencies:

```lisp
(asdf:defsystem "galileo"
  :description "A small native interface layer for Common Lisp, after CAPI."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("bordeaux-threads" "uiop")
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "protocol")
                             (:file "elements")
                             (:file "geometry")
                             (:file "null-backend"))))
  :in-order-to ((test-op (test-op "galileo/tests"))))
```

Add the dialogs to the protocol, in `src/protocol.lisp`, before drawing:

```lisp
;;; Dialogs.

(defgeneric native-display-message (backend interface message)
  (:documentation "Show MESSAGE in the platform's own message dialog."))

(defgeneric native-prompt-for-file (backend interface message operation callback)
  (:documentation "Show the platform's own dialog for choosing a file to
OPERATION, :OPEN or :SAVE, and call CALLBACK with its native namestring,
or with NIL."))
```

And to the null backend, before `press`, with two more functions for tests, which choose a menu item and answer a file dialog as the user would:

```lisp
(defmethod native-display-message ((backend null-backend) interface message)
  (note backend :message message))

(defmethod native-prompt-for-file ((backend null-backend) interface message
                                   operation callback)
  (note backend :prompt-for-file message operation)
  (setf (getf (native interface) :file-callback) callback))

(defun answer-file-prompt (interface namestring)
  "Answer the file dialog over INTERFACE with NAMESTRING, or cancel it with
NIL, as the user would."
  (funcall (getf (native interface) :file-callback) namestring))

(defun choose (interface menu-title item-title)
  "Choose the item called ITEM-TITLE from the menu called MENU-TITLE of
INTERFACE's menu bar, as the user would."
  (let* ((menu (find menu-title (interface-menu-bar-items interface)
                     :key #'menu-title :test #'string=))
         (item (find item-title (menu-items menu)
                     :key #'menu-item-title :test #'string=)))
    (choose-menu-item item interface)))
```

Export the new names from `galileo`:

```lisp
;;;; src/package.lisp

(defpackage #:galileo
  (:use #:cl)
  (:export
   ;; The front end
   #:element #:element-name #:element-parent #:element-interface
   #:element-backend
   #:pane #:label-pane #:push-button #:text-input-pane #:output-pane
   #:button-callback #:input-width #:min-width #:min-height
   #:pane-text #:pane-size #:redraw
   #:layout #:row-layout #:column-layout #:layout-description
   #:interface #:interface-title #:interface-width #:interface-height
   #:interface-layout #:interface-menu-bar-items
   #:menu #:menu-title #:menu-items
   #:menu-item #:menu-item-title #:menu-item-callback
   #:menu-item-accelerator #:menu-item-role
   #:display-message #:prompt-for-file
   #:display #:destroy #:call-in-event-loop #:run-application
   #:*backend*
   ;; Drawing in an output pane
   #:draw-line #:draw-circle #:draw-lines #:fill-circle #:draw-text
   #:set-colour
   ;; The backend protocol
   #:backend #:native #:create-native #:add-native-child
   #:show-native #:destroy-native #:native-text #:set-native-text
   #:native-size #:redraw-native
   #:start-event-loop #:run-event-loop #:stop-event-loop
   #:post-to-event-loop #:event-loop-running-p #:event-loop-thread
   #:native-preferred-size #:set-native-geometry #:arrange-interface
   #:native-display-message #:native-prompt-for-file #:choose-menu-item
   #:invoke-callback #:element-destroyed #:display-pane #:element-children
   ;; The null backend
   #:null-backend #:backend-log #:press #:type-text #:choose
   #:answer-file-prompt))
```

GTK4 builds a menu bar from a *menu model*, whose items name *actions* rather than calling functions, and GTK's keyboard shortcuts belong to a *shortcut controller* of the window, which turns a key into the same action.  The window's child becomes a vertical box, with the menu bar at the top and the interface's layout under it.  In `backends/gtk4.lisp`, add these functions after Cairo's:

```lisp
(cffi:defcfun "gtk_popover_menu_bar_new_from_model" :pointer (model :pointer))
(cffi:defcfun "gtk_widget_insert_action_group" :void
  (widget :pointer) (prefix :string) (group :pointer))
(cffi:defcfun "gtk_widget_add_controller" :void (widget :pointer) (controller :pointer))
(cffi:defcfun "gtk_shortcut_controller_new" :pointer)
(cffi:defcfun "gtk_shortcut_controller_set_scope" :void
  (controller :pointer) (scope :int))
(cffi:defcfun "gtk_shortcut_controller_add_shortcut" :void
  (controller :pointer) (shortcut :pointer))
(cffi:defcfun "gtk_shortcut_new" :pointer (trigger :pointer) (action :pointer))
(cffi:defcfun "gtk_shortcut_trigger_parse_string" :pointer (string :string))
(cffi:defcfun "gtk_named_action_new" :pointer (name :string))
(cffi:defcfun "g_menu_new" :pointer)
(cffi:defcfun "g_menu_append_submenu" :void
  (menu :pointer) (label :string) (submenu :pointer))
(cffi:defcfun "g_menu_append_item" :void (menu :pointer) (item :pointer))
(cffi:defcfun "g_menu_item_new" :pointer (label :string) (action :string))
(cffi:defcfun "g_menu_item_set_attribute_value" :void
  (item :pointer) (attribute :string) (value :pointer))
(cffi:defcfun "g_variant_new_string" :pointer (string :string))
(cffi:defcfun "g_simple_action_group_new" :pointer)
(cffi:defcfun "g_simple_action_new" :pointer (name :string) (type :pointer))
(cffi:defcfun "g_action_map_add_action" :void (map :pointer) (action :pointer))
(cffi:defcfun "g_object_unref" :void (object :pointer))
(cffi:defcfun "g_file_get_path" :pointer (file :pointer))
(cffi:defcfun "g_free" :void (memory :pointer))
(cffi:defcfun "gtk_alert_dialog_show" :void (dialog :pointer) (parent :pointer))
(cffi:defcfun "gtk_file_dialog_new" :pointer)
(cffi:defcfun "gtk_file_dialog_set_title" :void (dialog :pointer) (title :string))
(cffi:defcfun "gtk_file_dialog_open" :void
  (dialog :pointer) (parent :pointer) (cancellable :pointer)
  (callback :pointer) (data :pointer))
(cffi:defcfun "gtk_file_dialog_open_finish" :pointer
  (dialog :pointer) (result :pointer) (error :pointer))
(cffi:defcfun "gtk_file_dialog_save" :void
  (dialog :pointer) (parent :pointer) (cancellable :pointer)
  (callback :pointer) (data :pointer))
(cffi:defcfun "gtk_file_dialog_save_finish" :pointer
  (dialog :pointer) (result :pointer) (error :pointer))
```

Replace the method of `create-native` for an interface with these, after `set-margins`:

```lisp
(defvar *boxes* (make-hash-table)
  "The box inside each window, that holds its menu bar and its layout.")

;;; Menus.  GTK builds a menu bar from a menu model, whose items name
;;; actions.  Each of Galileo's menu items becomes an action of the
;;; window, called item0, item1 and so on, whose activate signal calls
;;; the item's callback, and a shortcut for its accelerator.

(defun add-menu-bar (interface window box)
  "Put a menu bar for INTERFACE's menus at the top of BOX, in WINDOW."
  (let ((bar (g-menu-new))
        (actions (g-simple-action-group-new))
        (shortcuts (gtk-shortcut-controller-new))
        (number 0))
    (dolist (menu (interface-menu-bar-items interface))
      (let ((submenu (g-menu-new)))
        (dolist (item (menu-items menu))
          (let* ((name (format nil "item~D" (incf number)))
                 (action (g-simple-action-new name (cffi:null-pointer)))
                 (accelerator (menu-item-accelerator item))
                 (menu-item (g-menu-item-new (menu-item-title item)
                                             (format nil "win.~A" name))))
            (connect action "activate" 'menu-item-activated (cons item interface))
            (g-action-map-add-action actions action)
            (when accelerator
              (let ((trigger (format nil "<Control>~A" accelerator)))
                (g-menu-item-set-attribute-value menu-item "accel"
                                                 (g-variant-new-string trigger))
                (gtk-shortcut-controller-add-shortcut
                 shortcuts
                 (gtk-shortcut-new (gtk-shortcut-trigger-parse-string trigger)
                                   (gtk-named-action-new (format nil "win.~A" name))))))
            (g-menu-append-item submenu menu-item)
            (g-object-unref menu-item)))
        (g-menu-append-submenu bar (menu-title menu) submenu)))
    (gtk-widget-insert-action-group window "win" actions)
    (gtk-shortcut-controller-set-scope shortcuts 2) ; GTK_SHORTCUT_SCOPE_GLOBAL
    (gtk-widget-add-controller window shortcuts)
    (gtk-box-append box (gtk-popover-menu-bar-new-from-model bar))))

(defmethod create-native ((backend gtk4-backend) (interface interface))
  (let ((window (gtk-window-new))
        (box (gtk-box-new +vertical+ 0)))
    (gtk-window-set-title window (interface-title interface))
    (gtk-window-set-default-size window (interface-width interface)
                                 (interface-height interface))
    (gtk-window-set-child window box)
    (when (interface-menu-bar-items interface)
      (add-menu-bar interface window box))
    (connect window "destroy" 'window-destroyed interface)
    (setf (gethash (cffi:pointer-address window) *boxes*) box)
    window))
```

Since a window's child is now its box, the layout goes into the box:

```lisp
(defmethod add-native-child ((backend gtk4-backend) (parent interface) child)
  (set-margins (native child) 12)
  (gtk-widget-set-vexpand (native child) t)
  (gtk-box-append (gethash (cffi:pointer-address (native parent)) *boxes*)
                  (native child)))
```

Add the dialogs before the callbacks.  `gtk_alert_dialog_new` takes a format string and any number of arguments, as `printf` does, so it's called with `cffi:foreign-funcall-varargs`, which passes the extra arguments the way that C passes them to such a function, and the message itself is always passed as the argument for `%s`, so that a `%` in it is never read as a directive:

```lisp
;;; Dialogs.  GTK 4.10's dialogs are asynchronous: they return at once,
;;; and call back when the user has answered.

(defmethod native-display-message ((backend gtk4-backend) interface message)
  (let ((dialog (cffi:foreign-funcall-varargs "gtk_alert_dialog_new"
                                              (:string "%s") :string message
                                              :pointer)))
    (gtk-alert-dialog-show dialog (native interface))
    (g-object-unref dialog)))

(defvar *file-callbacks* (make-hash-table)
  "The callbacks waiting for file dialogs to be answered, by number.")

(defmethod native-prompt-for-file ((backend gtk4-backend) interface message
                                   operation callback)
  (let ((dialog (gtk-file-dialog-new))
        (number (incf *next-number*)))
    (setf (gethash number *file-callbacks*) (cons operation callback))
    (gtk-file-dialog-set-title dialog message)
    (funcall (ecase operation
               (:open #'gtk-file-dialog-open)
               (:save #'gtk-file-dialog-save))
             dialog (native interface) (cffi:null-pointer)
             (cffi:get-callback 'file-chosen) (cffi:make-pointer number))))
```

And add the callbacks, at the start of the callbacks:

```lisp
(cffi:defcallback menu-item-activated :void
    ((action :pointer) (parameter :pointer) (data :pointer))
  (declare (ignore action parameter))
  (destructuring-bind (item . interface) (pointer-element data)
    (choose-menu-item item interface)))

(cffi:defcallback file-chosen :void
    ((dialog :pointer) (result :pointer) (data :pointer))
  (destructuring-bind (operation . callback)
      (gethash (cffi:pointer-address data) *file-callbacks*)
    (remhash (cffi:pointer-address data) *file-callbacks*)
    (let ((file (funcall (ecase operation
                           (:open #'gtk-file-dialog-open-finish)
                           (:save #'gtk-file-dialog-save-finish))
                         dialog result (cffi:null-pointer))))
      (g-object-unref dialog)
      (if (cffi:null-pointer-p file)
          (funcall callback nil)
          (let* ((path (g-file-get-path file))
                 (namestring (cffi:foreign-string-to-lisp path)))
            (g-free path)
            (g-object-unref file)
            (funcall callback namestring))))))
```

In Win32, each menu item has a *command number*, which comes back in a `WM_COMMAND` message when the item is chosen, and an *accelerator table* turns a key into the same command, if the message loop asks it to, before it dispatches each message.  In `backends/win32.lisp`, load comdlg32.dll, which has the file dialogs, after kernel32.dll:

```lisp
(cffi:define-foreign-library comdlg32 (:windows "comdlg32.dll"))
(cffi:use-foreign-library comdlg32)
```

Add these structures and functions before `GetModuleHandleW`:

```lisp
(cffi:defcstruct accel
  (flags :uint8) (key :uint16) (command :uint16))

(cffi:defcstruct openfilename
  (size :uint32) (owner :pointer) (instance :pointer) (filter :pointer)
  (custom-filter :pointer) (max-custom-filter :uint32) (filter-index :uint32)
  (file :pointer) (max-file :uint32) (file-title :pointer)
  (max-file-title :uint32) (initial-directory :pointer) (title :pointer)
  (flags :uint32) (file-offset :uint16) (file-extension :uint16)
  (default-extension :pointer) (custom-data :intptr) (hook :pointer)
  (template-name :pointer) (reserved :pointer) (reserved-too :uint32)
  (flags-ex :uint32))

(cffi:defcfun ("CreateMenu" create-menu) :pointer)
(cffi:defcfun ("CreatePopupMenu" create-popup-menu) :pointer)
(cffi:defcfun ("AppendMenuW" append-menu) :boolean
  (menu :pointer) (flags :uint) (id :uintptr) (text wstring))
(cffi:defcfun ("CreateAcceleratorTableW" create-accelerator-table) :pointer
  (accelerators :pointer) (count :int))
(cffi:defcfun ("TranslateAcceleratorW" translate-accelerator) :int
  (window :pointer) (table :pointer) (msg (:pointer (:struct msg))))
(cffi:defcfun ("GetAncestor" get-ancestor) :pointer (window :pointer) (flags :uint))
(cffi:defcfun ("MessageBoxW" message-box) :int
  (owner :pointer) (text wstring) (caption wstring) (type :uint))
(cffi:defcfun ("GetOpenFileNameW" get-open-file-name) :boolean
  (dialog (:pointer (:struct openfilename))))
(cffi:defcfun ("GetSaveFileNameW" get-save-file-name) :boolean
  (dialog (:pointer (:struct openfilename))))
```

And these constants after `+black-pen+`:

```lisp
(defconstant +mf-string+ #x0000)
(defconstant +mf-popup+ #x0010)
(defconstant +fvirtkey+ #x01)
(defconstant +fcontrol+ #x08)
(defconstant +ga-root+ 2)
(defconstant +mb-iconinformation+ #x40)
(defconstant +ofn-overwriteprompt+ #x00000002)
(defconstant +ofn-pathmustexist+ #x00000800)
(defconstant +ofn-filemustexist+ #x00001000)
(defconstant +ofn-explorer+ #x00080000)
```

Replace the method of `create-native` for an interface with these, after `create-control`:

```lisp
;;; Menus.  Each item of a Win32 menu has a number, which comes back
;;; with WM_COMMAND when it's chosen, and the number of each of
;;; Galileo's items is its place in this vector.  An accelerator table
;;; for each window turns Control and a key into the same command.

(defvar *menu-items* (make-array 0 :adjustable t :fill-pointer t)
  "Every menu item that Win32 has been given, by its command number.")

(defvar *accelerators* (make-hash-table)
  "The accelerator table of each window that has one, by its address.")

(defconstant +first-command+ 1000
  "The command number of the first menu item.  Controls send WM_COMMAND
too, but with their own window, so the numbers needn't differ, but it
makes them easier to tell apart while debugging.")

(defun menu-item-text (item)
  "Return ITEM's title as Win32 shows it, with its accelerator after a tab."
  (if (menu-item-accelerator item)
      (format nil "~A~CCtrl+~A" (menu-item-title item) #\Tab
              (char-upcase (menu-item-accelerator item)))
      (menu-item-title item)))

(defun make-menu-bar (interface)
  "Return a Win32 menu bar for INTERFACE's menus, and an accelerator table
for their accelerators, or NIL."
  (let ((bar (create-menu)) (accelerators '()))
    (dolist (menu (interface-menu-bar-items interface))
      (let ((popup (create-popup-menu)))
        (dolist (item (menu-items menu))
          (let ((command (+ +first-command+
                            (vector-push-extend item *menu-items*))))
            (append-menu popup +mf-string+ command (menu-item-text item))
            (when (menu-item-accelerator item)
              (push (cons (char-code (char-upcase (menu-item-accelerator item)))
                          command)
                    accelerators))))
        (append-menu bar +mf-popup+ (cffi:pointer-address popup) (menu-title menu))))
    (values bar (and accelerators (make-accelerator-table accelerators)))))

(defun make-accelerator-table (accelerators)
  "Return an accelerator table for ACCELERATORS, a list of (key . command)."
  (let ((count (length accelerators)))
    (cffi:with-foreign-object (table '(:struct accel) count)
      (loop for (key . command) in accelerators
            for i from 0
            for entry = (cffi:mem-aptr table '(:struct accel) i)
            do (setf (cffi:foreign-slot-value entry '(:struct accel) 'flags)
                     (logior +fvirtkey+ +fcontrol+)
                     (cffi:foreign-slot-value entry '(:struct accel) 'key) key
                     (cffi:foreign-slot-value entry '(:struct accel) 'command) command))
      (create-accelerator-table table count))))

(defmethod create-native ((backend win32-backend) (interface interface))
  (multiple-value-bind (menu-bar accelerators)
      (if (interface-menu-bar-items interface)
          (make-menu-bar interface)
          (values (cffi:null-pointer) nil))
    (let ((window (create-window-ex 0 "GalileoWindow" (interface-title interface)
                                    (logior +ws-overlappedwindow+ +ws-clipchildren+)
                                    +cw-usedefault+ +cw-usedefault+
                                    (interface-width interface)
                                    (interface-height interface)
                                    (cffi:null-pointer) menu-bar
                                    (get-module-handle (cffi:null-pointer))
                                    (cffi:null-pointer))))
      (setf (gethash (cffi:pointer-address window) *elements*) interface)
      (when accelerators
        (setf (gethash (cffi:pointer-address window) *accelerators*) accelerators))
      window)))
```

Add the dialogs before the window procedures:

```lisp
;;; Dialogs.  Win32's dialogs are modal: each runs a message loop of its
;;; own, and returns once the user has answered.

(defmethod native-display-message ((backend win32-backend) interface message)
  (message-box (native interface) message (interface-title interface)
               +mb-iconinformation+))

(defmethod native-prompt-for-file ((backend win32-backend) interface message
                                   operation callback)
  (let ((size 1024))
    (cffi:with-foreign-objects ((dialog '(:struct openfilename))
                                (file :uint16 size))
      (cffi:with-foreign-string (title message :encoding :utf-16le)
        (loop for i below (cffi:foreign-type-size '(:struct openfilename))
              do (setf (cffi:mem-aref dialog :uint8 i) 0))
        (setf (cffi:mem-aref file :uint16 0) 0)
        (flet ((field (slot value)
                 (setf (cffi:foreign-slot-value dialog '(:struct openfilename) slot)
                       value)))
          (field 'size (cffi:foreign-type-size '(:struct openfilename)))
          (field 'owner (native interface))
          (field 'file file)
          (field 'max-file size)
          (field 'title title)
          (field 'flags (logior +ofn-explorer+ +ofn-pathmustexist+
                                (ecase operation
                                  (:open +ofn-filemustexist+)
                                  (:save +ofn-overwriteprompt+)))))
        (funcall callback
                 (and (ecase operation
                        (:open (get-open-file-name dialog))
                        (:save (get-save-file-name dialog)))
                      (cffi:foreign-string-to-lisp file :encoding :utf-16le)))))))
```

Replace the window procedure with this, which chooses a menu item when a `WM_COMMAND` message comes from a menu or an accelerator, which is when its `lparam` is zero:

```lisp
(cffi:defcallback (window-procedure :convention :stdcall) :intptr
    ((window :pointer) (message :uint) (wparam :uintptr) (lparam :intptr))
  (let ((backend *backend-of-callbacks*)
        (interface (window-element window)))
    (cond ((null interface))
          ((= message +wm-size+)
           (arrange-interface backend interface
                              (ldb (byte 16 0) lparam) (ldb (byte 16 16) lparam))
           (return-from window-procedure 0))
          ((and (= message +wm-command+) (zerop lparam))
           ;; A menu item or an accelerator, by its command number.
           (let ((item (aref *menu-items* (- (ldb (byte 16 0) wparam)
                                             +first-command+))))
             (choose-menu-item item interface)
             (return-from window-procedure 0)))
          ((and (= message +wm-command+)
                (= (ldb (byte 16 16) wparam) +bn-clicked+))
           (let ((pane (window-element (cffi:make-pointer lparam))))
             (when (typep pane 'push-button)
               (invoke-callback (button-callback pane) pane)
               (return-from window-procedure 0))))
          ((= message +wm-destroy+)
           (remhash (cffi:pointer-address window) *elements*)
           (remhash (cffi:pointer-address window) *accelerators*)
           (element-destroyed backend interface)
           (when (and (zerop (decf (window-count backend)))
                      (quit-when-closed backend))
             (post-quit-message 0))
           (return-from window-procedure 0))))
  (def-window-proc window message wparam lparam))
```

And let the message loop translate accelerators.  Add `translated-accelerator-p` before `run-message-loop`, and replace `run-message-loop`:

```lisp
(defun translated-accelerator-p (msg)
  "If MSG is a key that's an accelerator of the window it was sent to,
turn it into a WM_COMMAND and return true."
  (let ((window (cffi:foreign-slot-value msg '(:struct msg) 'window)))
    (unless (cffi:null-pointer-p window)
      (let* ((top (get-ancestor window +ga-root+))
             (table (gethash (cffi:pointer-address top) *accelerators*)))
        (and table (plusp (translate-accelerator top table msg)))))))

(defun run-message-loop (backend)
  "Register Galileo's window classes, and run the message loop in this
thread until a WM_QUIT arrives."
  (setf *backend-of-callbacks* backend
        (event-loop-thread backend) (bt2:current-thread))
  (enable-visual-styles)
  (setf (gui-font backend) (message-font))
  (register-window-class "GalileoWindow" 'window-procedure +color-3dface+)
  (register-window-class "GalileoOutputPane" 'output-pane-procedure +color-window+)
  (register-window-class "GalileoMessages" 'message-procedure +color-window+)
  (setf (message-window backend)
        (create-window-ex 0 "GalileoMessages" "" 0 0 0 0 0
                          (cffi:make-pointer (ldb (byte 64 0) +hwnd-message+))
                          (cffi:null-pointer)
                          (get-module-handle (cffi:null-pointer))
                          (cffi:null-pointer)))
  (post-message (message-window backend) +wm-app+ 0 0)
  (cffi:with-foreign-object (msg '(:struct msg))
    (loop while (plusp (get-message msg (cffi:null-pointer) 0 0))
          do (unless (translated-accelerator-p msg)
               (translate-message msg)
               (dispatch-message msg))))
  (setf (event-loop-thread backend) nil
        (message-window backend) nil))
```

<!-- TODO(verify): every Cocoa step of this stage on macOS. -->

On a Mac, the menu bar is the application's own, so the Cocoa backend puts the menus of the interface that was shown last into it, with About and Quit moved to the application's menu.  In `backends/cocoa.lisp`, add these functions after `send-size`:

```lisp
(cffi:defcfun ("objc_msgSend" send-returning-integer) :long
  (receiver :pointer) (selector :pointer))
(cffi:defcfun ("objc_msgSend" send-menu-item) :pointer
  (receiver :pointer) (selector :pointer) (title :pointer) (action :pointer)
  (key :pointer))
(cffi:defcfun ("objc_msgSend" send-other-event) :pointer
  (receiver :pointer) (selector :pointer) (type :ulong) (location (:struct ns-point))
  (modifiers :ulong) (timestamp :double) (window-number :long) (context :pointer)
  (subtype :short) (data1 :long) (data2 :long))
(cffi:defcfun ("objc_msgSend" send-post-event) :void
  (receiver :pointer) (selector :pointer) (event :pointer) (at-start :boolean))
```

Add a constant before `+window-style+`, and a table of menu items after `*backend-of-callbacks*`:

```lisp
(defconstant +application-defined+ 15
  "NSEventTypeApplicationDefined.")
```

```lisp
(defvar *menu-items* (make-array 0 :adjustable t :fill-pointer t)
  "Every menu item that Cocoa has been given, by its tag.")
```

Give the backend a slot for the interface whose menus are in the menu bar:

```lisp
(defclass cocoa-backend (backend)
  ((target :initform nil
           :accessor target
           :documentation "The instance of GalileoTarget.")
   (delegate :initform nil
             :accessor delegate
             :documentation "The instance of GalileoWindowDelegate.")
   (posted :initform '()
           :accessor posted
           :documentation "Functions waiting to be called in the event loop.")
   (lock :initform (bt2:make-lock :name "Cocoa posted functions")
         :reader posted-lock
         :documentation "Guards POSTED, which other threads add to.")
   (windows :initform 0
            :accessor window-count
            :documentation "How many windows are open.")
   (menu-interface :initform nil
                   :accessor menu-interface
                   :documentation "The interface whose menus are in the menu
bar, for when no window is the key window.")
   (quit-when-closed :initform nil
                     :accessor quit-when-closed
                     :documentation "True if the application should end when
its last window is closed."))
  (:documentation "Galileo's backend for Cocoa."))
```

Add a callback for the menu items' action after `target-action`, and its method to the target's class:

```lisp
(cffi:defcallback target-menu-action :void
    ((self :pointer) (cmd :pointer) (sender :pointer))
  (declare (ignore self cmd))
  (let* ((backend *backend-of-callbacks*)
         (item (aref *menu-items* (send-returning-integer sender (selector "tag"))))
         (key-window (send (shared-application) (selector "keyWindow")))
         (interface (or (and (not (cffi:null-pointer-p key-window))
                             (object-element key-window))
                        (menu-interface backend))))
    (when interface
      (choose-menu-item item interface))))

(defun define-classes ()
  "Define Galileo's own Objective-C classes."
  (define-class "GalileoContentView" "NSView"
                '(("setFrameSize:" content-set-frame-size "v@:{CGSize=dd}")
                  ("isFlipped" flipped "c@:")))
  (define-class "GalileoOutputView" "NSView"
                '(("drawRect:" output-draw-rect "v@:{CGRect={CGPoint=dd}{CGSize=dd}}")
                  ("isFlipped" flipped "c@:")))
  (define-class "GalileoWindowDelegate" "NSObject"
                '(("windowWillClose:" window-will-close "v@:@")))
  (define-class "GalileoTarget" "NSObject"
                '(("galileoAction:" target-action "v@:@")
                  ("galileoMenuAction:" target-menu-action "v@:@")
                  ("galileoRunPosted:" target-run-posted "v@:@"))))
```

Replace `show-native` with these:

```lisp
(defun shared-application ()
  "Return the NSApplication of this process."
  (send (class-named "NSApplication") (selector "sharedApplication")))

;;; Menus.  A Mac has one menu bar, at the top of the screen, which
;;; belongs to the application rather than to any window, and whose
;;; first menu is named after the application and holds About and
;;; Quit.  So Galileo moves the items with those roles there, and puts
;;; the menus of the interface that was shown last in the menu bar.
;;; Each item's tag is its place in *MENU-ITEMS*.

(defun ns-menu-item (backend item)
  "Return an NSMenuItem for Galileo's menu ITEM."
  (let ((ns-item (send-menu-item (send (class-named "NSMenuItem") (selector "alloc"))
                                 (selector "initWithTitle:action:keyEquivalent:")
                                 (ns-string (menu-item-title item))
                                 (selector "galileoMenuAction:")
                                 (ns-string (if (menu-item-accelerator item)
                                                (string (menu-item-accelerator item))
                                                "")))))
    (send-object ns-item (selector "setTarget:") (target backend))
    (send-integer ns-item (selector "setTag:") (vector-push-extend item *menu-items*))
    ns-item))

(defun ns-menu (title items)
  "Return an NSMenuItem for the menu bar, titled TITLE, whose submenu holds
the NSMenuItems ITEMS."
  (let ((menu (send-object (send (class-named "NSMenu") (selector "alloc"))
                           (selector "initWithTitle:") (ns-string title)))
        (holder (new "NSMenuItem")))
    (dolist (item items)
      (send-object menu (selector "addItem:") item))
    (send-object holder (selector "setSubmenu:") menu)
    holder))

(defun install-menu-bar (backend interface)
  "Put INTERFACE's menus in the menu bar, with About and Quit moved to the
application's menu."
  (let* ((menus (interface-menu-bar-items interface))
         (all-items (loop for menu in menus append (menu-items menu)))
         (about (find :about all-items :key #'menu-item-role))
         (quit (find :quit all-items :key #'menu-item-role))
         (bar (new "NSMenu")))
    (send-object bar (selector "addItem:")
                 (ns-menu "Application"
                          (append (and about (list (ns-menu-item backend about)
                                                   (send (class-named "NSMenuItem")
                                                         (selector "separatorItem"))))
                                  (and quit (list (ns-menu-item backend quit))))))
    (dolist (menu menus)
      (let ((items (remove-if #'menu-item-role (menu-items menu))))
        (when items
          (send-object bar (selector "addItem:")
                       (ns-menu (menu-title menu)
                                (mapcar (lambda (item) (ns-menu-item backend item))
                                        items))))))
    (send-object (shared-application) (selector "setMainMenu:") bar)
    (setf (menu-interface backend) interface)))

(defmethod show-native ((backend cocoa-backend) interface)
  (incf (window-count backend))
  (when (interface-menu-bar-items interface)
    (install-menu-bar backend interface))
  (send-object (native interface) (selector "makeKeyAndOrderFront:") (cffi:null-pointer))
  (send-boolean (shared-application) (selector "activateIgnoringOtherApps:") t))
```

And add the dialogs after `native-size`:

```lisp
;;; Dialogs.  AppKit's alerts and panels can run modally, in a loop of
;;; their own, and return once the user has answered.

(defmethod native-display-message ((backend cocoa-backend) interface message)
  (declare (ignore interface))
  (let ((alert (new "NSAlert")))
    (send-object alert (selector "setMessageText:") (ns-string message))
    (send alert (selector "runModal"))))

(defconstant +modal-response-ok+ 1
  "NSModalResponseOK, which a panel returns when the user chooses a file.")

(defmethod native-prompt-for-file ((backend cocoa-backend) interface message
                                   operation callback)
  (declare (ignore interface))
  (let ((panel (send (class-named (ecase operation
                                    (:open "NSOpenPanel")
                                    (:save "NSSavePanel")))
                     (selector (ecase operation
                                 (:open "openPanel")
                                 (:save "savePanel"))))))
    (send-object panel (selector "setMessage:") (ns-string message))
    (funcall callback
             (and (= (send-returning-integer panel (selector "runModal"))
                     +modal-response-ok+)
                  (lisp-string (send (send panel (selector "URL"))
                                     (selector "path")))))))
```

Reading Stage 5's backend again, for this stage, shows two mistakes in it, which are worth fixing now.  The first is a classic of foreign function interfaces: `objc_getClass` returns a null pointer, not `nil`, when there's no such class, and a null pointer is true in Lisp, so `run-application-loop` never defined Galileo's classes.  The second is that `stop:` only stops AppKit's event loop once it's handled another event, so `stop-event-loop` posts one that does nothing.  Replace `window-will-close`, `run-application-loop` and `stop-event-loop`, which use `shared-application` now too:

```lisp
(cffi:defcallback window-will-close :void
    ((self :pointer) (cmd :pointer) (notification :pointer))
  (declare (ignore self cmd))
  (let* ((backend *backend-of-callbacks*)
         (window (send notification (selector "object")))
         (interface (object-element window)))
    (when interface
      (remhash (cffi:pointer-address window) *elements*)
      (element-destroyed backend interface)
      (when (and (zerop (decf (window-count backend)))
                 (quit-when-closed backend))
        (send-object (shared-application)
                     (selector "terminate:") (cffi:null-pointer))))))

(defun run-application-loop (backend)
  "Set up AppKit in this thread, which must be the main thread, and run
the application until it's stopped."
  (float-features:with-float-traps-masked t
    (let ((pool (autorelease-pool-push))
          (application (shared-application)))
      (setf *backend-of-callbacks* backend
            (event-loop-thread backend) (bt2:current-thread))
      (when (cffi:null-pointer-p (class-named "GalileoTarget"))
        (define-classes))
      (setf (target backend) (new "GalileoTarget")
            (delegate backend) (new "GalileoWindowDelegate"))
      (send-integer application (selector "setActivationPolicy:") 0)
      (run-posted-soon backend)
      (send application (selector "run"))
      (autorelease-pool-pop pool)
      (setf (event-loop-thread backend) nil))))

(defmethod stop-event-loop ((backend cocoa-backend))
  ;; stop: only takes effect once the application has handled an event,
  ;; so post one that does nothing.
  (post-to-event-loop
   backend
   (lambda ()
     (send-object (shared-application) (selector "stop:") (cffi:null-pointer))
     (send-post-event (shared-application) (selector "postEvent:atStart:")
                      (send-other-event
                       (class-named "NSEvent")
                       (selector (concatenate 'string
                                              "otherEventWithType:location:"
                                              "modifierFlags:timestamp:"
                                              "windowNumber:context:subtype:"
                                              "data1:data2:"))
                       +application-defined+ (list 'x 0d0 'y 0d0)
                       0 0d0 0 (cffi:null-pointer) 0 0 0)
                      t))))
```

Now the planner gets its menus.  File has Open, Save As and Quit, which is `destroy` itself, since closing the planner's only window ends a standalone application; Plan has Plot Course; and Help has About.  `plot-course` now takes the window rather than the button, so that a menu item can call it too, and the button's callback calls it with the button's interface.  In `ui/window.lisp`, change the `defpackage`:

```lisp
(defpackage #:flight-planner/ui
  (:use #:cl #:galileo #:flight-planner)
  (:export #:planner-window #:window-plan #:window-course
           #:speed-field #:angle-field #:burn-time-field #:burn-speed-field
           #:plot-button #:status-label #:chart
           #:plot-course #:open-plan #:save-plan-as #:about #:start))
```

Give the class its menus:

```lisp
(defclass planner-window (interface)
  ((plan :initform (make-instance 'flight-plan)
         :accessor window-plan
         :documentation "The plan that the window shows.")
   (course :initform nil
           :accessor window-course
           :documentation "The course of the plan, once it's been plotted.")
   (speed-field :reader speed-field)
   (angle-field :reader angle-field)
   (burn-time-field :reader burn-time-field)
   (burn-speed-field :reader burn-speed-field)
   (plot-button :reader plot-button)
   (status :reader status-label)
   (chart :reader chart))
  (:default-initargs :title "The Galileo's Flight Planner" :width 900 :height 600
                     :menu-bar-items (planner-menus))
  (:documentation "The flight planner's main window."))
```

Add `planner-menus` before `field`:

```lisp
(defun planner-menus ()
  "Return the menus of the planner's menu bar."
  (list (make-instance 'menu
                       :title "File"
                       :items (list (make-instance 'menu-item :title "Open…"
                                                              :accelerator #\o
                                                              :callback 'open-plan)
                                    (make-instance 'menu-item :title "Save As…"
                                                              :accelerator #\s
                                                              :callback 'save-plan-as)
                                    (make-instance 'menu-item :title "Quit"
                                                              :accelerator #\q
                                                              :role :quit
                                                              :callback 'destroy)))
        (make-instance 'menu
                       :title "Plan"
                       :items (list (make-instance 'menu-item :title "Plot Course"
                                                              :callback 'plot-course)))
        (make-instance 'menu
                       :title "Help"
                       :items (list (make-instance 'menu-item :title "About the Planner"
                                                              :role :about
                                                              :callback 'about)))))
```

Change the button's callback, in the method of `initialize-instance`:

```lisp
(defmethod initialize-instance :after ((window planner-window) &key)
  (let ((plan (window-plan window)))
    (with-slots (speed-field angle-field burn-time-field burn-speed-field
                 plot-button status chart)
        window
      (setf speed-field (field (launch-speed plan))
            angle-field (field (launch-angle plan))
            burn-time-field (field (burn-time plan))
            burn-speed-field (field (burn-speed plan))
            plot-button (make-instance 'push-button
                                       :text "Plot Course"
                                       :callback (lambda (button)
                                                   (plot-course
                                                    (element-interface button))))
            status (make-instance 'label-pane :text "No course plotted yet.")
            chart (make-instance 'output-pane :display-callback 'draw-chart
                                              :min-width 500 :min-height 500))
      (setf (interface-layout window)
            (make-instance
             'row-layout
             :description
             (list (make-instance
                    'column-layout
                    :description
                    (list (labelled "Launch speed (km/s)" speed-field)
                          (labelled "Launch angle (°)" angle-field)
                          (labelled "Burn after (hours)" burn-time-field)
                          (labelled "Burn (km/s)" burn-speed-field)
                          plot-button
                          status))
                   chart))))))
```

Replace `plot-course`:

```lisp
(defun plot-course (window)
  "Read the plan from WINDOW's fields, plot its course, and draw it."
  (let ((plan (window-plan window)))
    (handler-case
        (progn
          (setf (launch-speed plan) (read-number (speed-field window))
                (launch-angle plan) (read-number (angle-field window))
                (burn-time plan) (read-number (burn-time-field window))
                (burn-speed plan) (read-number (burn-speed-field window))
                (window-course window) (course plan)
                (pane-text (status-label window))
                (describe-course (window-course window)))
          (redraw (chart window)))
      (error (condition)
        (setf (pane-text (status-label window)) (princ-to-string condition))))))
```

And add these before `draw-chart`:

```lisp
(defun show-plan (window plan)
  "Make PLAN WINDOW's plan, and show it in WINDOW's fields."
  (setf (window-plan window) plan
        (pane-text (speed-field window)) (format nil "~,3F" (launch-speed plan))
        (pane-text (angle-field window)) (format nil "~,3F" (launch-angle plan))
        (pane-text (burn-time-field window)) (format nil "~,3F" (burn-time plan))
        (pane-text (burn-speed-field window)) (format nil "~,3F" (burn-speed plan))))

(defun open-plan (window)
  "Ask for a flight plan to open, then show it in WINDOW and plot it."
  (prompt-for-file window "Open a flight plan"
                   (lambda (pathname)
                     (when pathname
                       (handler-case
                           (progn (show-plan window (load-plan pathname))
                                  (plot-course window))
                         (error (condition)
                           (display-message window (princ-to-string condition))))))))

(defun save-plan-as (window)
  "Ask for a file to save WINDOW's plan in, and save it there."
  (prompt-for-file window "Save the flight plan"
                   (lambda (pathname)
                     (when pathname
                       (plot-course window)
                       (save-plan (window-plan window) pathname)))
                   :operation :save))

(defun about (window)
  "Tell the user what the planner is."
  (display-message window "The Galileo's Flight Planner, for the trip to the Moon."))
```

Add a test, before `bad-numbers-are-reported` in `tests/window.lisp`:

```lisp
(test menus-open-and-save
  "Saving a plan from the File menu and opening it again shows the same plan."
  (let ((window (displayed-window))
        (file (uiop:tmpize-pathname #p"/tmp/galileo.plan")))
    (unwind-protect
         (progn
           (type-text (speed-field window) "11.12")
           (choose window "File" "Save As…")
           (answer-file-prompt window (uiop:native-namestring file))
           (type-text (speed-field window) "10")
           (choose window "File" "Open…")
           (answer-file-prompt window (uiop:native-namestring file))
           (is (string= "11.120" (pane-text (speed-field window))))
           (is (eq :moon (course-outcome (window-course window)))))
      (delete-file file))))
```

##### In the REPL

Start a new Lisp on Linux, and show the planner:

```lisp
(ql:quickload "flight-planner/app")

(in-package #:flight-planner/ui)

(defparameter *window* (display (make-instance 'planner-window)))

(mapcar #'menu-title (interface-menu-bar-items *window*))

(about *window*)

(save-plan-as *window*)
```

##### What You Should See

```lisp
* (ql:quickload "flight-planner/app")
To load "flight-planner/app":
  Load 1 ASDF system:
    flight-planner/app
; Loading "flight-planner/app"
..................................................
[package flight-planner]..........................
[package alexandria]..............................
[package alexandria-2]............................
[package global-vars].............................
[package trivial-garbage].........................
[package bordeaux-threads]........................
[package bt2].....................................
[package galileo].................................
[package flight-planner/ui].......................
[package babel-encodings].........................
[package babel]...................................
..................................................
[package cffi-sys]................................
[package cffi-features]...........................
[package cffi]....................................
..................................................
[package trivial-indent]..........................
[package documentation-utils].....................
[package float-features]..........................
[package galileo/gtk4]........
("flight-planner/app")

* (in-package #:flight-planner/ui)
#<PACKAGE "FLIGHT-PLANNER/UI">

* (defparameter *window* (display (make-instance 'planner-window)))
*WINDOW*

* (mapcar #'menu-title (interface-menu-bar-items *window*))
("File" "Plan" "Help")

* (about *window*)

* (save-plan-as *window*)
```

The window has a menu bar now.  Its File menu, with the shortcuts that GTK shows for the accelerators, looks like this:

<picture>![The flight planner on Linux with GTK4, with its File menu open below a menu bar of File, Plan and Help: Open... with Ctrl+O, Save As... with Ctrl+S, and Quit with Ctrl+Q.](/static/img/3-04-02-menu-gtk4.png)</picture>

`about` shows GTK's own message dialog, and `save-plan-as` its own file dialog, which returns at once:

<picture>![The flight planner with GTK's message dialog over it, saying "The Galileo's Flight Planner, for the trip to the Moon.", with a Close button.](/static/img/3-04-02-message-gtk4.png)</picture>

<picture>![The flight planner with GTK's file dialog over it, titled "Save the flight plan", with a Name field, places on the left, and the files of the home folder, moon.plan among them.](/static/img/3-04-02-save-gtk4.png)</picture>

Under Wine, About shows Win32's message box, which is modal:

<!-- TODO(verify): take this screenshot on Windows. -->

<picture>![The flight planner under Wine, with a menu bar of File, Plan and Help, the course plotted to the Moon, and Win32's message box over it, with an information icon, the same message, and an OK button.](/static/img/3-04-02-message-win32.png)</picture>

Run the window's tests, which now open and save a plan through the File menu:

```lisp
(destroy *window*)

(asdf:test-system "flight-planner/ui-tests")
```

```lisp
* (destroy *window*)

* (asdf:test-system "flight-planner/ui-tests")

Running test suite FLIGHT-PLANNER/UI
 Running test PLOTTING-REACHES-THE-MOON ..
 Running test PLOTTING-DRAWS-THE-COURSE ....
 Running test MENUS-OPEN-AND-SAVE ..
 Running test BAD-NUMBERS-ARE-REPORTED ..
 Did 10 checks.
    Pass: 10 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

#### Stage 8: The Same Planner on CAPI

<!-- TODO(verify): every step of this stage, with LispWorks 8.1. -->

Now that Galileo can do everything the planner needs, it's worth putting the same planner next to CAPI, on which Galileo is modelled, to see what the architecture has given you, and what the library still lacks.  The core is unchanged: the CAPI version uses the same `flight-planner` system, and only the window is new.

CAPI defines an interface with `capi:define-interface`, which is a definer for a new kind of first-class object, in exactly the sense of the style guide in Exercise 1.1.7: it defines a class, with slots for its panes, layouts and menus, and the code that makes them.  Its panes can have titles of their own, so a text field needs no separate label.  Its output pane's display callback is called with the region that needs drawing, and draws with Graphics Ports, whose functions take the colour as an argument, rather than keeping one in the port.  Its menu items' accelerators are strings, such as `"accelerator-o"`, where `accelerator` stands for Control on Windows and Linux and Command on a Mac.  And its dialogs, `capi:display-message` and `capi:prompt-for-file`, return the answer, even on GTK.

##### In the File

In the `flight-planner` folder, make a folder called `capi`, and create `capi/window.lisp`:

```lisp
;;;; capi/window.lisp

(defpackage #:flight-planner/capi
  (:use #:cl #:flight-planner)
  (:export #:planner-window #:start))

(in-package #:flight-planner/capi)

;;; The same window as ui/window.lisp, in LispWorks CAPI.  This is
;;; LispWorks code, and only loads in LispWorks.

(capi:define-interface planner-window ()
  ((plan :initform (make-instance 'flight-plan) :accessor window-plan)
   (course :initform nil :accessor window-course))
  (:panes
   (speed-field capi:text-input-pane :title "Launch speed (km/s)"
                                     :text (format nil "~,3F" 10.9d0))
   (angle-field capi:text-input-pane :title "Launch angle (°)" :text "0.000")
   (burn-time-field capi:text-input-pane :title "Burn after (hours)" :text "0.000")
   (burn-speed-field capi:text-input-pane :title "Burn (km/s)" :text "0.000")
   (plot-button capi:push-button :text "Plot Course"
                                 :callback 'plot-course
                                 :callback-type :interface)
   (status capi:title-pane :text "No course plotted yet.")
   (chart capi:output-pane :display-callback 'draw-chart
                           :background :white
                           :visible-min-width 500
                           :visible-min-height 500))
  (:layouts
   (main capi:row-layout '(controls chart))
   (controls capi:column-layout
             '(speed-field angle-field burn-time-field burn-speed-field
               plot-button status)))
  (:menus
   (file-menu "File"
              (("Open…" :accelerator "accelerator-o" :callback 'open-plan)
               ("Save As…" :accelerator "accelerator-s" :callback 'save-plan-as)
               ("Quit" :accelerator "accelerator-q" :callback 'capi:quit-interface))
              :callback-type :interface)
   (plan-menu "Plan"
              (("Plot Course" :callback 'plot-course))
              :callback-type :interface)
   (help-menu "Help"
              (("About the Planner" :callback 'about))
              :callback-type :interface))
  (:menu-bar file-menu plan-menu help-menu)
  (:default-initargs :title "The Galileo's Flight Planner"
                     :best-width 900 :best-height 600))

(defun read-number (pane)
  "Return the number typed into the text input PANE, or signal an error."
  (let ((text (string-trim " " (capi:text-input-pane-text pane))))
    (handler-case (let ((*read-default-float-format* 'double-float)
                        (*read-eval* nil))
                    (let ((number (read-from-string text)))
                      (check-type number real)
                      (float number 1d0)))
      (error ()
        (error "~S is not a number." text)))))

(defun describe-course (course)
  "Return a sentence about how COURSE ends."
  (format nil "~A after ~,1F hours."
          (ecase (course-outcome course)
            (:moon "Reaches the Moon")
            (:earth "Falls back to the Earth")
            (:escape "Misses the Moon and leaves")
            (:time-out "Still going"))
          (/ (course-duration course) 3600)))

(defun plot-course (window)
  "Read the plan from WINDOW's fields, plot its course, and draw it."
  (with-slots (plan speed-field angle-field burn-time-field burn-speed-field
               status chart)
      window
    (handler-case
        (progn
          (setf (launch-speed plan) (read-number speed-field)
                (launch-angle plan) (read-number angle-field)
                (burn-time plan) (read-number burn-time-field)
                (burn-speed plan) (read-number burn-speed-field)
                (window-course window) (course plan)
                (capi:title-pane-text status) (describe-course (window-course window)))
          (gp:invalidate-rectangle chart))
      (error (condition)
        (setf (capi:title-pane-text status) (princ-to-string condition))))))

(defun show-plan (window plan)
  "Make PLAN WINDOW's plan, and show it in WINDOW's fields."
  (with-slots (speed-field angle-field burn-time-field burn-speed-field) window
    (flet ((show (pane number)
             (setf (capi:text-input-pane-text pane) (format nil "~,3F" number))))
      (setf (window-plan window) plan)
      (show speed-field (launch-speed plan))
      (show angle-field (launch-angle plan))
      (show burn-time-field (burn-time plan))
      (show burn-speed-field (burn-speed plan)))))

(defun open-plan (window)
  "Ask for a flight plan to open, then show it in WINDOW and plot it."
  (let ((pathname (capi:prompt-for-file "Open a flight plan" :owner window)))
    (when pathname
      (handler-case (progn (show-plan window (load-plan pathname))
                           (plot-course window))
        (error (condition)
          (capi:display-message "~A" condition))))))

(defun save-plan-as (window)
  "Ask for a file to save WINDOW's plan in, and save it there."
  (let ((pathname (capi:prompt-for-file "Save the flight plan"
                                        :operation :save :owner window)))
    (when pathname
      (plot-course window)
      (save-plan (window-plan window) pathname))))

(defun about (window)
  "Tell the user what the planner is."
  (declare (ignore window))
  (capi:display-message "The Galileo's Flight Planner, for the trip to the Moon."))

(defun draw-chart (pane x y width height)
  "Draw the Earth, the Moon's orbit and the course on output PANE."
  (declare (ignore x y width height))
  (multiple-value-bind (width height) (capi:simple-pane-visible-size pane)
    (flet ((point (x y) (world-to-pane x y width height))
           (radius (r) (- (world-to-pane r 0d0 width height)
                          (world-to-pane 0d0 0d0 width height)))
           (colour (r g b) (color:make-rgb r g b))
           ;; Graphics Ports puts text on its baseline.
           (text-y (y) (+ y (gp:get-font-ascent pane))))
      (multiple-value-bind (cx cy) (point 0d0 0d0)
        (gp:draw-circle pane cx cy (radius +moon-distance+)
                        :foreground (colour 0.75 0.75 0.75))
        (gp:draw-circle pane cx cy (max 4 (radius +earth-radius+))
                        :filled t :foreground (colour 0.15 0.35 0.75))
        (gp:draw-string pane "Earth" (+ cx 8) (text-y (+ cy 4))
                        :foreground (colour 0.15 0.35 0.75)))
      (let ((course (window-course (capi:element-interface pane))))
        (when course
          (gp:draw-polygon pane
                           (loop for (x . y) in (course-points course)
                                 append (multiple-value-list (point x y)))
                           :closed nil :foreground (colour 0.85 0.4 0.1))
          (multiple-value-bind (mx my) (moon-position (course-duration course))
            (multiple-value-bind (px py) (point mx my)
              (gp:draw-circle pane px py (max 4 (radius +moon-radius+))
                              :filled t :foreground (colour 0.45 0.45 0.45))
              (gp:draw-string pane (format nil "Moon, ~,1F hours"
                                           (/ (course-duration course) 3600))
                              (+ px 8) (text-y (+ py 4))
                              :foreground (colour 0.45 0.45 0.45)))))))))

(defun start ()
  "Show the flight planner."
  (capi:display (make-instance 'planner-window)))
```

And add a system to the end of `flight-planner.asd`:

```lisp
(asdf:defsystem "flight-planner/capi"
  :description "The flight planner's window, in LispWorks CAPI, for comparison."
  :depends-on ("flight-planner")
  :components ((:module "capi"
                :components ((:file "window")))))
```

##### In the REPL

In LispWorks, load the system with Quicklisp, and show the planner:

```lisp
(ql:quickload "flight-planner/capi")

(flight-planner/capi:start)
```

<!-- TODO(verify): add the transcript, and a screenshot of the CAPI planner on Windows. -->

Put the two versions of the window side by side, and they're nearly the same length, made of nearly the same parts: an interface with panes, a layout of rows and columns, menus of items with accelerators, an output pane with a display callback, and dialogs.  That's no accident, since Galileo was designed after CAPI, but it's also the point of the architecture.  Where the two differ, CAPI is ahead: its panes have titles, and its toolkit has many more kinds of pane, such as lists, trees, tabs and editors.  Each of those would be a new class and a few methods in Galileo, one for each backend, which is exactly the kind of work that the architecture makes possible, one pane at a time.

#### Stage 9: Packaging the Application

The last step turns the planner into a program that someone without Lisp can run.  For the open-source version, Deploy, by Yukari Hafner, builds a standalone program from an ASDF system: it loads the system, copies every foreign library that CFFI has loaded into a folder beside the program, and saves the Lisp image as an executable, which reloads those libraries when it starts.  The platform's own libraries mustn't be copied, since they're on every computer that can run the program already, so each of them is marked with `:dont-deploy`.  GTK4 is the one library that isn't the platform's own and still isn't copied, since it depends on dozens of other libraries: on Linux, the planner expects GTK4 to be installed by the system's package manager, as any GNOME application does.

##### In the File

In the `flight-planner` folder, make a folder called `app`, and create `app/deploy.lisp`:

```lisp
;;;; app/deploy.lisp

(in-package #:flight-planner/ui)

;;; Deploy copies every foreign library that CFFI has loaded into the
;;; application's folder, so that it runs on a computer without them.
;;; The platform's own libraries are already on every computer that
;;; can run the application, and mustn't be copied, so they're marked
;;; here.  GTK4 is the one exception that isn't the platform's own: it
;;; has to be installed beside the application, by the system's package
;;; manager, since it depends on dozens of other libraries.

#+(and (or linux bsd) (not darwin))
(deploy:define-library galileo/gtk4::libgtk4 :dont-deploy t)

#+(or win32 windows)
(progn
  ;; Deploy expects SBCL for Windows to need libwinpthread-1.dll, as
  ;; builds made with MinGW once did, but the official installer for
  ;; SBCL 2.7.0 has no such file, so tell Deploy not to look for it.
  #+sbcl (deploy:define-library deploy::libwinpthread :dont-deploy t)
  (deploy:define-library galileo/win32::user32 :dont-deploy t)
  (deploy:define-library galileo/win32::gdi32 :dont-deploy t)
  (deploy:define-library galileo/win32::kernel32 :dont-deploy t)
  (deploy:define-library galileo/win32::comdlg32 :dont-deploy t))

#+darwin
(progn
  (deploy:define-library galileo/cocoa::objc :dont-deploy t)
  (deploy:define-library galileo/cocoa::appkit :dont-deploy t)
  (deploy:define-library cffi::libffi :dont-deploy t))
```

Deploy expects SBCL for Windows to need a library called `libwinpthread-1.dll`, which builds of SBCL made with MinGW once did, but the official installer for SBCL 2.7.0 doesn't include it, and Deploy stops with an error when it can't find it.  Each library is named by the symbol that its `cffi:define-foreign-library` defined, which isn't exported from the backend's package, or from CFFI's in the case of libffi, so the file names them with two colons.  It also marks Deploy's own definition of that library as one not to copy, which means naming a symbol that Deploy doesn't export, so it's worth checking whether a newer Deploy still needs this.

Then change the `flight-planner/app` system in `flight-planner.asd`, so that it builds with Deploy, and starts the planner's `start` function:

```lisp
(asdf:defsystem "flight-planner/app"
  :description "The flight planner, with the native backend for its platform."
  :defsystem-depends-on ("deploy")
  :depends-on ("flight-planner/ui" "galileo/native")
  :components ((:module "app"
                :components ((:file "deploy"))))
  :build-operation "deploy-op"
  :build-pathname "galileo-planner"
  :entry-point "flight-planner/ui:start")
```

##### On the Command Line

On Linux, in `~/quicklisp/local-projects/flight-planner/`, build the planner:

```
$ sbcl --non-interactive --eval '(asdf:make "flight-planner/app")' 2>&1 | grep -E '^ ==>|^   ->|^      \('
```

##### What You Should See

```
$ sbcl --non-interactive --eval '(asdf:make "flight-planner/app")' 2>&1 | grep -E '^ ==>|^   ->|^      \('
 ==> Running load hooks.
 ==> Gathering system information.
   -> Will load the following foreign libs on boot:
      (#<DEPLOY:LIBRARY GALILEO/GTK4::LIBGTK4>)
 ==> Deploying files to /home/you/quicklisp/local-projects/flight-planner/bin/
   -> Running DEPLOY/DEPLOY:FOREIGN-LIBRARIES
   -> Running DEPLOY/DEPLOY:PATCH-SONAMES
 ==> Running build hooks.
   -> Running BUILD/DEPLOY::UIOP
   -> Running BUILD/DEPLOY:SOURCE-CHECKSUM
   -> Running BUILD/DEPLOY::FINALIZE-CLOS
   -> Running BUILD/DEPLOY:FOREIGN-LIBRARIES
   -> Closing foreign library #<LIBRARY GALILEO/GTK4::LIBGTK4>.
   -> Running BUILD/DEPLOY:CLEAR-ASDF
 ==> Dumping image to /home/you/quicklisp/local-projects/flight-planner/bin/galileo-planner
```

```
$ ls -sh bin
total 57M
57M galileo-planner
```

Then start it, keeping what it prints in a log:

```
$ bin/galileo-planner > planner.log 2>&1 &
```

The planner's window appears, just as it did from the REPL, and choosing Quit from the File menu ends the program.  Its log shows Deploy reloading GTK4 when it starts:

```
$ cat planner.log
 ==> Performing warm boot.
   -> Build time was: 2026-12-31 15:31:43 UTC
   -> Source checksum: 8EFED5B991844F8C7CE3EB6351ED4014E2DFCE6EEADAE0789C98F68F
   -> Runtime directory is /home/you/quicklisp/local-projects/flight-planner/bin/
   -> Library directory is /home/you/quicklisp/local-projects/flight-planner/bin/
   -> Resource directory is /home/you/quicklisp/local-projects/flight-planner/bin/
 ==> Running boot hooks.
   -> Running BOOT/DEPLOY:FOREIGN-LIBRARIES
 ==> Reloading foreign libraries.
   -> Loading foreign library #<LIBRARY GALILEO/GTK4::LIBGTK4>.
   -> Running BOOT/DEPLOY::UIOP
   -> Running BOOT/DEPLOY:TRANSFORM-SOURCE-LOCATIONS
 ==> Launching application.
 ==> Epilogue.
 ==> Running quit hooks.
```

<picture>![The standalone flight planner on Linux with GTK4, as it first appears: the menu bar, the four fields with the default plan, the Plot Course button, "No course plotted yet.", and the chart with only the Moon's orbit and the Earth.](/static/img/3-04-02-standalone-gtk4.png)</picture>

On Windows, the same command, in PowerShell, builds `bin\galileo-planner.exe`, with no console window, since Deploy builds a GUI program on Windows unless it's asked for a console one.  Under Wine, the program runs, and Control-Q quits it.

<!-- TODO(verify): build and run the planner on Windows itself. -->

On macOS, Deploy has an operation of its own, `macos-app-deploy-op`, which builds an application bundle instead of a bare program, and which the system's `:build-operation` can name instead of `deploy-op`.

<!-- TODO(verify): build the planner on macOS with macos-app-deploy-op, and check that the Cocoa backend works in a standalone program, where AppKit runs in the program's own main thread. -->

The CAPI version is delivered with LispWorks Delivery instead, which needs the HobbyistDV, Professional or Enterprise edition.  `deliver` saves a standalone program from a running LispWorks image, after *shaking* the image, which removes whatever the program can't reach, at one of six delivery levels, from 0, which removes the least, to 5, which removes the most.  Start at 0 until delivery works, and only then raise the level, testing the program at each one; Exercise 1.23.19 goes further, for readers who took it.

<!-- TODO(verify): run this script on Windows with LispWorks 8.1 Enterprise, and try the program it builds. -->

In the `capi` folder, create `capi/deliver.lisp`:

```lisp
;;;; capi/deliver.lisp

;;; Deliver the CAPI version of the planner as a standalone application.
;;; Run it with LispWorks' own image, for example on Windows:
;;;
;;;   lispworks-8-1-0-x64-windows.exe -build deliver.lisp
;;;
;;; Delivery needs the HobbyistDV, Professional or Enterprise edition.

(in-package "CL-USER")

(load-all-patches)

(load (merge-pathnames "quicklisp/setup.lisp" (user-homedir-pathname)))

(funcall (intern "QUICKLOAD" "QL") "flight-planner/capi")

(deliver (intern "START" "FLIGHT-PLANNER/CAPI")
         (merge-pathnames "galileo-planner" (user-homedir-pathname))
         0
         :interface :capi)
```

Run it with LispWorks' own image, in PowerShell on Windows, in the `capi` folder:

```
lispworks-8-1-0-x64-windows.exe -build deliver.lisp
```

A standalone program is still not an installed application.  Each platform expects a few more things of one, which are worth knowing even though this Project leaves them to the Example Implementation's suggestions:

* An icon, in the platform's own format: an `.ico` file on Windows, an `.icns` file on macOS, and a set of PNG files of standard sizes on Linux.
* On macOS, an *application bundle*: a folder whose name ends in `.app`, with the program, its libraries and its icon in standard places, and an `Info.plist` file that describes it.
* On Windows, either a single folder that the user can put anywhere, or an installer, made with a tool such as the WiX Toolset or Inno Setup, which also adds the program to the Start menu.
* On Linux, a *desktop entry*, a `.desktop` file that names the program and its icon for the desktop's menus, and a package for the distribution, or a Flatpak, which can bring GTK4 with it.
* A place for the user's saved plans that's the platform's own, such as the Documents folder, rather than the folder the program happens to be in.

<ul class="pager">
  <li class="previous"><a href="/book/3-04-01-one-codebase/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-04-03-galileo-flight-planner/">Next &raquo;</a><li>
</ul>
