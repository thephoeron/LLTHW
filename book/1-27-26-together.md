<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Putting Them Together</li>
</ol>

## Exercise 1.27.26

# Putting Them Together

To finish this chapter, we will be drawing a solid object in perspective, using vectors to describe it, matrices to turn it, and `project` to put it on the screen.  The result will be a *wireframe*, a picture with a line for each edge, and we will be saving it as an image with the BMP encoder from Exercise 1.25.15.

Copy `octets.lisp` and `picture.lisp` from your folder for Chapter 1.25 into your `math` folder.

### In the File

Create `wireframe.lisp`:

```lisp
(defparameter *cube*
  (loop for x in '(-1 1)
        append (loop for y in '(-1 1)
                     append (loop for z in '(-1 1)
                                  collect (vector x y z))))
  "The eight corners of a cube.")

(defun edges (corners)
  "Return a list of the pairs of CORNERS that are two steps apart."
  (loop for (a . others) on corners
        append (loop for b in others
                     when (= (dot (v- a b) (v- a b)) 4)
                       collect (list a b))))

(defun place (corner angle)
  "Turn CORNER by ANGLE, tilt it, and move it in front of the viewer."
  (v+ #(0 0 5)
      (transform (matrix-multiply (rotation-x -0.5d0) (rotation-y angle))
                 corner)))

(defun screen-position (point size)
  "Return the column and row for POINT in a picture of SIZE by SIZE."
  (flet ((dots (distance)
           (round (* (1- size) (+ 1/2 distance)))))
    (let ((position (project point)))
      (vector (dots (aref position 0))
              (dots (- (aref position 1)))))))

(defun draw-line (picture from to)
  "Draw a line of # characters in PICTURE between two positions."
  (let* ((line (v- to from))
         (steps (max 1 (abs (aref line 0)) (abs (aref line 1)))))
    (loop for i from 0 to steps
          for position = (v+ from (scale (/ i steps) line))
          do (setf (aref picture
                         (round (aref position 1))
                         (round (aref position 0)))
                   #\#))))

(defun picture-rows (picture)
  "Return the rows of PICTURE, a matrix of characters, as strings."
  (destructuring-bind (rows columns) (array-dimensions picture)
    (loop for i below rows
          collect (coerce (loop for j below columns
                                collect (aref picture i j))
                          'string))))

(defun draw-cube (angle size)
  "Return a picture of a cube turned by ANGLE, as a list of SIZE strings."
  (let ((picture (make-array (list size size) :initial-element #\Space)))
    (loop for (a b) in (edges *cube*)
          do (draw-line picture
                        (screen-position (place a angle) size)
                        (screen-position (place b angle) size)))
    (picture-rows picture)))
```

Create `tests.lisp`:

```lisp
(5am:def-suite wireframe)

(5am:in-suite wireframe)

(5am:test cube-has-twelve-edges
  (5am:is (= 12 (length (edges *cube*)))))

(5am:test placing-keeps-distances
  (loop for (a b) in (edges *cube*)
        do (5am:is (close-to-p 2 (distance (place a 1d0) (place b 1d0))))))

(5am:test middle-of-screen
  (5am:is (equalp #(50 50) (screen-position #(0 0 5) 101))))

(5am:test lines-reach-both-ends
  (let ((picture (make-array '(3 3) :initial-element #\Space)))
    (draw-line picture #(0 0) #(2 2))
    (5am:is (equal '("#  " " # " "  #")
                   (picture-rows picture)))))

(5am:test cube-fits-at-every-angle
  (loop for degrees from 0 below 360 by 5
        do (5am:finishes (draw-cube (radians degrees) 60))))
```

### In the REPL

```lisp
(ql:quickload "fiveam" :silent t)

(dolist (name '("geometry" "vectors" "matrices" "perspective"
                "wireframe" "octets" "picture" "tests"))
  (load (format nil "~A.lisp" name)))

(5am:run! 'wireframe)

(length (edges *cube*))

(place (first *cube*) 0)

(format t "~{~A~%~}" (draw-cube 0.4d0 48))

(defparameter *colours* '((#\Space . #x101030) (#\# . #x40FF80)))

(octets:save-octets (picture:encode-picture (draw-cube 0.4d0 240) *colours*
                                            :scale 2)
                    "cube.bmp")
```

### What You Should See

```lisp
* (ql:quickload "fiveam" :silent t)
("fiveam")

* (dolist (name '("geometry" "vectors" "matrices" "perspective"
                  "wireframe" "octets" "picture" "tests"))
    (load (format nil "~A.lisp" name)))
NIL

* (5am:run! 'wireframe)

Running test suite WIREFRAME
 Running test CUBE-HAS-TWELVE-EDGES .
 Running test PLACING-KEEPS-DISTANCES ............
 Running test MIDDLE-OF-SCREEN .
 Running test LINES-REACH-BOTH-ENDS .
 Running test CUBE-FITS-AT-EVERY-ANGLE ........................................................................
 Did 87 checks.
    Pass: 87 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
NIL
NIL

* (length (edges *cube*))
12

* (place (first *cube*) 0)
#(-1.0 -1.3570081004945758d0 4.60184297671383d0)

* (format t "~{~A~%~}" (draw-cube 0.4d0 48))











                  ######
                ## #    ########
              ##   #            #####
            ##     #               ##
          ##       #               ##
        ###        #              # #
        #  ######  #             # #
        #        ######         #  #
        #           #  ######   #  #
         #          #        ###   #
         #          #          #   #
         #          #          #   #
         #          #          #   #
         #          #          #   #
          #         ###       #   #
          #        #   #####  #   #
          #       #         ####  #
          #      #            # ###
          #     #             #   #
          #    #              #  #
          #   #               #  #
           # #                # #
           ##                 # #
           ##                 # #
             ###              ##
                ###          # #
                   ###       ##
                      ###    ##
                         ### #
                            ##







NIL

* (defparameter *colours* '((#\Space . #x101030) (#\# . #x40FF80)))
*COLOURS*

* (octets:save-octets (picture:encode-picture (draw-cube 0.4d0 240) *colours*
                                              :scale 2)
                      "cube.bmp")
691254
```

Open `cube.bmp`, and you will see the same cube at a much higher resolution, in green on dark blue.  In the REPL, it looks taller than it is, because most fonts have characters that are taller than they are wide.  With a smooth line for each edge, and a dot for each corner, it looks like this:

<picture>![A cube in perspective, with twelve blue edges and eight orange corners](/static/img/1-27-26-cube.svg)</picture>

Each corner goes through the same steps.  `place` turns it around the *y* axis, tilts it around the *x* axis, and moves it away from you, with the two rotations combined in a single matrix.  `screen-position` projects it onto the screen, and converts the result to a column and a row, turning it upside-down along the way, because the rows of a picture are counted from the top.  `draw-line` then goes from one corner to the next in steps small enough that there are no gaps.

None of the functions knows what a cube is, except for the list of corners at the beginning.  To draw something else, you only need a different list, along with a list of its edges, whether you type them in yourself or generate them with a function.

The tests don't look at the picture at all, since it's difficult to say in advance what every dot in it is supposed to be.  They check what you can be certain of: a cube has twelve edges, turning it doesn't change its size, and it stays within the picture at every angle.

There are plenty of ways to take this further.  By drawing the cube at a series of angles, you can save the frames of an animation.  You could use the cross product from Exercise 1.27.15 to find out which sides are facing away from you, and leave them out.  In Chapter 3.24, we will be starting from the same place, to build a complete 3D game.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-25-simplifying/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-27-dual-numbers/">Next &raquo;</a><li>
</ul>
