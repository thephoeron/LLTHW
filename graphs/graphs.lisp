;;;; -*- Mode: LISP; Syntax: COMMON-LISP; Base: 10 -*-
;;;; file: graphs/graphs.lisp

;;;; Draws the graphs in Chapters 1.27 and 1.28 as SVG images, in static/img/.
;;;; The functions in the graphs are read from the exercises themselves, so
;;;; that the graphs always match the code in the book.
;;;;
;;;; To draw them all again, load this file, and call:
;;;;
;;;;   (llthw-graphs:draw-all)
;;;;
;;;; Author: Claude (Anthropic).  Maintainer: "the Phoeron".
;;;; See LICENSE for additional information.

(defpackage #:llthw-book-code
  (:use #:common-lisp)
  (:documentation "Holds the definitions read from the book's exercises."))

(defpackage #:llthw-graphs
  (:use #:common-lisp)
  (:export #:draw-all)
  (:documentation "Draws the graphs for Learn Lisp The Hard Way."))

(in-package #:llthw-graphs)

(defparameter *root*
  (merge-pathnames "../" (make-pathname :name nil :type nil
                                        :defaults (or *load-truename*
                                                      *default-pathname-defaults*)))
  "The top directory of the book's repository.")

;;; Colours.  Like a block of source code, each graph is a panel with its own
;;; background, so that it looks the same on a light page and on a dark one.

(defparameter *panel* "#262b33" "The colour of the background.")
(defparameter *border* "#565e6b" "The colour of the line around the panel.")
(defparameter *grid* "#3a414c" "The colour of the lines across a graph.")
(defparameter *ink* "#d7dce3" "The colour of text and of the main curve.")
(defparameter *muted* "#99a2b0" "The colour of axes and their numbers.")
(defparameter *blue* "#4d9be8" "The colour of the steps that lead to a result.")
(defparameter *dim-blue* "#4675a8" "The colour of an earlier step towards blue.")
(defparameter *orange* "#e0823d" "The colour of what a graph is about.")

;;; Reading the book

(defun heading-p (line)
  "Return true if LINE is a heading inside an exercise."
  (eql 0 (search "### " line)))

(defun code-blocks (lines heading)
  "Return the blocks of Lisp code in LINES under HEADING, as strings."
  (loop with section = (rest (member heading lines :test #'string=))
        with next = (member-if #'heading-p section)
        for start = (member "```lisp" (ldiff section next) :test #'string=)
          then (member "```lisp" end :test #'string=)
        for end = (member "```" start :test #'string=)
        while start
        collect (format nil "~{~A~%~}" (ldiff (rest start) end))))

(defun read-forms (code)
  "Return a list of all the forms in the string CODE."
  (let ((*package* (find-package '#:llthw-book-code))
        (forms '())
        (start 0))
    (loop
      (multiple-value-bind (form end)
          (handler-case (read-from-string code nil code :start start)
            ;; A form that names a package the graphs don't load, such
            ;; as (ql:quickload ...), has nothing to draw: skip it.
            (reader-error ()
              (let ((*read-suppress* t))
                (values nil (nth-value 1 (read-from-string code nil code
                                                           :start start))))))
        (when (eq form code)
          (return (nreverse forms)))
        (when form
          (push form forms))
        (setf start end)))))

(defun definition-p (form)
  "Return true if FORM defines a function or a parameter."
  (and (consp form) (member (first form) '(defun defparameter))))

(defun load-exercise (name)
  "Evaluate the functions and parameters in the exercise called NAME."
  (let ((lines (with-open-file (in (merge-pathnames (format nil "book/~A.md" name)
                                                    *root*)
                                   :external-format :utf-8)
                 (loop for line = (read-line in nil)
                       while line
                       collect (string-right-trim '(#\Return) line)))))
    (dolist (code (append (code-blocks lines "### In the File")
                          (code-blocks lines "### In the REPL")))
      ;; The tests need FiveAM, and there's nothing in them to draw.
      (unless (search "5am:" code)
        (mapc #'eval (remove-if-not #'definition-p (read-forms code)))))))

;;; Drawing

(defclass graph ()
  ((left :initarg :left :reader left
         :documentation "The left edge of the graph, in pixels.")
   (top :initarg :top :reader top
        :documentation "The top edge of the graph, in pixels.")
   (width :initarg :width :reader width
          :documentation "The width of the graph, in pixels.")
   (height :initarg :height :reader height
           :documentation "The height of the graph, in pixels.")
   (x-range :initarg :x-range :reader x-range
            :documentation "A list of the first and last values of x.")
   (y-range :initarg :y-range :reader y-range
            :documentation "A list of the first and last values of y."))
  (:documentation "A rectangle in an image, with its own coordinates."))

(defun scale (value range start length)
  "Return the pixel for VALUE, with RANGE spread over LENGTH from START."
  (destructuring-bind (low high) range
    (+ start (* length (/ (- value low) (- high low))))))

(defun place (graph x y)
  "Return the pixels for the point X, Y in GRAPH, as a list."
  (list (scale x (x-range graph) (left graph) (width graph))
        (scale y (y-range graph) (+ (top graph) (height graph))
               (- (height graph)))))

(defun number-text (number)
  "Return NUMBER as a short decimal string."
  (let ((text (format nil "~,3F" number)))
    (string-right-trim "." (string-right-trim "0" text))))

(defun points-text (graph points)
  "Return POINTS, a list of lists of x and y, for the SVG points attribute."
  (format nil "~{~A,~A~^ ~}"
          (loop for (x y) in points
                append (mapcar #'number-text (place graph x y)))))

(defun path (out graph points &key (color *ink*) (width 2) dash)
  "Draw a line through all of the POINTS."
  (format out "<polyline points=\"~A\" fill=\"none\" stroke=\"~A\" ~
               stroke-width=\"~A\"~@[ stroke-dasharray=\"~A\"~] ~
               stroke-linejoin=\"round\" stroke-linecap=\"round\"/>~%"
          (points-text graph points) color width dash))

(defun shape (out graph points &key (color *blue*))
  "Fill in the shape with its corners at POINTS."
  (format out "<polygon points=\"~A\" fill=\"~A\" fill-opacity=\"0.3\" ~
               stroke=\"~A\" stroke-width=\"1.5\"/>~%"
          (points-text graph points) color color))

(defun dot (out graph x y &key (color *ink*) (radius 4.5))
  "Draw a dot at the point X, Y."
  (destructuring-bind (px py) (place graph x y)
    (format out "<circle cx=\"~A\" cy=\"~A\" r=\"~A\" fill=\"~A\" ~
                 stroke=\"~A\" stroke-width=\"1.5\"/>~%"
            (number-text px) (number-text py) radius color *panel*)))

(defun arrow (out graph from to &key (color *ink*) (width 2.5))
  "Draw an arrow from one point to another."
  (destructuring-bind ((x1 y1) (x2 y2))
      (list (apply #'place graph from) (apply #'place graph to))
    (let ((angle (atan (- y2 y1) (- x2 x1))))
      (flet ((behind (distance turn)
               (format nil "~A,~A"
                       (number-text (- x2 (* distance (cos (+ angle turn)))))
                       (number-text (- y2 (* distance (sin (+ angle turn))))))))
        (format out "<polyline points=\"~A,~A ~A\" stroke=\"~A\" ~
                     stroke-width=\"~A\"/>~%"
                (number-text x1) (number-text y1) (behind 8 0) color width)
        (format out "<polygon points=\"~A,~A ~A ~A\" fill=\"~A\"/>~%"
                (number-text x2) (number-text y2)
                (behind 13 0.4) (behind 13 -0.4) color)))))

(defun label (out graph x y text &key (right 0) (down 0) (anchor "start")
                                   (color *ink*) (size 14))
  "Write TEXT at the point X, Y, moved RIGHT and DOWN by some pixels."
  (destructuring-bind (px py) (place graph x y)
    (format out "<text x=\"~A\" y=\"~A\" text-anchor=\"~A\" fill=\"~A\" ~
                 font-size=\"~A\">~A</text>~%"
            (number-text (+ px right)) (number-text (+ py down))
            anchor color size text)))

(defun curve-points (function start end &optional (steps 400))
  "Return points along the curve of FUNCTION from START to END."
  (loop for i from 0 to steps
        for x = (+ start (* (- end start) (/ i steps)))
        collect (list x (funcall function x))))

(defun axes (out graph x-marks y-marks)
  "Draw the axes of GRAPH, with numbers at X-MARKS and Y-MARKS."
  (destructuring-bind ((x-low x-high) (y-low y-high))
      (list (x-range graph) (y-range graph))
    (dolist (y y-marks)
      (path out graph (list (list x-low y) (list x-high y))
            :color *grid* :width 1)
      (label out graph x-low y (number-text y)
             :right -8 :down 5 :anchor "end" :color *muted* :size 13))
    (let ((floor (max y-low (min 0 y-high))))
      (path out graph (list (list x-low floor) (list x-high floor))
            :color *muted* :width 1))
    (dolist (x x-marks)
      (label out graph x y-low (number-text x)
             :down 20 :anchor "middle" :color *muted* :size 13))))

(defun draw (name width height title body)
  "Write the image called NAME, with BODY, a function of a stream, inside it."
  (with-open-file (out (merge-pathnames (format nil "static/img/~A.svg" name) *root*)
                       :direction :output :if-exists :supersede
                       :external-format :utf-8)
    (format out "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"~D\" height=\"~D\" ~
                 viewBox=\"0 0 ~D ~D\" role=\"img\" ~
                 font-family=\"Menlo, Consolas, 'DejaVu Sans Mono', monospace\">~%~
                 <title>~A</title>~%~
                 <rect x=\"0.5\" y=\"0.5\" width=\"~D\" height=\"~D\" rx=\"6\" ~
                 fill=\"~A\" stroke=\"~A\"/>~%"
            width height width height title
            (1- width) (1- height) *panel* *border*)
    (funcall body out)
    (format out "</svg>~%"))
  name)

;;; Exercise 1.27.9

(defun square-graph (left top width x-range y-range)
  "Return a graph with the same scale on both of its axes."
  (destructuring-bind ((x-low x-high) (y-low y-high)) (list x-range y-range)
    (make-instance 'graph :left left :top top :width width
                          :height (* width (/ (- y-high y-low) (- x-high x-low)))
                          :x-range x-range :y-range y-range)))

(defun circle-points (radius)
  "Return points around a circle at the middle of a graph."
  (loop for i from 0 to 120
        for angle = (* 2 pi (/ i 120))
        collect (list (* radius (cos angle)) (* radius (sin angle)))))

(defun draw-turns ()
  "Draw *SHIP*, and where two quarter turns move it."
  (let ((graph (square-graph 30 15 580 '(-9 9) '(-6 6))))
    (draw "1-27-09-turns" 640 420 "Two quarter turns in the complex plane"
          (lambda (out)
            (path out graph '((-6 0) (6 0)) :color *grid* :width 1)
            (path out graph '((0 -6) (0 6)) :color *grid* :width 1)
            (path out graph (circle-points (abs llthw-book-code::*ship*))
                  :color *muted* :width 1 :dash "4 5")
            (loop for (color right down anchor) in `((,*ink* 10 -4 "start")
                                                     (,*blue* -10 -4 "end")
                                                     (,*orange* -10 14 "end"))
                  for ship = llthw-book-code::*ship* then (* ship #C(0 1))
                  for x = (realpart ship)
                  for y = (imagpart ship)
                  do (arrow out graph '(0 0) (list x y) :color color)
                     (label out graph x y (format nil "~S" ship)
                            :right right :down down :anchor anchor))
            (label out graph 6 0 "real" :right 8 :down 5 :color *muted* :size 13)
            (label out graph 0 6 "imaginary" :right 8 :down 10 :color *muted* :size 13)))))

;;; Exercise 1.27.11

(defun draw-waves ()
  "Draw an angle of 30 degrees on a circle, beside the waves of SIN and COS."
  (let* ((circle (square-graph 25 45 250 '(-5/4 5/4) '(-5/4 5/4)))
         (waves (make-instance 'graph :left 335 :top 45 :width 280 :height 250
                                      :x-range '(0 360) :y-range '(-5/4 5/4)))
         (angle (llthw-book-code::radians 30))
         (x (cos angle))
         (y (sin angle)))
    (flet ((in-degrees (function)
             (lambda (degrees)
               (funcall function (llthw-book-code::radians degrees)))))
      (draw "1-27-11-waves" 640 345 "Sine and cosine on a circle, and as waves"
            (lambda (out)
              (axes out waves '(0 90 180 270 360) '(-1 0 1))
              (path out circle '((-5/4 0) (5/4 0)) :color *grid* :width 1)
              (path out circle '((0 -5/4) (0 5/4)) :color *grid* :width 1)
              (path out circle (circle-points 1) :color *muted* :width 1.5)
              (path out circle `((0 0) (,x ,y)))
              (path out circle `((0 0) (,x 0)) :color *blue* :width 3)
              (path out circle `((,x 0) (,x ,y)) :color *orange* :width 3)
              (dot out circle x y)
              (label out circle 0 0 "30°" :right 34 :down -5 :size 13)
              (loop for (function color) in `((cos ,*blue*) (sin ,*orange*))
                    for wave = (in-degrees function)
                    do (path out waves (curve-points wave 0 360) :color color)
                       (dot out waves 30 (funcall wave 30) :color color))
              (label out waves 0 5/4 "(cos angle)" :down -14 :right 28 :color *blue*)
              (label out waves 0 5/4 "(sin angle)" :down -14 :right 150 :color *orange*))))))

;;; Exercise 1.27.12

(defun draw-ships ()
  "Draw the Sisu, its movement, and the way to the raider, from above."
  (flet ((from-above (v)
           (list (aref v 0) (aref v 2))))
    (let* ((graph (square-graph 55 20 560 '(0 640) '(0 480)))
           (sisu llthw-book-code::*sisu*)
           (raider llthw-book-code::*raider*)
           (moved (llthw-book-code::v+
                   sisu (llthw-book-code::scale 60 llthw-book-code::*velocity*))))
      (draw "1-27-12-ships" 640 480 "The Sisu and the raider, seen from above"
            (lambda (out)
              (axes out graph '(0 200 400 600) '(0 200 400))
              (arrow out graph (from-above sisu) (from-above moved) :color *blue*)
              (arrow out graph (from-above sisu) (from-above raider) :color *orange*)
              (loop for (v text right down) in `((,sisu "*sisu*" -26 26)
                                                 (,raider "*raider*" 12 5))
                    for (x y) = (from-above v)
                    do (dot out graph x y)
                       (label out graph x y text :right right :down down))
              (destructuring-bind (x y) (from-above moved)
                (label out graph x y "(scale 60 *velocity*)" :right 10 :down 5))
              (label out graph 250 250 "(v- *raider* *sisu*)" :right 14 :down 10))))))

;;; Exercise 1.27.14

(defun draw-order ()
  "Draw a shape turned and reflected, in both orders."
  (flet ((corners (shape)
           (mapcar (lambda (v) (coerce v 'list)) shape)))
    (draw "1-27-14-order" 640 350 "The same two transformations, in both orders"
          (lambda (out)
            (loop with shape = llthw-book-code::*shape*
                  for (left title first second)
                    in `((40 "reflect, then turn"
                             ,llthw-book-code::*reflect* ,llthw-book-code::*turn*)
                         (350 "turn, then reflect"
                              ,llthw-book-code::*turn* ,llthw-book-code::*reflect*))
                  for graph = (square-graph left 60 250 '(-5 5) '(-5 5))
                  for middle = (llthw-book-code::transform-all first shape)
                  for last = (llthw-book-code::transform-all second middle)
                  do (path out graph '((-5 0) (5 0)) :color *grid* :width 1)
                     (path out graph '((0 -5) (0 5)) :color *grid* :width 1)
                     (shape out graph (corners shape) :color *ink*)
                     (shape out graph (corners middle) :color *blue*)
                     (shape out graph (corners last) :color *orange*)
                     (label out graph -5 5 title :down -26)
                     (loop for corners in (list shape middle last)
                           for text in '("1" "2" "3")
                           for (x y) = (coerce (third corners) 'list)
                           do (label out graph x y text
                                     :right (cond ((> (abs x) 2) 8)
                                                  ((plusp x) 9)
                                                  (t -9))
                                     :down 5
                                     :anchor (if (< -2 x 0) "end" "start"))))))))

;;; Exercise 1.27.16

(defun draw-rail ()
  "Draw a rail from above, and where each point on it crosses the screen."
  (let ((graph (make-instance 'graph :left 60 :top 45 :width 550 :height 300
                                     :x-range '(0 11/2) :y-range '(0 1))))
    (draw "1-27-16-rail" 640 390 "Points on a rail, and where they cross the screen"
          (lambda (out)
            (path out graph '((0 0) (11/2 0)) :color *grid* :width 1)
            (path out graph '((0 1) (11/2 1)) :color *muted* :width 1.5)
            (path out graph '((1 0) (1 1)) :color *ink* :width 3)
            (loop for z from 1 to 5
                  for x = (aref (llthw-book-code::project (vector 1 -1 z)) 0)
                  do (path out graph (list (list 0 x) (list 1 x))
                           :color *grid* :width 1)
                     (path out graph (list '(0 0) (list z 1)) :color *blue* :width 1.5)
                     (dot out graph z 1 :color *blue*)
                     (label out graph z 0 (format nil "~D" z)
                            :down 20 :anchor "middle" :color *muted* :size 13)
                     (label out graph 0 x (format nil "~A" x)
                            :right -8 :down 5 :anchor "end" :color *muted* :size 13))
            (loop for z from 1 to 5
                  for x = (aref (llthw-book-code::project (vector 1 -1 z)) 0)
                  do (dot out graph 1 x :color *orange*))
            (dot out graph 0 0)
            (label out graph 0 0 "you" :right -8 :down 20 :size 13 :anchor "middle")
            (label out graph 1 1 "screen" :down -16 :anchor "middle")
            (label out graph 11/2 1 "rail" :down -16 :anchor "end")))))

;;; Exercise 1.27.19

(defun draw-differential ()
  "Draw the change in SQUARE from 3 to 4, as a differential and a remainder."
  (let* ((square 'llthw-book-code::square)
         (graph (make-instance 'graph :left 50 :top 20 :width 425 :height 370
                                      :x-range '(5/2 17/4) :y-range '(6 18)))
         (y (funcall square 3))
         (remainder (llthw-book-code::remainder square 3 1 6))
         (end (+ y (llthw-book-code::change square 3 1)))
         (middle (- end remainder)))
    (draw "1-27-19-differential" 640 430 "The change in square, in two parts"
          (lambda (out)
            (axes out graph '(3 4) '(6 9 12 15 18))
            (path out graph `((5/2 ,(- y 3)) (17/4 ,(+ y 15/2))) :color *muted* :width 1.5)
            (path out graph (curve-points square 5/2 17/4) :width 2.5)
            (path out graph `((3 ,y) (4 ,y)) :color *muted* :dash "4 5")
            (path out graph `((4 ,y) (4 ,middle)) :color *orange* :width 4)
            (path out graph `((4 ,middle) (4 ,end)) :color *blue* :width 4)
            (dot out graph 3 y)
            (dot out graph 4 end)
            (label out graph 7/2 y "dx = 1" :down 20 :anchor "middle")
            (label out graph 4 12 (format nil "(* 6 dx) = ~D" (- middle y))
                   :right 12 :down 5)
            (label out graph 4 end (format nil "remainder = ~D" remainder)
                   :right -12 :down -8 :anchor "end")
            (label out graph 17/4 18 "square" :right 8 :down 10)))))

;;; Exercise 1.27.20

(defun secant (function x dx)
  "Return a function for the line through FUNCTION at X and at X plus DX."
  (let ((slope (llthw-book-code::ratio-of-change function x dx))
        (y (funcall function x)))
    (lambda (other)
      (+ y (* slope (- other x))))))

(defun draw-secants ()
  "Draw lines through SQUARE at 3, closing in on its derivative."
  (let ((square 'llthw-book-code::square)
        (graph (make-instance 'graph :left 50 :top 20 :width 425 :height 370
                                     :x-range '(2 11/2) :y-range '(0 31))))
    (draw "1-27-20-secants" 640 430 "Lines through the curve of square, starting at 3"
          (lambda (out)
            (axes out graph '(2 3 4 5) '(0 10 20 30))
            (loop for (dx color) in `((2 ,*dim-blue*) (1 ,*blue*))
                  for line = (secant square 3 dx)
                  do (path out graph (curve-points line 2 11/2 1) :color color)
                     (label out graph 11/2 (funcall line 11/2)
                            (format nil "dx = ~D, ratio ~D" dx
                                    (llthw-book-code::ratio-of-change square 3 dx))
                            :right 8 :down 5))
            (let* ((slope (funcall (llthw-book-code::derivative square) 3))
                   (tangent (lambda (x) (+ 9 (* slope (- x 3))))))
              (path out graph (curve-points tangent 2 11/2 1)
                    :color *orange* :width 2.5)
              (label out graph 11/2 (funcall tangent 11/2)
                     (format nil "derivative, ~D" slope) :right 8 :down 5))
            (path out graph (curve-points square 2 11/2) :width 2.5)
            (label out graph 2 4 "square" :right 0 :down -28)
            (dolist (x '(3 4 5))
              (dot out graph x (funcall square x)))))))

;;; Exercise 1.27.21

(defun differential-points (derivative start end steps)
  "Return the points reached by adding up the differentials one at a time."
  (loop for i from 0 to steps
        for x = (+ start (* i (/ (- end start) steps)))
        collect (list x (if (zerop i)
                            0
                            (llthw-book-code::total-differential
                             derivative start x i)))))

(defun draw-totals ()
  "Draw the total change in SQUARE, and the total of its differentials."
  (let ((square 'llthw-book-code::square)
        (twice 'llthw-book-code::twice))
    (draw "1-27-21-totals" 640 390 "Adding up changes, and adding up differentials"
          (lambda (out)
            (destructuring-bind (changes differentials)
                (loop for left in '(45 365)
                      collect (make-instance 'graph :left left :top 65
                                                    :width 240 :height 280
                                                    :x-range '(0 3) :y-range '(0 9)))
              (dolist (graph (list changes differentials))
                (axes out graph '(0 1 2 3) '(0 3 6 9)))
              (path out changes (curve-points square 0 3) :width 2.5)
              (loop for x from 0 to 2
                    for y = (funcall square x)
                    for change = (llthw-book-code::change square x 1)
                    do (path out changes `((,x ,y) (,(1+ x) ,y))
                             :color *muted* :dash "4 5" :width 1.5)
                       (path out changes `((,(1+ x) ,y) (,(1+ x) ,(+ y change)))
                             :color *orange* :width 3)
                       (label out changes (1+ x) (+ y (/ change 2))
                              (format nil "~D" change)
                              :right (if (= x 2) 8 7) :down 5 :size 13))
              (label out changes 0 9 "(total-change #'square 0 3 3)" :down -36 :size 13)
              (label out changes 0 9
                     (format nil "~A" (llthw-book-code::total-change square 0 3 3))
                     :down -18 :size 13 :color *orange*)
              (path out differentials (curve-points square 0 3) :width 2.5)
              (loop for (steps color) in `((3 ,*blue*) (30 ,*orange*))
                    do (path out differentials (differential-points twice 0 3 steps)
                             :color color))
              (label out differentials 0 9 "adding up (* (twice x) dx)" :down -36 :size 13)
              (label out differentials 0 9
                     (format nil "3 steps: ~A"
                             (llthw-book-code::total-differential twice 0 3 3))
                     :down -18 :size 13 :color *blue*)
              (label out differentials 0 9
                     (format nil "30 steps: ~A"
                             (llthw-book-code::total-differential twice 0 3 30))
                     :right 104 :down -18 :size 13 :color *orange*))))))

;;; Exercise 1.27.22

(defun step-shapes (function start end steps slanted)
  "Return the corners of each shape under FUNCTION, with SLANTED tops or flat."
  (loop with dx = (/ (- end start) steps)
        repeat steps
        for x = start then (+ x dx)
        for left = (funcall function x)
        for right = (if slanted (funcall function (+ x dx)) left)
        collect (list (list x 0) (list x left)
                      (list (+ x dx) right) (list (+ x dx) 0))))

(defun draw-areas ()
  "Draw the area under SQUARE as rectangles, and as trapezoids."
  (draw "1-27-22-areas" 640 390 "The area under square, as rectangles and as trapezoids"
        (lambda (out)
          (loop for (method slanted left) in '((llthw-book-code::rectangles nil 45)
                                               (llthw-book-code::trapezoids t 365))
                for graph = (make-instance 'graph :left left :top 65
                                                  :width 250 :height 280
                                                  :x-range '(0 3) :y-range '(0 9))
                do (axes out graph '(0 1 2 3) '(0 3 6 9))
                   (dolist (corners (step-shapes 'llthw-book-code::square 0 3 3 slanted))
                     (shape out graph corners))
                   (path out graph (curve-points 'llthw-book-code::square 0 3)
                         :width 2.5)
                   (label out graph 0 9
                          (format nil "(~(~A~) #'square 0 3 3)" method)
                          :down -36 :size 13)
                   (label out graph 0 9
                          (format nil "~A" (funcall method 'llthw-book-code::square 0 3 3))
                          :down -18 :size 13 :color *orange*)))))

(defun draw-hidden-gap ()
  "Draw HIDDEN-GAP, with every point where SIMPSON calls it."
  (let ((graph (make-instance 'graph :left 50 :top 20 :width 560 :height 340
                                     :x-range '(-1 2) :y-range '(-22 22)))
        (gap 'llthw-book-code::hidden-gap)
        (points '()))
    (llthw-book-code::simpson (lambda (x)
                                (let ((y (funcall gap x)))
                                  (push (list x y) points)
                                  y))
                              -1 2 10)
    (draw "1-27-22-hidden-gap" 640 400 "The curve of hidden-gap, and the points that simpson uses"
          (lambda (out)
            (axes out graph '(-1 0 1 2) '(-20 -10 0 10 20))
            (path out graph '((0 -22) (0 22)) :color *muted* :width 1.5 :dash "5 5")
            (path out graph (curve-points gap -1 -1/22) :width 2)
            (path out graph (curve-points gap 1/22 2) :width 2)
            (loop for (x y) in (remove-duplicates points :test #'equal)
                  do (dot out graph x y :color *orange*))
            (label out graph 0 -16 "no value at 0" :right 10)))))

;;; Exercise 1.27.23

(defun draw-step (out graph function guess color)
  "Draw one step of Newton's method from GUESS, and return the next one."
  (let ((y (funcall function guess))
        (next (llthw-book-code::improve function guess)))
    (path out graph `((,guess 0) (,guess ,y)) :color *muted* :dash "4 5" :width 1.5)
    (path out graph `((,guess ,y) (,next 0)) :color color)
    (dot out graph guess y)
    next))

(defun draw-newton ()
  "Draw two steps of Newton's method for ROOT-OF-TWO, starting from 3."
  (let ((graph (make-instance 'graph :left 50 :top 20 :width 560 :height 360
                                     :x-range '(1 16/5) :y-range '(-3/2 17/2)))
        (function 'llthw-book-code::root-of-two))
    (draw "1-27-23-newton" 640 420 "Two steps of Newton's method"
          (lambda (out)
            (axes out graph '(1 2) '(0 2 4 6 8))
            (path out graph (curve-points function 1 16/5) :width 2.5)
            (loop with guess = 3
                  for color in (list *blue* *orange*)
                  do (setf guess (draw-step out graph function guess color))
                     (label out graph guess 0 (format nil "~A" guess)
                            :down 20 :right 4 :anchor "middle"))
            (label out graph 3 0 "3" :down 20 :right 4 :anchor "middle")
            (label out graph 5/2 17/4 "root-of-two" :right -14 :down -8 :anchor "end")))))

(defun draw-restless ()
  "Draw the two steps between which RESTLESS sends Newton's method."
  (let ((graph (make-instance 'graph :left 50 :top 20 :width 560 :height 360
                                     :x-range '(-9/4 7/4) :y-range '(-3 4)))
        (function 'llthw-book-code::restless))
    (draw "1-27-23-restless" 640 420 "Newton's method, going back and forth"
          (lambda (out)
            (axes out graph '(-2 -1 0 1) '(-2 0 2 4))
            (path out graph (curve-points function -21/10 8/5) :width 2.5)
            (draw-step out graph function 0 *blue*)
            (draw-step out graph function 1 *orange*)
            (label out graph -4/5 3 "restless" :down -16 :anchor "middle")))))

;;; Exercise 1.27.26

(defun draw-cube ()
  "Draw the cube from the wireframe exercise, with smooth lines."
  (let ((graph (square-graph 135 5 370 '(-2/5 2/5) '(-2/5 2/5))))
    (flet ((on-screen (corner)
             (coerce (llthw-book-code::project (llthw-book-code::place corner 0.4d0))
                     'list)))
      (draw "1-27-26-cube" 640 380 "A cube in perspective"
            (lambda (out)
              (loop for (a b) in (llthw-book-code::edges llthw-book-code::*cube*)
                    do (path out graph (list (on-screen a) (on-screen b))
                             :color *blue*))
              (loop for corner in llthw-book-code::*cube*
                    for (x y) = (on-screen corner)
                    do (dot out graph x y :color *orange*)))))))

;;; Exercise 1.28.19

(defun curve-root (a b)
  "Return the real root of x^3 + Ax + B, when it has only one, by bisection."
  (loop with low = -10d0
        with high = 10d0
        repeat 100
        for middle = (/ (+ low high) 2)
        do (if (minusp (+ (expt middle 3) (* a middle) b))
               (setf low middle)
               (setf high middle))
        finally (return low)))

(defun draw-curve ()
  "Draw the sum of two points on the curve y^2 = x^3 - x + 1."
  (let* ((graph (make-instance 'graph :left 60 :top 20 :width 540 :height 380
                                      :x-range '(-3 4) :y-range '(-7 7)))
         (p '(0 1))
         (q '(3 5))
         (sum (llthw-book-code::curve-add p q -1))
         (third (list (first sum) (- (second sum))))
         (start (curve-root -1 1)))
    (flet ((upper (x)
             (sqrt (max 0d0 (+ (expt x 3) (- x) 1))))
           (line (x)
             (+ 1 (* 4/3 x))))
      (draw "1-28-19-curve" 640 440 "Adding two points on an elliptic curve"
            (lambda (out)
              (axes out graph '(-3 -2 -1 0 1 2 3 4) '(-6 -3 0 3 6))
              (path out graph (curve-points #'line -3 4 1) :color *blue*)
              (path out graph (append (reverse (curve-points (lambda (x) (- (upper x)))
                                                             start 37/10))
                                      (curve-points #'upper start 37/10))
                    :width 2.5)
              (path out graph (list third sum) :color *muted* :dash "4 5" :width 1.5)
              (loop for (point text color right down anchor)
                      in `((,p "(0, 1)" ,*ink* -10 -8 "end")
                           (,q "(3, 5)" ,*ink* -10 -8 "end")
                           (,third "third point" ,*blue* -12 6 "end")
                           (,sum "the sum" ,*orange* -12 6 "end"))
                    do (dot out graph (first point) (second point) :color color)
                       (label out graph (first point) (second point) text
                              :right right :down down :anchor anchor :color color))
              (label out graph 37/10 (- (upper 37/10)) "y^2 = x^3 - x + 1"
                     :right -16 :down 4 :anchor "end"))))))

(defun draw-all ()
  "Read the exercises, and draw every graph.  Return a list of their names."
  (mapc #'load-exercise '("1-27-09-complex-plane" "1-27-10-close-enough"
                          "1-27-11-triangles" "1-27-12-vectors"
                          "1-27-13-between-vectors" "1-27-14-transformations"
                          "1-27-15-space" "1-27-16-perspective"
                          "1-27-19-change" "1-27-20-derivatives"
                          "1-27-21-adding-change" "1-27-22-areas"
                          "1-27-23-newton" "1-27-26-together"
                          "1-28-19-elliptic-curves"))
  (mapcar #'funcall (list #'draw-turns #'draw-waves #'draw-ships #'draw-order
                          #'draw-rail #'draw-differential #'draw-secants
                          #'draw-totals #'draw-areas #'draw-hidden-gap
                          #'draw-newton #'draw-restless #'draw-cube
                          #'draw-curve)))
