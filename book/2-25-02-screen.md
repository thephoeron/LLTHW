<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-25-00-2d-game/">Extra Credit: Write a 2D Game</a></li>
  <li class="active">The Screen</li>
</ol>

## Exercise 2.25.2

# The Screen


SDL has two ways to draw.  A *surface* is a block of pixels in ordinary memory, which your program can read and write directly, and which any computer can draw on, with or without a display.  A *renderer* draws, with commands for filling boxes, drawing lines and copying images, either on a surface, in software, or on a window, usually with the graphics card's help.  A game that only drew in software on a surface couldn't be seen, and a game that only drew on a window couldn't be checked without one.

So the screen here is both.  Every frame is drawn on a surface of 320 by 240 pixels, by a software renderer, which is the same on every computer and can be read back pixel by pixel; then, if there's a window, the frame is copied to it, scaled up twice each way so it's big enough to see.  The surface is made with *masks* that say where each colour goes in a pixel's 32 bits, red in the third octet, green in the second and blue in the first, so the program can read pixels without asking SDL how they're laid out.

A window, a renderer and a surface are C objects, in memory Lisp's garbage collector doesn't manage, so the screen has to be closed explicitly, and `with-screen` closes it on the way out, by `unwind-protect`, whether the body finishes or fails.

Add to the end of `screen.lisp`:

```lisp
(defparameter *width* 320
  "The width of the screen, in pixels.")

(defparameter *height* 240
  "The height of the screen, in pixels.")


(defparameter *scale* 2
  "How many window pixels each screen pixel takes, each way.")


(defclass screen ()
  ((surface :initarg :surface :reader screen-surface
            :documentation "The SDL surface every frame is drawn on.")
   (renderer :initarg :renderer :reader screen-renderer
             :documentation "A software renderer that draws on the surface.")
   (window :initarg :window :initform nil :reader screen-window
           :documentation "The window the frames are shown in, or NIL to draw without one.")
   (window-renderer :initarg :window-renderer :initform nil :reader screen-window-renderer
                    :documentation "The renderer that copies frames to the window, or NIL."))
  (:documentation "A surface of *WIDTH* by *HEIGHT* pixels to draw frames on, and maybe a window to show them in."))


(defun open-screen (&key (title "Lisp") (window t))
  "Return a new screen, with a window titled TITLE if WINDOW is true."
  (let* ((surface (sdl2:create-rgb-surface *width* *height* 32
                                           :r-mask #xff0000 :g-mask #x00ff00 :b-mask #x0000ff :a-mask 0))
         (renderer (sdl2:create-software-renderer surface)))
    (if window
        (let ((window (sdl2:create-window :title title :w (* *width* *scale*) :h (* *height* *scale*)
                                          :flags '(:shown))))
          (make-instance 'screen :surface surface :renderer renderer :window window
                                 :window-renderer (sdl2:create-renderer window -1 '(:software))))
        (make-instance 'screen :surface surface :renderer renderer))))


(defun close-screen (screen)
  "Free the foreign memory SCREEN uses, and close its window."
  (when (screen-window screen)
    (sdl2:destroy-renderer (screen-window-renderer screen))
    (sdl2:destroy-window (screen-window screen)))
  (sdl2:destroy-renderer (screen-renderer screen))
  (sdl2:free-surface (screen-surface screen)))


(defmacro with-screen ((screen &rest options) &body body)
  "Evaluate BODY with SCREEN bound to a new screen made with OPTIONS, closing it afterwards."
  `(let ((,screen (open-screen ,@options)))
     (unwind-protect (progn ,@body)
       (close-screen ,screen))))
```

### In the REPL

```lisp
(ql:quickload '("sdl2" "float-features") :silent t)

(load "screen.lisp")

(with-sdl
  (with-screen (screen :title "The Warrens of Luna")
    (list (sdl2:surface-width (screen-surface screen))
          (sdl2:surface-height (screen-surface screen))
          (multiple-value-list (sdl2:get-window-size (screen-window screen)))
          (sdl2:get-window-title (screen-window screen)))))

(with-sdl
  (with-screen (screen :window nil)
    (list (screen-window screen) (sdl2:surface-pitch (screen-surface screen)))))
```

### What You Should See

```lisp
* (ql:quickload '("sdl2" "float-features") :silent t)
("sdl2" "float-features")

* (load "screen.lisp")
T

* (with-sdl
    (with-screen (screen :title "The Warrens of Luna")
      (list (sdl2:surface-width (screen-surface screen))
            (sdl2:surface-height (screen-surface screen))
            (multiple-value-list (sdl2:get-window-size (screen-window screen)))
            (sdl2:get-window-title (screen-window screen)))))
(320 240 (640 480) "The Warrens of Luna")

* (with-sdl
    (with-screen (screen :window nil)
      (list (screen-window screen) (sdl2:surface-pitch (screen-surface screen)))))
(NIL 1280)
```

The surface is 320 by 240, and the window twice that each way, titled as asked; on your computer, a black window flashed up and closed, since nothing was drawn and nothing kept it open.  The second screen had no window at all, which is how the transcripts in the rest of the chapter check what's drawn, and its surface's *pitch*, the number of octets in each row of pixels, is four for each of its 320 pixels.

Closing the screen in the wrong order would have freed the surface while the renderer still pointed at it, and SDL, being C, would have done whatever that memory happened to make it do.  `close-screen` destroys each thing before what it depends on, which is the kind of care Lisp's garbage collector usually takes for you, and which a C library leaves to you.

<ul class="pager">
  <li class="previous"><a href="/book/2-25-01-graphics/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-25-03-drawing/">Next &raquo;</a><li>
</ul>
