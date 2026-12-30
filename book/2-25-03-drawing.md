<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-25-00-2d-game/">Extra Credit: Write a 2D Game</a></li>
  <li class="active">Drawing</li>
</ol>

## Exercise 2.25.3

# Drawing


A renderer draws with a colour that's set first, and then used by every drawing command until it's set again: `sdl2:set-render-draw-color` takes red, green, blue and alpha, each from 0 to 255, and `sdl2:render-clear`, `sdl2:render-fill-rect` and `sdl2:render-draw-line` draw with it.  The functions here take the colour as arguments instead, so that each call says what it draws, which is easier to read and costs a call to set the colour each time.

A rectangle, for SDL, is a C structure of four integers.  `sdl2:with-rects` makes one for the length of its body and frees it afterwards, which is what to use for a rectangle made just to be drawn; `sdl2:make-rect` makes one that lasts until the garbage collector notices it, which Exercise 2.25.4 comes back to.

`pixel` reads a pixel back from the surface, by reading its 32 bits straight out of the surface's memory with CFFI's `mem-aref`, and taking the colours apart with `ldb`, as Chapter 1.25 did with octets.  A software renderer may hold drawing back until it's told the frame is finished, so `pixel` calls `sdl2:render-present` first.  `show` finishes a frame, and copies it to the window, if there is one, through a *texture*, an image the window's renderer can draw, made from the surface and destroyed as soon as it's been drawn.

Add to the end of `screen.lisp`:

```lisp
(defun clear-screen (screen red green blue)
  "Fill all of SCREEN with the colour RED, GREEN, BLUE."
  (sdl2:set-render-draw-color (screen-renderer screen) red green blue 255)
  (sdl2:render-clear (screen-renderer screen)))


(defun fill-box (screen x y width height red green blue)
  "Fill the box at X, Y of WIDTH by HEIGHT pixels on SCREEN with the colour RED, GREEN, BLUE."
  (sdl2:set-render-draw-color (screen-renderer screen) red green blue 255)
  (sdl2:with-rects ((box x y width height))
    (sdl2:render-fill-rect (screen-renderer screen) box)))


(defun draw-line (screen x1 y1 x2 y2 red green blue)
  "Draw a line on SCREEN from X1, Y1 to X2, Y2 in the colour RED, GREEN, BLUE."
  (sdl2:set-render-draw-color (screen-renderer screen) red green blue 255)
  (sdl2:render-draw-line (screen-renderer screen) x1 y1 x2 y2))


(defun pixel (screen x y)
  "Return the colour of the pixel at X, Y on SCREEN as a list of red, green and blue."
  (sdl2:render-present (screen-renderer screen))
  (let* ((surface (screen-surface screen))
         (value (cffi:mem-aref (sdl2:surface-pixels surface) :uint32
                               (+ (* y (/ (sdl2:surface-pitch surface) 4)) x))))
    (list (ldb (byte 8 16) value) (ldb (byte 8 8) value) (ldb (byte 8 0) value))))


(defun show (screen)
  "Finish the frame on SCREEN, and copy it to SCREEN's window, if it has one."
  (sdl2:render-present (screen-renderer screen))
  (when (screen-window screen)
    (let* ((renderer (screen-window-renderer screen))
           (texture (sdl2:create-texture-from-surface renderer (screen-surface screen))))
      (unwind-protect (progn (sdl2:render-copy renderer texture)
                             (sdl2:render-present renderer))
        (sdl2:destroy-texture texture)))))
```

### In the REPL

```lisp
(ql:quickload '("sdl2" "float-features") :silent t)

(load "screen.lisp")

(with-sdl
  (with-screen (screen :title "Drawing")
    (clear-screen screen 30 30 35)
    (fill-box screen 40 40 100 60 200 40 40)
    (draw-line screen 0 200 319 200 230 200 40)
    (show screen)
    (sdl2:delay 2000)
    (list (pixel screen 0 0) (pixel screen 50 50) (pixel screen 160 200) (pixel screen 319 239))))
```

### What You Should See

```lisp
* (ql:quickload '("sdl2" "float-features") :silent t)
("sdl2" "float-features")

* (load "screen.lisp")
T

* (with-sdl
    (with-screen (screen :title "Drawing")
      (clear-screen screen 30 30 35)
      (fill-box screen 40 40 100 60 200 40 40)
      (draw-line screen 0 200 319 200 230 200 40)
      (show screen)
      (sdl2:delay 2000)
      (list (pixel screen 0 0) (pixel screen 50 50) (pixel screen 160 200) (pixel screen 319 239))))
((30 30 35) (200 40 40) (230 200 40) (30 30 35))
```

On your computer, a window showed a dark background, a red box and a yellow line across it, near the bottom, for two seconds, and then closed.  The pixels read back say the same: the corner is the background, the point inside the box is red, a point in the middle of the line is yellow, and the bottom-right corner is background again, below the line.

Every picture in the rest of the chapter is made of these three operations, clearing, filling boxes and copying, and every check of a picture is a call to `pixel`.

<ul class="pager">
  <li class="previous"><a href="/book/2-25-02-screen/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-25-04-frames/">Next &raquo;</a><li>
</ul>
