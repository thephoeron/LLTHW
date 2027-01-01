<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-04-00-gui/">Cross-Platform Desktop Applications</a></li>
  <li class="active">The Same Interface in a Terminal</li>
</ol>

## Extra Credit Project 3.4.4

# The Same Interface in a Terminal

<!-- Replayed on 2026-12-31 with SBCL 2.7.0 and ncurses 6.4 on Ubuntu 24.04, in a tmux session 100 columns wide and 32 rows high, with a UTF-8 locale; the screens below are what tmux captured from it.  On Windows, ncurses comes with MSYS2, and on macOS with the system. -->

Galileo's front end was designed for windows, and a terminal has none: it's a grid of characters, a cursor, and a stream of characters going each way, with commands for the screen hidden in one of them.  But nothing in the front end says how an interface is shown, so a fifth backend can show the same interfaces with characters, and the planner can run in a terminal without changing a line of it.  That's the strongest test of the architecture yet, and it's also a first look at the problems that Chapter 3.27 solves properly, for the LispOS.

The backend uses **ncurses** (open source), the free implementation of the *curses* library, which hides the differences between terminals behind a grid of characters that a program writes to and then refreshes, and which reads the keyboard, function keys and arrows included.  Its *wide* version, `libncursesw`, handles UTF-8, which lets the backend draw boxes with the box-drawing characters of Unicode.

Some of the front end maps onto a terminal easily, and some doesn't.  Layout does, since the front end's own layout engine works just as well in character cells as in pixels, with a gap of one cell instead of eight pixels.  Menus and dialogs do too, drawn as boxes over everything else, and so does keyboard focus, which moves between buttons and fields with Tab.  Drawing is harder: a character cell is about twice as tall as it is wide, so the backend's port counts one point across each column and two down each row, which keeps circles round, and every line and circle comes out as dots.  And some things have no answer at all.  There's no mouse, by default, no colour beyond eight, a file dialog can only ask for a name to be typed, and a terminal is shared with the REPL that's running in it, so the backend can only run a whole application, never an interface displayed from the REPL.

### Requirements

* A fifth backend for Galileo, over ncurses through CFFI, which shows any interface in a text terminal
* Layout in character cells, with the front end's own layout engine
* Labels, buttons, text fields and output panes, drawn with characters, and a focus that moves between buttons and fields with the keyboard
* A menu bar on the top row, with menus that open with F10, and accelerators with Control
* Message and file dialogs, as boxes in the middle of the terminal
* The planner running in a terminal, unchanged

### Tools

* Everything from the Project, and **ncurses** (open source, under an MIT-style licence), version 6 or later, with its wide-character library; Debian and Ubuntu package it as `libncursesw6`.
* A terminal that uses UTF-8.

### Building It

The front end's layout engine has to be reachable from a backend now, with its spacing, so export `arrange`, `preferred-size`, `*spacing*` and `*margin*` from `galileo`:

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
   #:arrange #:preferred-size #:*spacing* #:*margin*
   #:native-display-message #:native-prompt-for-file #:choose-menu-item
   #:invoke-callback #:element-destroyed #:display-pane #:element-children
   ;; The null backend
   #:null-backend #:backend-log #:press #:type-text #:choose
   #:answer-file-prompt))
```

Create `backends/curses.lisp`:

```lisp
;;;; backends/curses.lisp

(defpackage #:galileo/curses
  (:use #:cl #:galileo)
  (:export #:curses-backend))

(in-package #:galileo/curses)

;;; A text terminal, through the wide-character version of ncurses.
;;; One interface fills the whole terminal at a time.  Its panes are
;;; placed by the front end's own layout, in character cells instead of
;;; pixels, and everything is drawn by Galileo, with characters.

(cffi:define-foreign-library ncursesw
  (:darwin "libncurses.dylib")
  (:unix (:or "libncursesw.so.6" "libncursesw.so"))
  (t (:default "libncursesw")))

(cffi:use-foreign-library ncursesw)

(cffi:defcfun "setlocale" :string (category :int) (locale :string))
(cffi:defcfun "initscr" :pointer)
(cffi:defcfun "endwin" :int)
(cffi:defcfun "raw" :int)
(cffi:defcfun "noecho" :int)
(cffi:defcfun "keypad" :int (window :pointer) (on :boolean))
(cffi:defcfun "timeout" :void (milliseconds :int))
(cffi:defcfun "getch" :int)
(cffi:defcfun "erase" :int)
(cffi:defcfun "refresh" :int)
(cffi:defcfun "move" :int (y :int) (x :int))
(cffi:defcfun "mvaddstr" :int (y :int) (x :int) (string :string))
(cffi:defcfun "curs_set" :int (visibility :int))
(cffi:defcfun "start_color" :int)
(cffi:defcfun "use_default_colors" :int)
(cffi:defcfun "init_pair" :int (pair :short) (foreground :short) (background :short))
(cffi:defcfun "attrset" :int (attributes :int))
(cffi:defcfun "getmaxy" :int (window :pointer))
(cffi:defcfun "getmaxx" :int (window :pointer))

(defconstant +a-reverse+ (ash 1 18) "A_REVERSE.")
(defconstant +a-bold+ (ash 1 21) "A_BOLD.")
(defconstant +key-down+ #o402)
(defconstant +key-up+ #o403)
(defconstant +key-left+ #o404)
(defconstant +key-right+ #o405)
(defconstant +key-backspace+ #o407)
(defconstant +key-f10+ (+ #o410 10))
(defconstant +key-btab+ #o541)
(defconstant +key-resize+ #o632)

(defun colour-pair (number)
  "Return the attribute that draws in colour pair NUMBER."
  (ash number 8))

;;; The eight colours of a terminal, numbered as curses numbers them,
;;; and the nearest of them to a colour that a program asks for.

(defparameter *colours*
  '((0 0 0 0) (1 1 0 0) (2 0 1 0) (3 1 1 0) (4 0 0 1) (5 1 0 1) (6 0 1 1) (7 1 1 1))
  "Each terminal colour's number, and its red, green and blue.")

(defun nearest-colour (red green blue)
  "Return the number of the terminal colour nearest RED, GREEN and BLUE."
  (first (first (sort (copy-list *colours*) #'<
                      :key (lambda (colour)
                             (destructuring-bind (r g b) (rest colour)
                               (+ (expt (- r red) 2) (expt (- g green) 2)
                                  (expt (- b blue) 2))))))))

(defclass curses-backend (backend)
  ((screen :initform nil
           :accessor screen
           :documentation "The curses window that covers the terminal.")
   (interface :initform nil
              :accessor current-interface
              :documentation "The interface that fills the terminal.")
   (focus :initform nil
          :accessor focus
          :documentation "The pane that keys go to.")
   (posted :initform '()
           :accessor posted
           :documentation "Functions waiting to be called in the event loop.")
   (lock :initform (bt2:make-lock :name "curses posted functions")
         :reader posted-lock
         :documentation "Guards POSTED, which other threads add to.")
   (running :initform nil
            :accessor running
            :documentation "True while the event loop should go on."))
  (:documentation "Galileo's backend for a text terminal."))

(defclass curses-port ()
  ((left :initarg :left :reader port-left
         :documentation "The column of the pane's left edge.")
   (top :initarg :top :reader port-top
        :documentation "The row of the pane's top edge.")
   (width :initarg :width :reader port-width
          :documentation "The pane's width, in columns.")
   (height :initarg :height :reader port-height
           :documentation "The pane's height, in rows."))
  (:documentation "A port that draws an output pane with characters.  A
character cell is about twice as tall as it is wide, so a port counts one
point across each column and two down each row, to keep circles round."))

;;; The natives.  Each element's native counterpart is a property list
;;; of its place on the screen and, for panes with text, its text.

(defmethod create-native ((backend curses-backend) element)
  (list :text (if (typep element '(or label-pane push-button text-input-pane))
                  (pane-text element)
                  "")))

(defmethod add-native-child ((backend curses-backend) parent child)
  (declare (ignore parent child)))

(defmethod show-native ((backend curses-backend) interface)
  (setf (current-interface backend) interface
        (focus backend) (first (focusable-panes interface)))
  (relayout backend))

(defmethod destroy-native ((backend curses-backend) interface)
  (element-destroyed backend interface)
  (setf (current-interface backend) nil
        (running backend) nil))

(defmethod native-text ((backend curses-backend) pane)
  (getf (native pane) :text))

(defmethod set-native-text ((backend curses-backend) pane text)
  (setf (getf (native pane) :text) text)
  (relayout backend))

(defmethod native-preferred-size ((backend curses-backend) (pane label-pane))
  (values (length (pane-text pane)) 1))

(defmethod native-preferred-size ((backend curses-backend) (pane push-button))
  (values (+ 4 (length (pane-text pane))) 1))

(defmethod native-preferred-size ((backend curses-backend) (pane text-input-pane))
  (values (+ 2 (input-width pane)) 1))

(defmethod preferred-size ((backend curses-backend) (pane output-pane))
  (values 20 8))

(defmethod set-native-geometry ((backend curses-backend) pane x y width height)
  (setf (getf (native pane) :geometry) (list x y width height)))

(defmethod native-size ((backend curses-backend) pane)
  (destructuring-bind (x y width height) (getf (native pane) :geometry)
    (declare (ignore x y))
    (values width (* 2 height))))

(defmethod redraw-native ((backend curses-backend) pane)
  (declare (ignore pane)))

(defun relayout (backend)
  "Place the interface's panes in the terminal as it is now, leaving the
top row for the menu bar and the bottom one for a line of help."
  (let ((interface (current-interface backend)))
    (when (and interface (interface-layout interface))
      (let ((*spacing* 1))
        (arrange backend (interface-layout interface) 1 2
                          (- (getmaxx (screen backend)) 2)
                          (- (getmaxy (screen backend)) 4))))))

(defun focusable-panes (interface)
  "Return INTERFACE's buttons and fields, in order."
  (let ((panes '()))
    (labels ((walk (element)
               (when (typep element '(or push-button text-input-pane))
                 (push element panes))
               (mapc #'walk (element-children element))))
      (walk interface))
    (nreverse panes)))

;;; Drawing with characters.

(defun put (row column string)
  "Write STRING at ROW and COLUMN of the terminal."
  (mvaddstr row column string))

(defun port-cell (port x y)
  "Return the row and column of PORT's point X, Y, or NIL if it's outside."
  (let ((column (floor x)) (row (floor y 2)))
    (when (and (< -1 column (port-width port)) (< -1 row (port-height port)))
      (values (+ (port-top port) row) (+ (port-left port) column)))))

(defun plot (port x y glyph)
  "Draw GLYPH at PORT's point X, Y, if it's inside the pane."
  (multiple-value-bind (row column) (port-cell port x y)
    (when row (put row column glyph))))

(defmethod draw-line ((port curses-port) x1 y1 x2 y2)
  (let ((steps (max 1 (ceiling (max (abs (- x2 x1)) (abs (- y2 y1)))))))
    (loop for i from 0 to steps
          for f = (/ i steps)
          do (plot port (+ x1 (* f (- x2 x1))) (+ y1 (* f (- y2 y1))) "*"))))

(defmethod draw-lines ((port curses-port) points)
  (loop for ((x1 . y1) (x2 . y2)) on points
        while x2
        do (draw-line port x1 y1 x2 y2)))

(defmethod draw-circle ((port curses-port) x y radius)
  (let ((steps (max 8 (ceiling (* 2 pi radius)))))
    (loop for i below steps
          for angle = (/ (* 2 pi i) steps)
          do (plot port (+ x (* radius (cos angle))) (+ y (* radius (sin angle))) "."))))

(defmethod fill-circle ((port curses-port) x y radius)
  (loop for dy from (- (ceiling radius)) to (ceiling radius)
        do (loop for dx from (- (ceiling radius)) to (ceiling radius)
                 when (<= (+ (* dx dx) (* dy dy)) (* radius radius))
                   do (plot port (+ x dx) (+ y dy) "@")))
  (plot port x y "@"))

(defmethod draw-text ((port curses-port) string x y)
  (loop for char across string
        for column from 0
        do (plot port (+ x column) y (string char))))

(defmethod set-colour ((port curses-port) red green blue)
  (attrset (colour-pair (1+ (nearest-colour red green blue)))))

(defun box (top left width height)
  "Draw an empty box at TOP and LEFT, WIDTH by HEIGHT characters."
  (put top left (format nil "┌~v,,,'─A┐" (- width 2) ""))
  (loop for row from (1+ top) below (+ top height -1)
        do (put row left (format nil "│~vA│" (- width 2) "")))
  (put (+ top height -1) left (format nil "└~v,,,'─A┘" (- width 2) "")))

(defgeneric draw-pane (backend pane)
  (:documentation "Draw PANE in the terminal.")
  (:method (backend (pane pane)))
  (:method (backend (pane label-pane))
    (destructuring-bind (x y width height) (getf (native pane) :geometry)
      (declare (ignore height))
      (put y x (subseq (pane-text pane) 0 (min width (length (pane-text pane)))))))
  (:method (backend (pane push-button))
    (destructuring-bind (x y width height) (getf (native pane) :geometry)
      (declare (ignore width height))
      (when (eq pane (focus backend)) (attrset +a-reverse+))
      (put y x (format nil "[ ~A ]" (pane-text pane)))
      (attrset 0)))
  (:method (backend (pane text-input-pane))
    (destructuring-bind (x y width height) (getf (native pane) :geometry)
      (declare (ignore height))
      (put y x (format nil "[~vA]" (max 0 (- width 2))
                       (let ((text (pane-text pane)))
                         (subseq text (max 0 (- (length text) (- width 2)))))))))
  (:method (backend (pane output-pane))
    (destructuring-bind (x y width height) (getf (native pane) :geometry)
      (box (1- y) (1- x) (+ width 2) (+ height 2))
      (display-pane pane (make-instance 'curses-port :left x :top y
                                                     :width width :height height))
      (attrset 0))))

;;; Menus.  The menu bar is the top row of the terminal.  F10 opens the
;;; first menu; the arrow keys move along the bar and down a menu, Enter
;;; chooses and Escape closes.  Control and a menu item's accelerator
;;; choose it at any time.

(defvar *open-menu* nil
  "The number of the open menu, or NIL.")

(defvar *menu-row* 0
  "The item that's highlighted in the open menu.")

(defun menu-columns (interface)
  "Return the column of each menu's title in the menu bar."
  (loop for menu in (interface-menu-bar-items interface)
        for column = 1 then (+ column (length (menu-title previous)) 3)
        for previous = menu
        collect column))

(defun item-label (item)
  "Return the text of ITEM in a menu, with its accelerator."
  (format nil "~A~@[  Ctrl+~A~]" (menu-item-title item)
          (and (menu-item-accelerator item)
               (char-upcase (menu-item-accelerator item)))))

(defun draw-menus (backend interface)
  "Draw the menu bar, and the open menu."
  (let ((menus (interface-menu-bar-items interface))
        (columns (menu-columns interface)))
    (attrset +a-reverse+)
    (put 0 0 (format nil "~vA" (getmaxx (screen backend)) ""))
    (loop for menu in menus
          for column in columns
          do (put 0 column (format nil " ~A " (menu-title menu))))
    (attrset 0)
    (when *open-menu*
      (let* ((menu (nth *open-menu* menus))
             (labels (mapcar #'item-label (menu-items menu)))
             (width (+ 4 (reduce #'max labels :key #'length)))
             (column (nth *open-menu* columns)))
        (box 1 column width (+ 2 (length labels)))
        (loop for label in labels
              for row from 0
              do (when (= row *menu-row*) (attrset +a-reverse+))
                 (put (+ 2 row) (1+ column) (format nil " ~vA " (- width 4) label))
                 (attrset 0))))))

(defun handle-menu-key (backend key)
  "Act on KEY while a menu is open."
  (let* ((interface (current-interface backend))
         (menus (interface-menu-bar-items interface))
         (items (menu-items (nth *open-menu* menus))))
    (cond ((= key +key-left+)
           (setf *open-menu* (mod (1- *open-menu*) (length menus)) *menu-row* 0))
          ((= key +key-right+)
           (setf *open-menu* (mod (1+ *open-menu*) (length menus)) *menu-row* 0))
          ((= key +key-up+) (setf *menu-row* (mod (1- *menu-row*) (length items))))
          ((= key +key-down+) (setf *menu-row* (mod (1+ *menu-row*) (length items))))
          ((= key 27) (setf *open-menu* nil))
          ((member key '(10 13))
           (let ((item (nth *menu-row* items)))
             (setf *open-menu* nil)
             (choose-menu-item item interface))))))

(defun accelerated-item (interface key)
  "Return the menu item of INTERFACE whose accelerator is Control and KEY."
  (when (<= 1 key 26)
    (let ((char (code-char (+ key 96))))
      (loop for menu in (interface-menu-bar-items interface)
            thereis (find char (menu-items menu) :key #'menu-item-accelerator)))))

;;; Dialogs.  A dialog is a box in the middle of the terminal, which
;;; takes every key until it's answered.

(defvar *dialog* nil
  "The open dialog, as a list of its kind and its state, or NIL.")

(defmethod native-display-message ((backend curses-backend) interface message)
  (declare (ignore interface))
  (setf *dialog* (list :message message)))

(defmethod native-prompt-for-file ((backend curses-backend) interface message
                                   operation callback)
  (declare (ignore interface operation))
  (setf *dialog* (list :file message (make-array 0 :element-type 'character
                                                    :adjustable t :fill-pointer t)
                       callback)))

(defun draw-dialog (backend)
  "Draw the open dialog, if there is one."
  (when *dialog*
    (let* ((screen (screen backend))
           (width (min (- (getmaxx screen) 4) 60))
           (left (floor (- (getmaxx screen) width) 2))
           (top (floor (- (getmaxy screen) 6) 2)))
      (box top left width 6)
      (ecase (first *dialog*)
        (:message
         (let ((message (second *dialog*)))
           (put (+ top 2) (+ left 2)
                (subseq message 0 (min (- width 4) (length message)))))
         (attrset +a-reverse+)
         (put (+ top 4) (+ left (floor width 2) -3) "[ OK ]")
         (attrset 0))
        (:file
         (put (+ top 1) (+ left 2) (second *dialog*))
         (put (+ top 3) (+ left 2) (format nil "File: ~A_" (third *dialog*))))))))

(defun handle-dialog-key (key)
  "Act on KEY while a dialog is open."
  (ecase (first *dialog*)
    (:message
     (when (member key '(10 13 27))
       (setf *dialog* nil)))
    (:file
     (destructuring-bind (message buffer callback) (rest *dialog*)
       (declare (ignore message))
       (cond ((member key '(10 13))
              (setf *dialog* nil)
              (funcall callback (and (plusp (length buffer)) (copy-seq buffer))))
             ((= key 27)
              (setf *dialog* nil)
              (funcall callback nil))
             ((member key (list +key-backspace+ 127 8))
              (when (plusp (length buffer)) (vector-pop buffer)))
             ((<= 32 key 126)
              (vector-push-extend (code-char key) buffer)))))))

;;; Keys for the panes.

(defun move-focus (backend step)
  "Move the focus STEP panes along, wrapping round."
  (let* ((panes (focusable-panes (current-interface backend)))
         (position (or (position (focus backend) panes) 0)))
    (setf (focus backend) (nth (mod (+ position step) (length panes)) panes))))

(defun handle-key (backend key)
  "Act on KEY, which getch returned."
  (let ((interface (current-interface backend))
        (pane (focus backend)))
    (cond (*dialog* (handle-dialog-key key))
          (*open-menu* (handle-menu-key backend key))
          ((= key +key-resize+) (relayout backend))
          ((= key +key-f10+)
           (when (interface-menu-bar-items interface)
             (setf *open-menu* 0 *menu-row* 0)))
          ((accelerated-item interface key)
           (choose-menu-item (accelerated-item interface key) interface))
          ((= key 9) (move-focus backend 1))
          ((= key +key-btab+) (move-focus backend -1))
          ((typep pane 'push-button)
           (when (member key '(10 13 32))
             (invoke-callback (button-callback pane) pane)))
          ((typep pane 'text-input-pane)
           (let ((text (pane-text pane)))
             (cond ((member key '(10 13)) (move-focus backend 1))
                   ((member key (list +key-backspace+ 127 8))
                    (when (plusp (length text))
                      (set-native-text backend pane (subseq text 0 (1- (length text))))))
                   ((<= 32 key 126)
                    (set-native-text backend pane
                                     (concatenate 'string text
                                                  (string (code-char key)))))))))))

;;; The event loop.

(defun repaint (backend)
  "Draw the whole terminal again."
  (let ((interface (current-interface backend)))
    (erase)
    (when interface
      (labels ((walk (element)
                 (draw-pane backend element)
                 (mapc #'walk (element-children element))))
        (when (interface-layout interface)
          (walk (interface-layout interface))))
      (put (1- (getmaxy (screen backend))) 1
           "F10 menus   Tab next   Enter press   Ctrl+Q quit")
      (draw-menus backend interface)
      (draw-dialog backend))
    (move 0 0)
    (refresh)))

(defmethod draw-pane (backend (layout layout)))

(defmethod post-to-event-loop ((backend curses-backend) function)
  (bt2:with-lock-held ((posted-lock backend))
    (setf (posted backend) (append (posted backend) (list function))))
  (values))

(defun start-curses (backend)
  "Take over the terminal for BACKEND."
  (setlocale 6 "")                      ; LC_ALL, for UTF-8
  (setf (screen backend) (initscr))
  (raw)
  (noecho)
  (keypad (screen backend) t)
  (curs-set 0)
  (timeout 100)
  (start-color)
  (use-default-colors)
  (loop for (number) in *colours*
        do (init-pair (1+ number) number -1)))

(defmethod run-event-loop ((backend curses-backend))
  (setf (event-loop-thread backend) (bt2:current-thread)
        (running backend) t)
  (start-curses backend)
  (unwind-protect
       (loop while (running backend)
             do (loop for function = (bt2:with-lock-held ((posted-lock backend))
                                       (pop (posted backend)))
                      while function
                      do (invoke-callback function))
                (when (running backend)
                  (repaint backend)
                  (let ((key (getch)))
                    (unless (= key -1)
                      (handle-key backend key)))))
    (endwin)
    (setf (event-loop-thread backend) nil)))

(defmethod start-event-loop ((backend curses-backend))
  (error "The curses backend takes over the terminal that the REPL is
using, so it can only run a whole application, with RUN-APPLICATION."))

(defmethod stop-event-loop ((backend curses-backend))
  (setf (running backend) nil))
```

The method for `preferred-size` on an output pane is the one place where a backend overrides the front end's layout engine: an output pane would like 500 by 500 pixels in the planner, which would be 500 columns in a terminal, so the curses backend asks for 20 by 8 cells, and lets the pane expand from there.

Add the system to the end of `galileo.asd`:

```lisp
(asdf:defsystem "galileo/curses"
  :description "Galileo's backend for a text terminal, through curses."
  :depends-on ("galileo" "cffi")
  :components ((:module "backends"
                :components ((:file "curses")))))
```

The planner needs a way to start in a terminal, with the curses backend rather than the native one.  In the `flight-planner` folder, make a folder called `terminal`, and create `terminal/start.lisp`:

```lisp
;;;; terminal/start.lisp

(defpackage #:flight-planner/terminal
  (:use #:cl)
  (:export #:start))

(in-package #:flight-planner/terminal)

(defun start ()
  "Run the flight planner in this terminal until it's quit."
  (galileo:run-application (make-instance 'flight-planner/ui:planner-window)
                           (make-instance 'galileo/curses:curses-backend)))
```

And add a system to the end of `flight-planner.asd`:

```lisp
(asdf:defsystem "flight-planner/terminal"
  :description "The flight planner in a text terminal, on Galileo's curses backend."
  :depends-on ("flight-planner/ui" "galileo/curses")
  :components ((:module "terminal"
                :components ((:file "start")))))
```

### Running It

In a terminal, start the planner, with a Lisp that has Quicklisp:

```
$ sbcl --noinform --eval '(ql:quickload "flight-planner/terminal" :silent t)' --eval '(flight-planner/terminal:start)' --quit
```

The whole terminal becomes the planner's window, with its menu bar on the top row and a line of help on the bottom one, and the focus in the speed field:

```
  File   Plan   Help
                               ┌───────────────────────────────────────────────────────────────────┐
 Launch speed (km/s) [10.900  ]│                                                                   │
                               │                         .................                         │
 Launch angle (°) [0.000   ]   │                     ....                 ....                     │
                               │                  ...                         ...                  │
 Burn after (hours) [0.000   ] │                ..                               ..                │
                               │              ..                                   ..              │
 Burn (km/s) [0.000   ]        │            ..                                       ..            │
                               │           .                                           .           │
 [ Plot Course ]               │          .                                             .          │
                               │         .                                               .         │
 No course plotted yet.        │         .                                               .         │
                               │        .                                                 .        │
                               │        .                      @@@@@                      .        │
                               │        .                     @@@@@@@                     .        │
                               │        .                    @@@@@@@@@                    .        │
                               │        .                     @@@@@@@                     .        │
                               │        .                        @       Earth            .        │
                               │         .                                               .         │
                               │         .                                               .         │
                               │          .                                             .          │
                               │           .                                           .           │
                               │            ..                                       ..            │
                               │              ..                                   ..              │
                               │                ..                               ..                │
                               │                  ...                         ...                  │
                               │                     ....                 ....                     │
                               │                         .................                         │
                               │                                                                   │
                               └───────────────────────────────────────────────────────────────────┘
 F10 menus   Tab next   Enter press   Ctrl+Q quit
```

Type a new speed, then Tab to the Plot Course button and press Enter, and the course is drawn with dots, with the Earth and the Moon as filled circles:

```
  File   Plan   Help
                                   ┌───────────────────────────────────────────────────────────────┐
 Launch speed (km/s) [11.12   ]    │                                                               │
                                   │                       .................                       │
 Launch angle (°) [0.000   ]       │                   ....                 ....                   │
                                   │                ...                         ...                │
 Burn after (hours) [0.000   ]     │              ..                               ..              │
                                   │            ..                                   ..            │
 Burn (km/s) [0.000   ]            │          ..                                       ..          │
                                   │         .                                           .         │
 [ Plot Course ]                   │        .                                             .        │
                                   │      @.                                               .       │
 Reaches the Moon after 64.7 hours.│   @@@@@@@                                             .       │
                                   │  @@@@@@@@@****                                         .      │
                                   │   @@@@@@@    ****************@@@@                      .      │
                                   │    @@@@@     Moon, 64.7 hours**@@@                     .      │
                                   │      .                    @@@@*@@@@                    .      │
                                   │      .                     @@@@@@@                     .      │
                                   │      .                        @       Earth            .      │
                                   │       .                                               .       │
                                   │       .                                               .       │
                                   │        .                                             .        │
                                   │         .                                           .         │
                                   │          ..                                       ..          │
                                   │            ..                                   ..            │
                                   │              ..                               ..              │
                                   │                ...                         ...                │
                                   │                   ....                 ....                   │
                                   │                       .................                       │
                                   │                                                               │
                                   └───────────────────────────────────────────────────────────────┘
 F10 menus   Tab next   Enter press   Ctrl+Q quit
```

F10 opens the first menu, and the arrow keys move along the menu bar and down a menu, with the chosen item in reverse video, which doesn't show here:

```
  File   Plan   Help
        ┌─────────────┐            ┌───────────────────────────────────────────────────────────────┐
 Launch │ Plot Course │1.12   ]    │                                                               │
        └─────────────┘            │                       .................                       │
 Launch angle (°) [0.000   ]       │                   ....                 ....                   │
                                   │                ...                         ...                │
 Burn after (hours) [0.000   ]     │              ..                               ..              │
                                   │            ..                                   ..            │
 Burn (km/s) [0.000   ]            │          ..                                       ..          │
                                   │         .                                           .         │
 [ Plot Course ]                   │        .                                             .        │
                                   │      @.                                               .       │
 Reaches the Moon after 64.7 hours.│   @@@@@@@                                             .       │
                                   │  @@@@@@@@@****                                         .      │
                                   │   @@@@@@@    ****************@@@@                      .      │
                                   │    @@@@@     Moon, 64.7 hours**@@@                     .      │
                                   │      .                    @@@@*@@@@                    .      │
                                   │      .                     @@@@@@@                     .      │
                                   │      .                        @       Earth            .      │
                                   │       .                                               .       │
                                   │       .                                               .       │
                                   │        .                                             .        │
                                   │         .                                           .         │
                                   │          ..                                       ..          │
                                   │            ..                                   ..            │
                                   │              ..                               ..              │
                                   │                ...                         ...                │
                                   │                   ....                 ....                   │
                                   │                       .................                       │
                                   │                                                               │
                                   └───────────────────────────────────────────────────────────────┘
 F10 menus   Tab next   Enter press   Ctrl+Q quit
```

Control-O asks for a plan to open, in a dialog in the middle of the terminal:

```
  File   Plan   Help
                                   ┌───────────────────────────────────────────────────────────────┐
 Launch speed (km/s) [11.12   ]    │                                                               │
                                   │                       .................                       │
 Launch angle (°) [0.000   ]       │                   ....                 ....                   │
                                   │                ...                         ...                │
 Burn after (hours) [0.000   ]     │              ..                               ..              │
                                   │            ..                                   ..            │
 Burn (km/s) [0.000   ]            │          ..                                       ..          │
                                   │         .                                           .         │
 [ Plot Course ]                   │        .                                             .        │
                                   │      @.                                               .       │
 Reaches the Moon after 64.7 hours.│   @@@@@@@                                             .       │
                    ┌──────────────────────────────────────────────────────────┐            .      │
                    │ Open a flight plan                                       │            .      │
                    │                                                          │            .      │
                    │ File: /home/you/moon.plan_                               │            .      │
                    │                                                          │            .      │
                    └──────────────────────────────────────────────────────────┘            .      │
                                   │       .                                               .       │
                                   │       .                                               .       │
                                   │        .                                             .        │
                                   │         .                                           .         │
                                   │          ..                                       ..          │
                                   │            ..                                   ..            │
                                   │              ..                               ..              │
                                   │                ...                         ...                │
                                   │                   ....                 ....                   │
                                   │                       .................                       │
                                   │                                                               │
                                   └───────────────────────────────────────────────────────────────┘
 F10 menus   Tab next   Enter press   Ctrl+Q quit
```

And About shows its message the same way, until Enter closes it:

```
  File   Plan   Help
                                   ┌───────────────────────────────────────────────────────────────┐
 Launch speed (km/s) [11.120  ]    │                                                               │
                                   │                       .................                       │
 Launch angle (°) [0.000   ]       │                   ....                 ....                   │
                                   │                ...                         ...                │
 Burn after (hours) [0.000   ]     │              ..                               ..              │
                                   │            ..                                   ..            │
 Burn (km/s) [0.000   ]            │          ..                                       ..          │
                                   │         .                                           .         │
 [ Plot Course ]                   │        .                                             .        │
                                   │      @.                                               .       │
 Reaches the Moon after 64.7 hours.│   @@@@@@@                                             .       │
                    ┌──────────────────────────────────────────────────────────┐            .      │
                    │                                                          │            .      │
                    │ The Galileo's Flight Planner, for the trip to the Moon.  │            .      │
                    │                                                          │            .      │
                    │                          [ OK ]                          │            .      │
                    └──────────────────────────────────────────────────────────┘            .      │
                                   │       .                                               .       │
                                   │       .                                               .       │
                                   │        .                                             .        │
                                   │         .                                           .         │
                                   │          ..                                       ..          │
                                   │            ..                                   ..            │
                                   │              ..                               ..              │
                                   │                ...                         ...                │
                                   │                   ....                 ....                   │
                                   │                       .................                       │
                                   │                                                               │
                                   └───────────────────────────────────────────────────────────────┘
 F10 menus   Tab next   Enter press   Ctrl+Q quit
```

Control-Q quits, and gives the terminal back to the shell as it was.

In principle, nothing about the planner had to change to run here, and in practice nothing did; but the terminal shows where an interface designed for windows starts to strain.  The chart is the clearest case: a course drawn with dots in a grid of characters says much less than a line in a window, and labels that overlap a circle are hard to read.  A text interface that's designed for a terminal from the start works differently, with output that remembers what each piece of it stands for, so that a command can ask for a body, and the user can point at the Earth or the Moon on the screen.  That's the interface you'll build for your LispOS in [Chapter 3.27](/book/3-27-00-text-interface/).

<ul class="pager">
  <li class="previous"><a href="/book/3-04-03-galileo-flight-planner/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-05-00-mobile/">Next &raquo;</a><li>
</ul>
