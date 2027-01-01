<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-09-00-audio/">Generative Audio</a></li>
  <li class="active">Breeding an Instrument</li>
</ol>

## Extra Credit Project 3.9.5

# Breeding an Instrument

<!-- Replayed on 2026-12-31 with SBCL 2.7.0 and the 2026-12-26 Quicklisp dist, as an ordinary user, against a snapshot of the finished project.  The bells liked in the first generation were picked by number, not by ear, since nobody listened; yours should be picked by listening.  The church bell's partials, as multiples of its note, are the ones that bell founders tune a church bell to: hum, prime, tierce, quint, nominal and superquint; their loudness and how quickly each dies away were made up for this Project, TODO(verify) against a recording. -->

The bell from Stage 3 has three numbers: how fast the bending wave goes compared with the note, how far it bends, and how long the bell rings.  Each setting is a different bell, and most of them are horrible; finding a good one by turning the three knobs by hand takes a long time, and finding a good one in an instrument with thirty knobs takes for ever.

*Breeding* is another way, the one that people have used on plants and animals for ten thousand years, and that John Holland made into a *genetic algorithm*, in the 1970s: make a crowd of them at random; keep the ones you like; cross them, so that each child takes each of its numbers from one parent or the other; change a few numbers a little, at random, so that something new can turn up; and do it again.  Ten generations later, you have a sound that nobody designed.

You can be the one who chooses, by listening.  Or, with nobody choosing, you can give it a sound to aim at, and a way to measure how far off each bell is: a *spectrum*, how loud each of 48 frequencies is in the first half second, from 100 to 8,000 hertz, each the same ratio above the last, as the keys of a piano are; and the distance between two spectra.  The sound to aim at should be a recording of a real bell, which is better if you have one: record a bell, and convert the recording to a 16-bit stereo WAV file, with SoX or Audacity, for `read-wav`.  Here, a bell built from the partials that a church bell is tuned to stands in for it.

### In the File

Add the breeding system to `joel.asd`:

```lisp
(asdf:defsystem "joel/breeding"
  :description "Bells bred by choosing, crossing and changing."
  :depends-on ("joel")
  :components ((:module "src"
                :components ((:file "breeding")))))
```

Create `src/breeding.lisp`:

```lisp
;;;; src/breeding.lisp
;;;;
;;;; Breeding an instrument: bells whose numbers are picked by chance,
;;;; crossed and changed, and chosen by an ear or by a measure.

(defpackage #:joel/breeding
  (:use #:cl #:joel)
  (:export
   #:*genes*
   #:random-genome
   #:genome-bell
   #:audition
   #:breed
   #:church-bell
   #:spectrum
   #:spectrum-distance
   #:evolve))

(in-package #:joel/breeding)

;;; Genes

(defparameter *genes*
  '((:ratio 1/2 8) (:index 0 12) (:ring 1/2 5))
  "The numbers a bell is made from, and the lowest and highest each can be: the ratio of the bending wave's frequency to the note's, how much it bends, and how long the bell rings.")

(defun random-genome ()
  "Return a bell's genes picked by chance: a plist of each gene's value."
  (loop for (name low high) in *genes*
        append (list name (+ low (* (chance) (- high low))))))

(defun genome-bell (genome &key (frequency 440d0))
  "Return the samples of the bell that GENOME makes, at FREQUENCY."
  (bell frequency 1 0.8d0 :ratio (getf genome :ratio) :index (getf genome :index)
                          :ring (getf genome :ring)))

(defun audition (population directory)
  "Write each bell of POPULATION to DIRECTORY as a WAV file, numbered from 1, for choosing by ear, and return the directory."
  (let ((directory (ensure-directories-exist directory)))
    (loop for genome in population
          for i from 1
          for samples = (genome-bell genome)
          do (write-wav (merge-pathnames (format nil "bell-~2,'0d.wav" i) directory) samples))
    directory))

;;; Crossing and changing

(defun cross (mother father)
  "Return a child of MOTHER and FATHER, taking each gene from one of them, by chance."
  (loop for (name) in *genes*
        append (list name (getf (if (< (chance) 1/2) mother father) name))))

(defun mutate (genome &key (rate 1/5) (size 1/10))
  "Return GENOME with each gene changed, RATE of the time, by up to SIZE of its range either way, and kept in its range."
  (loop for (name low high) in *genes*
        for value = (getf genome name)
        append (list name (if (< (chance) rate)
                              (max low (min high (+ value (* size (- high low) (- (* 2 (chance)) 1)))))
                              value))))

(defun breed (chosen &key (size 40) (rate 1/5))
  "Return a new population of SIZE from CHOSEN, the genomes that were liked: they stay, and the rest are their children, crossed and changed."
  (append chosen
          (loop repeat (- size (length chosen))
                collect (mutate (cross (pick chosen) (pick chosen)) :rate rate))))

;;; A measure instead of an ear

(defun church-bell (&key (frequency 440d0) (seconds 4))
  "Return a bell built from the partials a church bell is tuned to, at these multiples of its note: the hum an octave below, the prime, a minor third, a fifth, the nominal an octave above, and a fifth above that, each dying away at its own rate.  It stands in for a recording of a real bell, which is better if you have one."
  (let ((samples (make-samples seconds)))
    (loop for (multiple loudness decay) in '((1/2 0.6 0.6) (1 0.5 1.2) (6/5 0.45 1.5)
                                             (3/2 0.3 2) (2 0.6 2.5) (3 0.25 4))
          for rate = (/ (* 2 pi frequency multiple) *sample-rate*)
          do (dotimes (i (length samples))
               (let ((time (/ i *sample-rate* 1d0)))
                 (incf (aref samples i)
                       (* loudness (min 1 (* 200 time)) (exp (- (* decay time))) (sin (* rate i)))))))
    samples))

(defparameter *bands*
  (loop for i from 0 below 48 collect (* 100 (expt 80 (/ i 47d0))))
  "The frequencies a spectrum is measured at: 48 of them, from 100 to 8,000 hertz, each the same ratio above the last.")

(defun spectrum (samples &key (seconds 1/2))
  "Return how much of each of *BANDS* there is in the first SECONDS of SAMPLES, as the logarithm of its loudness."
  (let ((end (min (length samples) (round (* seconds *sample-rate*)))))
    (mapcar (lambda (frequency)
              (log (+ 1d-3 (joel::loudness-at samples frequency 0 end))))
            *bands*)))

(defun spectrum-distance (a b)
  "Return how far apart two spectra are: the sum of how far apart they are in each band."
  (reduce #'+ (mapcar (lambda (x y) (abs (- x y))) a b)))

(defun evolve (target &key (size 40) (generations 10) (keep 8) (seed 1))
  "Breed bells for GENERATIONS generations of SIZE, keeping the KEEP whose spectra are nearest TARGET's each time, with nobody choosing.  Return the best genome, and its distance from TARGET in each generation."
  (with-seed (seed)
    (let* ((target (spectrum target))
           (population (loop repeat size collect (random-genome)))
           (history '()))
      (flet ((rank (population)
               (sort (mapcar (lambda (genome)
                               (cons (spectrum-distance target (spectrum (genome-bell genome)))
                                     genome))
                             population)
                     #'< :key #'car)))
        (loop repeat generations
              for ranked = (rank population)
              do (push (car (first ranked)) history)
                 (setf population (breed (mapcar #'cdr (subseq ranked 0 keep)) :size size)))
        (let ((best (first (rank population))))
          (values (cdr best) (reverse (cons (car best) history))))))))
```

### In the REPL

Make forty bells, and listen to them; choose the ones you like, by number, and breed the next generation; then let the measure choose, from the church bell, with four different seeds:

```lisp
(ql:quickload "joel/breeding")

(in-package :joel/breeding)

(defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))

*genes*

(defparameter *population* (with-seed (1) (loop repeat 40 collect (random-genome))))

(subseq *population* 0 3)

(audition *population* (merge-pathnames "generation-1/" *out*))
```

```bash
$ ls out/generation-1 | head -5
```

```lisp
(defparameter *liked* (mapcar (lambda (number) (nth (1- number) *population*)) '(4 9 17 30)))

(defparameter *population* (with-seed (2) (breed *liked*)))

(subseq *population* 4 7)

(audition *population* (merge-pathnames "generation-2/" *out*))

(write-wav (merge-pathnames "church-bell.wav" *out*) (church-bell))

(length *bands*)

(spectrum-distance (spectrum (church-bell)) (spectrum (church-bell)))

(spectrum-distance (spectrum (church-bell))
                   (spectrum (genome-bell '(:ratio 1.4d0 :index 4 :ring 3))))

(multiple-value-bind (best history) (time (evolve (church-bell) :seed 1))
  (list best (mapcar #'round history)))

(loop for seed from 2 to 4
      collect (multiple-value-bind (best history) (evolve (church-bell) :seed seed)
                (list (round (first (last history))) best)))

(write-wav (merge-pathnames "evolved-bell.wav" *out*)
           (genome-bell (evolve (church-bell) :seed 1)))
```

### What You Should See

```
* (ql:quickload "joel/breeding")
To load "joel/breeding":
  Load 1 ASDF system:
    joel/breeding
; Loading "joel/breeding"
[package joel]....................................
[package joel/breeding]..
("joel/breeding")

* (in-package :joel/breeding)
#<PACKAGE "JOEL/BREEDING">

* (defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))
*OUT*

* *genes*
((:RATIO 1/2 8) (:INDEX 0 12) (:RING 1/2 5))

* (defparameter *population* (with-seed (1) (loop repeat 40 collect (random-genome))))
*POPULATION*

* (subseq *population* 0 3)
((:RATIO 2.7168064484139904d0 :INDEX 0.6514757126569748d0 :RING
  2.8268643382471055d0)
 (:RATIO 2.909100463264622d0 :INDEX 8.159862807020545d0 :RING
  1.2817050446756184d0)
 (:RATIO 2.5866476057562977d0 :INDEX 3.178840309381485d0 :RING
  2.515304237487726d0))

* (audition *population* (merge-pathnames "generation-1/" *out*))
#P"/home/you/quicklisp/local-projects/joel/out/generation-1/"

$ ls out/generation-1 | head -5
bell-01.wav
bell-02.wav
bell-03.wav
bell-04.wav
bell-05.wav

* (defparameter *liked* (mapcar (lambda (number) (nth (1- number) *population*)) '(4 9 17 30)))
*LIKED*

* (defparameter *population* (with-seed (2) (breed *liked*)))
*POPULATION*

* (subseq *population* 4 7)
((:RATIO 2.4183003215584904d0 :INDEX 3.1693139020353556d0 :RING
  3.7442895823623985d0)
 (:RATIO 0.9747717949794605d0 :INDEX 2.315890206210315d0 :RING
  3.7442895823623985d0)
 (:RATIO 0.9747717949794605d0 :INDEX 10.410520260594785d0 :RING
  2.1001363892573863d0))

* (audition *population* (merge-pathnames "generation-2/" *out*))
#P"/home/you/quicklisp/local-projects/joel/out/generation-2/"

* (write-wav (merge-pathnames "church-bell.wav" *out*) (church-bell))
#P"/home/you/quicklisp/local-projects/joel/out/church-bell.wav"

* (length *bands*)
48

* (spectrum-distance (spectrum (church-bell)) (spectrum (church-bell)))
0.0d0

* (spectrum-distance (spectrum (church-bell))
                     (spectrum (genome-bell '(:ratio 1.4d0 :index 4 :ring 3))))
87.40602350961085d0

* (multiple-value-bind (best history) (time (evolve (church-bell) :seed 1))
    (list best (mapcar #'round history)))
Evaluation took:
  21.895 seconds of real time
  21.887894 seconds of total run time (21.616587 user, 0.271307 system)
  [ Real times consist of 0.338 seconds GC time, and 21.557 seconds non-GC time. ]
  [ Run times consist of 0.338 seconds GC time, and 21.550 seconds non-GC time. ]
  99.97% CPU
  59,116,512,562 processor cycles
  19,103,256,800 bytes consed
  
((:RATIO 1.513173408107832d0 :INDEX 1.2765909003093838d0 :RING
  3.149723856151104d0)
 (73 69 66 45 45 45 45 45 45 45 45))

* (loop for seed from 2 to 4
        collect (multiple-value-bind (best history) (evolve (church-bell) :seed seed)
                  (list (round (first (last history))) best)))
((26 (:RATIO 1/2 :INDEX 1.4775110671296714d0 :RING 4.133421067590826d0))
 (26 (:RATIO 1/2 :INDEX 1.5499637285247445d0 :RING 5))
 (40
  (:RATIO 1.4948725175345317d0 :INDEX 1.0171239836141468d0 :RING
   1.3939727412769571d0)))

* (write-wav (merge-pathnames "evolved-bell.wav" *out*)
             (genome-bell (evolve (church-bell) :seed 1)))
#P"/home/you/quicklisp/local-projects/joel/out/evolved-bell.wav"
```

Breeding by ear is slow, and that's the point: a generation of forty takes a few minutes to listen to, and after five or six, the crowd sounds like a family, with the numbers that you liked in common, and variations on them that you'd never have tried.

With the measure choosing, the distance falls quickly, and then stops: each run finds a bell as close as its first crowd allows, and stays there.  What it finds is revealing.  Two runs found a ratio of exactly a half, the bending wave an octave below the note, which makes partials at every multiple of half the note: the hum, the prime, the quint, the nominal and the superquint, five of the church bell's six, all but the tierce.  The others found a ratio near one and a half, the quint.  And the ring, how long the bell sounds, is different in every run, from under a second and a half to five: the measure only looks at the first half second, so it doesn't care how long a bell rings, and neither does the breeding.  Listen to `out/evolved-bell.wav` beside `out/church-bell.wav`: close at the start, and then wrong.

That's the lesson of every measure that stands in for an ear: the search finds exactly what you measured, and nothing that you didn't.  Some things to try:

* Measure the spectrum over several windows, the first half second, the next, and the one after, so that how the bell dies away counts too.  Does the ring settle down?
* Add genes: a second bending wave, or a different ring for the high partials than the low ones.  How many generations does it take now?
* Breed the string instead, with the loop's damping and the noise's brightness as genes, against a recording of a real guitar.

<ul class="pager">
  <li class="previous"><a href="/book/3-09-04-live-coding/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-10-00-data/">Next &raquo;</a><li>
</ul>
