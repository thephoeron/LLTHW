<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-25-00-2d-game/">Extra Credit: Write a 2D Game</a></li>
  <li class="active">Screenshots</li>
</ol>

## Extra Credit Exercise 2.25.20

# Screenshots


A transcript can only show numbers, and a game is pictures.  A *screenshot*, a frame saved as an image file, lets you look at what the game drew without running it, keep it with a bug report, or compare it with yesterday's.  SDL can save a surface as a BMP file in C, and doing it in Lisp instead is a few dozen lines, and the octets of Chapter 1.25 again: a BMP file is a 54-octet header of little-endian numbers, the file's size, where the pixels start, the image's width and height, and the number of bits per pixel, followed by the pixels, three octets each, in blue, green, red order, and rows from the bottom of the image up.

`little-endian`, from `sound.lisp`, writes the header's numbers, as it wrote the WAV file's.  Each row of a BMP file must be a whole number of four-octet words long, and 320 pixels of three octets each is 960 octets, which already is, so this screen needs no padding.

Create `screenshot.lisp`:

```lisp
;;;; screenshot.lisp --- saving a frame as a BMP file

(defun screen-octets (screen)
  "Return the pixels of SCREEN as BMP pixel data: three octets each, blue, green and red, with the
rows from the bottom up."
  (let ((octets (make-array (* *width* *height* 3) :element-type '(unsigned-byte 8)))
        (index 0))
    (loop for y from (1- *height*) downto 0
          do (dotimes (x *width*)
               (destructuring-bind (red green blue) (pixel screen x y)
                 (setf (aref octets index) blue
                       (aref octets (+ index 1)) green
                       (aref octets (+ index 2)) red)
                 (incf index 3))))
    octets))

(defun save-screenshot (screen path)
  "Save the frame on SCREEN as a 24-bit BMP file at PATH, and return PATH."
  (let* ((pixels (screen-octets screen))
         (header (append (map 'list #'char-code "BM") (little-endian (+ 54 (length pixels)) 4)
                         (little-endian 0 4) (little-endian 54 4)
                         (little-endian 40 4) (little-endian *width* 4) (little-endian *height* 4)
                         (little-endian 1 2) (little-endian 24 2) (little-endian 0 4)
                         (little-endian (length pixels) 4) (little-endian 2835 4) (little-endian 2835 4)
                         (little-endian 0 4) (little-endian 0 4))))
    (with-open-file (out path :direction :output :element-type '(unsigned-byte 8) :if-exists :supersede)
      (write-sequence (coerce header '(vector (unsigned-byte 8))) out)
      (write-sequence pixels out))
    path))
```

### In the REPL

```lisp
(ql:quickload '("sdl2" "sdl2-ttf" "float-features" "closer-mop" "cl-isaac") :silent t)

(float-features:with-float-traps-masked t
  (ql:quickload "sdl2-mixer" :silent t))

(load "../engine/engine.lisp")

(load "../engine/script.lisp")

(dolist (file '("screen" "sprites" "skin" "rooms" "physics" "game" "art" "text" "sound" "screenshot"))
  (load (format nil "~A.lisp" file)))

(with-sdl
  (open-font)
  (with-screen (screen :window nil)
    (let ((game (start-game screen "../engine/luna.game")))
      (run-frames game '((90 :north) (90 (:toward :terminal)) (1 :interact) (30 :wait)))
      (save-screenshot screen "workshop.bmp"))))

(with-open-file (in "workshop.bmp" :element-type '(unsigned-byte 8))
  (let ((header (make-array 54 :element-type '(unsigned-byte 8))))
    (read-sequence header in)
    (list (file-length in) (map 'string #'code-char (subseq header 0 2)) (subseq header 18 26))))
```

### What You Should See

```lisp
* (ql:quickload '("sdl2" "sdl2-ttf" "float-features" "closer-mop" "cl-isaac") :silent t)
("sdl2" "sdl2-ttf" "float-features" "closer-mop" "cl-isaac")

* (float-features:with-float-traps-masked t
    (ql:quickload "sdl2-mixer" :silent t))
("sdl2-mixer")

* (load "../engine/engine.lisp")
T

* (load "../engine/script.lisp")
T

* (dolist (file '("screen" "sprites" "skin" "rooms" "physics" "game" "art" "text" "sound" "screenshot"))
    (load (format nil "~A.lisp" file)))
NIL

* (with-sdl
    (open-font)
    (with-screen (screen :window nil)
      (let ((game (start-game screen "../engine/luna.game")))
        (run-frames game '((90 :north) (90 (:toward :terminal)) (1 :interact) (30 :wait)))
        (save-screenshot screen "workshop.bmp"))))
"workshop.bmp"

* (with-open-file (in "workshop.bmp" :element-type '(unsigned-byte 8))
    (let ((header (make-array 54 :element-type '(unsigned-byte 8))))
      (read-sequence header in)
      (list (file-length in) (map 'string #'code-char (subseq header 0 2)) (subseq header 18 26))))
(230454 "BM" #(64 1 0 0 240 0 0 0))
```

The screenshot was saved without a window at all, which is what makes it useful for checking a game on a computer with no display, and reading the file's header back shows a file of 54 octets of header and 230,400 of pixels, the letters `BM` that every BMP file starts with, and the width, 320, and height, 240, as four little-endian octets each.  Open `workshop.bmp` in any image viewer, and you'll see the workshop, the terminal, the pass card, the player beside the terminal, and the terminal's message along the bottom.

Saving a screenshot at a known point in a walkthrough, and comparing it with the one saved the last time, octet for octet, is how games test their drawing; when they differ, the two images, side by side, show what changed.

<ul class="pager">
  <li class="previous"><a href="/book/2-25-19-worlds/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-26-00-tree-shaker/">Next &raquo;</a><li>
</ul>
