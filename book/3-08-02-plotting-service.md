<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-08-00-graphics/">Graphics Rendering</a></li>
  <li class="active">A Web-Based Data Plotting Service</li>
</ol>

## Project 3.8.2

# A Web-Based Data Plotting Service

<!-- Every transcript below was replayed on 2026-12-31 with SBCL 2.7.0 and the 2026-12-26 Quicklisp dist, on Ubuntu 24.04 with Cairo 1.18.0 and the DejaVu fonts, as an ordinary user, each stage against a snapshot of the project as it stands at the end of that stage; Stage 1 with an empty ASDF cache, and the rest with the cache that the stage before them left, as yours will be.  The images are the ones that the replays drew.  The font directories for macOS and Windows, and the Cairo backend's fonts there, are TODO(verify).  Object addresses, times, and the dots that Quicklisp prints while it loads, will be different on your computer. -->

In *Job: A Comedy of Justice*, Alexander Hergensheimer is shifted from one world to the next, again and again: the ship he's on, the money in his pocket, even the history of his country change around him, and the one thing that stays the same, in every world, is Margrethe.  The charting library that you'll write in this Project is named after her, since that's its job too: a chart, drawn the same way whichever world it lands in, a PNG file from Vecto, a PDF from Cairo, or an SVG file written directly.

You'll start below the libraries, with a rasterizer of your own, to see what turning shapes into pixels involves; then draw with Vecto, and with Cairo, and work with bitmaps through opticl.  With those in hand, you'll build Margrethe in two layers: one that turns data into a description of a chart, with nice scales and ticks, and another that draws that description through one protocol, on any of three backends.  Then you'll put it behind HTTP, on Clack and Lack, as Chapter 3.1 did, and finish by testing what it draws, against images that you've checked by eye.

### Requirements

* A small rasterizer of your own, which fills paths with anti-aliasing and writes PNG files, to compare with the libraries
* A charting library: scales, axes with nice tick marks, labels in a TrueType font, and line, bar and scatter charts
* One drawing protocol, with backends for Vecto (PNG), Cairo (PNG, PDF and SVG) and cl-svg (SVG), so that every chart reaches every format
* Bitmaps read, resized and written with opticl
* A service on Clack and Lack that takes data as JSON or CSV over HTTP, and sends back a chart in the format that the client asks for
* Tests that compare rendered charts with reference images, within a tolerance

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp.
* Open source: **Vecto** (BSD), with **cl-vectors** (MIT), **zpng** (BSD) and **zpb-ttf** (BSD); **cl-cairo2** (Boost 1.0), with **Cairo** (LGPL 2.1 or MPL 1.1) installed, as Ubuntu's `libcairo2` and most Linux desktops have it; **cl-svg** (MIT); **opticl** (BSD); **Clack**, **Lack** (MIT) and **Hunchentoot** (BSD), with **com.inuoe.jzon** (MIT) and **flexi-streams** (BSD), as in Chapter 3.1; and **FiveAM** (BSD).  A TrueType font: Margrethe uses DejaVu Sans, which comes with most Linux systems, as Debian's and Ubuntu's `fonts-dejavu-core`.
* On the command line: **curl**, and **xmllint**, from libxml2, to check SVG files.

Every Lisp library is in Quicklisp.  You'll keep the project in `~/quicklisp/local-projects/margrethe/`, and its pictures in an `out` folder inside it.

### Building It

#### Stage 1: A Rasterizer of Your Own

Vector graphics describe shapes: a path of lines and curves, filled or stroked.  A PNG file, or a screen, is a grid of pixels, so something has to decide which pixels each shape covers, and by how much; that's *rasterizing*, and every library in this chapter does it, in C or in Lisp.  It's worth writing one, if only once, to know what they're doing.

The idea is old and simple.  Go down the image a row at a time, along a horizontal *scanline*, and find every place where the line crosses an edge of the shape.  Between the crossings, the line is either inside or outside the shape, and a *winding rule* says which: walking along the line from the left, add one for every edge that goes down, and take one away for every edge that goes up; by the *non-zero* rule, the line is inside wherever the count isn't zero, and by the *even-odd* rule, wherever it's odd.  The two only disagree where a shape overlaps itself, as a pentagram drawn in one stroke does, in the middle.

A pixel that an edge passes through is partly inside and partly out, and painting it fully or not at all leaves jagged edges.  *Anti-aliasing* paints it as much as the shape covers it.  Margrethe's rasterizer measures that coverage exactly along each row, and samples it at several heights within the row, four by default, and then blends the shape's colour over what's there, with Thomas Porter and Tom Duff's *over* operator.  zpng keeps the pixels, and writes them as PNG.

##### In the File

Make a folder called `margrethe` in `~/quicklisp/local-projects/`, with folders called `src` and `tests` inside it, and create `margrethe.asd`:

```lisp
;;;; margrethe.asd

(asdf:defsystem "margrethe"
  :description "Charts from data, drawn the same way in every format."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("zpng" "opticl")
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "raster"))))
  :in-order-to ((test-op (test-op "margrethe/tests"))))

(asdf:defsystem "margrethe/tests"
  :description "Tests for Margrethe."
  :depends-on ("margrethe" "fiveam")
  :serial t
  :components ((:module "tests"
                :components ((:file "package")
                             (:file "raster"))))
  :perform (test-op (operation component)
             (declare (ignore operation component))
             (unless (uiop:symbol-call :fiveam :run!
                                       (uiop:find-symbol* :margrethe :margrethe/tests))
               (error "Margrethe's tests failed."))))
```

Create `src/package.lisp`:

```lisp
;;;; src/package.lisp

(defpackage #:margrethe
  (:use #:cl)
  (:export
   ;; The rasterizer
   #:raster
   #:make-raster
   #:raster-width
   #:raster-height
   #:save-raster
   #:read-raster
   #:fill-polygon
   #:star-points
   #:pentagram-points
   #:difference))
```

Create `src/raster.lisp`.  `edges` turns the polygon into its edges, each from its top to its bottom, with the direction it went in; `crossings` finds where a scanline crosses them; `spans` applies the winding rule; and `add-span` adds each span's coverage to the pixels of the row.  `read-raster` reads a PNG file back with opticl, so that a raster can be compared with an image drawn by another library.

```lisp
;;;; src/raster.lisp
;;;;
;;;; A small rasterizer: polygons filled a scanline at a time, with the
;;;; non-zero or even-odd rule, anti-aliased by how much of each pixel
;;;; they cover, and blended over an image that zpng can write as PNG.

(in-package #:margrethe)

(defclass raster ()
  ((png :initarg :png :reader raster-png))
  (:documentation "An image of WIDTH by HEIGHT pixels, each four octets of red, green, blue and alpha, kept in a zpng image so that it can be written as PNG."))

(defun make-raster (width height &key (background '(1 1 1 1)))
  "Return a raster of WIDTH by HEIGHT pixels, filled with BACKGROUND, a list of red, green, blue and alpha from 0 to 1."
  (let* ((png (make-instance 'zpng:png :width width :height height
                                       :color-type :truecolor-alpha))
         (data (zpng:data-array png)))
    (dotimes (y height)
      (dotimes (x width)
        (loop for channel from 0 below 4
              for value in background
              do (setf (aref data y x channel) (round (* 255 value))))))
    (make-instance 'raster :png png)))

(defun raster-width (raster)
  "Return the width of RASTER, in pixels."
  (zpng:width (raster-png raster)))

(defun raster-height (raster)
  "Return the height of RASTER, in pixels."
  (zpng:height (raster-png raster)))

(defun save-raster (raster path)
  "Write RASTER to PATH as a PNG file, and return PATH."
  (zpng:write-png (raster-png raster) path)
  path)

(defun blend-pixel (raster x y color coverage)
  "Paint COLOR, a list of red, green, blue and alpha from 0 to 1, over the pixel at X and Y in RASTER, as much as COVERAGE, from 0 to 1, says, with Porter and Duff's over operator."
  (let ((data (zpng:data-array (raster-png raster)))
        (alpha (* coverage (fourth color))))
    (when (plusp alpha)
      (let* ((old-alpha (/ (aref data y x 3) 255))
             (new-alpha (+ alpha (* old-alpha (- 1 alpha)))))
        (loop for channel from 0 below 3
              for value in color
              do (let ((old (/ (aref data y x channel) 255)))
                   (setf (aref data y x channel)
                         (round (* 255 (/ (+ (* value alpha) (* old old-alpha (- 1 alpha)))
                                          new-alpha))))))
        (setf (aref data y x 3) (round (* 255 new-alpha)))))))

(defun edges (points)
  "Return the edges of the closed polygon through POINTS, a list of (X . Y), as a list of (X0 Y0 X1 Y1 DIRECTION), leaving out the horizontal ones, with Y0 above Y1 and DIRECTION 1 for an edge that goes down and -1 for one that goes up."
  (loop for (start . rest) on points
        for end = (if rest (first rest) (first points))
        for (x0 . y0) = start
        for (x1 . y1) = end
        unless (= y0 y1)
          collect (if (< y0 y1)
                      (list x0 y0 x1 y1 1)
                      (list x1 y1 x0 y0 -1))))

(defun crossings (edges y)
  "Return the places where EDGES cross the horizontal line at Y, as a list of (X . DIRECTION), from left to right."
  (sort (loop for (x0 y0 x1 y1 direction) in edges
              when (and (<= y0 y) (< y y1))
                collect (cons (+ x0 (* (- y y0) (/ (- x1 x0) (- y1 y0)))) direction))
        #'< :key #'car))

(defun spans (crossings rule)
  "Return the spans, as a list of (START . END), that are inside the shape along a line with CROSSINGS, by RULE, :NONZERO or :EVENODD."
  (loop with winding = 0
        for ((x . direction) next) on crossings
        do (incf winding direction)
        when (and next
                  (if (eq rule :nonzero)
                      (/= winding 0)
                      (oddp winding)))
          collect (cons x (car next))))

(defun add-span (coverage start end weight)
  "Add WEIGHT to each pixel in COVERAGE, a vector for one row, for the part of it that the span from START to END covers."
  (let ((start (max start 0))
        (end (min end (length coverage))))
    (loop for x from (floor start) below (ceiling end)
          do (incf (aref coverage x)
                   (* weight (- (min end (1+ x)) (max start x)))))))

(defun fill-polygon (raster points color &key (rule :nonzero) (samples 4))
  "Fill the polygon through POINTS, a list of (X . Y) with Y downwards, in RASTER with COLOR.  Each row of pixels is sampled at SAMPLES heights, and each sample covers its pixels exactly along the row, so the edges are anti-aliased."
  (let ((edges (edges points))
        (width (raster-width raster))
        (height (raster-height raster)))
    (when edges
      (let ((top (max 0 (floor (reduce #'min edges :key #'second))))
            (bottom (min height (ceiling (reduce #'max edges :key #'fourth)))))
        (loop for y from top below bottom
              do (let ((coverage (make-array width :initial-element 0)))
                   (dotimes (sample samples)
                     (let ((line (+ y (/ (+ sample 1/2) samples))))
                       (loop for (start . end) in (spans (crossings edges line) rule)
                             do (add-span coverage start end (/ 1 samples)))))
                   (dotimes (x width)
                     (let ((amount (min 1 (aref coverage x))))
                       (when (plusp amount)
                         (blend-pixel raster x y color amount))))))))
    raster))

(defun star-points (cx cy outer inner &key (points 5))
  "Return the corners of a star centred on CX and CY, with POINTS points, reaching OUTER from the centre at its points and INNER between them, starting at the top."
  (loop for i from 0 below (* 2 points)
        for angle = (- (* i (/ pi points)) (/ pi 2))
        for radius = (if (evenp i) outer inner)
        collect (cons (+ cx (* radius (cos angle)))
                      (+ cy (* radius (sin angle))))))

(defun pentagram-points (cx cy radius)
  "Return the five points of a pentagram centred on CX and CY, in the order that draws it in one stroke, crossing itself."
  (loop for i from 0 below 5
        for angle = (- (* i 4 (/ pi 5)) (/ pi 2))
        collect (cons (+ cx (* radius (cos angle)))
                      (+ cy (* radius (sin angle))))))

(defun difference (raster-a raster-b)
  "Return the mean and the largest difference between the channels of the pixels of RASTER-A and RASTER-B, which must be the same size, from 0 to 255."
  (let ((a (zpng:data-array (raster-png raster-a)))
        (b (zpng:data-array (raster-png raster-b)))
        (total 0)
        (largest 0))
    (dotimes (i (array-total-size a))
      (let ((d (abs (- (row-major-aref a i) (row-major-aref b i)))))
        (incf total d)
        (setf largest (max largest d))))
    (values (float (/ total (array-total-size a))) largest)))

(defun read-raster (path)
  "Read the PNG file at PATH with opticl, and return it as a raster, with an alpha channel whether the file has one or not."
  (let* ((image (opticl:read-png-file path))
         (height (array-dimension image 0))
         (width (array-dimension image 1))
         (channels (if (= 3 (array-rank image)) (array-dimension image 2) 1))
         (raster (make-raster width height))
         (data (zpng:data-array (raster-png raster))))
    (dotimes (y height raster)
      (dotimes (x width)
        (dotimes (channel 4)
          (setf (aref data y x channel)
                (cond ((= channels 1) (if (= channel 3) 255 (aref image y x)))
                      ((< channel channels) (aref image y x channel))
                      (t 255))))))))
```

Create `tests/package.lisp`:

```lisp
;;;; tests/package.lisp

(defpackage #:margrethe/tests
  (:use #:cl #:margrethe #:fiveam)
  (:export #:margrethe))

(in-package #:margrethe/tests)

(def-suite margrethe
  :description "All of Margrethe's tests.")

(defun pixel (raster x y)
  "Return the four octets of the pixel at X and Y in RASTER, as a list."
  (let ((data (zpng:data-array (margrethe::raster-png raster))))
    (loop for channel from 0 below 4
          collect (aref data y x channel))))
```

Create `tests/raster.lisp`:

```lisp
;;;; tests/raster.lisp

(in-package #:margrethe/tests)

(in-suite margrethe)

(test whole-pixels
  "A square on pixel boundaries covers its pixels completely, and nothing else."
  (let ((raster (fill-polygon (make-raster 4 4) '((1 . 1) (3 . 1) (3 . 3) (1 . 3)) '(0 0 0 1))))
    (is (equal '(0 0 0 255) (pixel raster 1 1)))
    (is (equal '(0 0 0 255) (pixel raster 2 2)))
    (is (equal '(255 255 255 255) (pixel raster 0 0)))
    (is (equal '(255 255 255 255) (pixel raster 3 3)))))

(test half-pixel
  "An edge through the middle of a pixel paints it half way."
  (let ((raster (fill-polygon (make-raster 2 1) '((0 . 0) (1/2 . 0) (1/2 . 1) (0 . 1)) '(0 0 0 1))))
    (is (equal '(128 128 128 255) (pixel raster 0 0)))))

(test winding-rules
  "The middle of a pentagram is inside by the non-zero rule, and outside by the even-odd rule."
  (let ((points (pentagram-points 20 20 18)))
    (is (equal '(0 0 0 255) (pixel (fill-polygon (make-raster 40 40) points '(0 0 0 1)) 20 20)))
    (is (equal '(255 255 255 255)
               (pixel (fill-polygon (make-raster 40 40) points '(0 0 0 1) :rule :evenodd) 20 20)))))
```

##### In the REPL

Draw a star, and a pentagram by both rules; then draw the same star with Vecto, and compare the two:

```lisp
(ql:quickload "margrethe")

(in-package :margrethe)

(defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "margrethe" "out/")))

(star-points 100 100 90 40 :points 3)

(defparameter *star* (fill-polygon (make-raster 200 200) (star-points 100 100 90 40) '(0.8 0.1 0.1 1)))

(save-raster *star* (merge-pathnames "star.png" *out*))

(save-raster (fill-polygon (make-raster 200 200) (pentagram-points 100 100 90) '(0 0.3 0.7 1))
             (merge-pathnames "pentagram-nonzero.png" *out*))

(save-raster (fill-polygon (make-raster 200 200) (pentagram-points 100 100 90) '(0 0.3 0.7 1) :rule :evenodd)
             (merge-pathnames "pentagram-evenodd.png" *out*))

(ql:quickload "vecto")

(vecto:with-canvas (:width 200 :height 200)
  (vecto:set-rgb-fill 1 1 1)
  (vecto:clear-canvas)
  (vecto:set-rgb-fill 0.8 0.1 0.1)
  (let ((points (star-points 100 100 90 40)))
    ;; Vecto's Y axis goes up, so turn each Y upside down.
    (vecto:move-to (car (first points)) (- 200 (cdr (first points))))
    (dolist (point (rest points))
      (vecto:line-to (car point) (- 200 (cdr point))))
    (vecto:close-subpath)
    (vecto:fill-path))
  (vecto:save-png (merge-pathnames "vecto-star.png" *out*)))

(difference *star* (read-raster (merge-pathnames "vecto-star.png" *out*)))

(time (fill-polygon (make-raster 200 200) (star-points 100 100 90 40) '(0.8 0.1 0.1 1) :samples 16))

(difference (fill-polygon (make-raster 200 200) (star-points 100 100 90 40) '(0.8 0.1 0.1 1) :samples 16)
            (read-raster (merge-pathnames "vecto-star.png" *out*)))

(ql:quickload "margrethe/tests")

(asdf:test-system "margrethe")
```

##### What You Should See

```
* (ql:quickload "margrethe")
To load "margrethe":
  Load 1 ASDF system:
    margrethe
; Loading "margrethe"
..................................................
[package impl-specific-gray]......................
[package trivial-gray-streams]....................
[package salza2]..................................
[package zpng]....................................
[package alexandria]..............................
[package alexandria-2]............................
[package com.gigamonkeys.binary-data].............
[package com.gigamonkeys.binary-data.common-datatypes].
..................................................
[package flexi-streams]...........................
..................................................
..................................................
..................................................
[package ieee-floats].............................
[package jpeg]..Performing compile-time optimization.. please wait.
Done.
..................................
[package deflate].................................
[package opticl-core].............................
[package opticl-cltl2]............................
[package retrospectiff.constants].................
[package retrospectiff.globals]...................
[package retrospectiff.binary-types]..............
[package retrospectiff.util]......................
[package retrospectiff.bit-array].................
[package retrospectiff.compression]...............
[package retrospectiff.image].....................
[package retrospectiff.ifd].......................
[package retrospectiff]...........................
[package retrospectiff2]..........................
[package babel-encodings].........................
[package babel]...................................
..................................................
[package cffi-sys]................................
[package cffi-features]...........................
[package cffi]....................................
..................................................
[package trivial-indent]..........................
[package documentation-utils].....................
[package pathname-utils]..........................
[package mmap]....................................
[package nibbles].................................
[package 3bz].....................................
..................................................
[package parse-float].............................
[package static-vectors]..........................
[package swap-bytes]..............................
[package zpb-exif]................................
[package pngload].................................
..................................................
[package skippy]..................................
[package cl-tga]..................................
[package opticl]..................................
[package opticl-color]............................
[package opticl-cltl2]............................
..................................................
[package margrethe]..
("margrethe")

* (in-package :margrethe)
#<PACKAGE "MARGRETHE">

* (defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "margrethe" "out/")))
*OUT*

* (star-points 100 100 90 40 :points 3)
((100.0d0 . 10.0d0) (134.64101615137753d0 . 80.0d0)
 (177.94228634059948d0 . 145.0d0) (100.0d0 . 140.0d0)
 (22.057713659400534d0 . 145.00000000000003d0)
 (65.35898384862244d0 . 80.00000000000003d0))

* (defparameter *star* (fill-polygon (make-raster 200 200) (star-points 100 100 90 40) '(0.8 0.1 0.1 1)))
*STAR*

* (save-raster *star* (merge-pathnames "star.png" *out*))
#P"/home/you/quicklisp/local-projects/margrethe/out/star.png"

* (save-raster (fill-polygon (make-raster 200 200) (pentagram-points 100 100 90) '(0 0.3 0.7 1))
               (merge-pathnames "pentagram-nonzero.png" *out*))
#P"/home/you/quicklisp/local-projects/margrethe/out/pentagram-nonzero.png"

* (save-raster (fill-polygon (make-raster 200 200) (pentagram-points 100 100 90) '(0 0.3 0.7 1) :rule :evenodd)
               (merge-pathnames "pentagram-evenodd.png" *out*))
#P"/home/you/quicklisp/local-projects/margrethe/out/pentagram-evenodd.png"

* (ql:quickload "vecto")
To load "vecto":
  Load 1 ASDF system:
    vecto
; Loading "vecto"
[package net.tuxee.aa]............................
[package net.tuxee.aa-bin]........................
[package net.tuxee.paths].........................
[package net.tuxee.vectors].......................
[package zpb-ttf].................................
[package vecto]......
("vecto")

* (vecto:with-canvas (:width 200 :height 200)
    (vecto:set-rgb-fill 1 1 1)
    (vecto:clear-canvas)
    (vecto:set-rgb-fill 0.8 0.1 0.1)
    (let ((points (star-points 100 100 90 40)))
      ;; Vecto's Y axis goes up, so turn each Y upside down.
      (vecto:move-to (car (first points)) (- 200 (cdr (first points))))
      (dolist (point (rest points))
        (vecto:line-to (car point) (- 200 (cdr point))))
      (vecto:close-subpath)
      (vecto:fill-path))
    (vecto:save-png (merge-pathnames "vecto-star.png" *out*)))
#P"/home/you/quicklisp/local-projects/margrethe/out/vecto-star.png"

* (difference *star* (read-raster (merge-pathnames "vecto-star.png" *out*)))
0.0228875
20

* (time (fill-polygon (make-raster 200 200) (star-points 100 100 90 40) '(0.8 0.1 0.1 1) :samples 16))
Evaluation took:
  0.009 seconds of real time
  0.009011 seconds of total run time (0.008982 user, 0.000029 system)
  100.00% CPU
  24,323,208 processor cycles
  6,905,136 bytes consed
  
#<RASTER {1202C188E3}>

* (difference (fill-polygon (make-raster 200 200) (star-points 100 100 90 40) '(0.8 0.1 0.1 1) :samples 16)
              (read-raster (merge-pathnames "vecto-star.png" *out*)))
0.0038875
2

* (ql:quickload "margrethe/tests")
To load "margrethe/tests":
  Load 1 ASDF system:
    margrethe/tests
; Loading "margrethe/tests"
[package net.didierverna.asdf-flv]................
[package trivial-backtrace].......................
[package it.bese.fiveam]..........................
[package margrethe/tests]
("margrethe/tests")

* (asdf:test-system "margrethe")

Running test suite MARGRETHE
 Running test WHOLE-PIXELS ....
 Running test HALF-PIXEL .
 Running test WINDING-RULES ..
 Did 7 checks.
    Pass: 7 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

<picture>![A red five-pointed star on white, drawn by Margrethe's rasterizer, with smooth edges.](/static/img/3-08-02-star.png)</picture>

<picture>![Two pentagrams drawn in one stroke, in blue: by the non-zero rule, filled solid, middle included; by the even-odd rule, the five points filled and the pentagon in the middle left white.](/static/img/3-08-02-pentagram-nonzero.png) ![](/static/img/3-08-02-pentagram-evenodd.png)</picture>

The two stars agree to about two hundredths of a step of colour on average, and the worst pixel differs by 20 steps out of 255, on an edge; with sixteen samples a row instead of four, the worst is 2 steps.  Vecto's rasterizer, cl-aa, which is part of cl-vectors, measures the area that the shape covers in every pixel exactly, and four samples is only an approximation of that.  For a 200 by 200 image, either is quick enough.

#### Stage 2: Vector Graphics with Vecto

**Vecto**, by Zach Beane, is a drawing library in the style of PostScript and PDF, written entirely in Common Lisp: you build a path, with `move-to`, `line-to` and `curve-to`, and then fill it or stroke it, in the current colour and line width; and you change the coordinates with `translate`, `rotate` and `scale`, inside `with-graphics-state`, which puts them back afterwards.  Its curves are cubic Béziers, as PostScript's are, each defined by its two ends and two control points that pull the curve towards them.  Like PostScript, and unlike most screens, its Y axis goes up, from the bottom left corner.

Vecto sets text with zpb-ttf, also by Zach Beane, which reads TrueType fonts.  Margrethe needs to measure text itself, to place its labels before anything draws them, and on a backend, SVG, that can't measure text at all; so this stage gives it a function that finds a font, and one that measures a string in it, by adding up each letter's *advance width*, and the font's *kerning* between pairs of letters, such as A and V, which fit closer together than their widths say.

##### In the File

Add `"zpb-ttf"` to the main system's dependencies in `margrethe.asd`, and `(:file "fonts")` after `(:file "raster")` in both systems' components, and add `"vecto"` to the test system's dependencies, since its tests compare with Vecto's measurements:

```lisp
(asdf:defsystem "margrethe"
  :description "Charts from data, drawn the same way in every format."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("zpng" "opticl" "zpb-ttf")
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "raster")
                             (:file "fonts"))))
  :in-order-to ((test-op (test-op "margrethe/tests"))))
```

Add the new exports at the end of the list in `src/package.lisp`:

```lisp
   ;; Fonts
   #:*font-directories*
   #:*default-font*
   #:font-not-found
   #:find-font
   #:text-width
   #:text-height))
```

Create `src/fonts.lisp`:

```lisp
;;;; src/fonts.lisp
;;;;
;;;; Finding a TrueType font, and measuring text in it with zpb-ttf, for
;;;; every backend, including those that can't measure text themselves.

(in-package #:margrethe)

(defparameter *font-directories*
  '("/usr/share/fonts/truetype/dejavu/"
    "/usr/share/fonts/TTF/"
    "/usr/local/share/fonts/"
    "/Library/Fonts/"
    "/System/Library/Fonts/Supplemental/"
    "C:/Windows/Fonts/")
  "The folders to look for fonts in, in order: Debian's and Ubuntu's, Arch's, a local one, macOS's two, and Windows'.")

(defparameter *default-font* "DejaVuSans.ttf"
  "The file name of the font that charts use when none is given.")

(define-condition font-not-found (error)
  ((name :initarg :name :reader font-not-found-name))
  (:report (lambda (condition stream)
             (format stream "There's no font called ~a in any of ~{~a~^, ~}."
                     (font-not-found-name condition) *font-directories*)))
  (:documentation "Signalled when a font file isn't in any of the font directories."))

(defun find-font (&optional (name *default-font*))
  "Return the pathname of the font file called NAME, from the first of *FONT-DIRECTORIES* that has it, or signal FONT-NOT-FOUND."
  (or (loop for directory in *font-directories*
            for path = (probe-file (merge-pathnames name directory))
            when path return path)
      (error 'font-not-found :name name)))

(defvar *font-loaders* (make-hash-table :test #'equal)
  "The zpb-ttf font loader for each font file that has been opened, by its namestring, kept open for as long as Lisp runs.")

(defun font-loader (path)
  "Return a zpb-ttf font loader for the font file at PATH, opening it the first time."
  (let ((key (namestring path)))
    (or (gethash key *font-loaders*)
        (setf (gethash key *font-loaders*) (zpb-ttf:open-font-loader path)))))

(defun text-width (string size &optional (font (find-font)))
  "Return the width of STRING, in the units of SIZE, when it's set at SIZE in the font at FONT, with the font's own kerning between pairs of characters."
  (let* ((loader (font-loader font))
         (scale (/ size (zpb-ttf:units/em loader)))
         (glyphs (map 'list (lambda (char) (zpb-ttf:find-glyph char loader)) string)))
    (* scale
       (+ (reduce #'+ glyphs :key #'zpb-ttf:advance-width)
          (loop for (left right) on glyphs
                while right
                sum (zpb-ttf:kerning-offset left right loader))))))

(defun text-height (size &optional (font (find-font)))
  "Return the height above the baseline of the tallest letters in the font at FONT, set at SIZE: its ascender."
  (let ((loader (font-loader font)))
    (* size (/ (zpb-ttf:ascender loader) (zpb-ttf:units/em loader)))))
```

Create `tests/fonts.lisp`.  A string's width, measured by its advance widths, isn't the same as the width of its ink, which Vecto's `string-bounding-box` gives, since each letter has a little space on each side of it, its *side bearings*; the test checks that the ink lies within the width.

```lisp
;;;; tests/fonts.lisp

(in-package #:margrethe/tests)

(in-suite margrethe)

(test text-width-holds-the-ink
  "The ink of a string, by Vecto's bounding box, lies within the width that Margrethe measures, which only adds the side bearings of the first and last letters."
  (let* ((font (find-font))
         (box (vecto:string-bounding-box "Margrethe" 24 (zpb-ttf:open-font-loader font)))
         (width (text-width "Margrethe" 24 font)))
    (is (<= 0 (aref box 0) (aref box 2) width))
    (is (< (- width (- (aref box 2) (aref box 0))) 6))))

(test kerning
  "A and V are kerned closer together than their widths add up to."
  (is (< (text-width "AV" 24) (+ (text-width "A" 24) (text-width "V" 24)))))

(test missing-font
  "A font that isn't installed is an error, not a guess."
  (signals font-not-found (find-font "No Such Font.ttf")))
```

##### In the REPL

Measure some text, then draw a ticket for the *Konge Knut*, the ship that Alec and Margrethe meet on, with a gradient, a rounded border, a wave of Bézier curves, and text centred, turned and placed by its width:

```lisp
(ql:quickload '("margrethe" "vecto"))

(in-package :margrethe)

(defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "margrethe" "out/")))

(find-font)

(text-width "Konge Knut" 24)

(float (text-width "Konge Knut" 24))

(list (text-width "AV" 24) (+ (text-width "A" 24) (text-width "V" 24)))

(find-font "Garamond.ttf")

(vecto:with-canvas (:width 400 :height 240)
  (let ((font (vecto:get-font (find-font))))
    ;; A ticket for the Konge Knut: a rounded card with a gradient.
    (vecto:set-gradient-fill 0 0 0.9 0.95 1 1
                             0 240 0.6 0.75 0.95 1)
    (vecto:rounded-rectangle 10 10 380 220 20 20)
    (vecto:fill-path)
    ;; A border, stroked with round joins.
    (vecto:set-rgb-stroke 0.1 0.2 0.4)
    (vecto:set-line-width 4)
    (vecto:set-line-join :round)
    (vecto:rounded-rectangle 10 10 380 220 20 20)
    (vecto:stroke)
    ;; A wave along the bottom, from two Bezier curves.
    (vecto:set-rgb-stroke 0.1 0.3 0.7)
    (vecto:move-to 30 60)
    (vecto:curve-to 90 100 150 20 210 60)
    (vecto:curve-to 270 100 330 20 370 60)
    (vecto:stroke)
    ;; The name of the ship, centred, and the cabin, turned.
    (vecto:set-rgb-fill 0.1 0.2 0.4)
    (vecto:set-font font 32)
    (vecto:draw-centered-string 200 150 "Konge Knut")
    (vecto:set-font font 14)
    (vecto:with-graphics-state
      (vecto:translate 360 120)
      (vecto:rotate-degrees 90)
      (vecto:draw-centered-string 0 0 "Cabin 119"))
    (vecto:draw-string (- 370 (text-width "First class" 14)) 30 "First class")
    (vecto:save-png (merge-pathnames "ticket.png" *out*))))

(ql:quickload "margrethe/tests")

(asdf:test-system "margrethe")
```

##### What You Should See

```
* (ql:quickload '("margrethe" "vecto"))
To load "margrethe":
  Load 1 ASDF system:
    margrethe
; Loading "margrethe"
..................................................
[package margrethe].
To load "vecto":
  Load 1 ASDF system:
    vecto
; Loading "vecto"

("margrethe" "vecto")

* (in-package :margrethe)
#<PACKAGE "MARGRETHE">

* (defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "margrethe" "out/")))
*OUT*

* (find-font)
#P"/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"

* (text-width "Konge Knut" 24)
35235/256

* (float (text-width "Konge Knut" 24))
137.63672

* (list (text-width "AV" 24) (+ (text-width "A" 24) (text-width "V" 24)))
(8013/256 4203/128)

* (find-font "Garamond.ttf")
;; Error (FONT-NOT-FOUND): There's no font called Garamond.ttf in any of /usr/share/fonts/truetype/dejavu/, /usr/share/fonts/TTF/, /usr/local/share/fonts/, /Library/Fonts/, /System/Library/Fonts/Supplemental/, C:/Windows/Fonts/.

* (vecto:with-canvas (:width 400 :height 240)
    (let ((font (vecto:get-font (find-font))))
      ;; A ticket for the Konge Knut: a rounded card with a gradient.
      (vecto:set-gradient-fill 0 0 0.9 0.95 1 1
                               0 240 0.6 0.75 0.95 1)
      (vecto:rounded-rectangle 10 10 380 220 20 20)
      (vecto:fill-path)
      ;; A border, stroked with round joins.
      (vecto:set-rgb-stroke 0.1 0.2 0.4)
      (vecto:set-line-width 4)
      (vecto:set-line-join :round)
      (vecto:rounded-rectangle 10 10 380 220 20 20)
      (vecto:stroke)
      ;; A wave along the bottom, from two Bezier curves.
      (vecto:set-rgb-stroke 0.1 0.3 0.7)
      (vecto:move-to 30 60)
      (vecto:curve-to 90 100 150 20 210 60)
      (vecto:curve-to 270 100 330 20 370 60)
      (vecto:stroke)
      ;; The name of the ship, centred, and the cabin, turned.
      (vecto:set-rgb-fill 0.1 0.2 0.4)
      (vecto:set-font font 32)
      (vecto:draw-centered-string 200 150 "Konge Knut")
      (vecto:set-font font 14)
      (vecto:with-graphics-state
        (vecto:translate 360 120)
        (vecto:rotate-degrees 90)
        (vecto:draw-centered-string 0 0 "Cabin 119"))
      (vecto:draw-string (- 370 (text-width "First class" 14)) 30 "First class")
      (vecto:save-png (merge-pathnames "ticket.png" *out*))))
#P"/home/you/quicklisp/local-projects/margrethe/out/ticket.png"

* (ql:quickload "margrethe/tests")
To load "margrethe/tests":
  Load 1 ASDF system:
    margrethe/tests
; Loading "margrethe/tests"

("margrethe/tests")

* (asdf:test-system "margrethe")

Running test suite MARGRETHE
 Running test WHOLE-PIXELS ....
 Running test HALF-PIXEL .
 Running test WINDING-RULES ..
 Running test TEXT-WIDTH-HOLDS-THE-INK ..
 Running test KERNING .
 Running test MISSING-FONT .
 Did 11 checks.
    Pass: 11 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

<picture>![A ticket drawn by Vecto: a rounded card shading from pale blue at the bottom to a stronger blue at the top, with a dark blue border, "Konge Knut" centred, a wavy blue line across the bottom, "Cabin 119" running up the right-hand side, and "First class" in the bottom right corner.](/static/img/3-08-02-ticket-vecto.png)</picture>

`text-width` returns a rational, since zpb-ttf's measurements are whole numbers of the font's units, 2,048 to its em for DejaVu Sans, and Margrethe keeps them exact until something has to draw them.  "AV" is a point and a half narrower than "A" and "V" measured apart, which is the kerning.  `draw-centered-string` centres text by Vecto's own measurement; "First class" is right-aligned by Margrethe's, which is how every label in the charts will be placed.

#### Stage 3: Cairo with cl-cairo2

**Cairo** is a C library for 2D graphics, with the same model as Vecto's, PostScript's, and much more besides: gradients of any kind, clipping, compositing operators, and text laid out by the system's font machinery.  It draws on *surfaces*, and the same drawing can go onto an image in memory, a PDF file, an SVG file, a window, or a printer, which is what makes it useful here.  **cl-cairo2** binds it for Lisp, with CFFI, and keeps a current context, which its drawing functions draw on, as Vecto does.  Unlike Vecto, Cairo's Y axis goes down, from the top left corner, as Margrethe's does.

Binding a C library brings back what Chapter 3.6 dealt with for deployment: Cairo has to be installed wherever the program runs, which it is on most Linux desktops, and isn't on a bare server or on Windows, and the version found there decides what the program can do.  cl-cairo2's last release was in 2021, and it works with Cairo 1.18, which Ubuntu 24.04 has, since Cairo keeps its API stable.

A PDF or SVG surface writes its file as it's drawn on, and only finishes it when the surface is *finished*.  cl-cairo2 keeps the context and the surface as Lisp objects, and a context holds on to its surface, so destroying the surface while a context still refers to it leaves the file empty, until the garbage collector happens to finalize both.  `call-with-cairo-file` destroys the context first, then finishes the surface, and writes a PNG surface out, since an image surface has no file of its own.

##### In the File

Add `"cl-cairo2"` to the main system's dependencies in `margrethe.asd`, and `(:file "cairo")` after `(:file "fonts")` in both systems' components, and the new exports to `src/package.lisp`:

```lisp
   ;; Cairo
   #:format-from-path
   #:call-with-cairo-file))
```

Create `src/cairo.lisp`:

```lisp
;;;; src/cairo.lisp
;;;;
;;;; Drawing into a file through Cairo, whatever the file's format, and
;;;; making sure that the file is finished when the drawing is.

(in-package #:margrethe)

(defun format-from-path (path)
  "Return the format of the file at PATH, from its type: :PNG, :PDF or :SVG."
  (let ((type (string-downcase (pathname-type path))))
    (cond ((string= type "png") :png)
          ((string= type "pdf") :pdf)
          ((string= type "svg") :svg)
          (t (error "Margrethe can't write a file of type ~a." type)))))

(defun make-cairo-surface (path format width height)
  "Return a new Cairo surface of WIDTH by HEIGHT for FORMAT.  A PDF or SVG surface writes to PATH as it's drawn on; a PNG surface is an image in memory, which has to be written to PATH at the end."
  (ecase format
    (:png (cairo:create-image-surface :argb32 width height))
    (:pdf (cairo:create-pdf-surface (namestring path) width height))
    (:svg (cairo:create-svg-surface (namestring path) width height))))

(defun call-with-cairo-file (path width height function &key (format (format-from-path path)))
  "Call FUNCTION with Cairo's current context drawing on a surface of WIDTH by HEIGHT, in points for PDF and SVG and pixels for PNG, and write the drawing to PATH in FORMAT.  Return PATH.

The context is destroyed before the surface is finished, since a context keeps its surface alive, and a PDF or SVG file is only complete once its surface is finished."
  (let ((surface (make-cairo-surface path format width height)))
    (unwind-protect
         (let ((context (cairo:create-context surface)))
           (unwind-protect
                (let ((cairo:*context* context))
                  (funcall function))
             (cairo:destroy context))
           (when (eq format :png)
             (cairo:surface-write-to-png surface (namestring path))))
      (cairo:surface-finish surface)
      (cairo:destroy surface)))
  path)
```

Create `tests/cairo.lisp`, and add `(:file "cairo")` to the test system's components:

```lisp
;;;; tests/cairo.lisp

(in-package #:margrethe/tests)

(in-suite margrethe)

(defun file-start (path count)
  "Return the first COUNT octets of the file at PATH, as a string of ASCII characters."
  (with-open-file (stream path :element-type '(unsigned-byte 8))
    (let ((octets (make-array count :element-type '(unsigned-byte 8))))
      (read-sequence octets stream)
      (map 'string #'code-char octets))))

(test cairo-files
  "Cairo writes a complete PNG, PDF and SVG file for the same drawing."
  (dolist (type '("png" "pdf" "svg"))
    (uiop:with-temporary-file (:pathname path :type type)
      (call-with-cairo-file path 100 50
                            (lambda ()
                              (cairo:rectangle 10 10 80 30)
                              (cairo:fill-path)))
      (let ((start (file-start path 5)))
        (is (search (cond ((string= type "png") "PNG")
                          ((string= type "pdf") "%PDF")
                          (t "<?xml"))
                    start)))
      (when (string= type "pdf")
        (with-open-file (stream path :external-format :latin-1)
          (let ((text (make-string (file-length stream))))
            (read-sequence text stream)
            (is (search "%%EOF" text))))))))
```

##### In the REPL

Draw the ticket again, with Cairo, into all three formats, and then see what happens to a PDF file whose surface is destroyed while its context still holds it:

```lisp
(ql:quickload "margrethe")

(in-package :margrethe)

(defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "margrethe" "out/")))

(cairo::%cairo-version)

(defun draw-ticket ()
  "Draw a ticket for the Konge Knut with Cairo's current context, on a page 400 by 240."
  (let ((gradient (cairo:create-linear-pattern 0 0 0 240)))
    (cairo:pattern-add-color-stop-rgb gradient 0 0.6 0.75 0.95)
    (cairo:pattern-add-color-stop-rgb gradient 1 0.9 0.95 1)
    (cairo:set-source gradient)
    (cairo:rectangle 10 10 380 220)
    (cairo:fill-preserve)
    (cairo:destroy gradient))
  (cairo:set-source-rgb 0.1 0.2 0.4)
  (cairo:set-line-width 4)
  (cairo:stroke)
  (cairo:set-source-rgb 0.1 0.3 0.7)
  (cairo:move-to 30 180)
  (cairo:curve-to 90 140 150 220 210 180)
  (cairo:curve-to 270 140 330 220 370 180)
  (cairo:stroke)
  (cairo:set-source-rgb 0.1 0.2 0.4)
  (cairo:select-font-face "DejaVu Sans" :normal :normal)
  (cairo:set-font-size 32)
  (cairo:move-to (- 200 (/ (text-width "Konge Knut" 32) 2)) 100)
  (cairo:show-text "Konge Knut"))

(dolist (type '("png" "pdf" "svg"))
  (call-with-cairo-file (merge-pathnames (format nil "ticket-cairo.~a" type) *out*) 400 240 #'draw-ticket))
```

```bash
$ cd out && ls -l ticket-cairo.* && file ticket-cairo.*
```

```lisp
(let ((surface (cairo:create-pdf-surface (namestring (merge-pathnames "unfinished.pdf" *out*)) 400 240)))
  (cairo:with-context ((cairo:create-context surface))
    (draw-ticket))
  (cairo:destroy surface))
```

```bash
$ ls -l out/unfinished.pdf
```

```lisp
(ql:quickload "margrethe/tests")

(asdf:test-system "margrethe")
```

##### What You Should See

```
* (ql:quickload "margrethe")
To load "margrethe":
  Load 1 ASDF system:
    margrethe
; Loading "margrethe"
..................................................
[package anaphora]................................
[package anaphora-basic]..........................
[package anaphora-symbol].........................
[package let-plus]................................
[package cl-colors]...............................
[package cl-utilities]............................
[package trivial-garbage].........................
[package metabang.bind]...........................
[package metabang.bind.developer].................
[package cl-cairo2]...............................
..................................................
[package margrethe].
("margrethe")

* (in-package :margrethe)
#<PACKAGE "MARGRETHE">

* (defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "margrethe" "out/")))
*OUT*

* (cairo::%cairo-version)
11800

* (defun draw-ticket ()
    "Draw a ticket for the Konge Knut with Cairo's current context, on a page 400 by 240."
    (let ((gradient (cairo:create-linear-pattern 0 0 0 240)))
      (cairo:pattern-add-color-stop-rgb gradient 0 0.6 0.75 0.95)
      (cairo:pattern-add-color-stop-rgb gradient 1 0.9 0.95 1)
      (cairo:set-source gradient)
      (cairo:rectangle 10 10 380 220)
      (cairo:fill-preserve)
      (cairo:destroy gradient))
    (cairo:set-source-rgb 0.1 0.2 0.4)
    (cairo:set-line-width 4)
    (cairo:stroke)
    (cairo:set-source-rgb 0.1 0.3 0.7)
    (cairo:move-to 30 180)
    (cairo:curve-to 90 140 150 220 210 180)
    (cairo:curve-to 270 140 330 220 370 180)
    (cairo:stroke)
    (cairo:set-source-rgb 0.1 0.2 0.4)
    (cairo:select-font-face "DejaVu Sans" :normal :normal)
    (cairo:set-font-size 32)
    (cairo:move-to (- 200 (/ (text-width "Konge Knut" 32) 2)) 100)
    (cairo:show-text "Konge Knut"))
DRAW-TICKET

* (dolist (type '("png" "pdf" "svg"))
    (call-with-cairo-file (merge-pathnames (format nil "ticket-cairo.~a" type) *out*) 400 240 #'draw-ticket))
NIL

$ cd out && ls -l ticket-cairo.* && file ticket-cairo.*
-rw-rw-r-- 1 you you 5879 Dec 31 18:22 ticket-cairo.pdf
-rw-rw-r-- 1 you you 9005 Dec 31 18:22 ticket-cairo.png
-rw-rw-r-- 1 you you 7481 Dec 31 18:22 ticket-cairo.svg
ticket-cairo.pdf: PDF document, version 1.7
ticket-cairo.png: PNG image data, 400 x 240, 8-bit/color RGBA, non-interlaced
ticket-cairo.svg: SVG Scalable Vector Graphics image

* (let ((surface (cairo:create-pdf-surface (namestring (merge-pathnames "unfinished.pdf" *out*)) 400 240)))
    (cairo:with-context ((cairo:create-context surface))
      (draw-ticket))
    (cairo:destroy surface))
T

$ ls -l out/unfinished.pdf
-rw-rw-r-- 1 you you 0 Dec 31 18:22 out/unfinished.pdf

* (ql:quickload "margrethe/tests")
To load "margrethe/tests":
  Load 1 ASDF system:
    margrethe/tests
; Loading "margrethe/tests"
[package margrethe/tests].
("margrethe/tests")

* (asdf:test-system "margrethe")

Running test suite MARGRETHE
 Running test WHOLE-PIXELS ....
 Running test HALF-PIXEL .
 Running test WINDING-RULES ..
 Running test TEXT-WIDTH-HOLDS-THE-INK ..
 Running test KERNING .
 Running test MISSING-FONT .
 Running test CAIRO-FILES ....
 Did 15 checks.
    Pass: 15 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

<picture>![The ticket drawn by Cairo: a rectangle shading from blue at the top to pale blue at the bottom, a dark blue border, "Konge Knut" centred, and a wavy line across the bottom.](/static/img/3-08-02-ticket-cairo.png)</picture>

`%cairo-version` gives Cairo's version as one number, 11800 for 1.18.0; cl-cairo2 doesn't export it.  The same function drew all three files.  The PDF drawn without `call-with-cairo-file` is empty: nothing was wrong with the drawing, but the file is only written when the surface is finished, and the context that still refers to the surface keeps that from happening, until both are garbage.

#### Stage 4: Bitmaps with opticl

**opticl**, by Cyrus Harmon, treats an image as an ordinary Lisp array: height by width by channels, of octets for an 8-bit image, so `aref` reads a pixel and `setf` writes one, and every function that works on arrays works on images.  It reads and writes PNG, JPEG, TIFF, GIF and the PNM formats, and has functions to crop, resize, blur, sharpen and convert images.  Margrethe uses it to read PNG files back, as you saw in Stage 1, to fit images into a box, and to lay one image over another, by its alpha channel, such as a logo over a chart.

##### In the File

Add `(:file "bitmaps")` after `(:file "cairo")` in both systems' components in `margrethe.asd`, and the new exports to `src/package.lisp`:

```lisp
   ;; Bitmaps
   #:raster-image
   #:rgba-image
   #:fit-image
   #:overlay-image
   #:write-image))
```

Create `src/bitmaps.lisp`:

```lisp
;;;; src/bitmaps.lisp
;;;;
;;;; Bitmaps as opticl images: converting rasters to and from them,
;;;; fitting them into a box, and laying one over another.

(in-package #:margrethe)

(defun raster-image (raster)
  "Return RASTER as an opticl 8-bit RGBA image, sharing nothing with it."
  (let* ((data (zpng:data-array (raster-png raster)))
         (height (raster-height raster))
         (width (raster-width raster))
         (image (opticl:make-8-bit-rgba-image height width)))
    (dotimes (y height image)
      (dotimes (x width)
        (dotimes (channel 4)
          (setf (aref image y x channel) (aref data y x channel)))))))

(defun rgba-image (image)
  "Return IMAGE, an opticl image of any kind, as an 8-bit RGBA image: grey, with or without alpha, becomes red, green and blue alike, and a missing alpha channel becomes opaque."
  (if (and (= 3 (array-rank image)) (= 4 (array-dimension image 2)))
      image
      (opticl:coerce-image image 'opticl:8-bit-rgba-image)))

(defun fit-image (image width height)
  "Return a copy of IMAGE scaled to fit within WIDTH by HEIGHT pixels, keeping its proportions, with bilinear interpolation."
  (let* ((image-height (array-dimension image 0))
         (image-width (array-dimension image 1))
         (scale (min (/ width image-width) (/ height image-height))))
    (opticl:resize-image image
                         (max 1 (round (* image-height scale)))
                         (max 1 (round (* image-width scale)))
                         :interpolate :bilinear)))

(defun overlay-image (base top x y &key (opacity 1))
  "Paint TOP over BASE with its top left corner at X and Y, both 8-bit RGBA opticl images, by TOP's alpha times OPACITY, and return BASE, which is changed.  The parts of TOP that fall outside BASE are left out."
  (let ((base-height (array-dimension base 0))
        (base-width (array-dimension base 1)))
    (dotimes (row (array-dimension top 0) base)
      (dotimes (column (array-dimension top 1))
        (let ((by (+ y row))
              (bx (+ x column)))
          (when (and (< -1 by base-height) (< -1 bx base-width))
            (let ((alpha (* opacity (/ (aref top row column 3) 255))))
              (dotimes (channel 3)
                (setf (aref base by bx channel)
                      (round (+ (* alpha (aref top row column channel))
                                (* (- 1 alpha) (aref base by bx channel))))))
              (setf (aref base by bx 3)
                    (round (+ (* alpha 255) (* (- 1 alpha) (aref base by bx 3))))))))))))

(defun write-image (image path)
  "Write IMAGE, an opticl image, to PATH as a PNG file, and return PATH."
  (opticl:write-png-file path image)
  path)
```

Create `tests/bitmaps.lisp`, and add `(:file "bitmaps")` to the test system's components:

```lisp
;;;; tests/bitmaps.lisp

(in-package #:margrethe/tests)

(in-suite margrethe)

(test fit-keeps-proportions
  "An image fitted into a box keeps its proportions."
  (let ((image (fit-image (opticl:make-8-bit-rgba-image 50 200) 100 100)))
    (is (equal '(25 100 4) (array-dimensions image)))))

(test overlay-blends
  "A half-transparent white pixel over a black one makes grey, and a pixel outside the base is left out."
  (let ((base (opticl:make-8-bit-rgba-image 1 1 :initial-element 0))
        (top (opticl:make-8-bit-rgba-image 1 2 :initial-element 255)))
    (setf (aref base 0 0 3) 255)
    (overlay-image base top 0 0 :opacity 1/2)
    (is (= 128 (aref base 0 0 0)))
    (is (= 255 (aref base 0 0 3)))))

(test raster-round-trip
  "A raster survives being turned into an image and written and read as PNG."
  (let ((raster (fill-polygon (make-raster 20 20) (star-points 10 10 9 4) '(0 0 1 1))))
    (uiop:with-temporary-file (:pathname path :type "png")
      (write-image (raster-image raster) path)
      (is (zerop (difference raster (read-raster path)))))))
```

##### In the REPL

Draw the star from Stage 1 on a transparent background, fit it into a badge, and lay it over Cairo's ticket from Stage 3; then blur the ticket, and turn it grey:

```lisp
(ql:quickload "margrethe")

(in-package :margrethe)

(defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "margrethe" "out/")))

(defparameter *star* (raster-image (fill-polygon (make-raster 200 200 :background '(1 1 1 0))
                                                  (star-points 100 100 90 40) '(0.8 0.1 0.1 1))))

(array-dimensions *star*)

(defparameter *ticket* (rgba-image (opticl:read-png-file (merge-pathnames "ticket-cairo.png" *out*))))

(array-dimensions *ticket*)

(defparameter *badge* (fit-image *star* 60 60))

(array-dimensions *badge*)

(write-image (overlay-image (opticl:copy-image *ticket*) *badge* 320 20 :opacity 0.8)
             (merge-pathnames "ticket-badge.png" *out*))

(write-image (opticl:blur-image *ticket*) (merge-pathnames "ticket-blurred.png" *out*))

(write-image (opticl:coerce-image *ticket* 'opticl:8-bit-gray-image) (merge-pathnames "ticket-grey.png" *out*))

(ql:quickload "margrethe/tests")

(asdf:test-system "margrethe")
```

##### What You Should See

```
* (ql:quickload "margrethe")
To load "margrethe":
  Load 1 ASDF system:
    margrethe
; Loading "margrethe"
..................................................
[package margrethe]..
("margrethe")

* (in-package :margrethe)
#<PACKAGE "MARGRETHE">

* (defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "margrethe" "out/")))
*OUT*

* (defparameter *star* (raster-image (fill-polygon (make-raster 200 200 :background '(1 1 1 0))
                                                    (star-points 100 100 90 40) '(0.8 0.1 0.1 1))))
*STAR*

* (array-dimensions *star*)
(200 200 4)

* (defparameter *ticket* (rgba-image (opticl:read-png-file (merge-pathnames "ticket-cairo.png" *out*))))
*TICKET*

* (array-dimensions *ticket*)
(240 400 4)

* (defparameter *badge* (fit-image *star* 60 60))
*BADGE*

* (array-dimensions *badge*)
(60 60 4)

* (write-image (overlay-image (opticl:copy-image *ticket*) *badge* 320 20 :opacity 0.8)
               (merge-pathnames "ticket-badge.png" *out*))
#P"/home/you/quicklisp/local-projects/margrethe/out/ticket-badge.png"

* (write-image (opticl:blur-image *ticket*) (merge-pathnames "ticket-blurred.png" *out*))
#P"/home/you/quicklisp/local-projects/margrethe/out/ticket-blurred.png"

* (write-image (opticl:coerce-image *ticket* 'opticl:8-bit-gray-image) (merge-pathnames "ticket-grey.png" *out*))
#P"/home/you/quicklisp/local-projects/margrethe/out/ticket-grey.png"

* (ql:quickload "margrethe/tests")
To load "margrethe/tests":
  Load 1 ASDF system:
    margrethe/tests
; Loading "margrethe/tests"
[package margrethe/tests].
("margrethe/tests")

* (asdf:test-system "margrethe")

Running test suite MARGRETHE
 Running test WHOLE-PIXELS ....
 Running test HALF-PIXEL .
 Running test WINDING-RULES ..
 Running test TEXT-WIDTH-HOLDS-THE-INK ..
 Running test KERNING .
 Running test MISSING-FONT .
 Running test CAIRO-FILES ....
 Running test FIT-KEEPS-PROPORTIONS .
 Running test OVERLAY-BLENDS ..
 Running test RASTER-ROUND-TRIP .
 Did 19 checks.
    Pass: 19 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

<picture>![The Cairo ticket with the red star laid over its top right corner, slightly transparent.](/static/img/3-08-02-ticket-badge.png)</picture>

<picture>![The same ticket in shades of grey.](/static/img/3-08-02-ticket-grey.png)</picture>

The star was 200 by 200, and fits into 60 by 60 at that size, since it was square.  The ticket's PNG has an alpha channel already, so `rgba-image` gives it back as it is; a JPEG, or a grey PNG, would have been converted.

#### Stage 5: A Charting Library

A chart is a set of decisions before it's a picture: what range of the data to show, where the ticks go and what they say, how much room the labels need, and where every series, label and legend goes.  Margrethe makes all of them in one function, `layout-chart`, which turns a chart's description into a list of shapes and text, with every position worked out; nothing in it draws, so it can be tested and looked at in the REPL, and any backend can draw the result.

The ticks are the subtle part.  The range of the data is rarely a nice one, such as 3 to 97, and ticks at 3, 26.5, 50, 73.5 and 97 are exact, and useless.  Paul Heckbert's algorithm, in *Graphics Gems* (1990), finds nice ones: round the range up to a *nice number*, 1, 2 or 5 times a power of ten; divide it by one less than the number of ticks you'd like, and round that to the nearest nice number, which is the spacing; and start and end at the multiples of the spacing just outside the data, so 3 to 97 gets ticks every 20, from 0 to 100.  Margrethe keeps every tick exact, as a rational, since a tick at 0.1 as a float isn't quite a tenth, and labels it with as many decimal places as the spacing needs.

A *scale* maps the data's range onto the page's; the Y axis's runs from the bottom of the plot to its top, since the page's Y goes down and the data's goes up.  A logarithmic scale maps the logarithms of the values, so each power of ten gets the same room, and puts its ticks at the powers of ten.

The colours of the series come from Masataka Okabe and Kei Ito's palette, which was chosen so that people with any of the common kinds of colour blindness can still tell the colours apart.

##### In the File

Add `(:file "scales")` and `(:file "charts")` after `(:file "bitmaps")` in the main system's components in `margrethe.asd`, and `(:file "charts")` after `(:file "bitmaps")` in the test system's, and the new exports to `src/package.lisp`:

```lisp
   ;; Scales and charts
   #:nice-number
   #:nice-ticks
   #:tick-label
   #:make-scale
   #:scale-position
   #:scale-ticks
   #:chart-error
   #:make-series
   #:make-chart
   #:layout-chart))
```

Create `src/scales.lisp`:

```lisp
;;;; src/scales.lisp
;;;;
;;;; Scales from data to the page, and nice tick marks for them, by Paul
;;;; Heckbert's algorithm from Graphics Gems (1990).

(in-package #:margrethe)

(defun nice-number (x round)
  "Return a nice number near X, a positive number: 1, 2 or 5 times a power of ten, or 10 times one.  With ROUND, the nearest one; without it, the smallest one that isn't less than X.  The result is exact, a rational, whatever X was."
  (let* ((exponent (floor (log x 10)))
         (power (expt 10 exponent))
         (fraction (/ x power)))
    (* power
       (if round
           (cond ((< fraction 1.5) 1)
                 ((< fraction 3) 2)
                 ((< fraction 7) 5)
                 (t 10))
           (cond ((<= fraction 1) 1)
                 ((<= fraction 2) 2)
                 ((<= fraction 5) 5)
                 (t 10))))))

(defun nice-ticks (low high &key (count 5))
  "Return a list of about COUNT nice tick values that cover LOW to HIGH, from the first multiple of the tick spacing at or below LOW to the first at or above HIGH, and the spacing.  Every value is exact."
  (when (= low high)
    (setf low (- low 1/2)
          high (+ high 1/2)))
  (let* ((range (nice-number (- high low) nil))
         (spacing (nice-number (/ range (max 1 (1- count))) t))
         (first (* spacing (floor low spacing)))
         (last (* spacing (ceiling high spacing))))
    (values (loop for tick = first then (+ tick spacing)
                  while (<= tick last)
                  collect tick)
            spacing)))

(defun log-ticks (low high)
  "Return the powers of ten that cover LOW to HIGH, both positive, from the one at or below LOW to the one at or above HIGH."
  (loop for exponent from (floor (log low 10)) to (ceiling (log high 10))
        collect (expt 10 exponent)))

(defun tick-label (value spacing)
  "Return VALUE as text, with as many decimal places as SPACING, the distance between ticks, needs, and none if it needs none."
  (let ((places (max 0 (- (floor (log spacing 10))))))
    (if (zerop places)
        (format nil "~d" (round value))
        (format nil "~,vf" places (float value 1d0)))))

(defclass scale ()
  ((low :initarg :low :reader scale-low)
   (high :initarg :high :reader scale-high)
   (start :initarg :start :reader scale-start)
   (end :initarg :end :reader scale-end)
   (kind :initarg :kind :initform :linear :reader scale-kind))
  (:documentation "A mapping from the data's values, LOW to HIGH, to positions on the page, START to END, which is linear, or :LOG, by the logarithm of the value."))

(defun make-scale (low high start end &key (kind :linear))
  "Return a scale from LOW to HIGH in the data, onto START to END on the page, of KIND, :LINEAR or :LOG."
  (when (and (eq kind :log) (not (plusp low)))
    (error "A logarithmic scale can't show ~a, which isn't positive." low))
  (make-instance 'scale :low low :high high :start start :end end :kind kind))

(defun scale-position (scale value)
  "Return the position on the page of VALUE, by SCALE."
  (flet ((transform (x)
           (if (eq (scale-kind scale) :log) (log x 10) x)))
    (let ((low (transform (scale-low scale)))
          (high (transform (scale-high scale))))
      (+ (scale-start scale)
         (* (- (scale-end scale) (scale-start scale))
            (/ (- (transform value) low) (- high low)))))))

(defun scale-ticks (low high kind &key (count 5))
  "Return the ticks for data from LOW to HIGH on a scale of KIND, as a list of (VALUE . LABEL), and the lowest and highest of them, which the scale should run between."
  (if (eq kind :log)
      (let ((ticks (log-ticks low high)))
        (values (mapcar (lambda (tick) (cons tick (tick-label tick tick))) ticks)
                (first ticks)
                (car (last ticks))))
      (multiple-value-bind (ticks spacing) (nice-ticks low high :count count)
        (values (mapcar (lambda (tick) (cons tick (tick-label tick spacing))) ticks)
                (first ticks)
                (car (last ticks))))))
```

Create `src/charts.lisp`.  `make-chart` checks the description when the chart is made, so that a chart that can't be drawn is refused before any work is done on it, with a `chart-error` that says why.  `layout-chart` measures the widest label on each axis before it decides where the plot goes, so that the labels always fit.

```lisp
;;;; src/charts.lisp
;;;;
;;;; Charts as data: a chart's description, and its layout as a list of
;;;; shapes and text, which any backend can draw.

(in-package #:margrethe)

(defparameter *palette*
  '((0 114/255 178/255) (230/255 159/255 0) (0 158/255 115/255)
    (213/255 94/255 0) (86/255 180/255 233/255) (204/255 121/255 167/255) (0 0 0))
  "The colours of the series, in order: Masataka Okabe and Kei Ito's palette, which people with any common kind of colour blindness can tell apart, without its yellow, which is too pale on white.")

(defparameter *ink* '(1/5 1/5 1/5)
  "The colour of the axes, ticks, labels and title.")

(defparameter *grid* '(9/10 9/10 9/10)
  "The colour of the grid lines.")

(define-condition chart-error (error)
  ((reason :initarg :reason :reader chart-error-reason))
  (:report (lambda (condition stream)
             (format stream "Margrethe can't draw that chart: ~a."
                     (chart-error-reason condition))))
  (:documentation "Signalled when a chart's description doesn't make sense, such as a series with no points."))

(defclass series ()
  ((name :initarg :name :reader series-name)
   (points :initarg :points :reader series-points))
  (:documentation "A named series of points, each (X . Y), where X is a number, or a category's name for a bar chart."))

(defclass chart ()
  ((kind :initarg :kind :reader chart-kind)
   (title :initarg :title :reader chart-title)
   (x-label :initarg :x-label :reader chart-x-label)
   (y-label :initarg :y-label :reader chart-y-label)
   (y-scale :initarg :y-scale :reader chart-y-scale)
   (series :initarg :series :reader chart-series)
   (width :initarg :width :reader chart-width)
   (height :initarg :height :reader chart-height)
   (font-size :initarg :font-size :reader chart-font-size))
  (:documentation "A description of a chart: its KIND, :LINE, :BAR or :SCATTER, its title and axis labels, the kind of its Y scale, :LINEAR or :LOG, its series, and its size."))

(defun make-series (name points)
  "Return a series called NAME, with POINTS, a list of (X . Y)."
  (make-instance 'series :name name :points points))

(defun make-chart (series &key (kind :line) title x-label y-label (y-scale :linear)
                               (width 640) (height 400) (font-size 12))
  "Return a chart of SERIES, a list of series, checking that it can be drawn."
  (unless (member kind '(:line :bar :scatter))
    (error 'chart-error :reason (format nil "there's no kind of chart called ~(~a~)" kind)))
  (unless (member y-scale '(:linear :log))
    (error 'chart-error :reason (format nil "there's no scale called ~(~a~)" y-scale)))
  (when (or (null series) (some (lambda (one) (null (series-points one))) series))
    (error 'chart-error :reason "every chart needs a series, and every series a point"))
  (unless (every (lambda (one)
                   (every (lambda (point)
                            (and (realp (cdr point))
                                 (if (eq kind :bar) (stringp (car point)) (realp (car point)))))
                          (series-points one)))
                 series)
    (error 'chart-error :reason (if (eq kind :bar)
                                    "a bar chart's points need a category's name and a number"
                                    "every point needs two numbers")))
  (when (and (eq y-scale :log)
             (some (lambda (one) (some (lambda (point) (not (plusp (cdr point)))) (series-points one)))
                   series))
    (error 'chart-error :reason "a logarithmic scale can only show positive values"))
  (make-instance 'chart :kind kind :title title :x-label x-label :y-label y-label
                        :y-scale y-scale :series series :width width :height height
                        :font-size font-size))

(defun all-points (chart)
  "Return every point of every series of CHART, in one list."
  (loop for series in (chart-series chart)
        append (series-points series)))

(defun categories (chart)
  "Return the names of the categories of CHART, a bar chart, in the order they first appear."
  (remove-duplicates (mapcar #'car (all-points chart)) :test #'string= :from-end t))

(defun series-colour (index)
  "Return the colour of the series at INDEX, from the palette, starting again after the last."
  (nth (mod index (length *palette*)) *palette*))

(defun legend-width (chart size)
  "Return how wide CHART's legend is, with its text at SIZE: a swatch, a gap, and its widest name; or 0 when there's only one series, which needs no legend."
  (if (< (length (chart-series chart)) 2)
      0
      (+ size 6 (reduce #'max (chart-series chart)
                        :key (lambda (series) (text-width (series-name series) size))))))

(defun layout-chart (chart)
  "Return CHART laid out as a list of shapes and text, in the order to draw them, each a list starting with :RECTANGLE, :LINE, :POLYLINE, :CIRCLE or :TEXT.  Positions are on a page of the chart's width and height, from its top left corner, with Y downwards."
  (let* ((size (chart-font-size chart))
         (width (chart-width chart))
         (height (chart-height chart))
         (points (all-points chart))
         (bar (eq (chart-kind chart) :bar))
         (y-values (mapcar #'cdr points))
         (y-low (if (and bar (eq (chart-y-scale chart) :linear))
                    (min 0 (reduce #'min y-values))
                    (reduce #'min y-values)))
         (y-high (reduce #'max y-values))
         (shapes '()))
    (multiple-value-bind (y-ticks y-first y-last)
        (scale-ticks y-low y-high (chart-y-scale chart))
      (let* ((label-width (reduce #'max y-ticks :key (lambda (tick) (text-width (cdr tick) size))))
             (left (+ 12 label-width 8 (if (chart-y-label chart) (+ size 8) 0)))
             (right (- width 12 (let ((legend (legend-width chart size)))
                                  (if (plusp legend) (+ legend 12) 0))))
             (top (+ 12 (if (chart-title chart) (* 2 size) 0)))
             (bottom (- height 12 size 8 (if (chart-x-label chart) (+ size 8) 0)))
             (y-scale (make-scale y-first y-last bottom top :kind (chart-y-scale chart))))
        (flet ((add (shape) (push shape shapes)))
          (add `(:rectangle 0 0 ,width ,height :colour (1 1 1)))
          ;; The Y axis's grid lines and labels.
          (loop for (value . label) in y-ticks
                for y = (scale-position y-scale value)
                do (add `(:line ,left ,y ,right ,y :colour ,*grid* :width 1))
                   (add `(:text ,(- left 8) ,(+ y (/ size 3)) ,label
                          :size ,size :colour ,*ink* :anchor :end)))
          ;; The X axis, and the series.
          (if bar
              (let* ((names (categories chart))
                     (band (/ (- right left) (length names)))
                     (count (length (chart-series chart)))
                     (bar-width (/ (* band 7/10) count))
                     (base (scale-position y-scale (max y-first (min 0 y-last)))))
                (loop for name in names
                      for i from 0
                      for centre = (+ left (* band (+ i 1/2)))
                      do (add `(:text ,centre ,(+ bottom 8 size) ,name
                                :size ,size :colour ,*ink* :anchor :middle)))
                (loop for series in (chart-series chart)
                      for s from 0
                      do (loop for (name . value) in (series-points series)
                               for i = (position name names :test #'string=)
                               for x = (+ left (* band i) (* band 3/20) (* s bar-width))
                               for y = (scale-position y-scale value)
                               do (add `(:rectangle ,x ,(min y base) ,bar-width ,(abs (- base y))
                                         :colour ,(series-colour s))))))
              (multiple-value-bind (x-ticks x-first x-last)
                  (scale-ticks (reduce #'min points :key #'car) (reduce #'max points :key #'car) :linear)
                (let ((x-scale (make-scale x-first x-last left right)))
                  (loop for (value . label) in x-ticks
                        for x = (scale-position x-scale value)
                        do (add `(:line ,x ,bottom ,x ,(+ bottom 4) :colour ,*ink* :width 1))
                           (add `(:text ,x ,(+ bottom 8 size) ,label
                                  :size ,size :colour ,*ink* :anchor :middle)))
                  (loop for series in (chart-series chart)
                        for s from 0
                        for positions = (mapcar (lambda (point)
                                                  (cons (scale-position x-scale (car point))
                                                        (scale-position y-scale (cdr point))))
                                                (sort (copy-list (series-points series)) #'< :key #'car))
                        do (if (eq (chart-kind chart) :line)
                               (add `(:polyline ,positions :colour ,(series-colour s) :width 2))
                               (dolist (position positions)
                                 (add `(:circle ,(car position) ,(cdr position) 3
                                        :colour ,(series-colour s)))))))))
          (add `(:line ,left ,bottom ,right ,bottom :colour ,*ink* :width 1))
          (add `(:line ,left ,top ,left ,bottom :colour ,*ink* :width 1))
          ;; The title, the axes' labels, and the legend.
          (when (chart-title chart)
            (add `(:text ,(/ (+ left right) 2) ,(+ 12 size) ,(chart-title chart)
                   :size ,(* 6/5 size) :colour ,*ink* :anchor :middle)))
          (when (chart-x-label chart)
            (add `(:text ,(/ (+ left right) 2) ,(- height 12) ,(chart-x-label chart)
                   :size ,size :colour ,*ink* :anchor :middle)))
          (when (chart-y-label chart)
            (add `(:text ,(+ 12 size) ,(/ (+ top bottom) 2) ,(chart-y-label chart)
                   :size ,size :colour ,*ink* :anchor :middle :angle -90)))
          (when (> (length (chart-series chart)) 1)
            (loop for series in (chart-series chart)
                  for s from 0
                  for y = (+ top (* s (+ size 6)))
                  do (add `(:rectangle ,(+ right 12) ,y ,size ,size :colour ,(series-colour s)))
                     (add `(:text ,(+ right 12 size 6) ,(+ y size -1) ,(series-name series)
                            :size ,size :colour ,*ink* :anchor :start)))))))
    (nreverse shapes)))
```

Create `tests/charts.lisp`:

```lisp
;;;; tests/charts.lisp

(in-package #:margrethe/tests)

(in-suite margrethe)

(test nice-ticks
  "Nice ticks are 1, 2 or 5 times a power of ten apart, exact, and cover the data."
  (is (equal '(0 20 40 60 80 100) (nice-ticks 3 97)))
  (is (equal '(-1 0 1 2) (nice-ticks -0.8 1.3)))
  (is (equal '(0 1/5 2/5 3/5 4/5 1) (nice-ticks 0 1)))
  (is (equal '("0.0" "0.2" "0.4") (mapcar (lambda (tick) (tick-label tick 1/5)) '(0 1/5 2/5)))))

(test scales
  "A linear scale maps its ends to the page's, upside down if the page's are, and a logarithmic one maps powers of ten evenly."
  (let ((scale (make-scale 0 100 300 50)))
    (is (= 300 (scale-position scale 0)))
    (is (= 175 (scale-position scale 50))))
  (let ((scale (make-scale 1 1000 0 300 :kind :log)))
    (is (< (abs (- 100 (scale-position scale 10))) 1d-9))))

(test chart-errors
  "A chart that can't be drawn is refused when it's made, not when it's drawn."
  (signals chart-error (make-chart '()))
  (signals chart-error (make-chart (list (make-series "a" '((1 . 2)))) :kind :pie))
  (signals chart-error (make-chart (list (make-series "a" '((1 . 0)))) :y-scale :log))
  (signals chart-error (make-chart (list (make-series "a" '((1 . 2)))) :kind :bar)))

(test layout
  "A line chart of two series lays out two polylines and a legend."
  (let ((shapes (layout-chart (make-chart (list (make-series "a" '((0 . 1) (1 . 2)))
                                                (make-series "b" '((0 . 2) (1 . 1))))))))
    (is (= 2 (count :polyline shapes :key #'first)))
    (is (find "b" shapes :key (lambda (shape) (and (eq (first shape) :text) (fourth shape)))
                         :test #'equal))))
```

##### In the REPL

```lisp
(ql:quickload "margrethe")

(in-package :margrethe)

(nice-number 87 nil)

(nice-number 87 t)

(nice-number 0.037 t)

(nice-ticks 3 97)

(nice-ticks 0.013 0.087)

(mapcar (lambda (tick) (tick-label tick 1/100)) (nice-ticks 0.013 0.087))

(scale-ticks 1 5000 :log)

(defparameter *scale* (make-scale 0 100 300 50))

(list (scale-position *scale* 0) (scale-position *scale* 25) (scale-position *scale* 100))

(defparameter *chart*
  (make-chart (list (make-series "Konge Knut" '((1 . 3) (2 . 5) (3 . 4)))
                    (make-series "The other ship" '((1 . 2) (2 . 5/2) (3 . 6))))
              :title "Passengers" :width 400 :height 240))

(subseq (layout-chart *chart*) 0 6)

(remove-if-not (lambda (shape) (member (first shape) '(:polyline :rectangle))) (layout-chart *chart*))

(make-chart (list (make-series "a" '((1 . 0) (2 . 10)))) :y-scale :log)

(ql:quickload "margrethe/tests")

(asdf:test-system "margrethe")
```

##### What You Should See

```
* (ql:quickload "margrethe")
To load "margrethe":
  Load 1 ASDF system:
    margrethe
; Loading "margrethe"
..................................................
[package margrethe]...
("margrethe")

* (in-package :margrethe)
#<PACKAGE "MARGRETHE">

* (nice-number 87 nil)
100

* (nice-number 87 t)
100

* (nice-number 0.037 t)
1/20

* (nice-ticks 3 97)
(0 20 40 60 80 100)
20

* (nice-ticks 0.013 0.087)
(0 1/50 1/25 3/50 2/25 1/10)
1/50

* (mapcar (lambda (tick) (tick-label tick 1/100)) (nice-ticks 0.013 0.087))
("0.00" "0.02" "0.04" "0.06" "0.08" "0.10")

* (scale-ticks 1 5000 :log)
((1 . "1") (10 . "10") (100 . "100") (1000 . "1000") (10000 . "10000"))
1
10000

* (defparameter *scale* (make-scale 0 100 300 50))
*SCALE*

* (list (scale-position *scale* 0) (scale-position *scale* 25) (scale-position *scale* 100))
(300 475/2 50)

* (defparameter *chart*
    (make-chart (list (make-series "Konge Knut" '((1 . 3) (2 . 5) (3 . 4)))
                      (make-series "The other ship" '((1 . 2) (2 . 5/2) (3 . 6))))
                :title "Passengers" :width 400 :height 240))
*CHART*

* (subseq (layout-chart *chart*) 0 6)
((:RECTANGLE 0 0 400 240 :COLOUR (1 1 1))
 (:LINE 14149/512 208 138893/512 208 :COLOUR (9/10 9/10 9/10) :WIDTH 1)
 (:TEXT 10053/512 212 "2" :SIZE 12 :COLOUR (1/5 1/5 1/5) :ANCHOR :END)
 (:LINE 14149/512 165 138893/512 165 :COLOUR (9/10 9/10 9/10) :WIDTH 1)
 (:TEXT 10053/512 169 "3" :SIZE 12 :COLOUR (1/5 1/5 1/5) :ANCHOR :END)
 (:LINE 14149/512 122 138893/512 122 :COLOUR (9/10 9/10 9/10) :WIDTH 1))

* (remove-if-not (lambda (shape) (member (first shape) '(:polyline :rectangle))) (layout-chart *chart*))
((:RECTANGLE 0 0 400 240 :COLOUR (1 1 1))
 (:POLYLINE ((14149/512 . 165) (76521/512 . 79) (138893/512 . 122)) :COLOUR
  (0 38/85 178/255) :WIDTH 2)
 (:POLYLINE ((14149/512 . 208) (76521/512 . 373/2) (138893/512 . 36)) :COLOUR
  (46/51 53/85 0) :WIDTH 2)
 (:RECTANGLE 145037/512 36 12 12 :COLOUR (0 38/85 178/255))
 (:RECTANGLE 145037/512 54 12 12 :COLOUR (46/51 53/85 0)))

* (make-chart (list (make-series "a" '((1 . 0) (2 . 10)))) :y-scale :log)
;; Error (CHART-ERROR): Margrethe can't draw that chart: a logarithmic scale can only show positive values.

* (ql:quickload "margrethe/tests")
To load "margrethe/tests":
  Load 1 ASDF system:
    margrethe/tests
; Loading "margrethe/tests"
[package margrethe/tests].
("margrethe/tests")

* (asdf:test-system "margrethe")

Running test suite MARGRETHE
 Running test WHOLE-PIXELS ....
 Running test HALF-PIXEL .
 Running test WINDING-RULES ..
 Running test TEXT-WIDTH-HOLDS-THE-INK ..
 Running test KERNING .
 Running test MISSING-FONT .
 Running test CAIRO-FILES ....
 Running test FIT-KEEPS-PROPORTIONS .
 Running test OVERLAY-BLENDS ..
 Running test RASTER-ROUND-TRIP .
 Running test NICE-TICKS ....
 Running test SCALES ...
 Running test CHART-ERRORS ....
 Running test LAYOUT ..
 Did 32 checks.
    Pass: 32 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

`nice-number` rounds 87 up to 100, and to 100 at the nearest too, and 0.037 to 1/20, exactly.  The ticks for 0.013 to 0.087 are every 1/50, and their labels need two decimal places.  The layout is a list of plain data, in the order to draw it: a white background, the grid lines and their labels, the ticks along the X axis, the two series as polylines, the axes, the title, and the legend's swatches and names.  Every position is a rational, since the scales and the measurements are exact; a backend rounds them when it has to.

#### Stage 6: One Protocol, Every Format

A layout is only a list until something draws it.  Margrethe draws it through a protocol of five generic functions, `draw-rectangle`, `draw-line`, `draw-polyline`, `draw-circle` and `draw-text`, and a sixth, `call-with-backend`, which makes a backend of a given kind, lets a function draw on it, and writes the file.  Each backend is a class with a method for each of them, as Chapter 3.4's interface layer had a backend for each toolkit, and `draw-shapes` goes through the layout and calls the right one for each shape.  A new format, or a new library, is a new class and six methods, and nothing else in Margrethe changes.

There are three backends: Vecto, which needs nothing outside Lisp, and only writes PNG; Cairo, which writes PNG, PDF and SVG, if Cairo is installed; and SVG, written directly with **cl-svg**, which needs nothing outside Lisp either.  Each one deals with its own differences: Vecto's Y axis goes up, so its backend turns every Y upside down; Cairo finds its font by name, through Fontconfig, so its backend asks for the font that Margrethe measures with; and cl-svg writes text exactly as it's given, without escaping the characters that mean something in XML, so its backend escapes them itself.  That last one matters most: a title with `<` or `&` in it would otherwise make the file invalid, and once the service in Stage 7 takes titles from anyone on the network, a title such as `<script>` would become part of the page that showed the SVG.

Every backend places text from Margrethe's own measurement, with `anchored-x`, so a label lands in the same place in every format, whether or not the backend could measure it.

##### In the File

Add `"vecto"` and `"cl-svg"` to the main system's dependencies in `margrethe.asd`, `(:file "protocol")` and `(:file "backends")` after `(:file "charts")` in its components, and `(:file "backends")` after `(:file "charts")` in the test system's; and add the new exports to `src/package.lisp`:

```lisp
   ;; The drawing protocol and its backends
   #:backend
   #:draw-rectangle
   #:draw-line
   #:draw-polyline
   #:draw-circle
   #:draw-text
   #:call-with-backend
   #:draw-shapes
   #:render-chart))
```

Create `src/protocol.lisp`:

```lisp
;;;; src/protocol.lisp
;;;;
;;;; The drawing protocol: what every backend must draw, and the
;;;; functions that draw a chart's layout on any of them.

(in-package #:margrethe)

(defclass backend ()
  ((width :initarg :width :reader backend-width)
   (height :initarg :height :reader backend-height)
   (font :initarg :font :initform (find-font) :reader backend-font))
  (:documentation "Something that a chart can be drawn on, WIDTH by HEIGHT, with positions from its top left corner and Y downwards, whatever the format underneath uses, and text in the TrueType font at FONT."))

(defgeneric draw-rectangle (backend x y width height colour)
  (:documentation "Fill the rectangle from X and Y, its top left corner, WIDTH wide and HEIGHT high, with COLOUR, a list of red, green and blue from 0 to 1."))

(defgeneric draw-line (backend x1 y1 x2 y2 colour width)
  (:documentation "Stroke a line from X1 and Y1 to X2 and Y2, WIDTH wide, in COLOUR."))

(defgeneric draw-polyline (backend points colour width)
  (:documentation "Stroke a line through POINTS, a list of (X . Y), WIDTH wide, in COLOUR, with round joins."))

(defgeneric draw-circle (backend x y radius colour)
  (:documentation "Fill a circle of RADIUS centred on X and Y with COLOUR."))

(defgeneric draw-text (backend x y string size colour anchor angle)
  (:documentation "Draw STRING at SIZE in COLOUR, with its baseline through Y, and X at its start, its middle or its end, as ANCHOR says, :START, :MIDDLE or :END, turned by ANGLE degrees about that point, anticlockwise for a negative ANGLE, since Y is downwards."))

(defgeneric call-with-backend (kind path width height function)
  (:documentation "Make a backend of KIND, :VECTO, :CAIRO or :SVG, WIDTH by HEIGHT, call FUNCTION with it, and write what was drawn to PATH, in the format that PATH's type names.  Return PATH."))

(defun anchored-x (x string size anchor font)
  "Return where STRING, set at SIZE in FONT, starts, if X is at its start, its middle or its end, as ANCHOR says.  Every backend places its text with this, from Margrethe's own measurement, so that the text lands in the same place in every format."
  (ecase anchor
    (:start x)
    (:middle (- x (/ (text-width string size font) 2)))
    (:end (- x (text-width string size font)))))

(defun draw-shapes (backend shapes)
  "Draw SHAPES, from LAYOUT-CHART, on BACKEND, in order."
  (dolist (shape shapes)
    (destructuring-bind (kind &rest arguments) shape
      (ecase kind
        (:rectangle
         (destructuring-bind (x y width height &key colour) arguments
           (draw-rectangle backend x y width height colour)))
        (:line
         (destructuring-bind (x1 y1 x2 y2 &key colour (width 1)) arguments
           (draw-line backend x1 y1 x2 y2 colour width)))
        (:polyline
         (destructuring-bind (points &key colour (width 1)) arguments
           (draw-polyline backend points colour width)))
        (:circle
         (destructuring-bind (x y radius &key colour) arguments
           (draw-circle backend x y radius colour)))
        (:text
         (destructuring-bind (x y string &key size colour (anchor :start) (angle 0)) arguments
           (draw-text backend x y string size colour anchor angle)))))))

(defun default-backend (path)
  "Return the backend for PATH when none is given: Vecto for PNG, since it needs no foreign library, and Cairo for PDF and SVG."
  (if (eq (format-from-path path) :png) :vecto :cairo))

(defun render-chart (chart path &key (backend (default-backend path)))
  "Draw CHART on BACKEND, and write it to PATH, in the format that PATH's type names.  Return PATH."
  (call-with-backend backend path (chart-width chart) (chart-height chart)
                     (lambda (target)
                       (draw-shapes target (layout-chart chart)))))
```

Create `src/backends.lisp`:

```lisp
;;;; src/backends.lisp
;;;;
;;;; Three backends for the drawing protocol: Vecto, for PNG; Cairo, for
;;;; PNG, PDF and SVG; and cl-svg, for SVG written directly.

(in-package #:margrethe)

;;; Vecto, whose Y axis goes up, from the bottom left corner.

(defclass vecto-backend (backend) ()
  (:documentation "A backend that draws with Vecto, inside its canvas, and writes PNG."))

(defun flip (backend y)
  "Return Y, from the top of BACKEND, as Vecto's Y, from its bottom."
  (- (backend-height backend) y))

(defmethod call-with-backend ((kind (eql :vecto)) path width height function)
  (unless (eq (format-from-path path) :png)
    (error "Vecto only writes PNG, not ~a." (pathname-type path)))
  (vecto:with-canvas (:width (round width) :height (round height))
    (funcall function (make-instance 'vecto-backend :width width :height height))
    (vecto:save-png path))
  path)

(defmethod draw-rectangle ((backend vecto-backend) x y width height colour)
  (apply #'vecto:set-rgb-fill colour)
  (vecto:rectangle x (flip backend (+ y height)) width height)
  (vecto:fill-path))

(defmethod draw-line ((backend vecto-backend) x1 y1 x2 y2 colour width)
  (apply #'vecto:set-rgb-stroke colour)
  (vecto:set-line-width width)
  (vecto:move-to x1 (flip backend y1))
  (vecto:line-to x2 (flip backend y2))
  (vecto:stroke))

(defmethod draw-polyline ((backend vecto-backend) points colour width)
  (apply #'vecto:set-rgb-stroke colour)
  (vecto:set-line-width width)
  (vecto:set-line-join :round)
  (vecto:move-to (car (first points)) (flip backend (cdr (first points))))
  (dolist (point (rest points))
    (vecto:line-to (car point) (flip backend (cdr point))))
  (vecto:stroke))

(defmethod draw-circle ((backend vecto-backend) x y radius colour)
  (apply #'vecto:set-rgb-fill colour)
  (vecto:centered-circle-path x (flip backend y) radius)
  (vecto:fill-path))

(defmethod draw-text ((backend vecto-backend) x y string size colour anchor angle)
  (vecto:with-graphics-state
    (apply #'vecto:set-rgb-fill colour)
    (vecto:set-font (vecto:get-font (backend-font backend)) size)
    (vecto:translate x (flip backend y))
    ;; Vecto turns anticlockwise for a positive angle, with Y upwards.
    (vecto:rotate-degrees (- angle))
    (vecto:draw-string (anchored-x 0 string size anchor (backend-font backend)) 0 string)))

;;; Cairo, whose Y axis goes down, as Margrethe's does.

(defclass cairo-backend (backend) ()
  (:documentation "A backend that draws with Cairo, through cl-cairo2, and writes PNG, PDF or SVG."))

(defmethod call-with-backend ((kind (eql :cairo)) path width height function)
  (call-with-cairo-file path width height
                        (lambda ()
                          (funcall function (make-instance 'cairo-backend :width width :height height)))))

(defmethod draw-rectangle ((backend cairo-backend) x y width height colour)
  (apply #'cairo:set-source-rgb colour)
  (cairo:rectangle x y width height)
  (cairo:fill-path))

(defmethod draw-line ((backend cairo-backend) x1 y1 x2 y2 colour width)
  (apply #'cairo:set-source-rgb colour)
  (cairo:set-line-width width)
  (cairo:move-to x1 y1)
  (cairo:line-to x2 y2)
  (cairo:stroke))

(defmethod draw-polyline ((backend cairo-backend) points colour width)
  (apply #'cairo:set-source-rgb colour)
  (cairo:set-line-width width)
  (cairo:set-line-join :round)
  (cairo:move-to (car (first points)) (cdr (first points)))
  (dolist (point (rest points))
    (cairo:line-to (car point) (cdr point)))
  (cairo:stroke))

(defmethod draw-circle ((backend cairo-backend) x y radius colour)
  (apply #'cairo:set-source-rgb colour)
  (cairo:arc x y radius 0 (* 2 pi))
  (cairo:fill-path))

(defmethod draw-text ((backend cairo-backend) x y string size colour anchor angle)
  (cairo:save)
  (apply #'cairo:set-source-rgb colour)
  ;; Cairo finds the font by its family name, through Fontconfig, so the
  ;; family must be the one that Margrethe measures with.
  (cairo:select-font-face "DejaVu Sans" :normal :normal)
  (cairo:set-font-size size)
  (cairo:translate x y)
  (cairo:rotate (* angle (/ pi 180)))
  (cairo:move-to (anchored-x 0 string size anchor (backend-font backend)) 0)
  (cairo:show-text string)
  (cairo:restore))

;;; SVG, written with cl-svg.

(defclass svg-backend (backend)
  ((scene :initarg :scene :reader svg-scene))
  (:documentation "A backend that writes SVG itself, with cl-svg, and needs no foreign library."))

(defun svg-colour (colour)
  "Return COLOUR as an SVG colour, such as rgb(0,114,178)."
  (format nil "rgb(~{~d~^,~})" (mapcar (lambda (value) (round (* 255 value))) colour)))

(defun svg-number (number)
  "Return NUMBER as SVG text, with at most two decimal places, since SVG has no rationals."
  (let ((text (format nil "~,2f" (float number 1d0))))
    (string-right-trim "." (if (find #\. text) (string-right-trim "0" text) text))))

(defun escape-xml (string)
  "Return STRING with the characters that XML gives a meaning to replaced by their entities, since cl-svg writes text as it's given."
  (with-output-to-string (out)
    (loop for char across string
          do (case char
               (#\& (write-string "&amp;" out))
               (#\< (write-string "&lt;" out))
               (#\> (write-string "&gt;" out))
               (#\" (write-string "&quot;" out))
               (t (write-char char out))))))

(defmethod call-with-backend ((kind (eql :svg)) path width height function)
  (unless (eq (format-from-path path) :svg)
    (error "The SVG backend only writes SVG, not ~a." (pathname-type path)))
  (let ((scene (svg:make-svg-toplevel 'svg:svg-1.1-toplevel
                                      :width (svg-number width) :height (svg-number height))))
    (funcall function (make-instance 'svg-backend :width width :height height :scene scene))
    (with-open-file (out path :direction :output :if-exists :supersede :external-format :utf-8)
      (svg:stream-out out scene)))
  path)

(defmethod draw-rectangle ((backend svg-backend) x y width height colour)
  (svg:draw (svg-scene backend) (:rect :x (svg-number x) :y (svg-number y)
                                       :width (svg-number width) :height (svg-number height))
            :fill (svg-colour colour)))

(defmethod draw-line ((backend svg-backend) x1 y1 x2 y2 colour width)
  (svg:draw (svg-scene backend) (:line :x1 (svg-number x1) :y1 (svg-number y1)
                                       :x2 (svg-number x2) :y2 (svg-number y2))
            :stroke (svg-colour colour) :stroke-width (svg-number width)))

(defmethod draw-polyline ((backend svg-backend) points colour width)
  (svg:draw (svg-scene backend)
            (:polyline :points (format nil "~{~a~^ ~}"
                                       (mapcar (lambda (point)
                                                 (format nil "~a,~a" (svg-number (car point))
                                                         (svg-number (cdr point))))
                                               points)))
            :fill "none" :stroke (svg-colour colour) :stroke-width (svg-number width)
            :stroke-linejoin "round"))

(defmethod draw-circle ((backend svg-backend) x y radius colour)
  (svg:draw (svg-scene backend) (:circle :cx (svg-number x) :cy (svg-number y)
                                         :r (svg-number radius))
            :fill (svg-colour colour)))

(defmethod draw-text ((backend svg-backend) x y string size colour anchor angle)
  (let ((start (anchored-x x string size anchor (backend-font backend))))
    (svg:text (svg-scene backend)
        (:x (svg-number start) :y (svg-number y) :font-size (svg-number size)
         :font-family "DejaVu Sans, sans-serif" :fill (svg-colour colour)
         :transform (format nil "rotate(~a ~a ~a)" (svg-number angle) (svg-number x) (svg-number y)))
      (escape-xml string))))
```

Create `tests/backends.lisp`:

```lisp
;;;; tests/backends.lisp

(in-package #:margrethe/tests)

(in-suite margrethe)

(defun sample-chart (&key (title "Passengers"))
  "Return a small line chart of two series, with TITLE."
  (make-chart (list (make-series "Konge Knut" '((1 . 3) (2 . 5) (3 . 4) (4 . 7)))
                    (make-series "The other ship" '((1 . 2) (2 . 5/2) (3 . 6) (4 . 5))))
              :title title :x-label "Day" :y-label "Hundreds"))

(test every-backend
  "Every backend writes the chart in every format that it can write."
  (loop for (backend . types) in '((:vecto "png") (:cairo "png" "pdf" "svg") (:svg "svg"))
        do (dolist (type types)
             (uiop:with-temporary-file (:pathname path :type type)
               (render-chart (sample-chart) path :backend backend)
               (is (< 1000 (with-open-file (stream path) (file-length stream))))))))

(test svg-escapes-text
  "Text with XML's special characters in it is escaped in SVG, so that the file is still XML, and the text is still text."
  (uiop:with-temporary-file (:pathname path :type "svg")
    (render-chart (sample-chart :title "<script>alert(1)</script> & co") path :backend :svg)
    (let ((text (uiop:read-file-string path)))
      (is (search "&lt;script&gt;alert(1)&lt;/script&gt; &amp; co" text))
      (is (null (search "<script>" text))))))

(test vecto-and-cairo-agree
  "Vecto and Cairo draw the same chart as PNG nearly alike: their fonts are hinted differently, and nothing else should differ."
  (uiop:with-temporary-file (:pathname vecto :type "png")
    (uiop:with-temporary-file (:pathname cairo :type "png")
      (render-chart (sample-chart) vecto :backend :vecto)
      (render-chart (sample-chart) cairo :backend :cairo)
      (is (< (difference (read-raster vecto) (read-raster cairo)) 2)))))
```

##### In the REPL

Draw one chart with every backend, in every format that each can write, and compare Vecto's PNG with Cairo's:

```lisp
(ql:quickload "margrethe")

(in-package :margrethe)

(defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "margrethe" "out/")))

(defparameter *chart*
  (make-chart (list (make-series "Konge Knut" '((1 . 3) (2 . 5) (3 . 4) (4 . 7)))
                    (make-series "The other ship" '((1 . 2) (2 . 5/2) (3 . 6) (4 . 5))))
              :title "Passengers" :x-label "Day" :y-label "Hundreds"))

(loop for (name backend) in '(("line-vecto.png" :vecto) ("line-cairo.png" :cairo)
                              ("line-cairo.pdf" :cairo) ("line-cairo.svg" :cairo)
                              ("line-svg.svg" :svg))
      do (render-chart *chart* (merge-pathnames name *out*) :backend backend))
```

```bash
$ cd out && ls -l line-* && xmllint --noout line-cairo.svg line-svg.svg && echo 'Both SVG files are well-formed XML.'
```

```lisp
(difference (read-raster (merge-pathnames "line-vecto.png" *out*))
            (read-raster (merge-pathnames "line-cairo.png" *out*)))

(render-chart (make-chart (list (make-series "2025" '(("Oslo" . 3) ("Bergen" . 5) ("Trondheim" . 2)))
                                (make-series "2026" '(("Oslo" . 4) ("Bergen" . 4) ("Trondheim" . 3))))
                          :kind :bar :title "Sailings")
              (merge-pathnames "bar.png" *out*))

(render-chart (make-chart (list (make-series "Readers" '((1 . 1) (2 . 30) (3 . 900) (4 . 5000))))
                          :kind :scatter :y-scale :log :title "Growth")
              (merge-pathnames "log.png" *out*))

(render-chart (make-chart (list (make-series "a" '((1 . 1) (2 . 2)))) :title "<b>Bold</b> & brave")
              (merge-pathnames "escaped.svg" *out*) :backend :svg)
```

```bash
$ grep -o '[^>]*Bold[^<]*' out/escaped.svg
```

```lisp
(render-chart *chart* (merge-pathnames "line.pdf" *out*) :backend :vecto)

(ql:quickload "margrethe/tests")

(asdf:test-system "margrethe")
```

##### What You Should See

```
* (ql:quickload "margrethe")
To load "margrethe":
  Load 1 ASDF system:
    margrethe
; Loading "margrethe"
..................................................
[package margrethe]......
("margrethe")

* (in-package :margrethe)
#<PACKAGE "MARGRETHE">

* (defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "margrethe" "out/")))
*OUT*

* (defparameter *chart*
    (make-chart (list (make-series "Konge Knut" '((1 . 3) (2 . 5) (3 . 4) (4 . 7)))
                      (make-series "The other ship" '((1 . 2) (2 . 5/2) (3 . 6) (4 . 5))))
                :title "Passengers" :x-label "Day" :y-label "Hundreds"))
*CHART*

* (loop for (name backend) in '(("line-vecto.png" :vecto) ("line-cairo.png" :cairo)
                                ("line-cairo.pdf" :cairo) ("line-cairo.svg" :cairo)
                                ("line-svg.svg" :svg))
        do (render-chart *chart* (merge-pathnames name *out*) :backend backend))
NIL

$ cd out && ls -l line-* && xmllint --noout line-cairo.svg line-svg.svg && echo 'Both SVG files are well-formed XML.'
-rw-rw-r-- 1 you you  8898 Dec 31 18:24 line-cairo.pdf
-rw-rw-r-- 1 you you 24125 Dec 31 18:24 line-cairo.png
-rw-rw-r-- 1 you you 38185 Dec 31 18:24 line-cairo.svg
-rw-rw-r-- 1 you you  4463 Dec 31 18:24 line-svg.svg
-rw-rw-r-- 1 you you 28239 Dec 31 18:24 line-vecto.png
Both SVG files are well-formed XML.

* (difference (read-raster (merge-pathnames "line-vecto.png" *out*))
              (read-raster (merge-pathnames "line-cairo.png" *out*)))
0.39710155
204

* (render-chart (make-chart (list (make-series "2025" '(("Oslo" . 3) ("Bergen" . 5) ("Trondheim" . 2)))
                                  (make-series "2026" '(("Oslo" . 4) ("Bergen" . 4) ("Trondheim" . 3))))
                            :kind :bar :title "Sailings")
                (merge-pathnames "bar.png" *out*))
#P"/home/you/quicklisp/local-projects/margrethe/out/bar.png"

* (render-chart (make-chart (list (make-series "Readers" '((1 . 1) (2 . 30) (3 . 900) (4 . 5000))))
                            :kind :scatter :y-scale :log :title "Growth")
                (merge-pathnames "log.png" *out*))
#P"/home/you/quicklisp/local-projects/margrethe/out/log.png"

* (render-chart (make-chart (list (make-series "a" '((1 . 1) (2 . 2)))) :title "<b>Bold</b> & brave")
                (merge-pathnames "escaped.svg" *out*) :backend :svg)
#P"/home/you/quicklisp/local-projects/margrethe/out/escaped.svg"

$ grep -o '[^>]*Bold[^<]*' out/escaped.svg
    &lt;b&gt;Bold&lt;/b&gt; &amp; brave

* (render-chart *chart* (merge-pathnames "line.pdf" *out*) :backend :vecto)
;; Error (SIMPLE-ERROR): Vecto only writes PNG, not pdf.

* (ql:quickload "margrethe/tests")
To load "margrethe/tests":
  Load 1 ASDF system:
    margrethe/tests
; Loading "margrethe/tests"
[package margrethe/tests].
("margrethe/tests")

* (asdf:test-system "margrethe")

Running test suite MARGRETHE
 Running test WHOLE-PIXELS ....
 Running test HALF-PIXEL .
 Running test WINDING-RULES ..
 Running test TEXT-WIDTH-HOLDS-THE-INK ..
 Running test KERNING .
 Running test MISSING-FONT .
 Running test CAIRO-FILES ....
 Running test FIT-KEEPS-PROPORTIONS .
 Running test OVERLAY-BLENDS ..
 Running test RASTER-ROUND-TRIP .
 Running test NICE-TICKS ....
 Running test SCALES ...
 Running test CHART-ERRORS ....
 Running test LAYOUT ..
 Running test EVERY-BACKEND .....
 Running test SVG-ESCAPES-TEXT ..
 Running test VECTO-AND-CAIRO-AGREE .
 Did 40 checks.
    Pass: 40 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

<picture>![A line chart titled "Passengers", with Hundreds up the side and Day along the bottom: a blue line for the Konge Knut, through 3, 5, 4 and 7, and an orange one for the other ship, through 2, 2.5, 6 and 5, with grid lines at every half, and a legend on the right.](/static/img/3-08-02-line.png)</picture>

<picture>![A bar chart titled "Sailings": pairs of blue and orange bars for 2025 and 2026 over Oslo, Bergen and Trondheim, on a scale from 0 to 5.](/static/img/3-08-02-bar.png)</picture>

<picture>![A scatter chart titled "Growth", on a logarithmic scale from 1 to 10000, with four blue dots rising steeply.](/static/img/3-08-02-log.png)</picture>

Cairo's SVG file is nearly nine times the size of Margrethe's own, since Cairo draws every letter as a path of its own, where Margrethe's writes the text as text, which a browser draws with whatever font it has.  That's the trade-off between them: Cairo's file looks exactly the same everywhere, and its text can't be searched, copied or read by a screen reader; Margrethe's can, and depends on the font it names, falling back to any sans-serif one.

Vecto's PNG and Cairo's differ by four tenths of a step on average, and in the worst pixel by 204, which is on the edge of a letter: Cairo hints its fonts to fit the pixel grid, through FreeType, and Vecto doesn't, so the same letters land a little differently.  Everything else is the same.  The title with `<b>` and `&` in it is escaped in Margrethe's SVG, and Vecto refuses to write a PDF, by name, instead of writing a PNG with the wrong name.

#### Stage 7: Plotting Data for the Web

A charting library behind HTTP lets anything that can make a request draw a chart: a shell script with curl, a page in a browser, a program in any language.  The service takes the data as the request's body, as JSON or CSV, and the chart's options in its query: `kind`, `title`, `x-label`, `y-label`, `y-scale`, `width` and `height`.  It sends the chart in the format that the request's `Accept` header asks for first, PNG, SVG or PDF, or PNG when it'll take anything.

Everything that comes over the network is checked before it's used, and every refusal has its own status code, with a message in JSON:

| Status | When |
|---|---|
| 400 Bad Request | The data isn't JSON or CSV in the shape the service expects |
| 404 Not Found | The request isn't for `/chart` |
| 405 Method Not Allowed | It isn't a POST |
| 406 Not Acceptable | The client accepts none of PNG, SVG and PDF |
| 413 Content Too Large | The body is over a megabyte, or the data over 10,000 points |
| 415 Unsupported Media Type | The body is neither JSON nor CSV |
| 422 Unprocessable Content | The data is well formed, but can't be drawn, or an option is wrong |

The same request always gets the same chart, so the service keeps the charts that it has drawn, by the format, the type of the data, the options and the data itself, and sends a kept one again, with an `X-Cache` header that says whether it did.  The cache is a hash table behind a lock, since Hunchentoot answers each request in a thread of its own, and when it's full, it's emptied, which is crude, but keeps its size bounded.

##### In the File

The service is a system of its own, so that a program that only draws charts doesn't need a web server.  Add it to the end of `margrethe.asd`:

```lisp
(asdf:defsystem "margrethe/server"
  :description "Margrethe's plotting service, on Clack and Lack."
  :depends-on ("margrethe" "clack" "clack-handler-hunchentoot" "lack-request"
               "com.inuoe.jzon" "flexi-streams" "bordeaux-threads")
  :components ((:module "src"
                :components ((:file "server")))))
```

Add `"margrethe/server"` and `"lack-test"` to the test system's dependencies, and `(:file "server")` after `(:file "backends")` in its components:

```lisp
(asdf:defsystem "margrethe/tests"
  :description "Tests for Margrethe."
  :depends-on ("margrethe" "margrethe/server" "fiveam" "vecto" "lack-test")
  :serial t
  :components ((:module "tests"
                :components ((:file "package")
                             (:file "raster")
                             (:file "fonts")
                             (:file "cairo")
                             (:file "bitmaps")
                             (:file "charts")
                             (:file "backends")
                             (:file "server"))))
  :perform (test-op (operation component)
             (declare (ignore operation component))
             (unless (uiop:symbol-call :fiveam :run!
                                       (uiop:find-symbol* :margrethe :margrethe/tests))
               (error "Margrethe's tests failed."))))
```

Add the new exports to `src/package.lisp`:

```lisp
   ;; The service, in margrethe/server
   #:*maximum-body*
   #:*maximum-points*
   #:*maximum-size*
   #:request-error
   #:parse-json-series
   #:parse-csv-series
   #:app
   #:start-server))
```

Create `src/server.lisp`.  `parse-number-text` reads a number from CSV as an exact rational, so `2.5` becomes 5/2, and JSON's floats are made rational by `json-number`, for the same reason.  `chart-octets` draws into a temporary file and reads it back, since Vecto and Cairo both write to files.

```lisp
;;;; src/server.lisp
;;;;
;;;; The plotting service: a Lack application that takes data as JSON or
;;;; CSV, and sends back a chart in the format that the client asks for.

(in-package #:margrethe)

(defparameter *maximum-body* (* 1024 1024)
  "The most octets of data that the service accepts in one request.")

(defparameter *maximum-points* 10000
  "The most points, in all the series together, that the service draws in one chart.")

(defparameter *maximum-size* 4000
  "The widest and highest chart, in pixels or points, that the service draws.")

(defparameter *cache-size* 100
  "The most charts that the service keeps, to send again for the same request.")

(defvar *cache* (make-hash-table :test #'equal)
  "The charts that the service has drawn, as octets, by format, options and data.")

(defvar *cache-lock* (bt2:make-lock :name "Margrethe's cache")
  "The lock around *CACHE*, which every thread that serves a request shares.")

(define-condition request-error (error)
  ((status :initarg :status :reader request-error-status)
   (message :initarg :message :reader request-error-message))
  (:report (lambda (condition stream)
             (format stream "~d: ~a" (request-error-status condition)
                     (request-error-message condition))))
  (:documentation "Signalled when a request can't be answered with a chart, with the HTTP status code to answer with instead."))

(defun refuse (status control &rest arguments)
  "Signal a REQUEST-ERROR with STATUS, and a message made by FORMAT from CONTROL and ARGUMENTS."
  (error 'request-error :status status :message (apply #'format nil control arguments)))

(defparameter *formats*
  '(("image/png" :png "png" :vecto)
    ("image/svg+xml" :svg "svg" :svg)
    ("application/pdf" :pdf "pdf" :cairo))
  "Each format that the service sends: its media type, its name, its file type, and the backend that draws it.")

(defun choose-format (accept)
  "Return the entry of *FORMATS* for the first media type in ACCEPT, an Accept header, that the service can send, or PNG for */* or image/*, or for no header at all; or refuse with 406."
  (if (or (null accept) (string= accept ""))
      (first *formats*)
      (or (loop for part in (uiop:split-string accept :separator ",")
                for type = (string-trim " " (subseq part 0 (or (position #\; part) (length part))))
                for entry = (or (assoc type *formats* :test #'string-equal)
                                (and (member type '("*/*" "image/*") :test #'string=)
                                     (first *formats*)))
                when entry return entry)
          (refuse 406 "Margrethe sends PNG, SVG and PDF, not ~a." accept))))

(defun parse-number-text (text)
  "Return the number written in TEXT, as a rational if it has a decimal point, or NIL if it isn't a number."
  (let ((text (string-trim '(#\Space #\Tab #\Return) text)))
    (handler-case
        (let ((point (position #\. text)))
          (if point
              (let ((whole (subseq text 0 point))
                    (fraction (subseq text (1+ point))))
                (unless (every #'digit-char-p fraction)
                  (return-from parse-number-text nil))
                (let ((sign (if (and (plusp (length whole)) (char= (char whole 0) #\-)) -1 1)))
                  (* sign (+ (abs (if (member whole '("" "-") :test #'string=)
                                      0
                                      (parse-integer whole)))
                             (if (string= fraction "")
                                 0
                                 (/ (parse-integer fraction) (expt 10 (length fraction))))))))
              (parse-integer text)))
      (error () nil))))

(defun json-number (value)
  "Return VALUE, from JSON, as a rational if it's a number, so that a chart's layout stays exact, or VALUE itself if it isn't."
  (if (floatp value) (rational value) value))

(defun parse-json-series (text)
  "Return the series in TEXT, JSON of the form {\"series\": [{\"name\": ..., \"points\": [[x, y], ...]}]}."
  (let ((data (handler-case (com.inuoe.jzon:parse text)
                (error () (refuse 400 "The data isn't JSON.")))))
    (unless (and (hash-table-p data) (vectorp (gethash "series" data)))
      (refuse 400 "The JSON needs a list of series, called \"series\"."))
    (map 'list (lambda (series)
                 (unless (and (hash-table-p series) (vectorp (gethash "points" series)))
                   (refuse 400 "Every series needs a list of points, called \"points\"."))
                 (make-series (princ-to-string (gethash "name" series ""))
                              (map 'list (lambda (point)
                                           (unless (and (vectorp point) (= 2 (length point)))
                                             (refuse 400 "Every point needs two values."))
                                           (cons (json-number (aref point 0))
                                                 (json-number (aref point 1))))
                                   (gethash "points" series))))
         (gethash "series" data))))

(defun parse-csv-series (text)
  "Return the series in TEXT, CSV with a header row naming the X column and then each series, and a row for each X.  Fields are separated by commas, without quotes, and a line can end in CR LF or LF.  An X that isn't a number is a category's name, for a bar chart."
  (let* ((lines (remove "" (mapcar (lambda (line) (string-trim '(#\Return #\Space) line))
                                   (uiop:split-string text :separator '(#\Newline)))
                        :test #'string=))
         (header (mapcar (lambda (field) (string-trim " " field))
                         (uiop:split-string (first lines) :separator ",")))
         (rows (mapcar (lambda (line) (uiop:split-string line :separator ",")) (rest lines))))
    (when (or (< (length header) 2) (null rows))
      (refuse 400 "The CSV needs a header row with at least two columns, and a row of data."))
    (loop for name in (rest header)
          for column from 1
          collect (make-series name
                               (loop for row in rows
                                     for x-text = (string-trim " " (first row))
                                     for x = (or (parse-number-text x-text) x-text)
                                     for y = (and (< column (length row))
                                                  (parse-number-text (nth column row)))
                                     unless y
                                       do (refuse 400 "~s isn't a number." (nth column row))
                                     collect (cons x y))))))

(defun query-option (query name)
  "Return the value of NAME in QUERY, an association list of the request's query parameters, or NIL."
  (cdr (assoc name query :test #'string=)))

(defun size-option (query name default)
  "Return the size in NAME in QUERY, or DEFAULT, refusing with 422 one that isn't a whole number from 100 to *MAXIMUM-SIZE*."
  (let ((text (query-option query name)))
    (if (null text)
        default
        (let ((size (parse-number-text text)))
          (unless (and (integerp size) (<= 100 size *maximum-size*))
            (refuse 422 "The ~a must be a whole number from 100 to ~d." name *maximum-size*))
          size))))

(defun keyword-option (query name choices default)
  "Return the keyword in NAME in QUERY, which must be one of CHOICES, or DEFAULT."
  (let ((text (query-option query name)))
    (if (null text)
        default
        (or (find text choices :test #'string-equal)
            (refuse 422 "The ~a must be ~{~(~a~)~^ or ~}." name choices)))))

(defun request-chart (query content-type body)
  "Return the chart that a request asks for: its data from BODY, as JSON or CSV by CONTENT-TYPE, and its options from QUERY."
  (let* ((series (cond ((search "json" (or content-type "")) (parse-json-series body))
                       ((search "csv" (or content-type "")) (parse-csv-series body))
                       (t (refuse 415 "Margrethe takes data as JSON or CSV, not ~a." content-type))))
         (points (reduce #'+ series :key (lambda (one) (length (series-points one))))))
    (when (> points *maximum-points*)
      (refuse 413 "That's ~:d points; Margrethe draws at most ~:d." points *maximum-points*))
    (handler-case
        (make-chart series
                    :kind (keyword-option query "kind" '(:line :bar :scatter) :line)
                    :y-scale (keyword-option query "y-scale" '(:linear :log) :linear)
                    :title (query-option query "title")
                    :x-label (query-option query "x-label")
                    :y-label (query-option query "y-label")
                    :width (size-option query "width" 640)
                    :height (size-option query "height" 400))
      (chart-error (condition)
        (refuse 422 "~a" condition)))))

(defun chart-octets (chart type backend)
  "Return CHART drawn by BACKEND as a file of TYPE, as a vector of octets.  Cairo and Vecto both write to files, so the chart is drawn into a temporary one and read back."
  (uiop:with-temporary-file (:pathname path :type type)
    (render-chart chart path :backend backend)
    (with-open-file (stream path :element-type '(unsigned-byte 8))
      (let ((octets (make-array (file-length stream) :element-type '(unsigned-byte 8))))
        (read-sequence octets stream)
        octets))))

(defun cached (key function)
  "Return the octets cached for KEY, and T, or call FUNCTION, cache its octets for KEY, and return them and NIL.  When the cache is full, it's emptied, which is crude, but bounded."
  (let ((octets (bt2:with-lock-held (*cache-lock*) (gethash key *cache*))))
    (if octets
        (values octets t)
        (let ((octets (funcall function)))
          (bt2:with-lock-held (*cache-lock*)
            (when (>= (hash-table-count *cache*) *cache-size*)
              (clrhash *cache*))
            (setf (gethash key *cache*) octets))
          (values octets nil)))))

(defun json-error (status message)
  "Return a Lack response with STATUS, and MESSAGE as JSON."
  (list status '(:content-type "application/json")
        (list (com.inuoe.jzon:stringify
               (let ((table (make-hash-table :test #'equal)))
                 (setf (gethash "error" table) message)
                 table)))))

(defun app (env)
  "Answer the request in ENV, a Lack environment: a POST to /chart with data gets a chart."
  (let ((request (lack/request:make-request env)))
    (handler-case
        (progn
          (unless (string= (lack/request:request-path-info request) "/chart")
            (refuse 404 "There's nothing at ~a; post data to /chart." (lack/request:request-path-info request)))
          (unless (eq (lack/request:request-method request) :post)
            (refuse 405 "Post the data to /chart."))
          (let ((length (or (lack/request:request-content-length request) 0)))
            (when (> length *maximum-body*)
              (refuse 413 "That's ~:d octets of data; Margrethe takes at most ~:d." length *maximum-body*)))
          (destructuring-bind (media-type format type backend)
              (choose-format (gethash "accept" (lack/request:request-headers request)))
            (declare (ignore format))
            (let* ((body (flexi-streams:octets-to-string (lack/request:request-content request)
                                                         :external-format :utf-8))
                   (query (lack/request:request-query-parameters request))
                   (key (list media-type (lack/request:request-content-type request) query body)))
              (multiple-value-bind (octets hit)
                  (cached key (lambda ()
                                (chart-octets (request-chart query (lack/request:request-content-type request) body)
                                              type backend)))
                (list 200
                      (list :content-type media-type
                            :content-length (length octets)
                            :x-cache (if hit "hit" "miss"))
                      octets)))))
      (request-error (condition)
        (json-error (request-error-status condition) (request-error-message condition)))
      (error (condition)
        ;; Anything else is a bug: say so in the log, and not in detail to the client.
        (format *error-output* "~&Margrethe failed on ~a: ~a~%"
                (lack/request:request-uri request) condition)
        (json-error 500 "Margrethe couldn't draw that chart.")))))

(defun start-server (&key (port 8080))
  "Start the plotting service on PORT, with Hunchentoot, and return Clack's handler, to stop it with CLACK:STOP."
  (clack:clackup 'app :server :hunchentoot :port port :silent t))
```

Create `tests/server.lisp`.  Lack's `generate-env` makes the same environment that Clack would, so the tests call `app` directly, without a server, or a port, or a network:

```lisp
;;;; tests/server.lisp

(in-package #:margrethe/tests)

(in-suite margrethe)

(defun post (path content &key (content-type "application/json") (accept "*/*"))
  "Return the status, headers and body of Margrethe's answer to a POST of CONTENT, a string, to PATH, without a server."
  (destructuring-bind (status headers body)
      (app (lack/test:generate-env path
                                   :method :post
                                   :content (flexi-streams:string-to-octets content :external-format :utf-8)
                                   :headers `(("content-type" . ,content-type)
                                              ("accept" . ,accept))))
    (values status headers body)))

(defparameter *json* "{\"series\": [{\"name\": \"a\", \"points\": [[1, 2], [2, 3.5], [3, 1]]}]}"
  "A series of three points, as JSON.")

(test chart-as-png
  "JSON data gets a PNG chart, which starts with PNG's signature."
  (multiple-value-bind (status headers body) (post "/chart?title=Test" *json*)
    (is (= 200 status))
    (is (string= "image/png" (getf headers :content-type)))
    (is (equalp #(137 80 78 71) (subseq body 0 4)))))

(test csv-and-svg
  "CSV data with CR LF line endings gets an SVG chart, when SVG is what's accepted."
  (multiple-value-bind (status headers body)
      (post "/chart" (format nil "day,a,b~c~%1,2,3~c~%2,4,1~c~%" #\Return #\Return #\Return)
            :content-type "text/csv" :accept "image/svg+xml")
    (is (= 200 status))
    (is (string= "image/svg+xml" (getf headers :content-type)))
    (is (search "<svg" (flexi-streams:octets-to-string body)))))

(test refusals
  "Requests that can't be answered with a chart get the right status."
  (is (= 422 (post "/chart" "{\"series\": []}")))
  (is (= 400 (post "/chart" "not JSON")))
  (is (= 406 (post "/chart" *json* :accept "text/html")))
  (is (= 415 (post "/chart" *json* :content-type "text/plain")))
  (is (= 422 (post "/chart?width=50" *json*)))
  (is (= 404 (post "/elsewhere" *json*))))

(test cache
  "The same request twice is drawn once."
  (post "/chart?title=Cached" *json*)
  (multiple-value-bind (status headers) (post "/chart?title=Cached" *json*)
    (is (= 200 status))
    (is (string= "hit" (getf headers :x-cache)))))
```

##### In the REPL

Start the server:

```lisp
(ql:quickload "margrethe/server")

(in-package :margrethe)

(defparameter *server* (start-server :port 8080))
```

##### On the Command Line

Post data to it as JSON and as CSV, ask for each format, ask for the same chart twice, and then for some that it should refuse:

```bash
$ curl -s -D - -o out/hello.png -H 'Content-Type: application/json' --data '{"series": [{"name": "a", "points": [[1, 2], [2, 3.5], [3, 1]]}]}' 'http://localhost:8080/chart?title=Hello' | tr -d '\r' && file out/hello.png
$ printf 'day,Konge Knut,The other ship\r\n1,3,2\r\n2,5,2.5\r\n3,4,6\r\n' | curl -s -D - -o out/csv.svg -H 'Content-Type: text/csv' -H 'Accept: image/svg+xml' --data-binary @- 'http://localhost:8080/chart?title=From%20CSV' | tr -d '\r' && head -c 80 out/csv.svg; echo
$ curl -s -o /dev/null -w '%{http_code} %{content_type}\n' -H 'Accept: application/pdf' -H 'Content-Type: application/json' --data '{"series": [{"name": "a", "points": [[1, 2], [2, 3]]}]}' 'http://localhost:8080/chart?kind=scatter'
$ curl -s -D - -o /dev/null -H 'Content-Type: application/json' --data '{"series": [{"name": "a", "points": [[1, 2], [2, 3.5], [3, 1]]}]}' 'http://localhost:8080/chart?title=Hello' | tr -d '\r' | grep X-Cache
$ for args in "--data {\"series\":[]}" "--data nonsense" "-H Accept:text/html --data {}" "--data {} -G"; do curl -s -w ' %{http_code}\n' -H 'Content-Type: application/json' $args 'http://localhost:8080/chart'; done
$ curl -s -w ' %{http_code}\n' -H 'Content-Type: application/json' --data '{"series": [{"name": "a", "points": [[1, 2]]}]}' 'http://localhost:8080/chart?width=99999&kind=pie'
```

##### In the REPL

Stop the server, and run the tests:

```lisp
(clack:stop *server*)

(ql:quickload "margrethe/tests")

(asdf:test-system "margrethe")
```

##### What You Should See

```
* (ql:quickload "margrethe/server")
To load "margrethe/server":
  Load 1 ASDF system:
    margrethe/server
; Loading "margrethe/server"
..................................................
[package margrethe]............
("margrethe/server")

* (in-package :margrethe)
#<PACKAGE "MARGRETHE">

* (defparameter *server* (start-server :port 8080))
*SERVER*

$ curl -s -D - -o out/hello.png -H 'Content-Type: application/json' --data '{"series": [{"name": "a", "points": [[1, 2], [2, 3.5], [3, 1]]}]}' 'http://localhost:8080/chart?title=Hello' | tr -d '\r' && file out/hello.png
HTTP/1.1 200 OK
Date: Thu, 31 Dec 2026 23:25:01 GMT
Server: Hunchentoot 1.3.1
X-Cache: miss
Content-Length: 18726
Content-Type: image/png

out/hello.png: PNG image data, 640 x 400, 8-bit/color RGBA, non-interlaced

$ printf 'day,Konge Knut,The other ship\r\n1,3,2\r\n2,5,2.5\r\n3,4,6\r\n' | curl -s -D - -o out/csv.svg -H 'Content-Type: text/csv' -H 'Accept: image/svg+xml' --data-binary @- 'http://localhost:8080/chart?title=From%20CSV' | tr -d '\r' && head -c 80 out/csv.svg; echo
HTTP/1.1 200 OK
Date: Thu, 31 Dec 2026 23:25:02 GMT
Server: Hunchentoot 1.3.1
X-Cache: miss
Content-Length: 4064
Content-Type: image/svg+xml

<?xml version="1.0" standalone="no"?>
<!DOCTYPE svg PUBLIC "-//W3C//DTD SVG 1.1/

$ curl -s -o /dev/null -w '%{http_code} %{content_type}\n' -H 'Accept: application/pdf' -H 'Content-Type: application/json' --data '{"series": [{"name": "a", "points": [[1, 2], [2, 3]]}]}' 'http://localhost:8080/chart?kind=scatter'
200 application/pdf

$ curl -s -D - -o /dev/null -H 'Content-Type: application/json' --data '{"series": [{"name": "a", "points": [[1, 2], [2, 3.5], [3, 1]]}]}' 'http://localhost:8080/chart?title=Hello' | tr -d '\r' | grep X-Cache
X-Cache: hit

$ for args in "--data {\"series\":[]}" "--data nonsense" "-H Accept:text/html --data {}" "--data {} -G"; do curl -s -w ' %{http_code}\n' -H 'Content-Type: application/json' $args 'http://localhost:8080/chart'; done
{"error":"Margrethe can't draw that chart: every chart needs a series, and every series a point."} 422
{"error":"The data isn't JSON."} 400
{"error":"Margrethe sends PNG, SVG and PDF, not text/html."} 406
{"error":"Post the data to /chart."} 405

$ curl -s -w ' %{http_code}\n' -H 'Content-Type: application/json' --data '{"series": [{"name": "a", "points": [[1, 2]]}]}' 'http://localhost:8080/chart?width=99999&kind=pie'
{"error":"The kind must be line or bar or scatter."} 422

* (clack:stop *server*)
T

* (ql:quickload "margrethe/tests")
To load "margrethe/tests":
  Load 1 ASDF system:
    margrethe/tests
; Loading "margrethe/tests"
[package margrethe/tests]..
("margrethe/tests")

* (asdf:test-system "margrethe")

Running test suite MARGRETHE
 Running test WHOLE-PIXELS ....
 Running test HALF-PIXEL .
 Running test WINDING-RULES ..
 Running test TEXT-WIDTH-HOLDS-THE-INK ..
 Running test KERNING .
 Running test MISSING-FONT .
 Running test CAIRO-FILES ....
 Running test FIT-KEEPS-PROPORTIONS .
 Running test OVERLAY-BLENDS ..
 Running test RASTER-ROUND-TRIP .
 Running test NICE-TICKS ....
 Running test SCALES ...
 Running test CHART-ERRORS ....
 Running test LAYOUT ..
 Running test EVERY-BACKEND .....
 Running test SVG-ESCAPES-TEXT ..
 Running test VECTO-AND-CAIRO-AGREE .
 Running test CHART-AS-PNG ...
 Running test CSV-AND-SVG ...
 Running test REFUSALS ......
 Running test CACHE ..
 Did 54 checks.
    Pass: 54 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

<picture>![The chart that the service drew for the first request: a single blue line titled "Hello", through 2, 3.5 and 1.](/static/img/3-08-02-hello.png)</picture>

The CSV was sent with CR LF line endings, as a spreadsheet writes it, and read the same as with LF.  Asking for the same chart again gets `X-Cache: hit`, and nothing is drawn.  The last request asks for a kind of chart that doesn't exist, and a width that's too large, and the answer is about the kind, which the service checks first; a client that fixes it will hear about the width next.

#### Stage 8: Testing Images

The tests so far check that a chart was drawn, and how big its file is, but not what it looks like.  The way to test a picture is to look at it once, carefully, and keep it as a *reference image*; after that, a test draws the chart again, and compares it with the reference, pixel by pixel.  The comparison can't ask for an exact match, since a new version of a library, or of its fonts, can move the edge of a letter by a fraction of a pixel; so `compare-images` allows a small average difference, and a few pixels, one in a thousand, that differ by more, and anything beyond that is a failure.  A failure writes an image of where the two differ: the reference, faded, with every pixel that differs too much in red.

Reference images are only meaningful for one backend, and one set of library versions, on one computer's fonts: Margrethe's are drawn with Vecto, which is all Lisp, and its fonts are the DejaVu ones.  When you change something on purpose, and the charts change with it, look at the new ones, and make them the references, with `update-references`.

##### In the File

Add `(:file "compare")` after `(:file "backends")` in the main system's components in `margrethe.asd`, and `(:file "images")` after `(:file "server")` in the test system's, and add `#:compare-images` to the exports in `src/package.lisp`, after `#:render-chart`.

Create `src/compare.lisp`:

```lisp
;;;; src/compare.lisp
;;;;
;;;; Comparing a rendered image with a reference image, within a
;;;; tolerance, and an image of where they differ.

(in-package #:margrethe)

(defun compare-images (actual reference &key (tolerance 1) (threshold 32))
  "Compare ACTUAL with REFERENCE, two rasters.  Return true if they're the same size, and their channels differ by no more than TOLERANCE on average, out of 255, and no pixel differs by more than THRESHOLD in more than one pixel in a thousand; then the mean difference, the share of pixels that differ by more than THRESHOLD, and a raster that shows them."
  (unless (and (= (raster-width actual) (raster-width reference))
               (= (raster-height actual) (raster-height reference)))
    (return-from compare-images
      (values nil nil nil nil)))
  (let* ((width (raster-width actual))
         (height (raster-height actual))
         (a (zpng:data-array (raster-png actual)))
         (r (zpng:data-array (raster-png reference)))
         (diff (make-raster width height))
         (d (zpng:data-array (raster-png diff)))
         (total 0)
         (bad 0))
    (dotimes (y height)
      (dotimes (x width)
        (let ((largest 0)
              (grey (round (+ 255 (aref r y x 0) (aref r y x 1) (aref r y x 2)) 4)))
          (dotimes (channel 4)
            (let ((difference (abs (- (aref a y x channel) (aref r y x channel)))))
              (incf total difference)
              (setf largest (max largest difference))))
          ;; The reference, faded, with the pixels that differ in red.
          (if (> largest threshold)
              (progn (incf bad)
                     (setf (aref d y x 0) 255 (aref d y x 1) 0 (aref d y x 2) 0))
              (setf (aref d y x 0) grey (aref d y x 1) grey (aref d y x 2) grey)))))
    (let ((mean (/ total (* width height 4)))
          (share (/ bad (* width height))))
      (values (and (<= mean tolerance) (<= share 1/1000))
              (float mean)
              (float share)
              diff))))
```

Create `tests/images.lisp`:

```lisp
;;;; tests/images.lisp

(in-package #:margrethe/tests)

(in-suite margrethe)

(defparameter *reference-charts*
  (list (cons "line" (lambda () (sample-chart)))
        (cons "bar" (lambda ()
                      (make-chart (list (make-series "2025" '(("Oslo" . 3) ("Bergen" . 5) ("Trondheim" . 2)))
                                        (make-series "2026" '(("Oslo" . 4) ("Bergen" . 4) ("Trondheim" . 3))))
                                  :kind :bar :title "Sailings")))
        (cons "log" (lambda ()
                      (make-chart (list (make-series "x" '((1 . 1) (2 . 30) (3 . 900) (4 . 5000))))
                                  :kind :scatter :y-scale :log :title "Growth"))))
  "The charts that are checked against reference images, by name, each made by a function.")

(defun reference-path (name)
  "Return the pathname of the reference image for the chart called NAME."
  (asdf:system-relative-pathname "margrethe" (format nil "tests/references/~a.png" name)))

(defun update-references ()
  "Draw every chart in *REFERENCE-CHARTS* with Vecto, and keep it as its reference image, after you've looked at it and found it right."
  (loop for (name . make) in *reference-charts*
        do (render-chart (funcall make) (ensure-directories-exist (reference-path name))
                         :backend :vecto)
        collect (reference-path name)))

(defun check-reference (name)
  "Draw the chart called NAME, and compare it with its reference image.  When they differ, write an image of the differences to out/NAME-diff.png, and return its pathname as the second value."
  (uiop:with-temporary-file (:pathname path :type "png")
    (render-chart (funcall (cdr (assoc name *reference-charts* :test #'string=))) path :backend :vecto)
    (multiple-value-bind (same mean share diff)
        (compare-images (read-raster path) (read-raster (reference-path name)))
      (declare (ignore mean share))
      (if same
          t
          (values nil
                  (and diff
                       (save-raster diff (ensure-directories-exist
                                          (asdf:system-relative-pathname
                                           "margrethe" (format nil "out/~a-diff.png" name))))))))))

(test reference-images
  "Every reference chart is drawn as it was when its reference was kept."
  (loop for (name) in *reference-charts*
        do (if (not (probe-file (reference-path name)))
               (skip "There's no reference image for ~a yet; make one with UPDATE-REFERENCES." name)
               (multiple-value-bind (same diff) (check-reference name)
                 (is-true same "~a differs from its reference: see ~a." name diff)))))

(test compare-tolerates-little
  "Two renderings that differ by a little noise are the same, and a moved line isn't."
  (let ((a (fill-polygon (make-raster 50 50) (star-points 25 25 20 8) '(0 0 0 1)))
        (b (fill-polygon (make-raster 50 50) (star-points 25 25 20 8) '(0 0 0 1) :samples 16))
        (c (fill-polygon (make-raster 50 50) (star-points 27 25 20 8) '(0 0 0 1))))
    (is-true (compare-images a b))
    (is-false (compare-images a c))))
```

##### In the REPL

Make the references, and look at them; they're in `tests/references`.  Then run the tests, change the palette on purpose, so that the first series is orange, and see what the tests say, and compare Cairo's drawing of the line chart with Vecto's reference:

```lisp
(ql:quickload "margrethe/tests")

(in-package :margrethe/tests)

(margrethe/tests::update-references)

(asdf:test-system "margrethe")

(let ((margrethe::*palette* (rest margrethe::*palette*)))
  (check-reference "line"))

(let ((margrethe::*palette* (rest margrethe::*palette*)))
  (fiveam:run! 'reference-images))

(let ((vecto (asdf:system-relative-pathname "margrethe" "tests/references/line.png")))
  (uiop:with-temporary-file (:pathname cairo :type "png")
    (render-chart (sample-chart) cairo :backend :cairo)
    (multiple-value-list (compare-images (read-raster cairo) (read-raster vecto)))))
```

##### What You Should See

```
* (ql:quickload "margrethe/tests")
To load "margrethe/tests":
  Load 1 ASDF system:
    margrethe/tests
; Loading "margrethe/tests"
..................................................
[package margrethe]...............................
[package margrethe/tests]..
("margrethe/tests")

* (in-package :margrethe/tests)
#<PACKAGE "MARGRETHE/TESTS">

* (margrethe/tests::update-references)
(#P"/home/you/quicklisp/local-projects/margrethe/tests/references/line.png"
 #P"/home/you/quicklisp/local-projects/margrethe/tests/references/bar.png"
 #P"/home/you/quicklisp/local-projects/margrethe/tests/references/log.png")

* (asdf:test-system "margrethe")

Running test suite MARGRETHE
 Running test WHOLE-PIXELS ....
 Running test HALF-PIXEL .
 Running test WINDING-RULES ..
 Running test TEXT-WIDTH-HOLDS-THE-INK ..
 Running test KERNING .
 Running test MISSING-FONT .
 Running test CAIRO-FILES ....
 Running test FIT-KEEPS-PROPORTIONS .
 Running test OVERLAY-BLENDS ..
 Running test RASTER-ROUND-TRIP .
 Running test NICE-TICKS ....
 Running test SCALES ...
 Running test CHART-ERRORS ....
 Running test LAYOUT ..
 Running test EVERY-BACKEND .....
 Running test SVG-ESCAPES-TEXT ..
 Running test VECTO-AND-CAIRO-AGREE .
 Running test CHART-AS-PNG ...
 Running test CSV-AND-SVG ...
 Running test REFUSALS ......
 Running test CACHE ..
 Running test REFERENCE-IMAGES ...
 Running test COMPARE-TOLERATES-LITTLE ..
 Did 59 checks.
    Pass: 59 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (let ((margrethe::*palette* (rest margrethe::*palette*)))
    (check-reference "line"))
NIL
#P"/home/you/quicklisp/local-projects/margrethe/out/line-diff.png"

* (let ((margrethe::*palette* (rest margrethe::*palette*)))
    (fiveam:run! 'reference-images))

Running test REFERENCE-IMAGES ff.
 Did 3 checks.
    Pass: 1 (33%)
    Skip: 0 ( 0%)
    Fail: 2 (66%)

 Failure Details:
 --------------------------------
 REFERENCE-IMAGES in MARGRETHE [Every reference chart is drawn as it was when its reference was kept.]: 
      line differs from its reference: see /home/you/quicklisp/local-projects/margrethe/out/line-diff.png.
 --------------------------------
 --------------------------------
 REFERENCE-IMAGES in MARGRETHE [Every reference chart is drawn as it was when its reference was kept.]: 
      bar differs from its reference: see /home/you/quicklisp/local-projects/margrethe/out/bar-diff.png.
 --------------------------------

NIL
(#<IT.BESE.FIVEAM::TEST-FAILURE {1206D0F163}>
 #<IT.BESE.FIVEAM::TEST-FAILURE {1206D0F173}>)
NIL

* (let ((vecto (asdf:system-relative-pathname "margrethe" "tests/references/line.png")))
    (uiop:with-temporary-file (:pathname cairo :type "png")
      (render-chart (sample-chart) cairo :backend :cairo)
      (multiple-value-list (compare-images (read-raster cairo) (read-raster vecto)))))
(NIL 0.39710155 0.0042695315 #<RASTER {120188CD13}>)
```

<picture>![The image of the differences: the line chart, faded to grey, with both lines and both legend swatches in red, since every series changed colour, and the title, labels and grid in grey, since they didn't.](/static/img/3-08-02-line-diff.png)</picture>

With the palette changed, two charts fail, the line chart and the bar chart, and the scatter chart, with one series in the first colour, passes, since its dots are too few to reach one pixel in a thousand.  That's the tolerance doing its job, and a reminder of its limit: a test against a reference catches what changes enough pixels, and a change to one small thing can slip under it, so the references should include charts where each thing that matters is large.  Cairo's drawing of the same chart fails against Vecto's reference, too, since four pixels in a thousand differ, at the edges of its hinted letters: the references belong to the backend that drew them.

<ul class="pager">
  <li class="previous"><a href="/book/3-08-01-charts-images-art/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-08-03-margrethe/">Next &raquo;</a><li>
</ul>
