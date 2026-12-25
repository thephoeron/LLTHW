<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-25-00-2d-game/">Extra Credit: Write a 2D Game</a></li>
  <li class="active">Cross-Stitch: A Language of Sprites</li>
</ol>

## Exercise 2.25.5

# Cross-Stitch: A Language of Sprites


A *sprite* is a small picture that moves around the screen: the player, a character, an item on the floor.  Games usually load sprites from image files, drawn in a paint program; this one draws them as text, which is how the earliest home-computer games often wrote their graphics, in their source code, as rows of characters standing for pixels.  It needs no files, keeps the art next to the code that uses it, and a sprite can be read, and changed, in any text editor.

Cross-Stitch, the chapter's language, is `sprite`, a form that takes a *palette*, a list of characters and the colour each stands for, `:none` for a transparent pixel, and then the rows of the picture, as strings.  It's a macro, so the strings are turned into a sprite at macroexpansion time, once, when the code is compiled, and the running game only ever sees the finished sprite: a structure with its width, its height, and a vector of its pixels, each a list of red, green and blue, or `nil`.  The work is done by a function, `build-sprite`, which the next exercises use at run time too.

A sprite made at macroexpansion time is a *literal* in the compiled code, like a quoted list, and `compile-file` has to know how to write a structure into a fasl file to be loaded again later; `make-load-form` says how, and `make-load-form-saving-slots` gives the obvious answer, saving each slot.  Without it, a file using `sprite` would load fine as source and fail to compile.

Create `sprites.lisp`:

```lisp
;;;; sprites.lisp --- pixel art written as strings, built at macroexpansion time

(defstruct (sprite (:print-function (lambda (sprite stream depth)
                                      (declare (ignore depth))
                                      (format stream "#<SPRITE ~Dx~D>" (sprite-width sprite) (sprite-height sprite)))))
  "A small picture: its width and height, and a vector of its pixels, row by row, each a list
of red, green and blue, or NIL for a transparent pixel."
  width height pixels)

(defparameter *colours*
  '((:black 0 0 0) (:white 255 255 255) (:grey 128 128 128) (:dark-grey 64 64 64)
    (:red 200 40 40) (:green 40 160 60) (:blue 50 80 200) (:yellow 230 200 40)
    (:brown 120 80 40) (:skin 230 180 140) (:orange 230 130 30) (:cyan 60 200 220))
  "The colours sprites can use, by name.")

(defun build-sprite (palette rows)
  "Return a sprite drawn by ROWS, strings of characters each standing for the colour PALETTE gives
it."
  (make-sprite :width (length (first rows)) :height (length rows)
               :pixels (coerce (loop for row in rows
                                     append (loop for character across row
                                                  collect (let ((colour (second (assoc character palette))))
                                                            (and (not (eq colour :none))
                                                                 (rest (assoc colour *colours*))))))
                               'simple-vector)))

(defmacro sprite (palette &body rows)
  "Return a sprite drawn by ROWS, strings of characters each standing for the colour PALETTE gives
it, checked and built at macroexpansion time."
  (build-sprite palette rows))

(defun draw-sprite (screen sprite x y &optional (scale 1))
  "Draw SPRITE on SCREEN with its top left corner at X, Y, each pixel SCALE pixels square."
  (dotimes (row (sprite-height sprite))
    (dotimes (column (sprite-width sprite))
      (let ((colour (svref (sprite-pixels sprite) (+ (* row (sprite-width sprite)) column))))
        (when colour
          (destructuring-bind (red green blue) colour
            (fill-box screen (+ x (* column scale)) (+ y (* row scale)) scale scale red green blue)))))))

(defmethod make-load-form ((sprite sprite) &optional environment)
  (make-load-form-saving-slots sprite :environment environment))
```

### In the REPL

```lisp
(ql:quickload '("sdl2" "float-features") :silent t)

(load "screen.lisp")

(load "sprites.lisp")

(macroexpand-1 '(sprite ((#\. :none) (#\y :yellow)) ".y." "yyy" ".y."))

(defparameter *star* (sprite ((#\. :none) (#\y :yellow)) ".y." "yyy" ".y."))

(sprite-pixels *star*)

(with-sdl
  (with-screen (screen :title "Sprites")
    (clear-screen screen 30 30 35)
    (draw-sprite screen *star* 10 10)
    (draw-sprite screen *star* 100 50 8)
    (show screen)
    (sdl2:delay 2000)
    (list (pixel screen 10 10) (pixel screen 11 10) (pixel screen 100 50) (pixel screen 110 60))))
```

### What You Should See

```lisp
* (ql:quickload '("sdl2" "float-features") :silent t)
("sdl2" "float-features")

* (load "screen.lisp")
T

* (load "sprites.lisp")
T

* (macroexpand-1 '(sprite ((#\. :none) (#\y :yellow)) ".y." "yyy" ".y."))
#<SPRITE 3x3>
T

* (defparameter *star* (sprite ((#\. :none) (#\y :yellow)) ".y." "yyy" ".y."))
*STAR*

* (sprite-pixels *star*)
#(NIL (230 200 40) NIL (230 200 40) (230 200 40) (230 200 40) NIL (230 200 40)
  NIL)

* (with-sdl
    (with-screen (screen :title "Sprites")
      (clear-screen screen 30 30 35)
      (draw-sprite screen *star* 10 10)
      (draw-sprite screen *star* 100 50 8)
      (show screen)
      (sdl2:delay 2000)
      (list (pixel screen 10 10) (pixel screen 11 10) (pixel screen 100 50) (pixel screen 110 60))))
((30 30 35) (230 200 40) (30 30 35) (230 200 40))
```

The expansion of `sprite` is the sprite itself, already built, which the REPL printed with its print function.  Its pixels are nine entries, row by row, the transparent corners `nil` and the cross yellow.

On your computer, a window showed two stars, a tiny one in the corner and one eight times the size.  The pixels read back agree: the tiny star's corner is transparent, so it shows the background, and its next pixel is yellow; the big star's top-left corner is background, and a point inside its middle row is yellow.  Each pixel of the big star was drawn as an eight-pixel box, which is the simplest way to scale pixel art, and keeps its edges sharp.

<ul class="pager">
  <li class="previous"><a href="/book/2-25-04-frames/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-25-06-checking/">Next &raquo;</a><li>
</ul>
