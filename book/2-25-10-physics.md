<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-25-00-2d-game/">Extra Credit: Write a 2D Game</a></li>
  <li class="active">Game Physics</li>
</ol>

## Exercise 2.25.10

# Game Physics


The player in a 2D game moves smoothly, a pixel or two at a time, not a tile at a time, and has to stop at walls.  That's *game physics*, in its simplest form: a *body* is a box with a position and a velocity, each step of the game moves it by its velocity times the time the step covers, and a move that would take it into a wall doesn't happen.  Real physics engines handle slopes, bounces, friction and collisions between moving bodies, and need far more than this; a top-down game in a world of square tiles needs only these few functions.

The move is made across and then down, separately, so that a player pushing diagonally into a wall slides along it instead of stopping dead: the part of the move along the wall is allowed even when the part into it isn't.  A box is checked against the walls by its four corners, which is enough while the box is smaller than a tile.  And a body whose middle has gone past an edge of the room, through an opening, is *leaving* the room, in that direction, which is how the game will know the player has walked through an exit.

Create `physics.lisp`:

```lisp
;;;; physics.lisp --- bodies that move, and stop at walls

(defclass body ()
  ((x :initarg :x :accessor body-x :documentation "The left edge, in pixels.")
   (y :initarg :y :accessor body-y :documentation "The top edge, in pixels.")
   (vx :initform 0 :accessor body-vx :documentation "The speed across, in pixels per second.")
   (vy :initform 0 :accessor body-vy :documentation "The speed down, in pixels per second.")
   (size :initarg :size :initform 12 :reader body-size :documentation "The width and height, in pixels."))
  (:documentation "Something that moves around a room: a box with a position and a velocity."))

(defun tile-at (room x y)
  "Return the tile of ROOM under the pixel X, Y, or :OUTSIDE if it's off the room."
  (let ((column (floor x *tile*))
        (row (floor y *tile*)))
    (if (and (< -1 column *columns*) (< -1 row *rows*))
        (aref (layout-tiles room) row column)
        :outside)))

(defun blocked-p (room x y size)
  "Return true if a box of SIZE at X, Y would overlap a wall or a rock in ROOM."
  (loop for (corner-x corner-y) in (list (list x y) (list (+ x size -1) y)
                                         (list x (+ y size -1)) (list (+ x size -1) (+ y size -1)))
        thereis (member (tile-at room corner-x corner-y) '(:wall :rock))))

(defun step-body (body room seconds)
  "Move BODY for SECONDS at its velocity, across and then down, not moving either way into a wall."
  (let ((x (+ (body-x body) (* (body-vx body) seconds))))
    (unless (blocked-p room x (body-y body) (body-size body))
      (setf (body-x body) x)))
  (let ((y (+ (body-y body) (* (body-vy body) seconds))))
    (unless (blocked-p room (body-x body) y (body-size body))
      (setf (body-y body) y)))
  body)

(defun leaving (body)
  "Return the direction BODY is leaving the room in, if its centre is past an edge, or NIL."
  (let ((centre-x (+ (body-x body) (/ (body-size body) 2)))
        (centre-y (+ (body-y body) (/ (body-size body) 2))))
    (cond ((< centre-x 0) :west)
          ((>= centre-x (* *columns* *tile*)) :east)
          ((< centre-y 0) :north)
          ((>= centre-y (* *rows* *tile*)) :south))))
```

### In the REPL

```lisp
(ql:quickload '("closer-mop" "cl-isaac") :silent t)

(load "../engine/engine.lisp")

(load "../engine/script.lisp")

(load "rooms.lisp")

(load "physics.lisp")

(build-world (check-script (read-script "../engine/luna.game")))

(defparameter *layout* (lay-out (find-thing :workshop)))

(defparameter *body* (make-instance 'body :x 146 :y 98))

(defun walk (body seconds vx vy)
  "Walk BODY around *LAYOUT* at VX, VY for SECONDS, in steps of a sixtieth of a second, and return
where it ended up, and the direction it's leaving in, if any."
  (setf (body-vx body) vx
        (body-vy body) vy)
  (loop repeat (round seconds 1/60)
        do (step-body body *layout* 1/60))
  (list (float (body-x body)) (float (body-y body)) (leaving body)))

(walk *body* 1 80 0)

(walk *body* 3 80 0)

(walk *body* 2 0 80)

(walk *body* 1 -80 0)

(tile-at *layout* 150 (* 12 16))

(setf (body-x *body*) 146)

(walk *body* 1 0 80)
```

### What You Should See

```lisp
* (ql:quickload '("closer-mop" "cl-isaac") :silent t)
("closer-mop" "cl-isaac")

* (load "../engine/engine.lisp")
T

* (load "../engine/script.lisp")
T

* (load "rooms.lisp")
T

* (load "physics.lisp")
T

* (build-world (check-script (read-script "../engine/luna.game")))
"The Warrens of Luna"

* (defparameter *layout* (lay-out (find-thing :workshop)))
*LAYOUT*

* (defparameter *body* (make-instance 'body :x 146 :y 98))
*BODY*

* (defun walk (body seconds vx vy)
    "Walk BODY around *LAYOUT* at VX, VY for SECONDS, in steps of a sixtieth of a second, and return
where it ended up, and the direction it's leaving in, if any."
    (setf (body-vx body) vx
          (body-vy body) vy)
    (loop repeat (round seconds 1/60)
          do (step-body body *layout* 1/60))
    (list (float (body-x body)) (float (body-y body)) (leaving body)))
WALK

* (walk *body* 1 80 0)
(226.0 98.0 NIL)

* (walk *body* 3 80 0)
(292.66666 98.0 NIL)

* (walk *body* 2 0 80)
(292.66666 180.66667 NIL)

* (walk *body* 1 -80 0)
(212.66667 180.66667 NIL)

* (tile-at *layout* 150 (* 12 16))
:SOUTH

* (setf (body-x *body*) 146)
146

* (walk *body* 1 0 80)
(146.0 260.66666 :SOUTH)
```

A second's walk east at eighty pixels a second moved the body eighty pixels, and three more seconds took it as far as the east wall, where it stopped, since the workshop has no exit east.  Walking south took it down as far as the south wall, and walking west took it back along the wall.  The tile in the middle of the bottom row is `:south`, the workshop's only exit, and with the body moved over it, walking south took it through the opening, until its middle was past the edge, so it's leaving, south.  Nothing outside the room is a wall, so a body that's left would carry on walking forever; the game never lets it, since leaving takes the player to the next room.

The physics knows nothing about exits leading anywhere: it reports that the body is leaving, and the next exercise has the engine decide what that means.

<ul class="pager">
  <li class="previous"><a href="/book/2-25-09-placing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-25-11-engine/">Next &raquo;</a><li>
</ul>
