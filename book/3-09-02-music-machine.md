<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-09-00-audio/">Generative Audio</a></li>
  <li class="active">A Machine That Makes Music</li>
</ol>

## Project 3.9.2

# A Machine That Makes Music

<!-- Every transcript below was replayed on 2026-12-31 with SBCL 2.7.0, CL-ISAAC 2.1.0 and the 2026-12-26 Quicklisp dist, on Ubuntu 24.04, as an ordinary user, each stage against a snapshot of the project as it stands at the end of that stage; Stage 1 with an empty ASDF cache, and the rest with the cache that the stage before them left, as yours will be.  Stages 11 and 12 played out loud through Harmony and PulseAudio, into a silent sink whose sound was recorded and checked; the MIDI device in Stage 11 was a FIFO, a named pipe, which the Lisp reads as it would read the device.  The two hidden shell commands that started and stopped the recording aren't shown.  Object addresses, times, the dots that Quicklisp prints while it loads, and the number of frames in a gap, will be different on your computer.  The two spectrograms were drawn with SoX, from sounds that the finished project made. -->

In *Variable Star*, Joel Johnston means to be a composer.  The program that you'll write in this Project is named after him, since that's its job too, and it will need all the help it can get: it has to make every sound it plays, out of nothing but numbers, and then decide, by itself, what to play.

You'll build it from the bottom up.  First the sound: a file of numbers, then notes with a beginning and an end, then instruments, each made by a different trick, and a room to play them in.  Then the decisions: rhythms spread as evenly as they'll go, chance that you can repeat, habits learned from old tunes, four voices that keep the rules of harmony, and patterns that grow.  Then **Sheffield**, a small language for saying what kind of piece you want, which puts them all together; noises and words; playing as you go, for as long as you like, out loud; being steered while it plays; and, at the end, an album.

### Requirements

* Makes every sound from numbers: no recordings, and no samples made by somebody else
* Has at least five instruments, in tune with each other, including a string, a bell and a drum
* Makes up rhythms, melodies and harmonies, each by more than one method
* Never breaks a rule of harmony that you've told it to keep, and can prove it
* Makes the same piece from the same seed, every time, in every Lisp that you have
* Makes pieces that go somewhere: a beginning, a middle, and an end that sounds like one
* Has a language for describing pieces, in which a piece is a list that you can print, save, change and play
* Plays for as long as you like without stopping, and without repeating itself
* Can be steered while it's playing, by a number from 0 to 1 for how tense things are, and changes in time with the music
* Makes noises as well as notes: rain, wind, footsteps, and a door
* Plays through your speakers, takes notes from a keyboard if you have one, and saves to a WAV file and a MIDI file
* Has tests that listen, since you can't sit through a thousand pieces

### Tools

* SBCL with Quicklisp, or LispWorks, or any other Common Lisp.  Everything up to and including Stage 10 needs nothing outside the language but a source of chance, and a program to play a WAV file, which every computer has.
* **CL-ISAAC** (BSD), the random number generator that you used in Chapter 2.18, by the author of this book, version 2.0 or later, which Quicklisp has carried since its dist of 2026-12-26
* **bordeaux-threads** (MIT), for the two threads of Stage 11, as in Chapter 2.9
* **Harmony** and **cl-mixed** (zlib), by Yukari Hafner, for playing out loud.  cl-mixed brings its own compiled library with it, and finds your system's sound output: PulseAudio, PipeWire or ALSA on Linux, CoreAudio on macOS, and WASAPI on Windows.
* **midi** (LGPL 2), by Robert Strandh and others, for reading and writing MIDI files
* **CFFI**, for taking notes from a keyboard on macOS and Windows, and **nibbles** (BSD), for writing numbers into Harmony's buffers
* A MIDI keyboard, if you have one.  Nothing depends on it.
* **FiveAM** (BSD), for the tests

Every Lisp library is in Quicklisp.  You'll keep the project in `~/quicklisp/local-projects/joel/`, and what it makes in an `out` folder inside it.  Listen to what you make as you go: that's the point.

### Building It

#### Stage 1: Forty-Four Thousand Numbers

Sound is air pressure, going up and down.  A microphone turns it into a voltage that goes up and down the same way, and a computer measures that voltage, over and over, at a steady rate: each measurement is a *sample*.  To play it back, the computer turns the numbers into a voltage again, and a speaker pushes the air.  How often you have to measure depends on the highest sound you want to keep: at least twice per cycle of it, as Harry Nyquist and Claude Shannon showed, and people hear up to about 20,000 cycles a second, so CDs measure 44,100 times a second, in each ear, and so will Joel.  Each number, here, is a double float from -1 to 1.

A sine wave is the simplest sound there is: one frequency and nothing else, like a tuning fork.  Its samples are the sine of a steadily growing angle, which grows by a whole circle for each cycle, 440 of them a second for the A that orchestras tune to.

To hear it, you need a file that a player understands, and the simplest is a WAV file, as in Chapter 1.25: a header of 44 octets saying what follows, and then the samples, as 16-bit integers, least significant octet first, left and right in turn.  A number too big for 16 bits can't be written, so it's *clipped* to the largest there is, which changes the shape of the wave, and you hear a harsh buzz.  And a sound that stops dead, in the middle of a cycle, jumps from wherever it was to nothing, which you hear as a click.  `largest-jump` finds the largest jump from one sample to the next.

##### In the File

Make a folder called `joel` in `~/quicklisp/local-projects/`, with folders called `src` and `tests` inside it, and create `joel.asd`:

```lisp
;;;; joel.asd

(asdf:defsystem "joel"
  :description "A machine that makes music: instruments, rules and chance."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "wav"))))
  :in-order-to ((test-op (test-op "joel/tests"))))

(asdf:defsystem "joel/tests"
  :description "Tests for Joel."
  :depends-on ("joel" "fiveam")
  :serial t
  :components ((:module "tests"
                :components ((:file "package")
                             (:file "wav"))))
  :perform (test-op (operation component)
             (unless (uiop:symbol-call :fiveam :run! (uiop:find-symbol* :joel :joel/tests))
               (error "Some of Joel's tests failed."))))
```

Create `src/package.lisp`:

```lisp
;;;; src/package.lisp

(defpackage #:joel
  (:use #:cl)
  (:export
   ;; Samples and WAV files
   #:*sample-rate*
   #:samples
   #:make-samples
   #:duration
   #:sine-wave
   #:count-clipped
   #:largest-jump
   #:write-wav
   #:read-wav))
```

Create `src/wav.lisp`.  `write-wav` builds the whole file in a vector of octets, one at a time, with `put-little-endian`, and writes it at once; `read-wav` reads one back, for the tests.

```lisp
;;;; src/wav.lisp

(in-package #:joel)

(defparameter *sample-rate* 44100
  "How many samples make one second of sound, for each ear.")

(deftype samples ()
  "A sound, as a vector of numbers from -1 to 1, one for each sample."
  '(simple-array double-float (*)))

(defun make-samples (seconds)
  "Return SECONDS of silence, as samples."
  (make-array (round (* seconds *sample-rate*))
              :element-type 'double-float
              :initial-element 0d0))

(defun duration (samples)
  "Return how many seconds SAMPLES lasts."
  (/ (length samples) *sample-rate*))

(defun sine-wave (frequency seconds &key (amplitude 1/2))
  "Return SECONDS of a sine wave of FREQUENCY, in hertz, at AMPLITUDE."
  (let ((samples (make-samples seconds))
        (step (/ (* 2 pi frequency) *sample-rate*))
        (amplitude (float amplitude 1d0)))
    (dotimes (i (length samples) samples)
      (setf (aref samples i) (* amplitude (sin (* step i)))))))

(defun count-clipped (samples)
  "Return how many of SAMPLES are louder than a WAV file can hold."
  (count-if (lambda (sample) (> (abs sample) 1d0)) samples))

(defun largest-jump (samples)
  "Return the largest change from one of SAMPLES to the next, counting silence before and after them, and where it happens.  A sudden jump is what you hear as a click."
  (let ((largest 0d0)
        (where 0)
        (previous 0d0))
    (loop for i from 0 to (length samples)
          for sample = (if (< i (length samples)) (aref samples i) 0d0)
          for jump = (abs (- sample previous))
          when (> jump largest)
            do (setf largest jump
                     where i)
          do (setf previous sample))
    (values largest where)))

(defun sample-integer (sample)
  "Return SAMPLE as a 16-bit signed integer, clipping it if it's too loud."
  (round (* 32767 (max -1d0 (min 1d0 sample)))))

(defun put-little-endian (integer count octets index)
  "Put the COUNT octets of INTEGER into OCTETS at INDEX, the least significant first, and return the index after them."
  (dotimes (i count (+ index count))
    (setf (aref octets (+ index i)) (ldb (byte 8 (* 8 i)) integer))))

(defun put-text (text octets index)
  "Put the characters of TEXT into OCTETS at INDEX, an octet each, and return the index after them."
  (loop for char across text
        for i from index
        do (setf (aref octets i) (char-code char)))
  (+ index (length text)))

(defun write-wav (path left &optional (right left))
  "Write LEFT and RIGHT to PATH as a 16-bit stereo WAV file, and return PATH."
  (assert (= (length left) (length right)) () "The two ears must be the same length.")
  (let* ((frames (length left))
         (data-size (* frames 2 2))
         (octets (make-array (+ 44 data-size) :element-type '(unsigned-byte 8)))
         (index 0))
    (flet ((text (string) (setf index (put-text string octets index)))
           (u16 (integer) (setf index (put-little-endian integer 2 octets index)))
           (u32 (integer) (setf index (put-little-endian integer 4 octets index))))
      (text "RIFF") (u32 (+ 36 data-size)) (text "WAVE")
      (text "fmt ") (u32 16)
      (u16 1)                           ; whole numbers, not floats
      (u16 2)                           ; two channels
      (u32 *sample-rate*)
      (u32 (* *sample-rate* 2 2))       ; octets a second
      (u16 4)                           ; octets a frame
      (u16 16)                          ; bits a sample
      (text "data") (u32 data-size)
      (dotimes (i frames)
        (u16 (ldb (byte 16 0) (sample-integer (aref left i))))
        (u16 (ldb (byte 16 0) (sample-integer (aref right i))))))
    (with-open-file (stream path :direction :output
                                 :element-type '(unsigned-byte 8)
                                 :if-exists :supersede)
      (write-sequence octets stream))
    path))

(defun read-wav (path)
  "Read a 16-bit stereo WAV file written by WRITE-WAV, and return its left and right samples, and its sample rate."
  (let ((octets (with-open-file (stream path :element-type '(unsigned-byte 8))
                  (let ((octets (make-array (file-length stream) :element-type '(unsigned-byte 8))))
                    (read-sequence octets stream)
                    octets))))
    (flet ((integer-at (index count &optional signed)
             (let ((value (loop for i below count
                                sum (ash (aref octets (+ index i)) (* 8 i)))))
               (if (and signed (logbitp (1- (* 8 count)) value))
                   (- value (ash 1 (* 8 count)))
                   value))))
      (assert (and (equalp (subseq octets 0 4) (map 'vector #'char-code "RIFF"))
                   (= (integer-at 22 2) 2) (= (integer-at 34 2) 16))
              () "~a isn't a 16-bit stereo WAV file." path)
      (let* ((frames (floor (integer-at 40 4) 4))
             (left (make-array frames :element-type 'double-float))
             (right (make-array frames :element-type 'double-float)))
        (dotimes (i frames)
          (setf (aref left i) (/ (integer-at (+ 44 (* 4 i)) 2 t) 32767d0)
                (aref right i) (/ (integer-at (+ 46 (* 4 i)) 2 t) 32767d0)))
        (values left right (integer-at 24 4))))))
```

Create `tests/package.lisp`:

```lisp
;;;; tests/package.lisp

(defpackage #:joel/tests
  (:use #:cl #:joel #:fiveam)
  (:export #:joel))

(in-package #:joel/tests)

(def-suite joel
  :description "All of Joel's tests.")

(defun temporary-file (name)
  "Return the path of a file called NAME in the system's temporary directory."
  (merge-pathnames name (uiop:temporary-directory)))
```

Create `tests/wav.lisp`:

```lisp
;;;; tests/wav.lisp

(in-package #:joel/tests)

(def-suite wav :in joel
  :description "Samples and WAV files.")

(in-suite wav)

(test header
  "A WAV file starts with the header that players expect."
  (let ((path (write-wav (temporary-file "joel-header.wav") (make-samples 1/10))))
    (with-open-file (stream path :element-type '(unsigned-byte 8))
      (let ((octets (make-array 44 :element-type '(unsigned-byte 8))))
        (read-sequence octets stream)
        (is (equalp (map 'vector #'char-code "RIFF") (subseq octets 0 4)))
        (is (equalp (map 'vector #'char-code "WAVE") (subseq octets 8 12)))
        (is (= (+ 44 (* 4410 4)) (file-length stream)))))))

(test round-trip
  "What's written is what's read, to within one step of 16 bits."
  (let ((wave (sine-wave 440 1/10)))
    (multiple-value-bind (left right rate)
        (read-wav (write-wav (temporary-file "joel-sine.wav") wave))
      (is (= 44100 rate))
      (is (= (length wave) (length left)))
      (is (every (lambda (a b) (< (abs (- a b)) (/ 1 32767))) wave left))
      (is (equalp left right)))))

(test clipping
  "Samples that are too loud are counted, and written as loud as a WAV file goes."
  (let ((wave (sine-wave 441 1/10 :amplitude 2)))
    (is (< 2000 (count-clipped wave) 3000))
    (is (= 1d0 (reduce #'max (read-wav (write-wav (temporary-file "joel-loud.wav") wave)))))))

(test clicks
  "A sine wave cut off halfway through a cycle ends with a jump."
  (is (< (largest-jump (sine-wave 441 1)) 0.04d0))
  (is (> (largest-jump (sine-wave 441 1025/44100 :amplitude 1/2)) 0.2d0)))
```

##### In the REPL

Make two seconds of an A, and write it to a file:

```lisp
(ql:quickload "joel")

(in-package :joel)

(defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))

(defparameter *a* (sine-wave 440 2))

(length *a*)

(subseq *a* 0 5)

(write-wav (merge-pathnames "a440.wav" *out*) *a*)
```

##### On the Command Line

Look at the file's header:

```bash
$ ls -l out/a440.wav && od -A d -t x1 -N 44 out/a440.wav
```

##### In the REPL

Then make one that's too loud, and one that stops in the middle of a cycle, twice, with a gap between; and run the tests:

```lisp
(defparameter *loud* (sine-wave 440 2 :amplitude 3/2))

(count-clipped *loud*)

(write-wav (merge-pathnames "loud.wav" *out*) *loud*)

(largest-jump *a*)

(largest-jump (sine-wave 440 2011/4000))

(write-wav (merge-pathnames "click.wav" *out*)
           (concatenate 'samples
                        (sine-wave 440 2011/4000) (make-samples 1/2) (sine-wave 440 2011/4000)))

(ql:quickload "joel/tests")

(asdf:test-system "joel")
```

##### What You Should See

```
* (ql:quickload "joel")
To load "joel":
  Load 1 ASDF system:
    joel
; Loading "joel"
[package joel]
("joel")

* (in-package :joel)
#<PACKAGE "JOEL">

* (defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))
*OUT*

* (defparameter *a* (sine-wave 440 2))
*A*

* (length *a*)
88200

* (subseq *a* 0 5)
#(0.0d0 0.03132416208937184d0 0.06252526184726405d0 0.09348072041362669d0
  0.12406892397186894d0)

* (write-wav (merge-pathnames "a440.wav" *out*) *a*)
#P"/home/you/quicklisp/local-projects/joel/out/a440.wav"

$ ls -l out/a440.wav && od -A d -t x1 -N 44 out/a440.wav
-rw-rw-r-- 1 you you 352844 Dec 31 20:16 out/a440.wav
0000000 52 49 46 46 44 62 05 00 57 41 56 45 66 6d 74 20
0000016 10 00 00 00 01 00 02 00 44 ac 00 00 10 b1 02 00
0000032 04 00 10 00 64 61 74 61 20 62 05 00
0000044

* (defparameter *loud* (sine-wave 440 2 :amplitude 3/2))
*LOUD*

* (count-clipped *loud*)
47200

* (write-wav (merge-pathnames "loud.wav" *out*) *loud*)
#P"/home/you/quicklisp/local-projects/joel/out/loud.wav"

* (largest-jump *a*)
0.03133955622173817d0
67253

* (largest-jump (sine-wave 440 2011/4000))
0.4728172398111151d0
22171

* (write-wav (merge-pathnames "click.wav" *out*)
             (concatenate 'samples
                          (sine-wave 440 2011/4000) (make-samples 1/2) (sine-wave 440 2011/4000)))
#P"/home/you/quicklisp/local-projects/joel/out/click.wav"

* (ql:quickload "joel/tests")
To load "joel/tests":
  Load 1 ASDF system:
    joel/tests
; Loading "joel/tests"
[package alexandria]..............................
[package alexandria-2]............................
[package net.didierverna.asdf-flv]................
[package trivial-backtrace].......................
[package it.bese.fiveam]..........................
[package joel/tests].
("joel/tests")

* (asdf:test-system "joel")

Running test suite JOEL
 Running test suite WAV
  Running test HEADER ...
  Running test ROUND-TRIP ....
  Running test CLIPPING ..
  Running test CLICKS ..
 Running test suite WAV
 Did 11 checks.
    Pass: 11 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

Play `out/a440.wav`, then `out/loud.wav`, then `out/click.wav`, with any player you have.  The A is pure and a little dull; the loud one buzzes, since more than half of its samples were too loud and were clipped flat; and the third clicks where each piece stops.

In the header, `52 49 46 46` is "RIFF", `57 41 56 45` is "WAVE", and `44 ac 00 00` is 44,100, least significant octet first.  The largest jump in the A is about three hundredths, just how far a sine wave moves in a sample; where the short one stops, it's nearly half the height of the wave.

#### Stage 2: Notes

A piano's keys are numbered as MIDI numbers them: middle C is 60, and the A above it is 69.  Each key is a twelfth of an octave above the last, and an octave doubles the frequency, so each key multiplies it by the twelfth root of two, about 1.0595, rather than adding to it; that's why the keys are evenly spaced to your ear, though the frequencies aren't.  `name-key` turns a name such as `"C4"` into its number, with octaves counted from C, as musicians count them.

How a note starts and stops is most of how you recognize it: a piano and an organ playing the same key sound nothing alike, largely because one strikes and dies away, and the other swells and holds.  An *envelope* describes that, in four parts: the *attack*, rising from nothing; the *decay*, falling to the *sustain* level, which is held while the key is down; and the *release*, dying away after it's let go.  A note that starts and stops at nothing never clicks.

A note, in Joel, is a list: when it starts, how long it lasts, both in beats, which key, how hard it's played, which instrument, and where it is, from left to right.  A *score* is a list of notes.  An *instrument* is a function of a frequency, a length in seconds and a velocity, which returns the note's samples; `render` plays each note of a score on its instrument, and adds it into a sound, at the right time and place, from the left ear to the right.  Adding sounds together can make them too loud, so `normalize` turns the result down until it fits.

##### In the File

Add `(:file "notes")` after `(:file "wav")`, in both systems in `joel.asd`, and add the new exports to `src/package.lisp`:

```lisp
   ;; Notes
   #:key-frequency
   #:name-key
   #:envelope
   #:apply-envelope
   #:sound
   #:make-sound
   #:sound-left
   #:sound-right
   #:add-into
   #:peak
   #:normalize
   #:save-sound
   #:instrument
   #:*instruments*
   #:note
   #:note-start
   #:note-length
   #:note-key
   #:note-velocity
   #:note-instrument
   #:note-pan
   #:score-length
   #:render))
```

Create `src/notes.lisp`.  `add-into` declares the types of its numbers, as the instruments will in the next stage: it's called for every note, and adds tens of thousands of samples each time, and telling the compiler that they're double floats lets it add them as they are, without making a new object for each one.

```lisp
;;;; src/notes.lisp

(in-package #:joel)

;;; From keys to frequencies

(defun key-frequency (key)
  "Return the frequency, in hertz, of KEY, numbered as MIDI numbers the keys of a piano: 60 is middle C, and 69 is the A above it, at 440 hertz.  Each key is a twelfth of an octave higher than the last, so a fraction of a key is a slightly sharper note."
  (* 440d0 (expt 2d0 (/ (- key 69) 12d0))))

(defun name-key (name)
  "Return the key of the note NAME, such as \"C4\", \"F#3\" or \"Bb5\": a letter, a sharp or a flat if it has one, and an octave.  Octaves are numbered from C, so C4 is middle C."
  (let* ((letter (char-upcase (char name 0)))
         (sharpness (case (char name 1) (#\# 1) (#\b -1) (t 0)))
         (octave (parse-integer name :start (if (zerop sharpness) 1 2))))
    (+ (* 12 (1+ octave))
       (ecase letter (#\C 0) (#\D 2) (#\E 4) (#\F 5) (#\G 7) (#\A 9) (#\B 11))
       sharpness)))

;;; Envelopes

(defun envelope (time length &key (attack 1/100) (decay 1/10) (sustain 7/10) (release 1/5))
  "Return how loud a note held for LENGTH seconds is at TIME, from 0 to 1.  It rises for ATTACK seconds, falls to SUSTAIN for DECAY seconds, stays there until it's let go, and then dies away for RELEASE seconds."
  (flet ((held (time)
           (cond ((< time attack) (/ time attack))
                 ((< time (+ attack decay))
                  (- 1 (* (- 1 sustain) (/ (- time attack) decay))))
                 (t sustain))))
    (cond ((< time 0) 0)
          ((< time length) (held time))
          ((< time (+ length release))
           (* (held length) (- 1 (/ (- time length) release))))
          (t 0))))

(defun apply-envelope (samples length &rest options)
  "Multiply SAMPLES by an envelope for a note held for LENGTH seconds, and return them.  OPTIONS are passed to ENVELOPE."
  (let ((rate (float *sample-rate* 1d0)))
    (declare (type samples samples) (type double-float rate))
    (dotimes (i (length samples) samples)
      (setf (aref samples i)
            (* (aref samples i)
               (float (apply #'envelope (/ i rate) length options) 1d0))))))

;;; Sounds, in stereo

(defstruct (sound (:constructor %make-sound (left right)))
  "Two ears' worth of samples."
  (left nil :type samples)
  (right nil :type samples))

(defun make-sound (seconds)
  "Return SECONDS of silence, in stereo."
  (%make-sound (make-samples seconds) (make-samples seconds)))

(defun add-into (sound samples seconds &key (gain 1) (pan 0))
  "Add SAMPLES into SOUND, starting SECONDS in, at GAIN, and from PAN, which goes from -1 on the left to 1 on the right.  Return SOUND.  Panning keeps the total power the same, so a sound in the middle isn't louder than one at the side."
  (let* ((start (round (* seconds *sample-rate*)))
         (left-gain (float (* gain (sqrt (/ (- 1 pan) 2))) 1d0))
         (right-gain (float (* gain (sqrt (/ (+ 1 pan) 2))) 1d0))
         (left (sound-left sound))
         (right (sound-right sound)))
    ;; Saying what the numbers are lets the compiler work on them directly,
    ;; rather than making a new object for each one.
    (declare (type samples samples left right) (type double-float left-gain right-gain))
    (loop for i from 0 below (length samples)
          for j from start below (length left)
          do (incf (aref left j) (* left-gain (aref samples i)))
             (incf (aref right j) (* right-gain (aref samples i))))
    sound))

(defun peak (sound)
  "Return the loudest sample in SOUND, in either ear."
  (max (reduce #'max (sound-left sound) :key #'abs :initial-value 0d0)
       (reduce #'max (sound-right sound) :key #'abs :initial-value 0d0)))

(defun normalize (sound &optional (loudest 9/10))
  "Turn SOUND up or down until its loudest sample is LOUDEST, and return it, and how much it was multiplied by."
  (let ((factor (if (zerop (peak sound)) 1d0 (float (/ loudest (peak sound)) 1d0))))
    (dolist (ear (list (sound-left sound) (sound-right sound)))
      (dotimes (i (length ear))
        (setf (aref ear i) (* factor (aref ear i)))))
    (values sound factor)))

(defun save-sound (sound path)
  "Write SOUND to PATH as a WAV file, and return PATH."
  (write-wav path (sound-left sound) (sound-right sound)))

;;; Instruments

(defvar *instruments* (make-hash-table)
  "Every instrument, by name.  An instrument is a function of a frequency, a length in seconds and a velocity from 0 to 1, which returns the samples of one note, including the sound it makes after it's let go.")

(defun instrument (name)
  "Return the instrument called NAME."
  (or (gethash name *instruments*)
      (error "There's no instrument called ~s." name)))

(defun (setf instrument) (function name)
  "Make FUNCTION the instrument called NAME."
  (setf (gethash name *instruments*) function))

(defun sine-instrument (frequency seconds velocity)
  "Play a sine wave at FREQUENCY for SECONDS, with an envelope."
  (apply-envelope (sine-wave frequency (+ seconds 1/5) :amplitude velocity) seconds))

(setf (instrument :sine) 'sine-instrument)

;;; Notes and scores

(defun note (start length key &key (velocity 3/4) (instrument :sine) (pan 0))
  "Return a note, which is a list: it starts START beats in, lasts LENGTH beats, and plays KEY on INSTRUMENT, at VELOCITY, from PAN."
  (list start length key velocity instrument pan))

(defun note-start (note) (first note))
(defun note-length (note) (second note))
(defun note-key (note) (third note))
(defun note-velocity (note) (fourth note))
(defun note-instrument (note) (fifth note))
(defun note-pan (note) (sixth note))

(defun score-length (score)
  "Return how many beats SCORE, a list of notes, lasts."
  (reduce #'max score :key (lambda (note) (+ (note-start note) (note-length note)))
                      :initial-value 0))

(defun render (score &key (tempo 120) (tail 2))
  "Play every note in SCORE at TEMPO, in beats a minute, and return the sound, with TAIL seconds after the last note for it to die away."
  (let* ((beat (/ 60 tempo))
         (sound (make-sound (+ (* beat (score-length score)) tail))))
    (dolist (note score sound)
      (add-into sound
                (funcall (instrument (note-instrument note))
                         (key-frequency (note-key note))
                         (* beat (note-length note))
                         (float (note-velocity note) 1d0))
                (* beat (note-start note))
                :pan (note-pan note)))))
```

Create `tests/notes.lisp`, and add it to the tests' system:

```lisp
;;;; tests/notes.lisp

(in-package #:joel/tests)

(def-suite notes :in joel
  :description "Keys, envelopes, sounds and rendering.")

(in-suite notes)

(test keys
  "Keys are numbered as MIDI numbers them, and every twelve keys is an octave."
  (is (= 440 (key-frequency 69)))
  (is (= 880 (key-frequency 81)))
  (is (< (abs (- (key-frequency 60) 261.6256d0)) 1d-4))
  (is (equal '(60 69 58 42 72)
             (mapcar #'name-key '("C4" "A4" "Bb3" "F#2" "C5")))))

(test envelopes
  "An envelope starts and ends in silence, and holds its sustain in between."
  (is (= 0 (envelope 0 1)))
  (is (= 1 (envelope 1/100 1)))
  (is (= 7/10 (envelope 1/2 1)))
  (is (= 0 (envelope 6/5 1)))
  (is (< (largest-jump (apply-envelope (sine-wave 440 1/2) 1/4)) 0.04d0)))

(test panning
  "A sound in the middle is as loud in both ears, and one at the side in only one."
  (let ((middle (add-into (make-sound 1/10) (sine-wave 441 1/10) 0))
        (left (add-into (make-sound 1/10) (sine-wave 441 1/10) 0 :pan -1)))
    (is (equalp (sound-left middle) (sound-right middle)))
    (is (< (peak (make-sound 1/10)) 1d-12))
    (is (< (reduce #'max (sound-right left) :key #'abs) 1d-9))))

(test rendering
  "A score is as long as its last note, and its tail, and can be turned down to fit."
  (let ((sound (render (list (note 0 1 60) (note 1 1 64) (note 1 1 67)) :tempo 60 :tail 1)))
    (is (= (* 3 44100) (length (sound-left sound))))
    (is (< 1 (peak sound)))
    (normalize sound)
    (is (< (abs (- 0.9d0 (peak sound))) 1d-12))))
```

##### In the REPL

Find some keys, look at an envelope, play a scale, and a chord that spreads from left to right:

```lisp
(ql:quickload "joel")

(in-package :joel)

(defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))

(key-frequency 69)

(key-frequency 81)

(key-frequency 60)

(mapcar #'name-key '("C4" "E4" "G4" "C5"))

(loop for time in '(0 1/200 1/100 1/20 11/100 1/2 1 11/10 6/5) collect (envelope time 1))

(largest-jump (sine-wave (key-frequency 60) 1/2))

(largest-jump (apply-envelope (sine-wave (key-frequency 60) 7/10) 1/2))

(defparameter *scale* (loop for name in '("C4" "D4" "E4" "F4" "G4" "A4" "B4" "C5")
                            for beat from 0
                            collect (note beat 1 (name-key name))))

(first *scale*)

(defparameter *sound* (render *scale* :tempo 120))

(peak *sound*)

(save-sound *sound* (merge-pathnames "scale.wav" *out*))

(defparameter *chord* (render (list (note 0 4 (name-key "C4") :pan -1)
                                    (note 1 3 (name-key "E4"))
                                    (note 2 2 (name-key "G4") :pan 1))
                              :tempo 60))

(peak *chord*)

(nth-value 1 (normalize *chord*))

(peak *chord*)

(save-sound *chord* (merge-pathnames "chord.wav" *out*))

(ql:quickload "joel/tests")

(asdf:test-system "joel")
```

##### What You Should See

```
* (ql:quickload "joel")
To load "joel":
  Load 1 ASDF system:
    joel
; Loading "joel"
[package joel].
("joel")

* (in-package :joel)
#<PACKAGE "JOEL">

* (defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))
*OUT*

* (key-frequency 69)
440.0d0

* (key-frequency 81)
880.0d0

* (key-frequency 60)
261.6255653005986d0

* (mapcar #'name-key '("C4" "E4" "G4" "C5"))
(60 64 67 72)

* (loop for time in '(0 1/200 1/100 1/20 11/100 1/2 1 11/10 6/5) collect (envelope time 1))
(0 1/2 1 22/25 7/10 7/10 7/10 7/20 0)

* (largest-jump (sine-wave (key-frequency 60) 1/2))
0.46843981335274243d0
22050

* (largest-jump (apply-envelope (sine-wave (key-frequency 60) 7/10) 1/2))
0.01855460659541963d0
506

* (defparameter *scale* (loop for name in '("C4" "D4" "E4" "F4" "G4" "A4" "B4" "C5")
                              for beat from 0
                              collect (note beat 1 (name-key name))))
*SCALE*

* (first *scale*)
(0 1 60 3/4 :SINE 0)

* (defparameter *sound* (render *scale* :tempo 120))
*SOUND*

* (peak *sound*)
0.8658614886982094d0

* (save-sound *sound* (merge-pathnames "scale.wav" *out*))
#P"/home/you/quicklisp/local-projects/joel/out/scale.wav"

* (defparameter *chord* (render (list (note 0 4 (name-key "C4") :pan -1)
                                      (note 1 3 (name-key "E4"))
                                      (note 2 2 (name-key "G4") :pan 1))
                                :tempo 60))
*CHORD*

* (peak *chord*)
1.1063995969113924d0

* (nth-value 1 (normalize *chord*))
0.8134493202206741d0

* (peak *chord*)
0.9d0

* (save-sound *chord* (merge-pathnames "chord.wav" *out*))
#P"/home/you/quicklisp/local-projects/joel/out/chord.wav"

* (ql:quickload "joel/tests")
To load "joel/tests":
  Load 1 ASDF system:
    joel/tests
; Loading "joel/tests"
[package joel/tests].
("joel/tests")

* (asdf:test-system "joel")

Running test suite JOEL
 Running test suite WAV
  Running test HEADER ...
  Running test ROUND-TRIP ....
  Running test CLIPPING ..
  Running test CLICKS ..
 Running test suite WAV
 Running test suite NOTES
  Running test KEYS ....
  Running test ENVELOPES .....
  Running test PANNING ...
  Running test RENDERING ...
 Running test suite NOTES
 Did 26 checks.
    Pass: 26 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

Middle C is 261.6 hertz, as the tuner on a phone will tell you.  With an envelope, the largest jump in the note is under two hundredths, instead of nearly a half, and `out/scale.wav` plays eight notes without a click.  The chord, in `out/chord.wav`, starts with C on the left, adds E in the middle, and G on the right; its three notes add up to more than 1, so it had to be turned down, by about a fifth, to fit.

#### Stage 3: Instruments

A sine wave sounds like nothing in particular.  Real instruments make many frequencies at once: the note's own, its *fundamental*, and others above it, its *partials*, and how loud each partial is, and how that changes, is what makes an instrument sound like itself.  There are many ways to make partials, and each instrument here uses a different one.

* **Adding**: an organ pad is a few sine waves at whole multiples of the note, each quieter than the last, which is how an organ's pipes are chosen too.  Playing them all twice, a few hundredths of a key apart, makes them beat slowly against each other, and the sound comes alive.
* **Bending**: John Chowning found, in 1973, that bending one sine wave's phase by another makes many partials at once, the more the further it bends.  If the bending wave's frequency isn't a whole multiple of the note's, neither are the partials, and that's what a bell sounds like.  Letting the bending fade as the bell rings makes it duller as it dies away, as a real one does.
* **Plucking**: Kevin Karplus and Alex Strong found, in 1983, that a burst of noise, going round a loop one period of a note long, with each sample averaged with the one before it each time round, turns into a plucked string: the averaging smooths the noise into a tone, and takes the high partials away first, as a real string loses them first.  It's about ten lines long, and you won't believe it until you hear it.
* A **drum** is a sine wave that starts high and falls fast, with a click of noise at the start; a **shaker** is a short burst of noise with its low part taken away.

The string has a catch.  Its loop is a whole number of samples long, so it can only play the frequencies that divide 44,100 by a whole number and a half: fine at the bottom, where a sample is a tiny part of a period, but a third of a key out at the top, where a period is only 21 samples long.  David Jaffe and Julius Smith's fix, published beside Karplus and Strong's paper, puts a small *all-pass filter* in the loop: it changes no frequency's loudness, but delays the sound by any fraction of a sample that you like, which makes up the difference.  `measure-pitch` checks how well it works, by finding the frequency near the expected one that's loudest in the note.

And instruments played in a silent, empty space sound dry and close.  A room adds echoes, thousands of them, each quieter than the last.  Manfred Schroeder's method, from 1962, fakes them with four rows of echoes side by side, each a different length, so that they never pile up on the same samples, and two *all-pass* filters after them, to smear the echoes together.  Each ear gets slightly different lengths, and that's what makes it sound like a room and not a tunnel.

##### In the File

Add `(:file "instruments")` after `(:file "notes")`, in both systems, and the new exports:

```lisp
   ;; Instruments
   #:noise
   #:organ
   #:bell
   #:pluck
   #:drum
   #:shaker
   #:measure-pitch
   #:reverberate))
```

Create `src/instruments.lisp`.  Its loops run tens of thousands of times for every note, so the busiest of them declare the types of their numbers, as `add-into` did.  `noise` uses Common Lisp's own `random`, for now.

```lisp
;;;; src/instruments.lisp

(in-package #:joel)

;;; Noise

(defun noise ()
  "Return a random sample, from -1 to 1."
  (- (random 2d0) 1d0))

;;; Adding: an organ pad

(defparameter *organ-partials* '((1 . 1) (2 . 1/2) (3 . 1/4) (4 . 1/8) (6 . 1/16))
  "The organ's partials: each is a multiple of the note's frequency, and how loud it is.")

(defun organ (frequency seconds velocity)
  "Play a soft organ pad: a few sine waves at whole multiples of FREQUENCY, twice over, a few hundredths of a key apart, so that they beat slowly against each other."
  (let* ((samples (make-samples (+ seconds 1/2)))
         (total (reduce #'+ *organ-partials* :key #'cdr))
         (step (/ (* 2 pi) *sample-rate*)))
    (declare (type samples samples) (type double-float step))
    (dolist (detune '(-3/100 3/100))
      (let ((base (* frequency (expt 2d0 (/ detune 12)))))
        (loop for (multiple . loudness) in *organ-partials*
              for gain = (float (/ (* velocity loudness) total 2) 1d0)
              for rate = (* step base multiple)
              when (< (* base multiple) (/ *sample-rate* 2))
                do (let ((gain gain) (rate rate))
                     (declare (type double-float gain rate))
                     (dotimes (i (length samples))
                       (incf (aref samples i) (* gain (sin (* rate i)))))))))
    (apply-envelope samples seconds :attack 1/5 :decay 1/5 :sustain 4/5 :release 1/2)))

;;; Bending: a bell

(defun bell (frequency seconds velocity &key (ratio 1.4d0) (index 4) (ring 3))
  "Play a bell: a sine wave at FREQUENCY, whose phase is bent by another at RATIO times its frequency, by INDEX at first and less as it rings.  A ratio that isn't a whole number gives partials that aren't, which is what makes a bell sound like a bell.  It rings for RING seconds, however long it's held."
  (declare (ignore seconds))
  (let ((samples (make-samples ring))
        (carrier (/ (* 2 pi frequency) *sample-rate*))
        (modulator (/ (* 2 pi frequency ratio) *sample-rate*))
        (index (float index 1d0))
        (ring (float ring 1d0))
        (velocity (float velocity 1d0)))
    (declare (type samples samples) (type double-float carrier modulator index ring velocity))
    (dotimes (i (length samples) samples)
      (let* ((time (/ i *sample-rate* 1d0))
             (fade (exp (- (/ (* 4 time) ring))))
             (bend (* index fade (sin (* modulator i)))))
        (setf (aref samples i)
              (* velocity fade (min 1 (* 200 time) (* 20 (- ring time)))
                 (sin (+ (* carrier i) bend))))))))

;;; Plucking: a string

(defun pluck (frequency seconds velocity &key (tuned t))
  "Play a plucked string, by Karplus and Strong's method: a burst of noise goes round a loop one period of FREQUENCY long, and each time round, each sample is averaged with the next, which smooths the noise into a tone that dies away.  If TUNED, a small all-pass filter makes up the fraction of a sample that a loop of whole samples can't."
  (let* ((period (/ *sample-rate* frequency))
         ;; Averaging delays the sound by half a sample, so the loop is
         ;; half a sample shorter than the period.
         ;; The all-pass filter makes up between a tenth of a sample and a
         ;; sample and a tenth: nearer nothing, it barely settles.
         (length (if tuned (floor (- period 1/2 1/10)) (round (- period 1/2))))
         (fraction (- period 1/2 length))
         (coefficient (/ (- 1 fraction) (+ 1 fraction)))
         (loop (make-array length :element-type 'double-float))
         (samples (make-samples (+ seconds 1/2)))
         (previous-in 0d0)
         (previous-out 0d0)
         (before 0d0)
         (index 0)
         (velocity (float velocity 1d0))
         (coefficient (float coefficient 1d0)))
    (declare (type samples loop samples) (type double-float previous-in previous-out before velocity coefficient)
             (type fixnum index length))
    (dotimes (i length)
      (setf (aref loop i) (noise)))
    (dotimes (i (length samples))
      (let* ((here (aref loop index))
             ;; HERE went round the loop LENGTH samples ago, and BEFORE
             ;; one sample before that.
             (smooth (* 0.996d0 (/ (+ here before) 2)))
             ;; The all-pass filter: it delays, but doesn't change how loud anything is.
             (out (if tuned
                      (+ (* coefficient smooth) previous-in (- (* coefficient previous-out)))
                      smooth)))
        (setf before here
              previous-in smooth
              previous-out out
              (aref loop index) out
              (aref samples i) (* velocity here)
              index (mod (1+ index) length))))
    (apply-envelope samples seconds :attack 1/1000 :decay 0 :sustain 1 :release 1/2)))

;;; A drum, and a shaker

(defun drum (frequency seconds velocity)
  "Play a drum: a sine wave that starts at three times FREQUENCY and falls to it in a few hundredths of a second, with a click of noise at the start."
  (declare (ignore seconds))
  (let ((samples (make-samples 1/2))
        (phase 0d0))
    (dotimes (i (length samples) samples)
      (let* ((time (/ i *sample-rate* 1d0))
             (pitch (* frequency (+ 1 (* 2 (exp (* -40 time)))))))
        (incf phase (/ (* 2 pi pitch) *sample-rate*))
        (setf (aref samples i)
              (* velocity (min 1 (* 20 (- 1/2 time)))
                 (+ (* (exp (* -8 time)) (sin phase))
                    (* 1/2 (exp (* -200 time)) (noise)))))))))

(defun shaker (frequency seconds velocity)
  "Play a shaker: a short burst of noise, with its low frequencies taken out."
  (declare (ignore frequency seconds))
  (let ((samples (make-samples 1/10))
        (low 0d0))
    (dotimes (i (length samples) samples)
      (let ((time (/ i *sample-rate* 1d0))
            (sample (noise)))
        ;; Following the noise slowly gives its low part; take that away.
        (setf low (+ low (* 1/10 (- sample low))))
        (setf (aref samples i)
              (* velocity 1/2 (min 1 (* 400 time)) (exp (* -60 time)) (- sample low)))))))

(setf (instrument :organ) 'organ
      (instrument :bell) 'bell
      (instrument :string) 'pluck
      (instrument :drum) 'drum
      (instrument :shaker) 'shaker)

;;; Measuring pitch

(defun loudness-at (samples frequency start end)
  "Return how much of FREQUENCY there is in SAMPLES from START to END, through a Hann window."
  (let ((rate (float (/ (* 2 pi frequency) *sample-rate*) 1d0))
        (step (float (/ (* 2 pi) (- end start)) 1d0))
        (real 0d0)
        (imaginary 0d0))
    (declare (type samples samples) (type double-float rate step real imaginary)
             (type fixnum start end))
    (loop for i from start below end
          for window = (- 0.5d0 (* 0.5d0 (cos (* step (- i start)))))
          do (incf real (* window (aref samples i) (cos (* rate i))))
             (incf imaginary (* window (aref samples i) (sin (* rate i)))))
    (sqrt (+ (* real real) (* imaginary imaginary)))))

(defun measure-pitch (samples expected &key (start 1/20) (seconds 1/4))
  "Return the frequency near EXPECTED, within half a key, that's loudest in SAMPLES, over SECONDS from START, and how far it is from EXPECTED in cents, hundredths of a key."
  (let* ((from (round (* start *sample-rate*)))
         (to (min (length samples) (+ from (round (* seconds *sample-rate*)))))
         (low (* expected (expt 2d0 -1/24)))
         (high (* expected (expt 2d0 1/24)))
         (golden (/ (- (sqrt 5d0) 1) 2)))
    ;; A golden-section search for the top of the peak.
    (loop repeat 60
          for a = (- high (* golden (- high low)))
          for b = (+ low (* golden (- high low)))
          do (if (> (loudness-at samples a from to) (loudness-at samples b from to))
                 (setf high b)
                 (setf low a)))
    (let ((found (/ (+ low high) 2)))
      (values found (* 1200 (log (/ found expected) 2))))))

;;; A room

(defun comb (samples delay feedback)
  "Return SAMPLES fed back into themselves DELAY samples later, by FEEDBACK each time: a row of echoes, dying away."
  (let ((out (make-array (length samples) :element-type 'double-float :initial-element 0d0))
        (feedback (float feedback 1d0)))
    (declare (type samples samples out) (type double-float feedback) (type fixnum delay))
    (dotimes (i (length samples) out)
      (setf (aref out i)
            (+ (aref samples i)
               (if (>= i delay) (* feedback (aref out (- i delay))) 0d0))))))

(defun all-pass (samples delay gain)
  "Return SAMPLES smeared over DELAY samples, without making any frequency louder than another."
  (let ((out (make-array (length samples) :element-type 'double-float :initial-element 0d0))
        (gain (float gain 1d0)))
    (declare (type samples samples out) (type double-float gain) (type fixnum delay))
    (dotimes (i (length samples) out)
      (let ((earlier-in (if (>= i delay) (aref samples (- i delay)) 0d0))
            (earlier-out (if (>= i delay) (aref out (- i delay)) 0d0)))
        (setf (aref out i)
              (+ (- (* gain (aref samples i))) earlier-in (* gain earlier-out)))))))

(defparameter *combs* '(1557 1617 1491 1422)
  "The delays, in samples, of the reverberator's echoes.  They have no common factors, so that their echoes don't pile up on the same samples.")

(defun reverberate (sound &key (size 1) (wet 1/4))
  "Put SOUND in a room, by Schroeder's method: four rows of echoes side by side, then two all-pass filters in a row to smear them, with each ear's delays slightly different.  SIZE stretches the delays, and WET is how much of the room to mix in.  Return the new sound."
  (flet ((in-room (samples spread)
           (let ((sum (make-array (length samples) :element-type 'double-float :initial-element 0d0)))
             (dolist (delay *combs*)
               (let ((echoes (comb samples (round (* size (+ delay spread))) 0.84d0)))
                 (dotimes (i (length sum))
                   (incf (aref sum i) (/ (aref echoes i) 4)))))
             (all-pass (all-pass sum (+ 556 spread) 1/2) (+ 225 spread) 1/2)))
         (blend (dry wet-samples)
           (let ((dry-gain (float (- 1 wet) 1d0))
                 (wet-gain (float wet 1d0)))
             (dotimes (i (length dry) dry)
               (setf (aref dry i) (+ (* dry-gain (aref dry i)) (* wet-gain (aref wet-samples i))))))))
    (let ((left (copy-seq (sound-left sound)))
          (right (copy-seq (sound-right sound))))
      (%make-sound (blend left (in-room (sound-left sound) 0))
                   (blend right (in-room (sound-right sound) 23))))))
```

Create `tests/instruments.lisp`, and add it to the tests' system:

```lisp
;;;; tests/instruments.lisp

(in-package #:joel/tests)

(def-suite instruments :in joel
  :description "The instruments, and the room.")

(in-suite instruments)

(test strings-in-tune
  "Tuned strings are within half a cent of their keys, from E2 to C7."
  (is (loop for key from (name-key "E2") to (name-key "C7") by 5
            for frequency = (key-frequency key)
            always (< (abs (nth-value 1 (measure-pitch (pluck frequency 1 0.8d0) frequency :seconds 1/5)))
                      1/2))))

(test strings-out-of-tune
  "Without the all-pass filter, the highest strings are a third of a key out."
  (let ((frequency (key-frequency (name-key "C7"))))
    (is (< (nth-value 1 (measure-pitch (pluck frequency 1 0.8d0 :tuned nil) frequency :seconds 1/5))
           -30))))

(test instruments-die-away
  "Every instrument is quieter at the end of a note than near the start."
  (dolist (name '(:organ :bell :string :drum :shaker))
    (let* ((samples (funcall (instrument name) 220d0 1/2 0.8d0))
           (tenth (floor (length samples) 10)))
      (is (> (reduce #'max samples :end (* 3 tenth) :key #'abs)
             (reduce #'max samples :start (* 9 tenth) :key #'abs))
          "~s doesn't die away." name))))

(test room
  "A room keeps a sound going after it's stopped, and a dry room changes nothing."
  (let ((sound (add-into (make-sound 1) (drum 110d0 1/2 0.8d0) 0)))
    (is (equalp (sound-left sound) (sound-left (reverberate sound :wet 0))))
    (is (> (reduce #'max (sound-left (reverberate sound)) :start 30000 :key #'abs)
           (* 10 (reduce #'max (sound-left sound) :start 30000 :key #'abs))))))
```

##### In the REPL

Play each instrument, measure some strings with the tuning filter and without it, and put a small band in a room, and then in a hall:

```lisp
(ql:quickload "joel")

(in-package :joel)

(defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))

(defun demo (instrument)
  (render (loop for name in '("C4" "E4" "G4" "C5")
                for beat from 0
                collect (note beat 1 (name-key name) :instrument instrument))
          :tempo 100 :tail 3))

(dolist (instrument '(:organ :bell :string :drum :shaker))
  (save-sound (normalize (demo instrument))
              (merge-pathnames (format nil "~(~a~).wav" instrument) *out*)))
```

```bash
$ ls out
```

```lisp
(measure-pitch (pluck 440d0 1 0.8d0) 440)

(defun cents (name &rest options)
  (let ((frequency (key-frequency (name-key name))))
    (format nil "~,2f" (nth-value 1 (measure-pitch (apply #'pluck frequency 1 0.8d0 options)
                                                   frequency)))))

(loop for name in '("E2" "A3" "E5" "C7")
      collect (list name (cents name) (cents name :tuned nil)))

(defparameter *band*
  (render (list (note 0 1/2 36 :instrument :drum)
                (note 1 1/2 36 :instrument :drum)
                (note 1/2 1/4 80 :instrument :shaker)
                (note 3/2 1/4 80 :instrument :shaker)
                (note 0 2 (name-key "A3") :instrument :organ)
                (note 0 1/2 (name-key "E4") :instrument :string)
                (note 1/2 1/2 (name-key "A4") :instrument :string)
                (note 1 1 (name-key "C5") :instrument :bell))
          :tempo 100 :tail 3))

(save-sound (normalize *band*) (merge-pathnames "band-dry.wav" *out*))

(save-sound (normalize (reverberate *band*)) (merge-pathnames "band-room.wav" *out*))

(save-sound (normalize (reverberate *band* :size 3/2 :wet 1/2))
            (merge-pathnames "band-hall.wav" *out*))

(ql:quickload "joel/tests")

(asdf:test-system "joel")
```

##### What You Should See

```
* (ql:quickload "joel")
To load "joel":
  Load 1 ASDF system:
    joel
; Loading "joel"
[package joel]...
("joel")

* (in-package :joel)
#<PACKAGE "JOEL">

* (defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))
*OUT*

* (defun demo (instrument)
    (render (loop for name in '("C4" "E4" "G4" "C5")
                  for beat from 0
                  collect (note beat 1 (name-key name) :instrument instrument))
            :tempo 100 :tail 3))
DEMO

* (dolist (instrument '(:organ :bell :string :drum :shaker))
    (save-sound (normalize (demo instrument))
                (merge-pathnames (format nil "~(~a~).wav" instrument) *out*)))
NIL

$ ls out
bell.wav
drum.wav
organ.wav
shaker.wav
string.wav

* (measure-pitch (pluck 440d0 1 0.8d0) 440)
439.9994569230391d0
-0.0021368043324416467d0

* (defun cents (name &rest options)
    (let ((frequency (key-frequency (name-key name))))
      (format nil "~,2f" (nth-value 1 (measure-pitch (apply #'pluck frequency 1 0.8d0 options)
                                                     frequency)))))
CENTS

* (loop for name in '("E2" "A3" "E5" "C7")
        collect (list name (cents name) (cents name :tuned nil)))
(("E2" "0.00" "-1.14") ("A3" "-0.00" "-0.39") ("E5" "-0.01" "10.22")
 ("C7" "-0.25" "-34.97"))

* (defparameter *band*
    (render (list (note 0 1/2 36 :instrument :drum)
                  (note 1 1/2 36 :instrument :drum)
                  (note 1/2 1/4 80 :instrument :shaker)
                  (note 3/2 1/4 80 :instrument :shaker)
                  (note 0 2 (name-key "A3") :instrument :organ)
                  (note 0 1/2 (name-key "E4") :instrument :string)
                  (note 1/2 1/2 (name-key "A4") :instrument :string)
                  (note 1 1 (name-key "C5") :instrument :bell))
            :tempo 100 :tail 3))
*BAND*

* (save-sound (normalize *band*) (merge-pathnames "band-dry.wav" *out*))
#P"/home/you/quicklisp/local-projects/joel/out/band-dry.wav"

* (save-sound (normalize (reverberate *band*)) (merge-pathnames "band-room.wav" *out*))
#P"/home/you/quicklisp/local-projects/joel/out/band-room.wav"

* (save-sound (normalize (reverberate *band* :size 3/2 :wet 1/2))
              (merge-pathnames "band-hall.wav" *out*))
#P"/home/you/quicklisp/local-projects/joel/out/band-hall.wav"

* (ql:quickload "joel/tests")
To load "joel/tests":
  Load 1 ASDF system:
    joel/tests
; Loading "joel/tests"
[package joel/tests].
("joel/tests")

* (asdf:test-system "joel")

Running test suite JOEL
 Running test suite WAV
  Running test HEADER ...
  Running test ROUND-TRIP ....
  Running test CLIPPING ..
  Running test CLICKS ..
 Running test suite WAV
 Running test suite NOTES
  Running test KEYS ....
  Running test ENVELOPES .....
  Running test PANNING ...
  Running test RENDERING ...
 Running test suite NOTES
 Running test suite INSTRUMENTS
  Running test STRINGS-IN-TUNE .
  Running test STRINGS-OUT-OF-TUNE .
  Running test INSTRUMENTS-DIE-AWAY .....
  Running test ROOM ..
 Running test suite INSTRUMENTS
 Did 35 checks.
    Pass: 35 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

<picture>![A spectrogram, time across and frequency up, of middle C on each instrument for two seconds: the organ as a few steady horizontal lines, evenly spaced; the bell as more lines, unevenly spaced, fading from the top down; the string as many evenly spaced lines, reaching to ten thousand hertz, the highest fading first; the drum as a short smear at the bottom; and the shaker as a thin vertical line of noise, top to bottom.](/static/img/3-09-02-instruments.png)</picture>

Listen to each instrument in `out`.  The organ swells and holds; the bell rings long after it's struck, with partials that don't fit together, as a bell's don't; the string is, to most people's surprise, a string.  With the all-pass filter, the strings are within a quarter of a cent of their keys, a cent being a hundredth of a key, from the bottom string of a guitar to the top of a piano; without it, the top C is a third of a key flat.  Then play `band-dry.wav`, `band-room.wav` and `band-hall.wav`, one after another: the same notes, further and further away.

#### Stage 4: Rhythm

In 2003, Eric Bjorklund needed to spread so many pulses over so many time slots, as evenly as they'd go, to run the high-voltage power supplies of the Spallation Neutron Source, an accelerator at Oak Ridge.  His method works like Euclid's algorithm for the greatest common divisor: start with a group for each pulse and a group for each empty slot, and keep putting the groups left over after the others, until at most one is left.  Two years later, Godfried Toussaint noticed that the patterns it makes are rhythms that people have played for centuries: three beats in eight is the *tresillo*, heard all over Latin America; five in eight is Cuba's *cinquillo*; seven in twelve is a bell pattern played across West Africa.  He called them *Euclidean rhythms*.

A rhythm can start on any of its steps, and the same pattern, turned around, feels completely different.  Several on top of each other, each with its own length, give a groove.  And people don't play exactly in time: *swing* plays every other step late, by the same amount each time, which is what makes jazz sound like jazz.

##### In the File

Add `(:file "rhythm")` after `(:file "instruments")`, in both systems, and the new exports:

```lisp
   ;; Rhythm
   #:euclid
   #:rotate
   #:pattern-string
   #:pattern-notes
   #:swing))
```

Create `src/rhythm.lisp`:

```lisp
;;;; src/rhythm.lisp

(in-package #:joel)

(defun euclid (beats steps)
  "Return a pattern of STEPS ones and zeros with BEATS ones in it, spread as evenly as they'll go, by Bjorklund's method: start with a group for each beat and each rest, then keep putting the remainder groups after the others, until there's at most one group left over."
  (assert (<= 0 beats steps))
  (let ((groups (loop repeat beats collect (list 1)))
        (remainder (loop repeat (- steps beats) collect (list 0))))
    (loop while (and groups (> (length remainder) 1))
          do (let* ((pairs (min (length groups) (length remainder)))
                    (left-over (if (> (length groups) pairs)
                                   (nthcdr pairs groups)
                                   (nthcdr pairs remainder))))
               (setf groups (loop for group in groups
                                  for extra in remainder
                                  repeat pairs
                                  collect (append group extra))
                     remainder left-over)))
    (apply #'append (append groups remainder))))

(defun rotate (pattern steps)
  "Return PATTERN started STEPS later, going round to the start."
  (let ((steps (mod steps (length pattern))))
    (append (nthcdr steps pattern) (subseq pattern 0 steps))))

(defun pattern-string (pattern)
  "Return PATTERN as a string, with an x for each beat and a dot for each rest."
  (map 'string (lambda (step) (if (zerop step) #\. #\x)) pattern))

(defun pattern-notes (pattern &key (step 1/4) (start 0) (bars 1) (key 36) (instrument :drum)
                                   (velocity 3/4) (pan 0))
  "Return the notes of PATTERN, a step being STEP beats long, from START, repeated BARS times."
  (loop for bar from 0 below bars
        append (loop for beat in pattern
                     for i from 0
                     unless (zerop beat)
                       collect (note (+ start (* step (+ i (* bar (length pattern)))))
                                     step key :velocity velocity :instrument instrument :pan pan))))

(defun swing (notes amount &key (step 1/4))
  "Return NOTES with every note that falls on the second step of a pair played AMOUNT of a step late, as people do."
  (mapcar (lambda (note)
            (let ((position (/ (note-start note) step)))
              (if (and (integerp position) (oddp position))
                  (list* (+ (note-start note) (* amount step)) (rest note))
                  note)))
          notes))
```

Create `tests/rhythm.lisp`, and add it to the tests' system:

```lisp
;;;; tests/rhythm.lisp

(in-package #:joel/tests)

(def-suite rhythm :in joel
  :description "Rhythms, spread evenly.")

(in-suite rhythm)

(test euclid
  "Beats are spread as evenly as they'll go."
  (is (equal "x..x..x." (pattern-string (euclid 3 8))))
  (is (equal "x.xx.xx." (pattern-string (euclid 5 8))))
  (is (equal "xxxxxxxx" (pattern-string (euclid 8 8))))
  (is (equal "........" (pattern-string (euclid 0 8))))
  (flet ((even-p (beats steps)
           (let ((pattern (euclid beats steps)))
             (and (= steps (length pattern))
                  (= beats (count 1 pattern))
                  ;; Evenly: the gaps between beats differ by one step at most.
                  (or (< beats 2)
                      (let* ((places (loop for step in pattern for i from 0
                                           unless (zerop step) collect i))
                             (gaps (mapcar #'- (append (rest places) (list (+ steps (first places))))
                                           places)))
                        (<= (- (reduce #'max gaps) (reduce #'min gaps)) 1)))))))
    (is (loop for steps from 1 to 24
              always (loop for beats from 0 to steps
                           always (even-p beats steps))))))

(test rotate-and-swing
  "Rotating starts a pattern later, and swing makes every other step late."
  (is (equal "..x..x.x" (pattern-string (rotate (euclid 3 8) 1))))
  (is (equal '(0 1/4 2/4 3/4)
             (mapcar #'note-start (pattern-notes '(1 1 1 1)))))
  (is (equal '(0 5/16 2/4 13/16)
             (mapcar #'note-start (swing (pattern-notes '(1 1 1 1)) 1/4)))))
```

##### In the REPL

```lisp
(ql:quickload "joel")

(in-package :joel)

(defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))

(euclid 3 8)

(pattern-string (euclid 3 8))

(loop for (beats steps) in '((2 5) (3 4) (3 8) (5 8) (5 12) (7 12) (5 16) (9 16))
      collect (format nil "E(~d,~d) ~a" beats steps (pattern-string (euclid beats steps))))

(pattern-string (rotate (euclid 3 8) 2))

(defparameter *groove*
  (append (pattern-notes (euclid 3 8) :step 1/2 :bars 4 :key 36 :velocity 9/10)
          (pattern-notes (rotate (euclid 5 16) 2) :bars 2 :key 48 :velocity 1/2 :pan -1/2)
          (pattern-notes (euclid 11 16) :bars 2 :instrument :shaker :velocity 2/5 :pan 1/2)))

(length *groove*)

(save-sound (normalize (reverberate (render *groove* :tempo 100)))
            (merge-pathnames "groove.wav" *out*))

(mapcar #'note-start (subseq (pattern-notes '(1 1 1 1)) 0 4))

(mapcar #'note-start (subseq (swing (pattern-notes '(1 1 1 1)) 1/3) 0 4))

(save-sound (normalize (reverberate (render (swing *groove* 1/3) :tempo 100)))
            (merge-pathnames "groove-swung.wav" *out*))

(ql:quickload "joel/tests")

(asdf:test-system "joel")
```

##### What You Should See

```
* (ql:quickload "joel")
To load "joel":
  Load 1 ASDF system:
    joel
; Loading "joel"
[package joel]...
("joel")

* (in-package :joel)
#<PACKAGE "JOEL">

* (defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))
*OUT*

* (euclid 3 8)
(1 0 0 1 0 0 1 0)

* (pattern-string (euclid 3 8))
"x..x..x."

* (loop for (beats steps) in '((2 5) (3 4) (3 8) (5 8) (5 12) (7 12) (5 16) (9 16))
        collect (format nil "E(~d,~d) ~a" beats steps (pattern-string (euclid beats steps))))
("E(2,5) x.x.." "E(3,4) xxx." "E(3,8) x..x..x." "E(5,8) x.xx.xx."
 "E(5,12) x..x.x..x.x." "E(7,12) x.xx.x.xx.x." "E(5,16) x..x..x..x..x..."
 "E(9,16) x.xx.x.x.xx.x.x.")

* (pattern-string (rotate (euclid 3 8) 2))
".x..x.x."

* (defparameter *groove*
    (append (pattern-notes (euclid 3 8) :step 1/2 :bars 4 :key 36 :velocity 9/10)
            (pattern-notes (rotate (euclid 5 16) 2) :bars 2 :key 48 :velocity 1/2 :pan -1/2)
            (pattern-notes (euclid 11 16) :bars 2 :instrument :shaker :velocity 2/5 :pan 1/2)))
*GROOVE*

* (length *groove*)
44

* (save-sound (normalize (reverberate (render *groove* :tempo 100)))
              (merge-pathnames "groove.wav" *out*))
#P"/home/you/quicklisp/local-projects/joel/out/groove.wav"

* (mapcar #'note-start (subseq (pattern-notes '(1 1 1 1)) 0 4))
(0 1/4 1/2 3/4)

* (mapcar #'note-start (subseq (swing (pattern-notes '(1 1 1 1)) 1/3) 0 4))
(0 1/3 1/2 5/6)

* (save-sound (normalize (reverberate (render (swing *groove* 1/3) :tempo 100)))
              (merge-pathnames "groove-swung.wav" *out*))
#P"/home/you/quicklisp/local-projects/joel/out/groove-swung.wav"

* (ql:quickload "joel/tests")
To load "joel/tests":
  Load 1 ASDF system:
    joel/tests
; Loading "joel/tests"
[package joel/tests].
("joel/tests")

* (asdf:test-system "joel")

Running test suite JOEL
 Running test suite WAV
  Running test HEADER ...
  Running test ROUND-TRIP ....
  Running test CLIPPING ..
  Running test CLICKS ..
 Running test suite WAV
 Running test suite NOTES
  Running test KEYS ....
  Running test ENVELOPES .....
  Running test PANNING ...
  Running test RENDERING ...
 Running test suite NOTES
 Running test suite INSTRUMENTS
  Running test STRINGS-IN-TUNE .
  Running test STRINGS-OUT-OF-TUNE .
  Running test INSTRUMENTS-DIE-AWAY .....
  Running test ROOM ..
 Running test suite INSTRUMENTS
 Running test suite RHYTHM
  Running test EUCLID .....
  Running test ROTATE-AND-SWING ...
 Running test suite RHYTHM
 Did 43 checks.
    Pass: 43 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

Every pattern is one of Toussaint's, or a rotation of one: E(3,4) comes out as `xxx.`, which, started on its second step, is his `x.xx`, the rhythm of the cumbia.  Play `out/groove.wav`, then `out/groove-swung.wav`: the same notes, with every other sixteenth a third of a step late.

#### Stage 5: Chance

So far, the only chance has been in the noise, from Common Lisp's `random`, and that's a problem: the standard doesn't say how `random` works, so each Lisp has its own generator, and you can't give it a number to start from and get the same numbers in another Lisp, or even, in some, in the same one after it restarts.  A piece that you liked, made by chance, would be lost for good.

CL-ISAAC, from Chapter 2.18, is written in portable Common Lisp, and gives the same numbers in every Lisp from the same *seed*.  `make-generator` puts the seed into ISAAC's starting words, thirty-two bits at a time, as Bob Jenkins' own code does, and `with-seed` makes a generator the source of chance for a while.  From then on, every piece needs a number that you can write down.

With chance in hand, you can make tunes by it.  Any note at all, from two octaves, sounds like a cat on the keyboard.  Only the notes of a scale, a *mode*, sound a great deal better for one line of code: the Dorian mode, D to D on the white keys, is as old as church music, and sounds a little sad and a little hopeful at once.  And small steps more often than large ones, a *random walk*, sound better again, with a leash to keep it from wandering off the keyboard.

##### In the File

Add `"cl-isaac"` to the `:depends-on` of `joel`, and `(:file "chance")` after `(:file "rhythm")`, in both systems:

```lisp
(asdf:defsystem "joel"
  :description "A machine that makes music: instruments, rules and chance."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("cl-isaac")
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "wav")
                             (:file "notes")
                             (:file "instruments")
                             (:file "rhythm")
                             (:file "chance"))))
  :in-order-to ((test-op (test-op "joel/tests"))))
```

Add the new exports:

```lisp
   ;; Chance
   #:make-generator
   #:*generator*
   #:with-seed
   #:chance
   #:chance-below
   #:pick
   #:weighted-pick
   #:*modes*
   #:mode-steps
   #:scale-keys
   #:in-scale-p
   #:random-tune
   #:*steps*
   #:walk))
```

Create `src/chance.lisp`:

```lisp
;;;; src/chance.lisp

(in-package #:joel)

;;; A source of chance that every Lisp agrees on

(defun make-generator (seed)
  "Return an ISAAC generator seeded with SEED, a non-negative integer, put into its first words thirty-two bits at a time.  The same seed gives the same numbers in every Lisp, since ISAAC is written in portable Common Lisp."
  (let ((generator (isaac:make-isaac-ctx)))
    (loop for i from 0 below 256
          for word = (ldb (byte 32 (* 32 i)) seed)
          do (setf (aref (isaac:isaac-ctx-randrsl generator) i) word))
    (isaac:scramble generator)))

(defvar *generator* (make-generator 0)
  "Where chance comes from.")

(defmacro with-seed ((seed) &body body)
  "Run BODY with chance coming from a new generator seeded with SEED."
  `(let ((*generator* (make-generator ,seed)))
     ,@body))

(defun chance ()
  "Return a number from 0 to 1, but never 1, as a double."
  (/ (isaac:rand32 *generator*) 4294967296d0))

(defun chance-below (limit)
  "Return a whole number from 0 to LIMIT, but never LIMIT, all equally likely."
  (assert (< 0 limit (expt 2 32)))
  ;; Throw away the numbers that would make some answers more likely than others.
  (let ((largest (* limit (floor (expt 2 32) limit))))
    (loop for number = (isaac:rand32 *generator*)
          when (< number largest)
            return (mod number limit))))

(defun pick (list)
  "Return one of the things in LIST, all equally likely."
  (nth (chance-below (length list)) list))

(defun weighted-pick (weights)
  "Return one of the things in WEIGHTS, a list of (THING . WEIGHT), each as likely as its weight."
  (let ((point (* (chance) (reduce #'+ weights :key #'cdr))))
    (loop for (thing . weight) in weights
          when (< point weight)
            return thing
          do (decf point weight)
          finally (return (car (first (last weights)))))))


;;; Scales

(defparameter *modes*
  '((:major 0 2 4 5 7 9 11)
    (:minor 0 2 3 5 7 8 10)
    (:dorian 0 2 3 5 7 9 10)
    (:mixolydian 0 2 4 5 7 9 10)
    (:pentatonic 0 2 4 7 9)
    (:chromatic 0 1 2 3 4 5 6 7 8 9 10 11))
  "Each mode's steps, in keys above its first note.")

(defun mode-steps (mode)
  "Return the steps of MODE, in keys above its first note."
  (or (rest (assoc mode *modes*))
      (error "There's no mode called ~s." mode)))

(defun scale-keys (tonic mode low high)
  "Return every key from LOW to HIGH in MODE, starting on TONIC."
  (let ((steps (mode-steps mode)))
    (loop for key from low to high
          when (member (mod (- key tonic) 12) steps)
            collect key)))

(defun in-scale-p (key tonic mode)
  "Return true if KEY is in MODE, starting on TONIC."
  (member (mod (- key tonic) 12) (mode-steps mode)))

;;; Tunes by chance

(defun random-tune (keys count &key (length 1/2) (instrument :string))
  "Return COUNT notes, one after another, each of them any of KEYS."
  (loop for i from 0 below count
        collect (note (* i length) length (pick keys) :instrument instrument)))

(defparameter *steps* '((0 . 2) (1 . 6) (-1 . 6) (2 . 3) (-2 . 3) (3 . 1) (-3 . 1) (4 . 1/2) (-4 . 1/2))
  "How likely each step along a scale is: small steps more than large ones.")

(defun walk (keys count &key (start (floor (length keys) 2)) (leash 5) (length 1/2)
                             (instrument :string))
  "Return COUNT notes, one after another, walking along KEYS, which are in order, from the one at START, by steps picked from *STEPS*.  The walk never strays more than LEASH steps from where it started: a step that would is turned round."
  (let ((place start))
    (loop for i from 0 below count
          collect (note (* i length) length (nth place keys) :instrument instrument)
          do (let ((step (weighted-pick *steps*)))
               (when (> (abs (- (+ place step) start)) leash)
                 (setf step (- step)))
               (setf place (max 0 (min (1- (length keys)) (+ place step))))))))
```

In `src/instruments.lisp`, make the noise come from chance:

```lisp
(defun noise ()
  "Return a random sample, from -1 to 1, by chance."
  (- (* 2 (chance)) 1))
```

Create `tests/chance.lisp`, and add it to the tests' system:

```lisp
;;;; tests/chance.lisp

(in-package #:joel/tests)

(def-suite chance :in joel
  :description "Chance, seeds and scales.")

(in-suite chance)

(test seeds
  "The same seed gives the same numbers, and different seeds different ones."
  (flet ((numbers (seed) (with-seed (seed) (loop repeat 300 collect (chance-below 1000)))))
    (is (equal (numbers 7) (numbers 7)))
    (is (not (equal (numbers 7) (numbers 8))))
    (is (every (lambda (number) (< -1 number 1000)) (numbers 7)))))

(test fairness
  "Every answer is about as likely as every other."
  (with-seed (1)
    (let ((counts (make-array 6 :initial-element 0)))
      (loop repeat 60000 do (incf (aref counts (chance-below 6))))
      (is (every (lambda (count) (< 9700 count 10300)) counts)))
    (let ((counts (list (cons :a 0) (cons :b 0))))
      (loop repeat 30000 do (incf (cdr (assoc (weighted-pick '((:a . 1) (:b . 2))) counts))))
      (is (< 9700 (cdr (assoc :a counts)) 10300)))))

(test scales
  "A scale has the right keys, and a walk never leaves it or strays too far."
  (is (equal '(62 64 65 67 69 71 72 74) (scale-keys 62 :dorian 62 74)))
  (is (in-scale-p 71 62 :dorian))
  (is (not (in-scale-p 70 62 :dorian)))
  (let ((keys (scale-keys 62 :dorian 50 86)))
    (with-seed (3)
      (let ((tune (walk keys 500 :leash 5)))
        (is (every (lambda (note) (member (note-key note) keys)) tune))
        (is (<= (- (reduce #'max tune :key #'note-key) (reduce #'min tune :key #'note-key))
                (- (nth 15 keys) (nth 5 keys))))))))

(test noise-by-seed
  "Instruments made from noise sound the same every time with the same seed."
  (is (equalp (with-seed (5) (pluck 220d0 1/2 0.8d0))
              (with-seed (5) (pluck 220d0 1/2 0.8d0)))))
```

##### In the REPL

```lisp
(ql:quickload "joel")

(in-package :joel)

(defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))

(with-seed (7) (loop repeat 8 collect (chance-below 100)))

(with-seed (7) (loop repeat 8 collect (chance-below 100)))

(with-seed (8) (loop repeat 8 collect (chance-below 100)))

(with-seed (1) (subseq (pluck 220d0 1 0.8d0) 0 3))

(with-seed (1) (subseq (pluck 220d0 1 0.8d0) 0 3))

(scale-keys 62 :dorian 62 74)

(defparameter *any* (with-seed (1) (random-tune (loop for key from 60 to 84 collect key) 32)))

(mapcar #'note-key (subseq *any* 0 12))

(defparameter *dorian* (scale-keys 62 :dorian 50 86))

(defparameter *in-scale* (with-seed (1) (random-tune *dorian* 32)))

(mapcar #'note-key (subseq *in-scale* 0 12))

(defparameter *walk* (with-seed (1) (walk *dorian* 32 :leash 4)))

(mapcar #'note-key (subseq *walk* 0 12))

(defun play-tune (tune name)
  (save-sound (normalize (reverberate (render tune :tempo 100)))
              (merge-pathnames (format nil "~a.wav" name) *out*)))

(play-tune *any* "any-key")

(play-tune *in-scale* "in-scale")

(play-tune *walk* "walk")

(ql:quickload "joel/tests")

(asdf:test-system "joel")
```

##### What You Should See

```
* (ql:quickload "joel")
To load "joel":
  Load 1 ASDF system:
    joel
; Loading "joel"
[package cl-isaac]................................
[package joel].....
("joel")

* (in-package :joel)
#<PACKAGE "JOEL">

* (defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))
*OUT*

* (with-seed (7) (loop repeat 8 collect (chance-below 100)))
(89 38 18 20 33 65 15 59)

* (with-seed (7) (loop repeat 8 collect (chance-below 100)))
(89 38 18 20 33 65 15 59)

* (with-seed (8) (loop repeat 8 collect (chance-below 100)))
(14 96 55 53 51 77 7 27)

* (with-seed (1) (subseq (pluck 220d0 1 0.8d0) 0 3))
#(-0.0d0 -0.01617089731622986d0 0.001239435033463026d0)

* (with-seed (1) (subseq (pluck 220d0 1 0.8d0) 0 3))
#(-0.0d0 -0.01617089731622986d0 0.001239435033463026d0)

* (scale-keys 62 :dorian 62 74)
(62 64 65 67 69 71 72 74)

* (defparameter *any* (with-seed (1) (random-tune (loop for key from 60 to 84 collect key) 32)))
*ANY*

* (mapcar #'note-key (subseq *any* 0 12))
(78 75 65 62 68 66 65 74 72 71 65 75)

* (defparameter *dorian* (scale-keys 62 :dorian 50 86))
*DORIAN*

* (defparameter *in-scale* (with-seed (1) (random-tune *dorian* 32)))
*IN-SCALE*

* (mapcar #'note-key (subseq *in-scale* 0 12))
(59 57 77 72 74 53 84 71 72 67 57 57)

* (defparameter *walk* (with-seed (1) (walk *dorian* 32 :leash 4)))
*WALK*

* (mapcar #'note-key (subseq *walk* 0 12))
(69 71 71 69 71 74 76 74 76 74 76 74)

* (defun play-tune (tune name)
    (save-sound (normalize (reverberate (render tune :tempo 100)))
                (merge-pathnames (format nil "~a.wav" name) *out*)))
PLAY-TUNE

* (play-tune *any* "any-key")
#P"/home/you/quicklisp/local-projects/joel/out/any-key.wav"

* (play-tune *in-scale* "in-scale")
#P"/home/you/quicklisp/local-projects/joel/out/in-scale.wav"

* (play-tune *walk* "walk")
#P"/home/you/quicklisp/local-projects/joel/out/walk.wav"

* (ql:quickload "joel/tests")
To load "joel/tests":
  Load 1 ASDF system:
    joel/tests
; Loading "joel/tests"
[package joel/tests]..
("joel/tests")

* (asdf:test-system "joel")

Running test suite JOEL
 Running test suite WAV
  Running test HEADER ...
  Running test ROUND-TRIP ....
  Running test CLIPPING ..
  Running test CLICKS ..
 Running test suite WAV
 Running test suite NOTES
  Running test KEYS ....
  Running test ENVELOPES .....
  Running test PANNING ...
  Running test RENDERING ...
 Running test suite NOTES
 Running test suite INSTRUMENTS
  Running test STRINGS-IN-TUNE .
  Running test STRINGS-OUT-OF-TUNE .
  Running test INSTRUMENTS-DIE-AWAY .....
  Running test ROOM ..
 Running test suite INSTRUMENTS
 Running test suite RHYTHM
  Running test EUCLID .....
  Running test ROTATE-AND-SWING ...
 Running test suite RHYTHM
 Running test suite CHANCE
  Running test SEEDS ...
  Running test FAIRNESS ..
  Running test SCALES .....
  Running test NOISE-BY-SEED .
 Running test suite CHANCE
 Did 54 checks.
    Pass: 54 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The same seed gives the same numbers, and the same string, noise and all.  Play `out/any-key.wav`, `out/in-scale.wav` and `out/walk.wav`, in that order.  The first is what people expect computer music to sound like.  The second is better, but jumps about.  The third sounds as if somebody meant it, nearly.

#### Stage 6: Habits

A tune isn't a random walk: some notes tend to follow others, and a tune's habits are what make it sound like itself.  Counting them is easy, as you did with words in Chapter 2.18: for each note, count which notes come after it.  That's a *Markov chain*, named after Andrey Markov, who counted the vowels and consonants in Pushkin in 1913.  Following the counts, choosing each next note with the chance that the tune chose it, makes new tunes with the old one's habits.

You need tunes old enough to belong to everybody.  *Frère Jacques* is from the eighteenth century, or earlier, and *Twinkle, Twinkle, Little Star* was first printed in France, in 1761, as *Ah! vous dirai-je, maman*.  Each is kept as steps of the scale, rather than keys, so that its habits work in any key and any mode.

Remembering more notes back makes the habits sharper, and then too sharp: with one note of memory, the new tune wanders through the old one's moves; with four or five, every context has only one way on, and it stops inventing, and starts quoting.  `longest-quote` measures how much.  Mixing two tunes' habits, each with a weight, gives tunes that sound related to both.

##### In the File

Add `(:file "habits")` after `(:file "chance")`, in both systems, and the new exports:

```lisp
   ;; Habits
   #:*frere-jacques*
   #:*twinkle*
   #:learn-habits
   #:follow-habits
   #:mix-habits
   #:longest-quote
   #:degree-key
   #:degrees-notes))
```

Create `src/habits.lisp`:

```lisp
;;;; src/habits.lisp

(in-package #:joel)

;;; Two tunes old enough to belong to everybody, as steps of the major
;;; scale: 0 is its first note, 7 the first note an octave up, and -3
;;; the fifth note an octave down.

(defparameter *frere-jacques*
  '(0 1 2 0  0 1 2 0  2 3 4  2 3 4
    4 5 4 3 2 0  4 5 4 3 2 0  0 -3 0  0 -3 0)
  "Frère Jacques, of the eighteenth century, or earlier.")

(defparameter *twinkle*
  '(0 0 4 4 5 5 4  3 3 2 2 1 1 0
    4 4 3 3 2 2 1  4 4 3 3 2 2 1
    0 0 4 4 5 5 4  3 3 2 2 1 1 0)
  "Twinkle, Twinkle, Little Star, first printed in France in 1761 as Ah! vous dirai-je, maman.")

;;; Habits

(defun learn-habits (tune &key (memory 1) (habits (make-hash-table :test #'equal)) (weight 1))
  "Count which note follows which in TUNE, a list of notes of any kind, remembering MEMORY notes back, into HABITS, a hash table from a list of MEMORY notes to an alist of (NEXT . COUNT), each count multiplied by WEIGHT.  Return HABITS.  The tune goes round to its start, so every habit leads somewhere."
  (let ((round-tune (append tune (subseq tune 0 memory))))
    (loop for rest on round-tune
          while (> (length rest) memory)
          do (let* ((context (subseq rest 0 memory))
                    (next (nth memory rest))
                    (counts (gethash context habits))
                    (entry (assoc next counts :test #'equal)))
               (if entry
                   (incf (cdr entry) weight)
                   (setf (gethash context habits)
                         (append counts (list (cons next weight))))))))
  habits)

(defun habits-memory (habits)
  "Return how many notes back HABITS remember."
  (loop for context being the hash-keys of habits
        return (length context)))

(defun follow-habits (habits start count)
  "Return a tune of COUNT notes, starting with START, a list of as many notes as HABITS remember, and going on as HABITS suggest."
  (let ((tune (reverse start)))
    (loop while (< (length tune) count)
          do (let* ((context (reverse (subseq tune 0 (habits-memory habits))))
                    (choices (gethash context habits)))
               (push (weighted-pick choices) tune)))
    (nreverse tune)))

(defun mix-habits (tunes &key (memory 1))
  "Return the habits of TUNES, a list of (TUNE . WEIGHT), learned together."
  (let ((habits (make-hash-table :test #'equal)))
    (loop for (tune . weight) in tunes
          do (learn-habits tune :memory memory :habits habits :weight weight))
    habits))

(defun longest-quote (tune sources)
  "Return the length of the longest run of notes in TUNE that's also in one of SOURCES, going round each source to its start."
  (let ((longest 0))
    (dolist (source sources longest)
      (let ((round-source (append source source)))
        (loop for start from 0 below (length tune)
              do (loop for length from (1+ longest) to (min (length tune) (length source))
                       while (<= (+ start length) (length tune))
                       while (search (subseq tune start (+ start length)) round-source)
                       do (setf longest length)))))))

;;; From steps of a scale to notes

(defun degree-key (degree tonic mode)
  "Return the key of DEGREE, counted in steps of MODE from TONIC, which is degree 0."
  (let* ((steps (mode-steps mode))
         (size (length steps)))
    (multiple-value-bind (octave step) (floor degree size)
      (+ tonic (* 12 octave) (nth step steps)))))

(defun degrees-notes (degrees &key (tonic 60) (mode :major) (length 1/2) (instrument :string)
                                   (start 0))
  "Return a tune of DEGREES of MODE from TONIC, each LENGTH beats long, from START."
  (loop for degree in degrees
        for i from 0
        collect (note (+ start (* i length)) length (degree-key degree tonic mode)
                      :instrument instrument)))
```

Create `tests/habits.lisp`, and add it to the tests' system:

```lisp
;;;; tests/habits.lisp

(in-package #:joel/tests)

(def-suite habits :in joel
  :description "Tunes from the habits of other tunes.")

(in-suite habits)

(defun steps-of (tune)
  "Return every pair of neighbours in TUNE, going round to its start."
  (loop for (a b) on (append tune (list (first tune)))
        while b collect (list a b)))

(test habits-only
  "A tune made from habits only ever takes steps that its source took."
  (let* ((habits (learn-habits *frere-jacques*))
         (allowed (steps-of *frere-jacques*)))
    (with-seed (11)
      (is (every (lambda (pair) (member pair allowed :test #'equal))
                 (loop for (a b) on (follow-habits habits '(0) 200)
                       while b collect (list a b)))))))

(test memory-quotes
  "The more a tune remembers, the longer the stretches it copies."
  (flet ((quoted (memory)
           (with-seed (2)
             (loop repeat 20
                   maximize (longest-quote (follow-habits (learn-habits *frere-jacques* :memory memory)
                                                          (subseq *frere-jacques* 0 memory)
                                                          32)
                                           (list *frere-jacques*))))))
    (is (< (quoted 1) (quoted 3)))
    (is (= 32 (quoted 5)))))

(test mixed
  "Mixed habits can take steps from both tunes."
  (let ((habits (mix-habits (list (cons *frere-jacques* 1) (cons *twinkle* 1)))))
    (is (equal '((1 . 2) (0 . 4) (2 . 1) (4 . 1) (-3 . 2))
               (gethash '(0) (learn-habits *frere-jacques*))))
    (is (find 4 (gethash '(0) habits) :key #'car))
    (is (find -3 (gethash '(0) habits) :key #'car))))

(test degrees
  "Steps of a scale become keys."
  (is (equal '(55 60 62 64 65 67 69 71 72)
             (mapcar (lambda (degree) (degree-key degree 60 :major)) '(-3 0 1 2 3 4 5 6 7)))))
```

##### In the REPL

```lisp
(ql:quickload "joel")

(in-package :joel)

(defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))

(defparameter *habits* (learn-habits *frere-jacques*))

(gethash '(0) *habits*)

(gethash '(4) *habits*)

(defparameter *new-tune* (with-seed (3) (follow-habits *habits* '(0) 32)))

*new-tune*

(longest-quote *new-tune* (list *frere-jacques*))

(loop for memory from 1 to 5
      collect (list memory
                    (with-seed (3)
                      (loop repeat 20
                            maximize (longest-quote
                                      (follow-habits (learn-habits *frere-jacques* :memory memory)
                                                     (subseq *frere-jacques* 0 memory) 32)
                                      (list *frere-jacques*))))))

(defparameter *both* (mix-habits (list (cons *frere-jacques* 1) (cons *twinkle* 1)) :memory 2))

(gethash '(0 0) *both*)

(defparameter *mixed-tune* (with-seed (3) (follow-habits *both* '(0 0) 32)))

*mixed-tune*

(defun play-degrees (degrees name)
  (let ((notes (degrees-notes degrees :tonic 62 :mode :dorian)))
    (save-sound (normalize (reverberate (render notes :tempo 100)))
                (merge-pathnames (format nil "~a.wav" name) *out*))))

(play-degrees *new-tune* "habits")

(play-degrees *mixed-tune* "mixed-habits")

(ql:quickload "joel/tests")

(asdf:test-system "joel")
```

##### What You Should See

```
* (ql:quickload "joel")
To load "joel":
  Load 1 ASDF system:
    joel
; Loading "joel"
[package joel]....
("joel")

* (in-package :joel)
#<PACKAGE "JOEL">

* (defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))
*OUT*

* (defparameter *habits* (learn-habits *frere-jacques*))
*HABITS*

* (gethash '(0) *habits*)
((1 . 2) (0 . 4) (2 . 1) (4 . 1) (-3 . 2))
T

* (gethash '(4) *habits*)
((2 . 1) (4 . 1) (5 . 2) (3 . 2))
T

* (defparameter *new-tune* (with-seed (3) (follow-habits *habits* '(0) 32)))
*NEW-TUNE*

* *new-tune*
(0 0 0 -3 0 0 1 2 0 0 2 3 4 4 5 4 2 3 2 0 -3 0 0 1 2 3 2 0 0 0 2 0)

* (longest-quote *new-tune* (list *frere-jacques*))
9

* (loop for memory from 1 to 5
        collect (list memory
                      (with-seed (3)
                        (loop repeat 20
                              maximize (longest-quote
                                        (follow-habits (learn-habits *frere-jacques* :memory memory)
                                                       (subseq *frere-jacques* 0 memory) 32)
                                        (list *frere-jacques*))))))
((1 9) (2 23) (3 29) (4 30) (5 26))

* (defparameter *both* (mix-habits (list (cons *frere-jacques* 1) (cons *twinkle* 1)) :memory 2))
*BOTH*

* (gethash '(0 0) *both*)
((1 . 2) (-3 . 2) (4 . 2) (0 . 1))
T

* (defparameter *mixed-tune* (with-seed (3) (follow-habits *both* '(0 0) 32)))
*MIXED-TUNE*

* *mixed-tune*
(0 0 -3 0 0 4 4 5 4 3 3 2 2 1 1 0 4 5 5 4 3 3 2 2 1 1 0 0 1 2 0 2)

* (defun play-degrees (degrees name)
    (let ((notes (degrees-notes degrees :tonic 62 :mode :dorian)))
      (save-sound (normalize (reverberate (render notes :tempo 100)))
                  (merge-pathnames (format nil "~a.wav" name) *out*))))
PLAY-DEGREES

* (play-degrees *new-tune* "habits")
#P"/home/you/quicklisp/local-projects/joel/out/habits.wav"

* (play-degrees *mixed-tune* "mixed-habits")
#P"/home/you/quicklisp/local-projects/joel/out/mixed-habits.wav"

* (ql:quickload "joel/tests")
To load "joel/tests":
  Load 1 ASDF system:
    joel/tests
; Loading "joel/tests"
[package joel/tests]..
("joel/tests")

* (asdf:test-system "joel")

Running test suite JOEL
 Running test suite WAV
  Running test HEADER ...
  Running test ROUND-TRIP ....
  Running test CLIPPING ..
  Running test CLICKS ..
 Running test suite WAV
 Running test suite NOTES
  Running test KEYS ....
  Running test ENVELOPES .....
  Running test PANNING ...
  Running test RENDERING ...
 Running test suite NOTES
 Running test suite INSTRUMENTS
  Running test STRINGS-IN-TUNE .
  Running test STRINGS-OUT-OF-TUNE .
  Running test INSTRUMENTS-DIE-AWAY .....
  Running test ROOM ..
 Running test suite INSTRUMENTS
 Running test suite RHYTHM
  Running test EUCLID .....
  Running test ROTATE-AND-SWING ...
 Running test suite RHYTHM
 Running test suite CHANCE
  Running test SEEDS ...
  Running test FAIRNESS ..
  Running test SCALES .....
  Running test NOISE-BY-SEED .
 Running test suite CHANCE
 Running test suite HABITS
  Running test HABITS-ONLY .
  Running test MEMORY-QUOTES ..
  Running test MIXED ...
  Running test DEGREES .
 Running test suite HABITS
 Did 61 checks.
    Pass: 61 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

After its first note, *Frère Jacques* goes on to its second note twice, to its first again four times, to its third once, to its fifth once, and down to the fifth below twice.  With one note of memory, the longest stretch of the new tune that's copied from the old is nine notes; with three or four, nearly the whole tune is a quote.  The mixed tune, in `out/mixed-habits.wav`, starts with the end of *Frère Jacques*, and turns into *Twinkle, Twinkle* within five notes, which, in the Dorian mode, is stranger than you'd think.

#### Stage 7: Four Voices

Chords have habits too.  In most of the music that you know, a chord on the fifth step of the scale wants to go to the chord on the first, and one on the second wants to go to the fifth; `*chord-habits*` is a table of them, as a Markov chain of chords, each named by the step it's built on.

Singing them, in four voices, soprano, alto, tenor and bass, is where the rules come in.  They were written down by teachers of counterpoint, from the sixteenth century on, and Lejaren Hiller and Leonard Isaacson gave the same kind to the ILLIAC computer, in 1956, for the four-part counterpoint of the *Illiac Suite*: each voice in its range; each below the one above it, and not too far; every note of the chord sung; no voice moving past where its neighbour just was; and no two voices moving in *parallel fifths or octaves*, the same interval apart before and after, which makes two voices sound like one, and which teachers have been marking in red for five hundred years.

That's a problem of constraints, as in Chapter 2.17.  The simplest way to solve it is to try everything: make every voicing of the next chord that keeps the rules for a single chord, throw out every one that breaks a rule with the chord before it, and keep whichever moves the voices least, since singers, and listeners, like small steps.  Sometimes no voicing of the next chord can follow: then try another chord that the habits allow, and if none of them can, go back a chord, and try another there, since when a choice leads nowhere, it's the choice before it that was wrong.

##### In the File

Add `(:file "voices")` after `(:file "habits")`, in both systems, and the new exports:

```lisp
   ;; Four voices
   #:*chord-habits*
   #:next-chord
   #:chord-degrees
   #:*ranges*
   #:voicings
   #:parallel-p
   #:overlap-p
   #:movement
   #:lead-voices
   #:shuffle-by-weight
   #:harmonize
   #:voicings-notes))
```

Create `src/voices.lisp`:

```lisp
;;;; src/voices.lisp

(in-package #:joel)

;;; Chords, and their habits

(defparameter *chord-habits*
  '((0 (3 . 3) (4 . 3) (5 . 2) (1 . 2) (2 . 1))
    (1 (4 . 4) (6 . 1) (3 . 1))
    (2 (5 . 3) (3 . 2))
    (3 (4 . 3) (0 . 2) (1 . 2))
    (4 (0 . 5) (5 . 2))
    (5 (1 . 3) (3 . 3) (4 . 1))
    (6 (0 . 3)))
  "Where each chord likes to go next.  A chord is named by the step of the scale it's built on, from 0 for the first.")

(defun next-chord (chord)
  "Return a chord that CHORD likes to go to."
  (weighted-pick (rest (assoc chord *chord-habits*))))

(defun chord-degrees (chord)
  "Return the steps of the scale in CHORD: its root, and a third and a fifth above it."
  (list chord (+ chord 2) (+ chord 4)))

(defun chord-classes (chord tonic mode)
  "Return the keys in CHORD, from 0 to 11, whatever octave they're in."
  (mapcar (lambda (degree) (mod (degree-key degree tonic mode) 12))
          (chord-degrees chord)))

;;; Four voices

(defparameter *ranges* '((60 . 79) (55 . 74) (48 . 67) (40 . 60))
  "The lowest and highest keys of each voice: soprano, alto, tenor and bass.")

(defun voicings (chord tonic mode)
  "Return every way of singing CHORD in four voices, each a list of four keys from the top down, that keeps the rules for a single chord: the bass sings the root, every note of the chord is sung, each voice is in its range and below the one above it, and the upper three are no more than an octave apart."
  (let ((classes (chord-classes chord tonic mode)))
    (flet ((choices (range)
             (loop for key from (car range) to (cdr range)
                   when (member (mod key 12) classes)
                     collect key)))
      (let ((results '()))
        (dolist (bass (choices (fourth *ranges*)))
          (when (= (mod bass 12) (first classes))
            (dolist (tenor (choices (third *ranges*)))
              (when (< bass tenor)
                (dolist (alto (choices (second *ranges*)))
                  (when (and (< tenor alto) (<= (- alto tenor) 12))
                    (dolist (soprano (choices (first *ranges*)))
                      (when (and (< alto soprano) (<= (- soprano alto) 12)
                                 (subsetp classes (mapcar (lambda (key) (mod key 12))
                                                          (list soprano alto tenor bass))))
                        (push (list soprano alto tenor bass) results)))))))))
        (nreverse results)))))

(defun parallel-p (before after)
  "Return true if two voices move from BEFORE to AFTER, each a list of four keys, in parallel fifths or octaves: the same pair of voices a fifth or an octave apart in both chords, having moved."
  (loop for (upper . lowers) on (mapcar #'cons before after)
        thereis (loop for lower in lowers
                      for interval-before = (mod (- (car upper) (car lower)) 12)
                      for interval-after = (mod (- (cdr upper) (cdr lower)) 12)
                      thereis (and (/= (car upper) (cdr upper))
                                   (= interval-before interval-after)
                                   (member interval-before '(0 7))))))

(defun overlap-p (before after)
  "Return true if a voice moves from BEFORE to AFTER past where the voice next to it just was."
  (loop for i from 0 below 3
        thereis (or (<= (nth i after) (nth (1+ i) before))
                    (>= (nth (1+ i) after) (nth i before)))))

(defun movement (before after)
  "Return how far the voices move, in all, from BEFORE to AFTER.  The bass counts less, since it often has to leap."
  (+ (loop for i from 0 below 3 sum (abs (- (nth i before) (nth i after))))
     (floor (abs (- (fourth before) (fourth after))) 2)))

(defun lead-voices (before chord tonic mode)
  "Return the voicing of CHORD that follows BEFORE, a voicing, without parallels or overlaps, and moving least, picking by chance among the voicings that move as little.  Return NIL if no voicing of CHORD can follow BEFORE."
  (let* ((allowed (remove-if (lambda (after) (or (parallel-p before after) (overlap-p before after)))
                             (voicings chord tonic mode)))
         (least (loop for after in allowed minimize (movement before after))))
    (when allowed
      (pick (remove-if-not (lambda (after) (= least (movement before after))) allowed)))))

(defun shuffle-by-weight (weights)
  "Return the things in WEIGHTS, a list of (THING . WEIGHT), in an order picked by chance, the heavier ones more likely to come first."
  (let ((left (copy-list weights)))
    (loop while left
          collect (let ((thing (weighted-pick left)))
                    (setf left (remove thing left :key #'car))
                    thing))))

(defun harmonize (count &key (tonic 60) (mode :major) (start 0))
  "Return COUNT chords that follow each other's habits, starting with START, and a voicing for each, as two lists.  Each chord is tried in turn, the likelier first, until one can be sung after the last one.  If none of them can, go back a chord and try another one there: when a choice leads nowhere, it's the choice before it that was wrong."
  (labels ((extend (chords voicings)
             (if (= (length chords) count)
                 (values (reverse chords) (reverse voicings))
                 (dolist (chord (shuffle-by-weight (rest (assoc (first chords) *chord-habits*)))
                                (values nil nil))
                   (let ((voicing (lead-voices (first voicings) chord tonic mode)))
                     (when voicing
                       (multiple-value-bind (found found-voicings)
                           (extend (cons chord chords) (cons voicing voicings))
                         (when found
                           (return (values found found-voicings))))))))))
    (multiple-value-bind (chords voicings)
        (extend (list start) (list (pick (voicings start tonic mode))))
      (unless chords
        (error "No ~d chords from ~d can be sung one after another." count start))
      (values chords voicings))))

(defun voicings-notes (voicings &key (length 2) (start 0) (instrument :organ)
                                     (velocities '(0.6 0.45 0.45 0.55)))
  "Return the notes of VOICINGS, each chord LENGTH beats long, from START, the voices spread from left to right."
  (loop for voicing in voicings
        for i from 0
        append (loop for key in voicing
                     for velocity in velocities
                     for pan in '(-1/2 -1/6 1/6 1/2)
                     collect (note (+ start (* i length)) length key
                                   :velocity velocity :instrument instrument :pan pan))))
```

Create `tests/voices.lisp`, and add it to the tests' system.  `forbidden-moves` checks every pair of voices from scratch, rather than calling `parallel-p`, so that a mistake in one isn't hidden by the same mistake in the other.

```lisp
;;;; tests/voices.lisp

(in-package #:joel/tests)

(def-suite voices :in joel
  :description "Four voices, singing together.")

(in-suite voices)

(test rules
  "Parallel fifths and octaves, and overlaps, are spotted."
  ;; C major to D minor, the soprano and the bass a fifth apart in both.
  (is (parallel-p '(67 64 60 48) '(69 65 62 50)))
  (is (parallel-p '(72 67 64 48) '(74 69 65 50)))
  (is (not (parallel-p '(72 67 64 48) '(72 69 65 53))))
  (is (overlap-p '(72 67 64 48) '(72 69 65 68)))
  (is (not (overlap-p '(72 67 64 48) '(72 69 65 53)))))

(defun forbidden-moves (voicings)
  "Count the parallel fifths and octaves in VOICINGS, checking every pair of voices from scratch."
  (loop for (before after) on voicings
        while after
        sum (loop for upper from 0 below 4
                  sum (loop for lower from (1+ upper) below 4
                            count (let ((then (- (nth upper before) (nth lower before)))
                                        (now (- (nth upper after) (nth lower after))))
                                    (and (/= (nth upper before) (nth upper after))
                                         (member (mod then 12) '(0 7))
                                         (= (mod then 12) (mod now 12))))))))

(test a-thousand-pieces
  "A thousand pieces of 24 chords have no forbidden moves, every chord follows the one before it, and every voice stays in its range."
  (let ((changes 0)
        (forbidden 0)
        (out-of-place 0))
    (loop for seed from 1 to 1000
          do (with-seed (seed)
               (multiple-value-bind (chords voicings) (harmonize 24 :tonic 62 :mode :dorian)
                 (incf changes (1- (length chords)))
                 (incf forbidden (forbidden-moves voicings))
                 (loop for (a b) on chords
                       while b
                       unless (assoc b (rest (assoc a *chord-habits*)))
                         do (incf out-of-place))
                 (dolist (voicing voicings)
                   (loop for key in voicing
                         for (low . high) in *ranges*
                         unless (<= low key high)
                           do (incf out-of-place))))))
    (is (= 23000 changes))
    (is (= 0 forbidden))
    (is (= 0 out-of-place))))
```

##### In the REPL

Look at the chords, voice eight of them, count how often the search has to go back in a thousand progressions of 24 chords, and run the tests:

```lisp
(ql:quickload "joel")

(in-package :joel)

(defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))

(rest (assoc 4 *chord-habits*))

(length (voicings 0 62 :dorian))

(subseq (voicings 0 62 :dorian) 0 4)

(parallel-p '(67 64 60 48) '(69 65 62 50))

(lead-voices '(74 69 65 50) 3 62 :dorian)

(multiple-value-bind (chords voicings) (with-seed (7) (harmonize 8 :tonic 62 :mode :dorian))
  (list chords voicings))

(let ((dead-ends 0)
      (original #'lead-voices))
  ;; Count the chords that can't follow, by wrapping LEAD-VOICES for a while.
  (setf (fdefinition 'lead-voices)
        (lambda (&rest arguments)
          (or (apply original arguments) (progn (incf dead-ends) nil))))
  (unwind-protect
       (loop for seed from 1 to 1000
             do (with-seed (seed) (harmonize 24 :tonic 62 :mode :dorian)))
    (setf (fdefinition 'lead-voices) original))
  dead-ends)

(defparameter *voices* (nth-value 1 (with-seed (7) (harmonize 8 :tonic 62 :mode :dorian))))

(save-sound (normalize (reverberate (render (voicings-notes *voices*) :tempo 80)))
            (merge-pathnames "four-voices.wav" *out*))

(ql:quickload "joel/tests")

(asdf:test-system "joel")
```

##### What You Should See

```
* (ql:quickload "joel")
To load "joel":
  Load 1 ASDF system:
    joel
; Loading "joel"
[package joel]......
("joel")

* (in-package :joel)
#<PACKAGE "JOEL">

* (defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))
*OUT*

* (rest (assoc 4 *chord-habits*))
((0 . 5) (5 . 2))

* (length (voicings 0 62 :dorian))
14

* (subseq (voicings 0 62 :dorian) 0 4)
((62 57 53 50) (65 57 53 50) (69 57 53 50) (69 62 53 50))

* (parallel-p '(67 64 60 48) '(69 65 62 50))
(7)

* (lead-voices '(74 69 65 50) 3 62 :dorian)
(74 71 67 55)

* (multiple-value-bind (chords voicings) (with-seed (7) (harmonize 8 :tonic 62 :mode :dorian))
    (list chords voicings))
((0 4 5 1 3 0 1 4)
 ((77 69 65 50) (72 69 64 45) (71 65 62 47) (71 67 64 52) (71 67 62 55)
  (69 65 62 50) (67 64 59 52) (69 64 60 57)))

* (let ((dead-ends 0)
        (original #'lead-voices))
    ;; Count the chords that can't follow, by wrapping LEAD-VOICES for a while.
    (setf (fdefinition 'lead-voices)
          (lambda (&rest arguments)
            (or (apply original arguments) (progn (incf dead-ends) nil))))
    (unwind-protect
         (loop for seed from 1 to 1000
               do (with-seed (seed) (harmonize 24 :tonic 62 :mode :dorian)))
      (setf (fdefinition 'lead-voices) original))
    dead-ends)
471

* (defparameter *voices* (nth-value 1 (with-seed (7) (harmonize 8 :tonic 62 :mode :dorian))))
*VOICES*

* (save-sound (normalize (reverberate (render (voicings-notes *voices*) :tempo 80)))
              (merge-pathnames "four-voices.wav" *out*))
#P"/home/you/quicklisp/local-projects/joel/out/four-voices.wav"

* (ql:quickload "joel/tests")
To load "joel/tests":
  Load 1 ASDF system:
    joel/tests
; Loading "joel/tests"
[package joel/tests]..
("joel/tests")

* (asdf:test-system "joel")

Running test suite JOEL
 Running test suite WAV
  Running test HEADER ...
  Running test ROUND-TRIP ....
  Running test CLIPPING ..
  Running test CLICKS ..
 Running test suite WAV
 Running test suite NOTES
  Running test KEYS ....
  Running test ENVELOPES .....
  Running test PANNING ...
  Running test RENDERING ...
 Running test suite NOTES
 Running test suite INSTRUMENTS
  Running test STRINGS-IN-TUNE .
  Running test STRINGS-OUT-OF-TUNE .
  Running test INSTRUMENTS-DIE-AWAY .....
  Running test ROOM ..
 Running test suite INSTRUMENTS
 Running test suite RHYTHM
  Running test EUCLID .....
  Running test ROTATE-AND-SWING ...
 Running test suite RHYTHM
 Running test suite CHANCE
  Running test SEEDS ...
  Running test FAIRNESS ..
  Running test SCALES .....
  Running test NOISE-BY-SEED .
 Running test suite CHANCE
 Running test suite HABITS
  Running test HABITS-ONLY .
  Running test MEMORY-QUOTES ..
  Running test MIXED ...
  Running test DEGREES .
 Running test suite HABITS
 Running test suite VOICES
  Running test RULES .....
  Running test A-THOUSAND-PIECES ...
 Running test suite VOICES
 Did 69 checks.
    Pass: 69 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

In a thousand progressions, the search went back 471 times, and never failed: every one of the 23,000 changes of chord keeps every rule, and every chord follows one that it's allowed to.  Play `out/four-voices.wav`: an organ, four voices spread from left to right, moving as little as they can.

#### Stage 8: Things That Grow

Some of the most interesting patterns aren't chosen at all: they grow, by a rule applied over and over.

A *Lindenmayer system*, which Aristid Lindenmayer invented in 1968 to describe how plants grow, rewrites each symbol as several, at once, generation after generation.  Rewriting each note of a tune as three, a step up, two steps up and a step down from it, gives a tune with the shape of a fern: each part of it a smaller copy of the whole.

A row of cells, each on or off, can be rewritten too, each cell looking at itself and its two neighbours: Stephen Wolfram numbered the 256 possible rules, in 1983.  Rule 90 draws Sierpiński's triangle.  Rule 30 draws something so irregular that Wolfram used it to make random numbers.  Each row, played as sixteen steps with a drum for each cell, is a drum machine that never plays the same bar twice.

And some patterns grow from time alone.  Loops of different lengths, started together, drift apart, and meet again only when every one has gone round a whole number of times: after the least common multiple of their lengths, which Common Lisp's `lcm` works out exactly, even for fractions.  Brian Eno built *Music for Airports*, in 1978, from tape loops of different lengths; Steve Reich built *It's Gonna Rain*, in 1965, from two copies of the same loop, one running a hair faster than the other, so that it drifts slowly ahead, and comes back into line much later.

##### In the File

Add `(:file "growth")` after `(:file "voices")`, in both systems, and the new exports:

```lisp
   ;; Things that grow
   #:*fern-rule*
   #:grow
   #:next-generation
   #:automaton
   #:automaton-drums
   #:meeting-time
   #:describe-time
   #:loop-notes
   #:phase-notes
   #:phase-period))
```

Create `src/growth.lisp`:

```lisp
;;;; src/growth.lisp

(in-package #:joel)

;;; A tune that grows like a fern

(defparameter *fern-rule* '(0 2 -1)
  "How each note grows: into three, this many steps of the scale from it.")

(defun grow (degrees &key (rule *fern-rule*) (generations 1))
  "Return DEGREES, steps of a scale, with each replaced by as many as RULE has, each that many steps from it, GENERATIONS times over."
  (if (zerop generations)
      degrees
      (grow (loop for degree in degrees
                  append (mapcar (lambda (step) (+ degree step)) rule))
            :rule rule
            :generations (1- generations))))

;;; A drum machine that watches its neighbours

(defun next-generation (cells rule)
  "Return the next generation of CELLS, a list of ones and zeros, by RULE, a number from 0 to 255, as Wolfram numbered them: each cell looks at itself and its two neighbours, going round at the ends, as a number from 0 to 7, and becomes that bit of RULE."
  (let ((cells (coerce cells 'vector)))
    (loop for i from 0 below (length cells)
          for neighbours = (+ (* 4 (aref cells (mod (1- i) (length cells))))
                              (* 2 (aref cells i))
                              (aref cells (mod (1+ i) (length cells))))
          collect (ldb (byte 1 neighbours) rule))))

(defun automaton (cells rule generations)
  "Return GENERATIONS generations of CELLS by RULE, the first being CELLS."
  (loop repeat generations
        for row = cells then (next-generation row rule)
        collect row))

(defun automaton-drums (rows drums &key (step 1/4))
  "Return the notes of ROWS, one bar each, each cell a step: DRUMS is a list of (KEY INSTRUMENT VELOCITY), and the cells take them in turn, the first cell the first drum."
  (loop for row in rows
        for bar from 0
        append (loop for cell in row
                     for i from 0
                     for (key instrument velocity) = (nth (mod i (length drums)) drums)
                     unless (zerop cell)
                       collect (note (* step (+ i (* bar (length row)))) step key
                                     :instrument instrument :velocity velocity))))

;;; Loops that won't meet

(defun meeting-time (lengths)
  "Return when loops of LENGTHS, in seconds, all start together again, if they start together: the least common multiple of their lengths, which can be rational."
  (let ((numerators (mapcar #'numerator lengths))
        (denominators (mapcar #'denominator lengths)))
    ;; The LCM of fractions in lowest terms is the LCM of the numerators
    ;; over the GCD of the denominators.
    (/ (apply #'lcm numerators) (apply #'gcd denominators))))

(defun describe-time (seconds)
  "Return SECONDS as a string in days, hours, minutes and seconds."
  (multiple-value-bind (minutes seconds) (floor seconds 60)
    (multiple-value-bind (hours minutes) (floor minutes 60)
      (multiple-value-bind (days hours) (floor hours 24)
        (format nil "~@[~d day~:p, ~]~d hour~:p, ~d minute~:p and ~,1f seconds"
                (and (plusp days) days) hours minutes (float seconds))))))

(defun loop-notes (tune length until)
  "Return TUNE, a score, played over and over every LENGTH beats, until UNTIL beats."
  (loop for start from 0 by length
        while (< start until)
        append (loop for note in tune
                     for at = (+ start (note-start note))
                     when (< at until)
                       collect (list* at (rest note)))))

(defun phase-notes (tune length until drift &key (pan 3/4))
  "Return TUNE played twice over, each time LENGTH beats, until UNTIL beats: once on the left, and once on the right, each time round DRIFT of a beat quicker than the last, so that the second drifts slowly ahead of the first."
  (append (mapcar (lambda (note) (list* (first note) (second note) (third note) (fourth note)
                                        (fifth note) (list (- pan))))
                  (loop-notes tune length until))
          (loop for round from 0
                for start = (* round (- length drift))
                while (< start until)
                append (loop for note in tune
                             collect (list* (+ start (* (note-start note) (/ (- length drift) length)))
                                            (second note) (third note) (fourth note) (fifth note)
                                            (list pan))))))

(defun phase-period (length drift)
  "Return how many times round a loop LENGTH beats long must go, and how many beats that is, before another that gains DRIFT beats a time comes back into line with it."
  (let ((rounds (/ length drift)))
    (values rounds (* rounds length))))
```

Create `tests/growth.lisp`, and add it to the tests' system:

```lisp
;;;; tests/growth.lisp

(in-package #:joel/tests)

(def-suite growth :in joel
  :description "Tunes, drums and loops that grow.")

(in-suite growth)

(test ferns
  "Each generation is three times as long, and keeps the shape of the one before."
  (is (equal '(0 2 -1) (grow '(0))))
  (is (= 81 (length (grow '(0) :generations 4))))
  (let ((grown (grow '(0) :generations 3)))
    (is (equal (grow '(0) :generations 2)
               (loop for degree in grown by #'cdddr collect degree)))))

(test automata
  "Rule 90 draws Sierpiński's triangle, and rule 30 doesn't repeat for a long time."
  (is (equal '("...x..." "..x.x.." ".x...x." "x.x.x.x")
             (mapcar #'pattern-string (automaton '(0 0 0 1 0 0 0) 90 4))))
  (let ((rows (automaton (euclid 1 16) 30 64)))
    (is (= 64 (length (remove-duplicates rows :test #'equal))))))

(test meetings
  "Loops meet again at the least common multiple of their lengths."
  (is (= 6 (meeting-time '(3/2 2))))
  (is (= 12 (meeting-time '(3 4 6))))
  (is (equal "1 day, 0 hours, 0 minutes and 0.0 seconds" (describe-time (* 24 60 60))))
  (is (equal '(384 2304) (multiple-value-list (phase-period 6 1/64))))
  (let ((notes (phase-notes (list (note 0 1 60) (note 3 1 64)) 6 24 1/2)))
    (is (= 18 (length notes)))
    (is (= 11/2 (note-start (find 11/2 notes :key #'note-start))))))
```

##### In the REPL

```lisp
(ql:quickload "joel")

(in-package :joel)

(defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))

(grow '(0))

(grow '(0) :generations 2)

(length (grow '(0) :generations 4))

(defparameter *fern*
  (degrees-notes (grow '(0 4 2) :generations 3) :tonic 62 :mode :dorian :length 1/4))

(defun save-score (score name &key (tempo 100))
  (save-sound (normalize (reverberate (render score :tempo tempo :tail 3)))
              (merge-pathnames (format nil "~a.wav" name) *out*)))

(save-score *fern* "fern")

(dolist (row (automaton (euclid 1 16) 30 8))
  (format t "~a~%" (pattern-string row)))

(dolist (row (automaton (euclid 1 16) 90 8))
  (format t "~a~%" (pattern-string row)))

(defparameter *machine*
  (automaton-drums (automaton (euclid 1 16) 30 8)
                   '((36 :drum 9/10) (80 :shaker 2/5) (43 :drum 3/5) (80 :shaker 1/4))))

(length *machine*)

(save-score *machine* "automaton")

(meeting-time '(3 4 6))

(meeting-time '(17/2 39/4 11))

(describe-time (meeting-time '(17/2 39/4 11)))

(describe-time (meeting-time '(61/4 83/4 131/5)))

(phase-period 6 1/32)

(defparameter *loop*
  (degrees-notes '(0 2 4 2 1 4 0 3 2 4 3 1) :tonic 62 :mode :dorian :length 1/2))

(defparameter *phase* (phase-notes *loop* 6 96 1/32))

(length *phase*)

(save-score *phase* "phase" :tempo 160)

(ql:quickload "joel/tests")

(asdf:test-system "joel")
```

##### What You Should See

```
* (ql:quickload "joel")
To load "joel":
  Load 1 ASDF system:
    joel
; Loading "joel"
[package joel].......
("joel")

* (in-package :joel)
#<PACKAGE "JOEL">

* (defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))
*OUT*

* (grow '(0))
(0 2 -1)

* (grow '(0) :generations 2)
(0 2 -1 2 4 1 -1 1 -2)

* (length (grow '(0) :generations 4))
81

* (defparameter *fern*
    (degrees-notes (grow '(0 4 2) :generations 3) :tonic 62 :mode :dorian :length 1/4))
*FERN*

* (defun save-score (score name &key (tempo 100))
    (save-sound (normalize (reverberate (render score :tempo tempo :tail 3)))
                (merge-pathnames (format nil "~a.wav" name) *out*)))
SAVE-SCORE

* (save-score *fern* "fern")
#P"/home/you/quicklisp/local-projects/joel/out/fern.wav"

* (dolist (row (automaton (euclid 1 16) 30 8))
    (format t "~a~%" (pattern-string row)))
x...............
xx.............x
..x...........xx
xxxx.........xx.
x...x.......xx..
xx.xxx.....xx.xx
...x..x...xx..x.
..xxxxxx.xx.xxxx
NIL

* (dolist (row (automaton (euclid 1 16) 90 8))
    (format t "~a~%" (pattern-string row)))
x...............
.x.............x
..x...........x.
.x.x.........x.x
....x.......x...
...x.x.....x.x..
..x...x...x...x.
.x.x.x.x.x.x.x.x
NIL

* (defparameter *machine*
    (automaton-drums (automaton (euclid 1 16) 30 8)
                     '((36 :drum 9/10) (80 :shaker 2/5) (43 :drum 3/5) (80 :shaker 1/4))))
*MACHINE*

* (length *machine*)
43

* (save-score *machine* "automaton")
#P"/home/you/quicklisp/local-projects/joel/out/automaton.wav"

* (meeting-time '(3 4 6))
12

* (meeting-time '(17/2 39/4 11))
7293

* (describe-time (meeting-time '(17/2 39/4 11)))
"2 hours, 1 minute and 33.0 seconds"

* (describe-time (meeting-time '(61/4 83/4 131/5)))
"7 days, 16 hours, 14 minutes and 13.0 seconds"

* (phase-period 6 1/32)
192
1152

* (defparameter *loop*
    (degrees-notes '(0 2 4 2 1 4 0 3 2 4 3 1) :tonic 62 :mode :dorian :length 1/2))
*LOOP*

* (defparameter *phase* (phase-notes *loop* 6 96 1/32))
*PHASE*

* (length *phase*)
396

* (save-score *phase* "phase" :tempo 160)
#P"/home/you/quicklisp/local-projects/joel/out/phase.wav"

* (ql:quickload "joel/tests")
To load "joel/tests":
  Load 1 ASDF system:
    joel/tests
; Loading "joel/tests"
[package joel/tests]...
("joel/tests")

* (asdf:test-system "joel")

Running test suite JOEL
 Running test suite WAV
  Running test HEADER ...
  Running test ROUND-TRIP ....
  Running test CLIPPING ..
  Running test CLICKS ..
 Running test suite WAV
 Running test suite NOTES
  Running test KEYS ....
  Running test ENVELOPES .....
  Running test PANNING ...
  Running test RENDERING ...
 Running test suite NOTES
 Running test suite INSTRUMENTS
  Running test STRINGS-IN-TUNE .
  Running test STRINGS-OUT-OF-TUNE .
  Running test INSTRUMENTS-DIE-AWAY .....
  Running test ROOM ..
 Running test suite INSTRUMENTS
 Running test suite RHYTHM
  Running test EUCLID .....
  Running test ROTATE-AND-SWING ...
 Running test suite RHYTHM
 Running test suite CHANCE
  Running test SEEDS ...
  Running test FAIRNESS ..
  Running test SCALES .....
  Running test NOISE-BY-SEED .
 Running test suite CHANCE
 Running test suite HABITS
  Running test HABITS-ONLY .
  Running test MEMORY-QUOTES ..
  Running test MIXED ...
  Running test DEGREES .
 Running test suite HABITS
 Running test suite VOICES
  Running test RULES .....
  Running test A-THOUSAND-PIECES ...
 Running test suite VOICES
 Running test suite GROWTH
  Running test FERNS ...
  Running test AUTOMATA ..
  Running test MEETINGS ......
 Running test suite GROWTH
 Did 80 checks.
    Pass: 80 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

Three loops of 15¼, 20¾ and 26⅕ seconds, started together at noon on a Wednesday, all start together again at a quarter past four in the morning, eight days later: a week on Thursday.  Two copies of a loop six beats long, one a thirty-second of a beat quicker each time round, come back into line after 192 times round.  Listen to `fern.wav`, `automaton.wav` and `phase.wav`; the last is half a minute of the same twelve notes, on the left and on the right, walking away from each other.

#### Stage 9: Sheffield, a Language for Pieces

Everything so far makes parts of music.  Putting them together, by hand, every time, is composing; describing the kind of piece you want, and letting the program put them together, is what this chapter is about.  That needs a language, small enough to write in a line or two, and to be written by another program, as Chapter 3.24's director will.  It's called **Sheffield**, after the *Charles Sheffield*, the colony ship that Joel travels on.

It has two levels.  At the bottom, scores combine: one after another, at the same time, transposed, upside down, backwards, slower, and repeated, the operations that composers have used on tunes since the Middle Ages.  Each takes scores and returns a new one, so they nest.

At the top, a *piece* is a list of settings: a seed; a *style*, which is a handful of settings of its own, a key and a mode, a tempo, how busy its tunes are, and an instrument for each part; how many bars a section has; a *form*, such as `(a b a)`, saying a thing, saying something else, and coming back to the first; how each section makes its tune and its drums, by any of the methods of the stages before; and a *tension curve*, from 0 to 1, over the length of the piece.  A piece is only a description: it can be printed, saved, read back, changed and compared, and it makes the same notes every time, since everything in it that's left to chance comes from its seed.

`compose` turns a piece into notes.  Each section of the form is made once, as *material*: its chords, with a voicing for each, and its tune, as steps of the scale, with the first note of each bar moved to the nearest note of its chord, so that the tune and the harmony agree where it matters most.  When a section comes back, its material is played again, the same tune over the same chords, since most of what people call *musical* is remembering.  What changes is the tension where it falls: the tenser, the louder, the higher the tune, the more drums, and bells doubling the tune at the top.

And a piece has to end, which is harder than it sounds: music that just stops sounds broken.  The last section's chords have to end on the fifth and then the first, the strongest way there is to say *that's all*; the other sections end on the fifth, which asks for more.  `harmonize` gets an `:end`, and tries only those chords in the last places, so that the search finds a way there without wandering far first.  The tune ends on the first note of the scale, and the piece on its first chord, held, with a bell, dying away.

##### In the File

Add `(:file "sheffield")` after `(:file "growth")`, in both systems, and the new exports:

```lisp
   ;; Sheffield
   #:shift
   #:seq
   #:par
   #:transpose
   #:invert
   #:retrograde
   #:stretch
   #:repeat
   #:*styles*
   #:style
   #:*default-piece*
   #:piece
   #:setting
   #:change
   #:tension-at
   #:make-section
   #:play-section
   #:ending
   #:compose
   #:perform))
```

In `src/voices.lisp`, let `harmonize` take the chords to end on:

```lisp
(defun harmonize (count &key (tonic 60) (mode :major) (start 0) end)
  "Return COUNT chords that follow each other's habits, starting with START, and ending with the chords in END, if it's given, and a voicing for each, as two lists.  Each chord is tried in turn, the likelier first, until one can be sung after the last one.  If none of them can, go back a chord and try another one there: when a choice leads nowhere, it's the choice before it that was wrong.  In the last places, only the chords in END are tried, so that the search never wanders far before finding out that it can't get there."
  (let ((free (- count (length end))))
    (labels ((candidates (chords)
               (let ((followers (shuffle-by-weight (rest (assoc (first chords) *chord-habits*))))
                     (place (length chords)))
                 (if (>= place free)
                     (let ((wanted (nth (- place free) end)))
                       (when (member wanted followers)
                         (list wanted)))
                     followers)))
             (extend (chords voicings)
               (if (= (length chords) count)
                   (values (reverse chords) (reverse voicings))
                   (dolist (chord (candidates chords) (values nil nil))
                     (let ((voicing (lead-voices (first voicings) chord tonic mode)))
                       (when voicing
                         (multiple-value-bind (found found-voicings)
                             (extend (cons chord chords) (cons voicing voicings))
                           (when found
                             (return (values found found-voicings))))))))))
      (multiple-value-bind (chords voicings)
          (extend (list start) (list (pick (voicings start tonic mode))))
        (unless chords
          (error "No ~d chords from ~d~@[ to ~{~d~^, ~}~] can be sung one after another"
                 count start end))
        (values chords voicings)))))
```

Create `src/sheffield.lisp`:

```lisp
;;;; src/sheffield.lisp
;;;;
;;;; Sheffield, a small language for saying what kind of piece you want,
;;;; without saying which notes.

(in-package #:joel)

;;; Scores, combined

(defun shift (score beats)
  "Return SCORE played BEATS later."
  (mapcar (lambda (note) (list* (+ (note-start note) beats) (rest note))) score))

(defun seq (&rest scores)
  "Return SCORES played one after the other."
  (let ((start 0))
    (loop for score in scores
          append (shift score start)
          do (incf start (score-length score)))))

(defun par (&rest scores)
  "Return SCORES played at the same time."
  (sort (copy-list (apply #'append scores)) #'< :key #'note-start))

(defun transpose (score keys)
  "Return SCORE played KEYS higher."
  (mapcar (lambda (note) (list* (note-start note) (note-length note) (+ (note-key note) keys)
                                (cdddr note)))
          score))

(defun invert (score axis)
  "Return SCORE upside down: each note as far below AXIS as it was above it."
  (mapcar (lambda (note) (list* (note-start note) (note-length note) (- (* 2 axis) (note-key note))
                                (cdddr note)))
          score))

(defun retrograde (score)
  "Return SCORE backwards."
  (let ((length (score-length score)))
    (sort (mapcar (lambda (note)
                    (list* (- length (note-start note) (note-length note)) (rest note)))
                  score)
          #'< :key #'note-start)))

(defun stretch (score factor)
  "Return SCORE FACTOR times as slow."
  (mapcar (lambda (note) (list* (* factor (note-start note)) (* factor (note-length note))
                                (cddr note)))
          score))

(defun repeat (score times)
  "Return SCORE played TIMES times."
  (apply #'seq (make-list times :initial-element score)))

;;; Styles

(defparameter *styles*
  '((:folk :tonic 62 :mode :dorian :tempo 100 :busyness 1/2
     :melody :string :chords :organ :bass :string :bell :bell
     :drums ((36 :drum 9/10) (72 :shaker 1/2)))
    (:night :tonic 57 :mode :minor :tempo 72 :busyness 1/4
     :melody :bell :chords :organ :bass :string :bell :bell
     :drums ((33 :drum 7/10) (72 :shaker 3/10)))
    (:march :tonic 60 :mode :major :tempo 112 :busyness 3/4
     :melody :string :chords :organ :bass :string :bell :bell
     :drums ((36 :drum 9/10) (43 :drum 7/10) (72 :shaker 1/2))))
  "Each style's settings: a key and a mode, a tempo, how busy its tunes are from 0 to 1, an instrument for each part, and its drums, each as (KEY INSTRUMENT VELOCITY).")

(defun style (name-or-settings)
  "Return the settings of the style called NAME-OR-SETTINGS, or NAME-OR-SETTINGS itself if it's already a list of settings."
  (if (listp name-or-settings)
      name-or-settings
      (or (rest (assoc name-or-settings *styles*))
          (error "There's no style called ~s." name-or-settings))))

;;; Pieces

(defparameter *default-piece*
  '(:seed 1 :style :folk :bars 8 :form (a b a)
    :sections ((a :melody :habits :drums :euclid)
               (b :melody :fern :drums :automaton))
    :tension ((0 . 1/5) (1/2 . 4/5) (1 . 1/10)))
  "The settings a piece has unless it says otherwise.  Each section has BARS bars, and needs at least three, to have room to end.")

(defun piece (&rest settings)
  "Return a piece: a list of SETTINGS, with the default for each that isn't given.  A piece is a description, not the notes: COMPOSE turns it into those."
  (let ((piece (list :piece)))
    (loop for (key value) on *default-piece* by #'cddr
          do (setf piece (append piece (list key (getf settings key value)))))
    piece))

(defun setting (piece key)
  "Return PIECE's setting for KEY."
  (getf (rest piece) key))

(defun change (piece &rest settings)
  "Return a copy of PIECE with SETTINGS changed."
  (apply #'piece (append settings (rest piece))))

;;; Tension

(defun tension-at (curve position)
  "Return the tension at POSITION, from 0 at the start of the piece to 1 at the end, on CURVE, a list of (POSITION . TENSION), in order, joined by straight lines."
  (loop for ((x0 . y0) (x1 . y1)) on curve
        while x1
        when (<= x0 position x1)
          return (if (= x0 x1) y1 (+ y0 (* (- y1 y0) (/ (- position x0) (- x1 x0)))))
        finally (return (cdr (first (last curve))))))

;;; Sections: the material that's remembered, and played again

(defun section-seed (piece letter)
  "Return the seed of the section called LETTER in PIECE: the same every time the section comes back."
  (+ (* 1000 (setting piece :seed))
     (reduce #'+ (map 'list #'char-code (symbol-name letter)))))

(defun melody-degrees (method count)
  "Return COUNT steps of the scale for a tune, by METHOD: :habits, :walk or :fern."
  (ecase method
    (:habits (follow-habits (mix-habits (list (cons *frere-jacques* 2) (cons *twinkle* 1)) :memory 2)
                            '(0 1) count))
    (:walk (mapcar (lambda (note) (note-key note))
                   (walk (loop for degree from -7 to 14 collect degree) count :leash 5)))
    (:fern (let ((degrees (grow (list (pick '(0 2 4))) :generations 4)))
             (subseq degrees 0 (min count (length degrees)))))))

(defun nearest-chord-degree (degree chord)
  "Return the step of the scale nearest DEGREE that's in CHORD, in any octave."
  (let ((classes (mapcar (lambda (d) (mod d 7)) (chord-degrees chord))))
    (loop for distance from 0
          for below = (- degree distance)
          for above = (+ degree distance)
          when (member (mod below 7) classes) return below
          when (member (mod above 7) classes) return above)))

(defun make-section (piece letter last)
  "Return the material of section LETTER of PIECE, as a plist: its chords, their voicings, and its tune, as a list of (BEAT LENGTH DEGREE).  The section ends on the first chord if LAST, as the end of a piece should, and on the fifth otherwise, which asks for something to follow."
  (let* ((style (style (setting piece :style)))
         (bars (setting piece :bars))
         (spec (rest (assoc letter (setting piece :sections))))
         (busyness (getf style :busyness)))
    (with-seed ((section-seed piece letter))
      (multiple-value-bind (chords voicings)
          (harmonize bars :tonic (getf style :tonic) :mode (getf style :mode)
                          :end (if last '(4 0) '(4)))
        (let* ((rhythms (loop repeat bars
                              collect (rotate (euclid (+ 3 (round (* 4 busyness)) (chance-below 2)) 8)
                                              (chance-below 2))))
               (onsets (loop for rhythm in rhythms
                             for bar from 0
                             append (loop for step in rhythm
                                          for i from 0
                                          unless (zerop step)
                                            collect (+ (* 4 bar) (/ i 2)))))
               (degrees (melody-degrees (getf spec :melody :habits) (length onsets)))
               (tune (loop for onset in onsets
                           for (next) on (rest onsets)
                           for degree in degrees
                           for chord = (nth (floor onset 4) chords)
                           collect (list onset
                                         (min 2 (- (or next (* 4 bars)) onset))
                                         ;; On the first beat of a bar, sing a note of the chord.
                                         (if (integerp (/ onset 4))
                                             (nearest-chord-degree degree chord)
                                             degree)))))
          (when last
            ;; End the tune on the first note of the scale.
            (setf (third (first (last tune))) (nearest-chord-degree (third (first (last tune))) 0)))
          (list :chords chords :voicings voicings :tune tune
                :drums (getf spec :drums :euclid)))))))

;;; Playing a section, at the tension where it falls

(defun drum-pattern (method tension bar seed)
  "Return a bar of sixteen steps for each drum, as many beats in it as TENSION asks, by METHOD: :euclid spreads them evenly, and :automaton grows them from the bar before."
  (ecase method
    (:euclid (list (euclid (+ 2 (round (* 3 tension))) 16)
                   (rotate (euclid (round (* 3 tension)) 16) 2)
                   (euclid (round (* 12 tension)) 16)))
    (:automaton (let ((rows (automaton (rotate (euclid 1 16) (mod seed 16)) 30 (1+ bar))))
                  (list (euclid (+ 2 (round (* 3 tension))) 16)
                        (if (> tension 1/2) (first (last rows)) (euclid 0 16))
                        (euclid (round (* 12 tension)) 16))))))

(defun play-section (piece material start position-of)
  "Return the notes of MATERIAL, a section of PIECE, starting at beat START.  POSITION-OF turns a beat into a place in the piece, from 0 to 1, where the tension curve says how tense things are: the tenser, the louder, the higher, and the more drums and bells."
  (let* ((style (style (setting piece :style)))
         (tonic (getf style :tonic))
         (mode (getf style :mode))
         (curve (setting piece :tension))
         (notes '()))
    (flet ((tension (beat) (tension-at curve (funcall position-of (+ start beat))))
           (add (note) (push note notes)))
      ;; The chords, and the bass.
      (loop for voicing in (getf material :voicings)
            for bar from 0
            for tension = (tension (* 4 bar))
            for loudness = (+ 1/2 (/ tension 2))
            do (dolist (key (butlast voicing))
                 (add (note (+ start (* 4 bar)) 4 key :velocity (* 3/10 loudness)
                            :instrument (getf style :chords) :pan (- (/ (- key 60) 40) 1/10))))
               (loop for step in (euclid (+ 1 (round (* 2 tension))) 4)
                     for beat from 0
                     unless (zerop step)
                       do (add (note (+ start (* 4 bar) beat) 1 (- (fourth voicing) 12)
                                     :velocity (* 3/5 loudness) :instrument (getf style :bass)))))
      ;; The tune, an octave up when things are tense, doubled by a bell at the top.
      (loop for (beat length degree) in (getf material :tune)
            for tension = (tension beat)
            for key = (+ (degree-key degree tonic mode) (if (> tension 3/4) 12 0))
            do (add (note (+ start beat) length key :velocity (+ 2/5 (* 2/5 tension))
                          :instrument (getf style :melody) :pan 1/5))
               (when (and (> tension 3/5) (integerp beat))
                 (add (note (+ start beat) length (+ key 12) :velocity (* 1/4 tension)
                            :instrument (getf style :bell) :pan -1/3))))
      ;; The drums: none at all when there's hardly any tension.
      (loop for bar from 0 below (length (getf material :voicings))
            for tension = (tension (* 4 bar))
            when (> tension 3/20)
              do (loop for pattern in (drum-pattern (getf material :drums) tension bar
                                                    (setting piece :seed))
                       for (key instrument velocity) in (getf style :drums)
                       do (dolist (note (pattern-notes pattern :start (+ start (* 4 bar)) :key key
                                                               :instrument instrument
                                                               :velocity (* velocity (+ 1/2 (/ tension 2)))))
                            (add note)))))
    notes))

(defun ending (piece start)
  "Return the last notes of PIECE, from START: the first chord of the scale, held, with its bass and a bell, getting quieter."
  (let* ((style (style (setting piece :style)))
         (tonic (getf style :tonic))
         (mode (getf style :mode))
         (voicing (with-seed ((setting piece :seed)) (pick (voicings 0 tonic mode)))))
    (append (loop for key in (butlast voicing)
                  collect (note start 6 key :velocity 1/5 :instrument (getf style :chords)))
            (list (note start 6 (- (fourth voicing) 12) :velocity 2/5 :instrument (getf style :bass))
                  (note start 6 (+ 12 (first voicing)) :velocity 1/4 :instrument (getf style :bell))))))

;;; Composing

(defun compose (piece)
  "Return the score of PIECE, and its tempo.  Each section in its form is made once, and played again each time it comes back, at the tension of the place where it falls."
  (let* ((form (setting piece :form))
         (bars (setting piece :bars))
         (length (+ (* 4 bars (length form)) 6))
         (materials (loop for letter in (remove-duplicates form)
                          collect (cons letter
                                        (make-section piece letter
                                                      (eq letter (first (last form))))))))
    (values (append (loop for letter in form
                          for start from 0 by (* 4 bars)
                          append (play-section piece (cdr (assoc letter materials)) start
                                               (lambda (beat) (/ beat length))))
                    (ending piece (* 4 bars (length form))))
            (getf (style (setting piece :style)) :tempo))))

(defun perform (piece path &key (room 1/4))
  "Compose PIECE, play it in a room, with ROOM of the room mixed in, and save it to PATH as a WAV file.  Return PATH, and how many seconds long it is."
  (multiple-value-bind (score tempo) (compose piece)
    (let ((sound (render score :tempo tempo :tail 3)))
      (unless (zerop room)
        (setf sound (reverberate sound :wet room)))
      (normalize sound)
      (save-sound sound path)
      (values path (float (duration (sound-left sound)))))))
```

Create `tests/sheffield.lisp`, and add it to the tests' system:

```lisp
;;;; tests/sheffield.lisp

(in-package #:joel/tests)

(def-suite sheffield :in joel
  :description "Sheffield: scores combined, and pieces composed.")

(in-suite sheffield)

(test combining
  "Scores can be played one after another, together, upside down, backwards and slower."
  (let ((a (list (note 0 1 60) (note 1 2 64)))
        (b (list (note 0 1 67))))
    (is (= 4 (score-length (seq a b))))
    (is (equal '(0 1 3) (mapcar #'note-start (seq a b))))
    (is (= 3 (score-length (par a b))))
    (is (equal '(60 56) (mapcar #'note-key (invert a 60))))
    (is (equal '(0 2) (mapcar #'note-start (retrograde a))))
    (is (equal a (retrograde (retrograde a))))
    (is (equal '(0 2) (mapcar #'note-start (stretch a 2))))
    (is (= 9 (score-length (repeat a 3))))
    (is (equal '(72 76) (mapcar #'note-key (transpose a 12))))))

(test pieces-are-lists
  "A piece can be printed, read back, changed and composed, and the same piece always gives the same notes."
  (let* ((piece (piece :seed 3 :bars 4))
         (again (read-from-string (with-standard-io-syntax (prin1-to-string piece)))))
    (is (equal piece again))
    (is (equal (compose piece) (compose again)))
    (is (not (equal (compose piece) (compose (change piece :seed 4)))))
    (is (= 4 (setting (change piece :seed 4) :seed)))
    (is (= 4 (setting (change piece :seed 4) :bars)))))

(test tension
  "The tension curve is followed, and the tenser it gets, the more notes there are."
  (is (= 1/2 (tension-at '((0 . 0) (1 . 1)) 1/2)))
  (is (= 1/10 (tension-at '((0 . 1/5) (1/2 . 4/5) (1 . 1/10)) 1)))
  (flet ((notes (tension) (length (compose (piece :seed 5 :bars 4 :form '(a)
                                                  :tension (list (cons 0 tension) (cons 1 tension)))))))
    (is (< (notes 1/10) (notes 1/2) (notes 1)))))

(test remembering
  "A section that comes back has the same tune and the same chords, and the last one ends where the scale starts."
  (let* ((piece (piece :seed 9 :bars 4 :form '(a b a) :tension '((0 . 1/2) (1 . 1/2))))
         (score (compose piece))
         (tune (remove :string score :key #'note-instrument :test-not #'eq))
         (first-a (remove-if-not (lambda (note) (< (note-start note) 16)) tune))
         (last-a (remove-if-not (lambda (note) (<= 32 (note-start note) 47)) tune)))
    (is (equal (mapcar #'note-key first-a) (mapcar #'note-key last-a)))
    (is (equal (getf (make-section piece 'a t) :chords)
               (getf (make-section piece 'a t) :chords)))
    (is (equal '(4 0) (last (getf (make-section piece 'a t) :chords) 2)))
    (is (= 4 (first (last (getf (make-section piece 'b nil) :chords)))))))
```

##### In the REPL

Combine some scores; make a piece, save it, and read it back; look inside it; and perform it three ways:

```lisp
(ql:quickload "joel")

(in-package :joel)

(defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))

(defparameter *motif* (list (note 0 1/2 62) (note 1/2 1/2 65) (note 1 1 69)))

(seq *motif* (transpose *motif* 5))

(retrograde *motif*)

(invert *motif* 65)

(stretch *motif* 2)

(score-length (repeat *motif* 4))

(piece :seed 7)

(defparameter *seven* (piece :seed 7))

(setting *seven* :form)

(change *seven* :style :night :form '(a b a b a))

(with-open-file (out (merge-pathnames "seven.piece" *out*)
                     :direction :output :if-exists :supersede)
  (with-standard-io-syntax (print *seven* out)))

(equal *seven* (with-open-file (in (merge-pathnames "seven.piece" *out*))
                 (with-standard-io-syntax (read in))))

(getf (make-section *seven* 'a t) :chords)

(getf (make-section *seven* 'b nil) :chords)

(subseq (getf (make-section *seven* 'a t) :tune) 0 6)

(loop for position in '(0 1/4 1/2 3/4 1) collect (tension-at (setting *seven* :tension) position))

(multiple-value-bind (score tempo) (compose *seven*)
  (list (length score) tempo (score-length score)))

(equal (compose *seven*) (compose (piece :seed 7)))

(time (perform *seven* (merge-pathnames "seven.wav" *out*)))

(perform (change *seven* :style :night :tension '((0 . 0) (3/4 . 1) (1 . 0)))
         (merge-pathnames "seven-night.wav" *out*))

(perform (change *seven* :style :march :form '(a a b a))
         (merge-pathnames "seven-march.wav" *out*))

(ql:quickload "joel/tests")

(asdf:test-system "joel")
```

##### What You Should See

```
* (ql:quickload "joel")
To load "joel":
  Load 1 ASDF system:
    joel
; Loading "joel"
[package joel].........
("joel")

* (in-package :joel)
#<PACKAGE "JOEL">

* (defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))
*OUT*

* (defparameter *motif* (list (note 0 1/2 62) (note 1/2 1/2 65) (note 1 1 69)))
*MOTIF*

* (seq *motif* (transpose *motif* 5))
((0 1/2 62 3/4 :SINE 0) (1/2 1/2 65 3/4 :SINE 0) (1 1 69 3/4 :SINE 0)
 (2 1/2 67 3/4 :SINE 0) (5/2 1/2 70 3/4 :SINE 0) (3 1 74 3/4 :SINE 0))

* (retrograde *motif*)
((0 1 69 3/4 :SINE 0) (1 1/2 65 3/4 :SINE 0) (3/2 1/2 62 3/4 :SINE 0))

* (invert *motif* 65)
((0 1/2 68 3/4 :SINE 0) (1/2 1/2 65 3/4 :SINE 0) (1 1 61 3/4 :SINE 0))

* (stretch *motif* 2)
((0 1 62 3/4 :SINE 0) (1 1 65 3/4 :SINE 0) (2 2 69 3/4 :SINE 0))

* (score-length (repeat *motif* 4))
8

* (piece :seed 7)
(:PIECE :SEED 7 :STYLE :FOLK :BARS 8 :FORM (A B A) :SECTIONS
 ((A :MELODY :HABITS :DRUMS :EUCLID) (B :MELODY :FERN :DRUMS :AUTOMATON))
 :TENSION ((0 . 1/5) (1/2 . 4/5) (1 . 1/10)))

* (defparameter *seven* (piece :seed 7))
*SEVEN*

* (setting *seven* :form)
(A B A)

* (change *seven* :style :night :form '(a b a b a))
(:PIECE :SEED 7 :STYLE :NIGHT :BARS 8 :FORM (A B A B A) :SECTIONS
 ((A :MELODY :HABITS :DRUMS :EUCLID) (B :MELODY :FERN :DRUMS :AUTOMATON))
 :TENSION ((0 . 1/5) (1/2 . 4/5) (1 . 1/10)))

* (with-open-file (out (merge-pathnames "seven.piece" *out*)
                       :direction :output :if-exists :supersede)
    (with-standard-io-syntax (print *seven* out)))
(:PIECE :SEED 7 :STYLE :FOLK :BARS 8 :FORM (A B A) :SECTIONS
 ((A :MELODY :HABITS :DRUMS :EUCLID) (B :MELODY :FERN :DRUMS :AUTOMATON))
 :TENSION ((0 . 1/5) (1/2 . 4/5) (1 . 1/10)))

* (equal *seven* (with-open-file (in (merge-pathnames "seven.piece" *out*))
                   (with-standard-io-syntax (read in))))
T

* (getf (make-section *seven* 'a t) :chords)
(0 1 4 0 1 3 4 0)

* (getf (make-section *seven* 'b nil) :chords)
(0 4 5 1 3 4 0 4)

* (subseq (getf (make-section *seven* 'a t) :tune) 0 6)
((0 1 0) (1 1/2 1) (3/2 1 2) (5/2 1/2 0) (3 3/2 0) (9/2 1/2 -3))

* (loop for position in '(0 1/4 1/2 3/4 1) collect (tension-at (setting *seven* :tension) position))
(1/5 1/2 4/5 9/20 1/10)

* (multiple-value-bind (score tempo) (compose *seven*)
    (list (length score) tempo (score-length score)))
(423 100 102)

* (equal (compose *seven*) (compose (piece :seed 7)))
T

* (time (perform *seven* (merge-pathnames "seven.wav" *out*)))
Evaluation took:
  4.121 seconds of real time
  4.121142 seconds of total run time (3.977064 user, 0.144078 system)
  [ Real times consist of 0.093 seconds GC time, and 4.028 seconds non-GC time. ]
  [ Run times consist of 0.093 seconds GC time, and 4.029 seconds non-GC time. ]
  100.00% CPU
  11,128,165,118 processor cycles
  4,438,226,176 bytes consed
  
#P"/home/you/quicklisp/local-projects/joel/out/seven.wav"
64.2

* (perform (change *seven* :style :night :tension '((0 . 0) (3/4 . 1) (1 . 0)))
           (merge-pathnames "seven-night.wav" *out*))
#P"/home/you/quicklisp/local-projects/joel/out/seven-night.wav"
88.0

* (perform (change *seven* :style :march :form '(a a b a))
           (merge-pathnames "seven-march.wav" *out*))
#P"/home/you/quicklisp/local-projects/joel/out/seven-march.wav"
74.78571

* (ql:quickload "joel/tests")
To load "joel/tests":
  Load 1 ASDF system:
    joel/tests
; Loading "joel/tests"
[package joel/tests]...
("joel/tests")

* (asdf:test-system "joel")

Running test suite JOEL
 Running test suite WAV
  Running test HEADER ...
  Running test ROUND-TRIP ....
  Running test CLIPPING ..
  Running test CLICKS ..
 Running test suite WAV
 Running test suite NOTES
  Running test KEYS ....
  Running test ENVELOPES .....
  Running test PANNING ...
  Running test RENDERING ...
 Running test suite NOTES
 Running test suite INSTRUMENTS
  Running test STRINGS-IN-TUNE .
  Running test STRINGS-OUT-OF-TUNE .
  Running test INSTRUMENTS-DIE-AWAY .....
  Running test ROOM ..
 Running test suite INSTRUMENTS
 Running test suite RHYTHM
  Running test EUCLID .....
  Running test ROTATE-AND-SWING ...
 Running test suite RHYTHM
 Running test suite CHANCE
  Running test SEEDS ...
  Running test FAIRNESS ..
  Running test SCALES .....
  Running test NOISE-BY-SEED .
 Running test suite CHANCE
 Running test suite HABITS
  Running test HABITS-ONLY .
  Running test MEMORY-QUOTES ..
  Running test MIXED ...
  Running test DEGREES .
 Running test suite HABITS
 Running test suite VOICES
  Running test RULES .....
  Running test A-THOUSAND-PIECES ...
 Running test suite VOICES
 Running test suite GROWTH
  Running test FERNS ...
  Running test AUTOMATA ..
  Running test MEETINGS ......
 Running test suite GROWTH
 Running test suite SHEFFIELD
  Running test COMBINING .........
  Running test PIECES-ARE-LISTS .....
  Running test TENSION ...
  Running test REMEMBERING ....
 Running test suite SHEFFIELD
 Did 101 checks.
    Pass: 101 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

<picture>![A spectrogram of seed 7: a minute of vertical streaks, the drums and the plucked notes, over a band of steady chords at the bottom; denser and reaching higher in the middle, around thirty seconds, with short horizontal dashes high up, the bells; thinning out towards the end, which is one long chord, fading.](/static/img/3-09-02-seven.png)</picture>

Seed 7 makes 423 notes, over 102 beats, in a minute and four seconds; rendering it takes a few seconds.  Play `out/seven.wav`: it starts quietly, with a tune from the habits of the two old tunes over the A section's chords; grows into the B section, with the fern's tune, the drums from rule 30, and bells at the top; and comes back, more quietly, to the A section's tune and chords, ending on the first chord.  `seven-night.wav` is the same material in A minor, slower, on bells, building later; `seven-march.wav` is in C major, quicker, and says its first section twice.  Each is different, and each is recognizably seed 7.

#### Stage 10: Joel's Songs

Notes aren't the only sounds that music can use, and a game needs the rest: weather, footsteps, doors.  They're all noise, shaped.  A *filter* keeps some frequencies and quietens the rest; Hal Chamberlin's *state-variable filter*, from 1985, does it in three lines, and gives the low, the middle and the high parts at once, around a frequency that can change as it goes.

* **Rain** is a hiss, and many drops, each a click of noise ringing at its own pitch.
* **Wind** is noise through a sharp filter whose pitch wanders slowly, getting louder and quieter as it does.
* **Footsteps** are a heel and a toe, each a burst of noise ringing at the floor's pitches: low and soft for wood, high and sharp for stone.
* **A door that needs oil** sticks and slips, a click each time, the clicks coming faster and slower, each ringing at the door's own pitches, and ends with the latch.

Joel Johnston, in *Variable Star*, means to be a composer, and a composer sets words.  A voice is a buzz, with every harmonic, shaped by the mouth, which rings at a few frequencies, its *formants*, whatever note is sung: the formants are what make an *ah* an *ah*.  Three filters, tuned to a vowel's formants, turn a buzz into a vowel.

Setting a sentence means giving each syllable a note.  Joel guesses the syllables, one for each group of vowels, and gives each word its own tune, from a hash of its letters: the FNV-1a hash, which, unlike `sxhash`, is the same in every Lisp.  So the same word is always sung to the same tune, wherever it comes, as the same word in a song tends to be.  A question climbs over its last word.  A worried sentence is sung in the minor mode, higher, quicker, with smaller steps, and a gap after each word, as people talk when they're worried.

##### In the File

Add `(:file "songs")` after `(:file "sheffield")`, in both systems, and the new exports:

```lisp
   ;; Joel's songs
   #:filter
   #:rain
   #:wind
   #:footsteps
   #:creak
   #:*vowels*
   #:sing
   #:word-hash
   #:syllables
   #:words
   #:word-tune
   #:set-words))
```

Create `src/songs.lisp`:

```lisp
;;;; src/songs.lisp

(in-package #:joel)

;;; A filter for shaping noise

(defun filter (samples cutoff &key (damping 1/2) (output :band))
  "Return SAMPLES through a state-variable filter, as Chamberlin described it: CUTOFF, in hertz, is either a number or a function of the time in seconds, and DAMPING, from near 0 to 2, how sharp the filter is, the smaller the sharper.  OUTPUT is :low, :band or :high, for what's below, around or above the cutoff."
  (let ((out (make-array (length samples) :element-type 'double-float))
        (low 0d0)
        (band 0d0)
        (damping (float damping 1d0)))
    (dotimes (i (length samples) out)
      (let* ((frequency (if (functionp cutoff) (funcall cutoff (/ i *sample-rate* 1d0)) cutoff))
             (f (* 2 (sin (/ (* pi (min frequency (/ *sample-rate* 6))) *sample-rate*))))
             (high (- (aref samples i) low (* damping band))))
        (incf band (* f high))
        (incf low (* f band))
        (setf (aref out i) (ecase output (:low low) (:band band) (:high high)))))))

(defun noise-samples (seconds)
  "Return SECONDS of noise."
  (let ((samples (make-samples seconds)))
    (dotimes (i (length samples) samples)
      (setf (aref samples i) (noise)))))

(defun fade-ends (samples seconds)
  "Fade SAMPLES in and out over SECONDS at each end, so that they don't click, and return them."
  (let ((count (min (floor (length samples) 2) (round (* seconds *sample-rate*)))))
    (dotimes (i count samples)
      (let ((gain (/ i count 1d0)))
        (setf (aref samples i) (* gain (aref samples i))
              (aref samples (- (length samples) 1 i)) (* gain (aref samples (- (length samples) 1 i))))))))

(defun slow-wander (seconds low high &key (changes 1))
  "Return a function of time that wanders smoothly between LOW and HIGH for SECONDS, changing direction about CHANGES times a second."
  (let* ((points (loop repeat (+ 2 (ceiling (* seconds changes)))
                       collect (+ low (* (chance) (- high low))))))
    (lambda (time)
      (multiple-value-bind (index fraction) (floor (* time changes))
        (let ((a (nth (min index (1- (length points))) points))
              (b (nth (min (1+ index) (1- (length points))) points))
              ;; A smooth step between the two, rather than a straight line.
              (smooth (* fraction fraction (- 3 (* 2 fraction)))))
          (+ a (* smooth (- b a))))))))

;;; Noises that aren't notes

(defun rain (frequency seconds velocity &key (drops 60))
  "Play SECONDS of rain: a hiss, and DROPS drops a second, each a click of noise ringing at its own pitch, high or low.  FREQUENCY is ignored."
  (declare (ignore frequency))
  (let ((samples (filter (noise-samples seconds) 4000 :output :high)))
    (dotimes (i (length samples))
      (setf (aref samples i) (* 0.05d0 (aref samples i))))
    (loop repeat (round (* drops seconds))
          for start = (chance-below (length samples))
          for drop = (filter (let ((click (make-samples 1/50)))
                               (dotimes (i 40 click) (setf (aref click i) (noise))))
                             (+ 1500 (* 5000 (chance))) :damping 1/20)
          for gain = (* 0.3d0 (chance))
          do (loop for j from 0 below (length drop)
                   for k from start below (length samples)
                   do (incf (aref samples k) (* gain (aref drop j)))))
    (dotimes (i (length samples) (fade-ends samples 1/2))
      (setf (aref samples i) (* velocity (aref samples i))))))

(defun wind (frequency seconds velocity)
  "Play SECONDS of wind: noise through a sharp filter whose pitch wanders, and getting louder and quieter as it does.  FREQUENCY is the middle of where it wanders."
  (let* ((pitch (slow-wander seconds (* frequency 1/2) (* frequency 2) :changes 1/2))
         (gust (slow-wander seconds 1/5 1 :changes 1/3))
         (samples (filter (noise-samples seconds) pitch :damping 1/8)))
    (dotimes (i (length samples) (fade-ends samples 1))
      (setf (aref samples i)
            (* velocity 1/2 (funcall gust (/ i *sample-rate* 1d0)) (aref samples i))))))

(defparameter *floors*
  '((:wood 160 800 1/2 25) (:stone 1100 3200 1/4 60))
  "For each kind of floor: the pitches that ring when it's stepped on, how sharply, and how quickly the sound dies, in how many times a second it halves.")

(defun footstep (floor velocity)
  "Return one step on FLOOR, :wood or :stone: a heel and then a toe, each a burst of noise ringing at the floor's pitches."
  (destructuring-bind (low high damping decay) (rest (assoc floor *floors*))
    (let ((step (make-samples 1/4)))
      (dolist (part '((0 . 1) (7/100 . 1/2)))
        (let* ((burst (let ((samples (make-samples 1/8)))
                        (dotimes (i (length samples) samples)
                          (setf (aref samples i)
                                (* (noise) (expt 2d0 (- (* decay (/ i *sample-rate*)))))))))
               (rung (filter burst low :damping damping))
               (bright (filter burst high :damping damping))
               (start (round (* (car part) *sample-rate*))))
          (loop for i from 0 below (length burst)
                for j from start below (length step)
                do (incf (aref step j) (* velocity (cdr part) (+ (aref rung i) (* 1/2 (aref bright i))))))))
      step)))

(defun footsteps (floor seconds velocity &key (pace 2))
  "Play SECONDS of someone walking on FLOOR, PACE steps a second, not quite evenly."
  (let ((samples (make-samples (+ seconds 1/4))))
    (loop for time from 0 by (/ 1 pace)
          while (< time seconds)
          for step = (footstep floor (* velocity (+ 7/10 (* 3/10 (chance)))))
          for start = (round (* (+ time (* 1/30 (chance))) *sample-rate*))
          do (loop for i from 0 below (length step)
                   for j from start below (length samples)
                   do (incf (aref samples j) (aref step i))))
    samples))

(defun creak (frequency seconds velocity)
  "Play SECONDS of a door that needs oil: it sticks and slips, a click each time, the clicks coming faster and slower, about FREQUENCY of them a second, each ringing at the door's own pitches.  It ends with the latch."
  (let* ((samples (make-samples (+ seconds 1/5)))
         (rate (slow-wander seconds (* frequency 1/2) (* frequency 3/2) :changes 3))
         (clicks (make-samples (+ seconds 1/5))))
    (loop with time = 0d0
          while (< time seconds)
          do (let ((index (round (* time *sample-rate*))))
               (setf (aref clicks index) (- 1 (* 1/2 (chance))))
               (incf time (/ 1 (funcall rate time)))))
    ;; The latch.
    (setf (aref clicks (round (* seconds *sample-rate*))) 3d0)
    (let ((wood (filter clicks 620 :damping 1/10))
          (panel (filter clicks 1500 :damping 1/6)))
      (dotimes (i (length samples) (fade-ends samples 1/100))
        (setf (aref samples i) (* velocity 1/4 (+ (aref wood i) (aref panel i))))))))

(setf (instrument :rain) 'rain
      (instrument :wind) 'wind
      (instrument :wood) (lambda (frequency seconds velocity)
                           (declare (ignore frequency))
                           (footsteps :wood seconds velocity))
      (instrument :stone) (lambda (frequency seconds velocity)
                            (declare (ignore frequency))
                            (footsteps :stone seconds velocity))
      (instrument :door) 'creak)

;;; A voice

(defparameter *vowels*
  '((:ah 730 1090 2440) (:eh 530 1840 2480) (:ee 270 2290 3010)
    (:oh 570 840 2410) (:oo 300 870 2240))
  "Each vowel's formants: the pitches at which the mouth rings, in hertz, whatever note is sung.")

(defun sing (vowel frequency seconds velocity)
  "Sing VOWEL at FREQUENCY for SECONDS: a buzz with every harmonic that can be heard, with a little vibrato, through three filters tuned to the vowel's formants."
  (let* ((formants (rest (assoc vowel *vowels*)))
         (buzz (make-samples (+ seconds 1/5)))
         (phase 0d0))
    (dotimes (i (length buzz))
      (let* ((time (/ i *sample-rate* 1d0))
             (pitch (* frequency (+ 1 (* 0.006d0 (min 1 time) (sin (* 2 pi 5.5d0 time)))))))
        (incf phase (/ pitch *sample-rate*))
        ;; A sawtooth, made of the harmonics below half the sample rate.
        (setf (aref buzz i)
              (loop for harmonic from 1 below (floor (/ *sample-rate* 2) pitch)
                    repeat 40
                    sum (/ (sin (* 2 pi harmonic phase)) harmonic)))))
    (let ((voice (make-samples (+ seconds 1/5))))
      (loop for formant in formants
            for gain in '(1 1/2 1/4)
            do (let ((rung (filter buzz formant :damping 1/5)))
                 (dotimes (i (length voice))
                   (incf (aref voice i) (* gain 0.15d0 (aref rung i))))))
      (apply-envelope voice seconds :attack 1/20 :decay 1/10 :sustain 4/5 :release 1/10)
      (dotimes (i (length voice) voice)
        (setf (aref voice i) (* velocity (aref voice i)))))))

(dolist (vowel (mapcar #'first *vowels*))
  (let ((vowel vowel))
    (setf (instrument vowel) (lambda (frequency seconds velocity)
                               (sing vowel frequency seconds velocity)))))

;;; Words, set to music

(defun word-hash (word)
  "Return a number made from WORD's letters, the same in every Lisp, by the FNV-1a method: for each letter, mix in its code and multiply by a large prime, keeping thirty-two bits."
  (let ((hash 2166136261))
    (loop for char across (string-downcase word)
          do (setf hash (ldb (byte 32 0) (* (logxor hash (char-code char)) 16777619))))
    hash))

(defun syllables (word)
  "Return the vowels of each syllable of WORD, guessing a syllable for each group of vowels in it, and at least one."
  (let ((groups '())
        (in-group nil))
    (loop for char across (string-downcase word)
          for vowelp = (find char "aeiouy")
          do (when (and vowelp (not in-group))
               (push (ecase char (#\a :ah) (#\e :eh) (#\i :ee) (#\o :oh) ((#\u #\y) :oo)) groups))
             (setf in-group vowelp))
    ;; A final e is usually silent.
    (when (and (> (length groups) 1)
               (char-equal #\e (char word (1- (length word))))
               (not (find (char word (max 0 (- (length word) 2))) "aeiouy")))
      (pop groups))
    (or (nreverse groups) (list :eh))))

(defun words (sentence)
  "Return the words in SENTENCE, without punctuation."
  (remove "" (uiop:split-string (remove-if-not (lambda (char) (or (alpha-char-p char) (char= char #\Space)
                                                                 (char= char #\')))
                                               sentence))
          :test #'string=))

(defun word-tune (word &key (mood :calm))
  "Return the steps of the scale that WORD is sung to, one for each syllable, made from WORD alone, so that it's always the same.  A worried word keeps its steps smaller."
  (let ((hash (word-hash word))
        (range (if (eq mood :worried) 3 7)))
    (loop for syllable in (syllables word)
          for i from 0
          collect (- (mod (ldb (byte 5 (* 5 i)) hash) range) (floor range 3)))))

(defun set-words (sentence &key (tonic 60) (mode :major) (mood :calm) (start 0))
  "Return a score of SENTENCE sung: each word to its own tune, each syllable to its own vowel.  A question goes up at the end.  A worried sentence is sung in the minor mode, higher, quicker, with a gap after each word."
  (let* ((mode (if (eq mood :worried) :minor mode))
         (tonic (if (eq mood :worried) (+ tonic 3) tonic))
         (length (if (eq mood :worried) 3/8 1/2))
         (question (find #\? sentence))
         (time start)
         (previous 0)
         (notes '()))
    (loop for (word . more) on (words sentence)
          do (let ((tune (word-tune word :mood mood))
                   (vowels (syllables word)))
               (loop for degree in tune
                     for vowel in vowels
                     for (nil . later) on tune
                     for last = (and (null more) (null later))
                     for held = (if last (* 2 length) length)
                     for step = (if (and question (null more))
                                    ;; A question climbs over its last word, from
                                    ;; wherever the one before it left off.
                                    (+ previous (* 2 (- (length tune) (length later))))
                                    degree)
                     do (push (note time held (degree-key step tonic mode)
                                    :instrument vowel :velocity 7/10)
                              notes)
                        (incf time held))
               (setf previous (if (and question (null more))
                                  previous
                                  (first (last tune))))
               (when (eq mood :worried)
                 (incf time 1/8))))
    (nreverse notes)))
```

Create `tests/songs.lisp`, and add it to the tests' system:

```lisp
;;;; tests/songs.lisp

(in-package #:joel/tests)

(def-suite songs :in joel
  :description "Noises, and words set to music.")

(in-suite songs)

(defun crossings-per-second (samples)
  "Return how often SAMPLES cross zero in a second: a rough measure of how high they sound."
  (/ (loop for (a b) on (coerce samples 'list)
           while b
           count (and (< a 0) (>= b 0)))
     (duration samples)))

(test floors
  "A step on stone sounds higher than a step on wood."
  (with-seed (1)
    (is (> (crossings-per-second (footsteps :stone 2 1))
           (* 3/2 (crossings-per-second (footsteps :wood 2 1)))))))

(test vowels
  "An ah rings near 730 hertz more than an ee does."
  (flet ((ring (vowel) (joel::loudness-at (sing vowel 220d0 1/2 1) 730 2205 22050)))
    (is (> (ring :ah) (* 2 (ring :ee))))))

(test words
  "Words are split into syllables, and hashed the same way everywhere."
  (is (= #xE40C292C (word-hash "a")))
  (is (= (word-hash "Door") (word-hash "door")))
  (is (equal '(("ship" 1) ("there" 1) ("Sheffield" 2) ("composer" 3))
             (mapcar (lambda (word) (list word (length (syllables word))))
                     '("ship" "there" "Sheffield" "composer"))))
  (is (equal '("Is" "the" "ship" "still" "there") (words "Is the ship still there?"))))

(test same-words-same-tune
  "The same word is sung to the same tune wherever it comes."
  (flet ((tune-of (sentence word)
           (let* ((notes (set-words sentence))
                  (index (loop for w in (words sentence)
                               until (string-equal w word)
                               sum (length (syllables w)))))
             (mapcar #'note-key (subseq notes index (+ index (length (syllables word))))))))
    (is (equal (tune-of "Open the door" "door")
               (tune-of "The door is closed" "door")))))

(test questions-and-worry
  "A question ends higher than it was, and a worried sentence is sung quicker, in the minor mode."
  (let ((asked (set-words "Is the ship still there?"))
        (worried (set-words "The ship is still there" :mood :worried)))
    (is (> (note-key (first (last asked))) (note-key (first (last asked 2)))))
    (is (every (lambda (note) (in-scale-p (note-key note) 63 :minor)) worried))
    (is (< (score-length worried) (* 1.5 (score-length (set-words "The ship is still there")))))))
```

##### In the REPL

```lisp
(ql:quickload "joel")

(in-package :joel)

(defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))

(defun save-noise (score name)
  (with-seed (1)
    (save-sound (normalize (reverberate (render score :tempo 60 :tail 1) :wet 1/5))
                (merge-pathnames (format nil "~a.wav" name) *out*))))

(save-noise (list (note 0 8 0 :instrument :rain)) "rain")

(save-noise (list (note 0 8 (name-key "C4") :instrument :wind)) "wind")

(save-noise (list (note 0 3 0 :instrument :wood) (note 3 3 0 :instrument :stone)) "footsteps")

(save-noise (list (note 0 2 (name-key "C2") :instrument :door)) "door")

(save-noise (list (note 0 8 0 :instrument :rain :velocity 1/2)
                  (note 0 8 (name-key "G3") :instrument :wind :velocity 1/3)
                  (note 1 3 0 :instrument :wood)
                  (note 4 2 (name-key "C2") :instrument :door :pan 1/2)
                  (note 6 2 0 :instrument :stone :pan -1/2))
            "someone-comes-in")

(words "Is the ship still there?")

(mapcar #'syllables (words "Joel Johnston wants to be a composer"))

(word-hash "door")

(word-tune "door")

(set-words "Open the door")

(set-words "The door is closed")

(set-words "Is the door closed?")

(set-words "Is the door closed?" :mood :worried)

(defun save-song (score name)
  (save-sound (normalize (reverberate (render score :tempo 90)))
              (merge-pathnames (format nil "~a.wav" name) *out*)))

(save-song (append (set-words "The door is closed")
                   (set-words "Is the door closed?" :start 4)
                   (set-words "Is the door closed?" :mood :worried :start 8))
           "door-songs")

(ql:quickload "joel/tests")

(asdf:test-system "joel")
```

##### What You Should See

```
* (ql:quickload "joel")
To load "joel":
  Load 1 ASDF system:
    joel
; Loading "joel"
[package joel]...........
("joel")

* (in-package :joel)
#<PACKAGE "JOEL">

* (defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))
*OUT*

* (defun save-noise (score name)
    (with-seed (1)
      (save-sound (normalize (reverberate (render score :tempo 60 :tail 1) :wet 1/5))
                  (merge-pathnames (format nil "~a.wav" name) *out*))))
SAVE-NOISE

* (save-noise (list (note 0 8 0 :instrument :rain)) "rain")
#P"/home/you/quicklisp/local-projects/joel/out/rain.wav"

* (save-noise (list (note 0 8 (name-key "C4") :instrument :wind)) "wind")
#P"/home/you/quicklisp/local-projects/joel/out/wind.wav"

* (save-noise (list (note 0 3 0 :instrument :wood) (note 3 3 0 :instrument :stone)) "footsteps")
#P"/home/you/quicklisp/local-projects/joel/out/footsteps.wav"

* (save-noise (list (note 0 2 (name-key "C2") :instrument :door)) "door")
#P"/home/you/quicklisp/local-projects/joel/out/door.wav"

* (save-noise (list (note 0 8 0 :instrument :rain :velocity 1/2)
                    (note 0 8 (name-key "G3") :instrument :wind :velocity 1/3)
                    (note 1 3 0 :instrument :wood)
                    (note 4 2 (name-key "C2") :instrument :door :pan 1/2)
                    (note 6 2 0 :instrument :stone :pan -1/2))
              "someone-comes-in")
#P"/home/you/quicklisp/local-projects/joel/out/someone-comes-in.wav"

* (words "Is the ship still there?")
("Is" "the" "ship" "still" "there")

* (mapcar #'syllables (words "Joel Johnston wants to be a composer"))
((:OH) (:OH :OH) (:AH) (:OH) (:EH) (:AH) (:OH :OH :EH))

* (word-hash "door")
569751337

* (word-tune "door")
(0)

* (set-words "Open the door")
((0 1/2 60 7/10 :OH 0) (1/2 1/2 67 7/10 :EH 0) (1 1/2 57 7/10 :EH 0)
 (3/2 1 60 7/10 :OH 0))

* (set-words "The door is closed")
((0 1/2 57 7/10 :EH 0) (1/2 1/2 60 7/10 :OH 0) (1 1/2 57 7/10 :EE 0)
 (3/2 1/2 65 7/10 :OH 0) (2 1 67 7/10 :EH 0))

* (set-words "Is the door closed?")
((0 1/2 57 7/10 :EE 0) (1/2 1/2 57 7/10 :EH 0) (1 1/2 60 7/10 :OH 0)
 (3/2 1/2 64 7/10 :OH 0) (2 1 67 7/10 :EH 0))

* (set-words "Is the door closed?" :mood :worried)
((0 3/8 61 7/10 :EE 0) (1/2 3/8 63 7/10 :EH 0) (1 3/8 61 7/10 :OH 0)
 (3/2 3/8 65 7/10 :OH 0) (15/8 3/4 68 7/10 :EH 0))

* (defun save-song (score name)
    (save-sound (normalize (reverberate (render score :tempo 90)))
                (merge-pathnames (format nil "~a.wav" name) *out*)))
SAVE-SONG

* (save-song (append (set-words "The door is closed")
                     (set-words "Is the door closed?" :start 4)
                     (set-words "Is the door closed?" :mood :worried :start 8))
             "door-songs")
#P"/home/you/quicklisp/local-projects/joel/out/door-songs.wav"

* (ql:quickload "joel/tests")
To load "joel/tests":
  Load 1 ASDF system:
    joel/tests
; Loading "joel/tests"
[package joel/tests]....
("joel/tests")

* (asdf:test-system "joel")

Running test suite JOEL
 Running test suite WAV
  Running test HEADER ...
  Running test ROUND-TRIP ....
  Running test CLIPPING ..
  Running test CLICKS ..
 Running test suite WAV
 Running test suite NOTES
  Running test KEYS ....
  Running test ENVELOPES .....
  Running test PANNING ...
  Running test RENDERING ...
 Running test suite NOTES
 Running test suite INSTRUMENTS
  Running test STRINGS-IN-TUNE .
  Running test STRINGS-OUT-OF-TUNE .
  Running test INSTRUMENTS-DIE-AWAY .....
  Running test ROOM ..
 Running test suite INSTRUMENTS
 Running test suite RHYTHM
  Running test EUCLID .....
  Running test ROTATE-AND-SWING ...
 Running test suite RHYTHM
 Running test suite CHANCE
  Running test SEEDS ...
  Running test FAIRNESS ..
  Running test SCALES .....
  Running test NOISE-BY-SEED .
 Running test suite CHANCE
 Running test suite HABITS
  Running test HABITS-ONLY .
  Running test MEMORY-QUOTES ..
  Running test MIXED ...
  Running test DEGREES .
 Running test suite HABITS
 Running test suite VOICES
  Running test RULES .....
  Running test A-THOUSAND-PIECES ...
 Running test suite VOICES
 Running test suite GROWTH
  Running test FERNS ...
  Running test AUTOMATA ..
  Running test MEETINGS ......
 Running test suite GROWTH
 Running test suite SHEFFIELD
  Running test COMBINING .........
  Running test PIECES-ARE-LISTS .....
  Running test TENSION ...
  Running test REMEMBERING ....
 Running test suite SHEFFIELD
 Running test suite SONGS
  Running test FLOORS .
  Running test VOWELS .
  Running test WORDS ....
  Running test SAME-WORDS-SAME-TUNE .
  Running test QUESTIONS-AND-WORRY ...
 Running test suite SONGS
 Did 111 checks.
    Pass: 111 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

Listen to `out/someone-comes-in.wav`: rain and wind, someone walking across a wooden floor, a door creaking open, and two steps on stone.  Then `out/door-songs.wav`: *door* is sung to the same note each time, and the question climbs from it; the worried question, a minor third higher, hurries.

The syllables are guesses: *Joel* is one, and *closed* two, as the letters suggest and the words aren't.  Try it on people: sing them something without telling them what it says, and ask whether it was a question, and whether the singer was worried.  Most people hear both, without a single word.

#### Stage 11: Out Loud

Writing a piece to a file, and playing the file, works for an album; it doesn't work for a game, which has to start the music now, and keep it going for as long as the player does.  That means playing as you go: a few thousandths of a second at a time, always a little ahead of what's being heard, and for ever.

Two threads share the work, as in Chapter 2.9.  The thread that *thinks* composes and renders a bar at a time, into a ring of samples twelve seconds long; each bar is put in a room of its own, and added into the ring where it starts, with everything still ringing from the bars before it, since a room is the same whether sounds go into it together or one at a time.  The thread that *plays* takes samples from the ring as the sound card asks for them, and that thread can't wait for anything, or you hear a gap: it takes what's ready, and plays silence for what isn't, and counts it.  *How far ahead* is the balance: the thinking thread has to stay further ahead than the longest it ever takes to think of a bar, garbage collection included, but the further ahead it is, the longer the music takes to do what it's told.

Playing for ever means never keeping what's been played: the ring stays the same size, and the piece moves on through *rounds* of its form, each with a seed of its own, so that no round repeats another, and only the current round's sections are kept.

**Harmony** plays it.  A Harmony *source* is a class with a `mix` method, which Harmony's mixing thread calls whenever it wants more; Joel's writes the player's frames into Harmony's buffer, as single floats, with nibbles.  The rest, finding the sound card and keeping it fed, Harmony does.

A MIDI keyboard sends a few octets each time a key goes down or up, as in Chapter 1.25: a *status* octet, with its top bit set, saying what happened and on which of sixteen channels, and then the key, and how hard.  When the status doesn't change, it can be left out, and clock ticks can turn up between any two octets, so the reader keeps a little state.  On Linux, a keyboard is a file, under `/dev/snd/`, that you can read an octet at a time; on macOS and Windows, you ask the system's own MIDI library, CoreMIDI or WinMM, through CFFI.  And the machine *answers*: it plays the key it was given, and a few notes that follow it, as the piece's tunes would, at the next step of the music.

##### In the File

Add `"bordeaux-threads"` to `joel`'s `:depends-on`, and `(:file "player")` after `(:file "songs")` in both systems, and define the system that plays out loud:

```lisp
(asdf:defsystem "joel"
  :description "A machine that makes music: instruments, rules and chance."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("cl-isaac" "bordeaux-threads")
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "wav")
                             (:file "notes")
                             (:file "instruments")
                             (:file "rhythm")
                             (:file "chance")
                             (:file "habits")
                             (:file "voices")
                             (:file "growth")
                             (:file "sheffield")
                             (:file "songs")
                             (:file "player"))))
  :in-order-to ((test-op (test-op "joel/tests"))))

(asdf:defsystem "joel/live"
  :description "Joel, out loud, and listening to a keyboard."
  :depends-on ("joel" "harmony" "nibbles" "cffi" "bordeaux-threads")
  :components ((:module "src"
                :components ((:file "live")))))
```

Add the new exports:

```lisp
   ;; Out loud
   #:*ring-seconds*
   #:*lookahead*
   #:*live-gain*
   #:player
   #:make-player
   #:player-piece
   #:player-tension
   #:player-bars
   #:player-gaps
   #:player-read
   #:player-written
   #:think
   #:take-frames
   #:start-thinking
   #:stop-thinking
   #:play-offline
   #:make-midi-reader
   #:midi-devices
   #:read-midi-device
   #:cue
   #:answer))
```

Create `src/player.lisp`:

```lisp
;;;; src/player.lisp
;;;;
;;;; Playing as you go: a thread that thinks a bar ahead, and a ring of
;;;; samples that the thread that plays takes from.

(in-package #:joel)

(defparameter *ring-seconds* 12
  "How many seconds of the future the ring holds: enough for a bar, and everything still ringing from the bars before it.")

(defparameter *lookahead* 1
  "How many seconds ahead of what's playing the player thinks.  Less, and a pause in the thinking thread is heard as a gap; more, and the music takes longer to do what it's told.")

(defparameter *live-gain* 3/5
  "How much to turn the player's sound down.  It can't be turned down to fit afterwards, as PERFORM does, since it never ends.")

(defclass player ()
  ((piece :initarg :piece :reader player-piece
          :documentation "The piece being played.")
   (tension :initarg :tension :accessor player-tension
            :documentation "How tense things should be, from 0 to 1, from the next bar on.")
   (round :initform 0 :accessor player-round
          :documentation "How many times the piece's form has been played through.")
   (section :initform 0 :accessor player-section
            :documentation "Which section of the form is playing.")
   (bar :initform 0 :accessor player-bar
        :documentation "Which bar of the section is playing.")
   (materials :initform '() :accessor player-materials
              :documentation "This round's sections, as (LETTER . MATERIAL), made when they're first needed.")
   (left :reader player-left)
   (right :reader player-right)
   (read :initform 0 :accessor player-read
         :documentation "How many frames have been taken to be heard.")
   (written :initform 0 :accessor player-written
            :documentation "How many frames have been thought of: the start of the next bar.")
   (bars :initform 0 :accessor player-bars
         :documentation "How many bars have been thought of.")
   (gaps :initform 0 :accessor player-gaps
         :documentation "How many frames were wanted before they'd been thought of, and so played as silence.")
   (generator :accessor player-generator
              :documentation "Where the player's chance comes from, so that it plays the same every time.")
   (lock :initform (bt2:make-lock :name "Joel's player") :reader player-lock)
   (thinker :initform nil :accessor player-thinker)
   (running :initform nil :accessor player-running))
  (:documentation "A piece being played as it's composed, a bar at a time, for ever."))

(defmethod initialize-instance :after ((player player) &key)
  (let ((frames (* *ring-seconds* *sample-rate*)))
    (setf (slot-value player 'left) (make-array frames :element-type 'double-float :initial-element 0d0)
          (slot-value player 'right) (make-array frames :element-type 'double-float :initial-element 0d0)
          (player-generator player) (make-generator (setting (player-piece player) :seed)))))

(defun make-player (piece &key (tension 1/2))
  "Return a player for PIECE, starting at TENSION."
  (make-instance 'player :piece piece :tension tension))

;;; Thinking

(defun round-piece (piece round)
  "Return PIECE as it is in ROUND: the same, with a seed of its own, so that no round repeats another."
  (change piece :seed (+ (* 1000 (setting piece :seed)) round)))

(defun player-material (player letter)
  "Return the material of section LETTER in PLAYER's round, making it if it hasn't been made."
  (let ((form (setting (player-piece player) :form)))
    (or (cdr (assoc letter (player-materials player)))
        (let ((material (make-section (round-piece (player-piece player) (player-round player))
                                      letter (eq letter (first (last form))))))
          (push (cons letter material) (player-materials player))
          material))))

(defun bar-material (material bar)
  "Return the part of MATERIAL in BAR, as material one bar long."
  (list :chords (list (nth bar (getf material :chords)))
        :voicings (list (nth bar (getf material :voicings)))
        :tune (loop for (beat length degree) in (getf material :tune)
                    when (<= (* 4 bar) beat (+ (* 4 bar) 4 -1/100))
                      collect (list (- beat (* 4 bar)) length degree))
        :drums (getf material :drums)))

(defun next-bar-notes (player)
  "Return the notes of PLAYER's next bar, at the tension it's been asked for, and move on a bar."
  (let* ((piece (player-piece player))
         (form (setting piece :form))
         (letter (nth (player-section player) form))
         (tension (player-tension player))
         (notes (play-section (change piece :tension (list (cons 0 tension) (cons 1 tension)))
                              (bar-material (player-material player letter) (player-bar player))
                              0
                              (constantly 0))))
    (incf (player-bar player))
    (when (= (player-bar player) (setting piece :bars))
      (setf (player-bar player) 0)
      (incf (player-section player))
      (when (= (player-section player) (length form))
        (setf (player-section player) 0
              (player-materials player) '())
        (incf (player-round player))))
    notes))

(defun bar-frames (piece)
  "Return how many frames a bar of PIECE lasts."
  (round (* 4 60 *sample-rate*) (getf (style (setting piece :style)) :tempo)))

(defun add-to-ring (player sound at)
  "Add SOUND into PLAYER's ring, starting AT frames from the start of the performance, turned down by *LIVE-GAIN*."
  (let* ((left (player-left player))
         (right (player-right player))
         (size (length left))
         (gain (float *live-gain* 1d0)))
    (bt2:with-lock-held ((player-lock player))
      (loop for i from 0 below (min (length (sound-left sound)) (- size (- at (player-read player))))
            for j = (mod (+ at i) size)
            do (incf (aref left j) (* gain (aref (sound-left sound) i)))
               (incf (aref right j) (* gain (aref (sound-right sound) i)))))))

(defun think (player)
  "Think of bars until PLAYER is *LOOKAHEAD* seconds ahead of what's been heard.  Each bar is played in a room of its own, with all that's still ringing added in: a room is the same whether sounds go into it together or one at a time."
  (loop while (< (- (player-written player) (player-read player))
                 (* *lookahead* *sample-rate*))
        do (let* ((piece (player-piece player))
                  (sound (reverberate (let ((*generator* (player-generator player)))
                                        (render (next-bar-notes player)
                                                :tempo (getf (style (setting piece :style)) :tempo)
                                                :tail 4))
                                      :wet 1/4)))
             (add-to-ring player sound (player-written player))
             (incf (player-written player) (bar-frames piece))
             (incf (player-bars player)))))

;;; Playing

(defun take-frames (player left right &key (count (length left)))
  "Fill LEFT and RIGHT, two vectors of single floats, with the next COUNT frames of PLAYER, softly limited so that they're never too loud, and return how many of them had been thought of.  The rest are silence.  It allocates nothing, since it's called in the thread that plays."
  (declare (type (simple-array single-float (*)) left right))
  (let* ((ring-left (player-left player))
         (ring-right (player-right player))
         (size (length ring-left))
         (ready (bt2:with-lock-held ((player-lock player))
                  (min count (- (player-written player) (player-read player)))))
         (read (player-read player)))
    (declare (type (simple-array double-float (*)) ring-left ring-right))
    (dotimes (i count)
      (if (< i ready)
          (let ((j (mod (+ read i) size)))
            (setf (aref left i) (coerce (tanh (aref ring-left j)) 'single-float)
                  (aref right i) (coerce (tanh (aref ring-right j)) 'single-float)
                  (aref ring-left j) 0d0
                  (aref ring-right j) 0d0))
          (setf (aref left i) 0f0
                (aref right i) 0f0)))
    (bt2:with-lock-held ((player-lock player))
      (incf (player-read player) ready)
      (incf (player-gaps player) (- count ready)))
    ready))

(defun start-thinking (player)
  "Start a thread that keeps PLAYER thinking ahead of what's heard, and return PLAYER."
  (setf (player-running player) t
        (player-thinker player)
        (bt2:make-thread (lambda ()
                           (loop while (player-running player)
                                 do (think player)
                                    (sleep 1/100)))
                         :name "Joel thinking"))
  player)

(defun stop-thinking (player)
  "Stop PLAYER's thinking thread, and return PLAYER."
  (setf (player-running player) nil)
  (when (player-thinker player)
    (bt2:join-thread (player-thinker player))
    (setf (player-thinker player) nil))
  player)

(defun play-offline (player seconds path &key (block 441))
  "Play SECONDS of PLAYER into a WAV file at PATH, thinking and taking BLOCK frames at a time, as the two threads would, but one after the other.  Return PATH."
  (let* ((frames (round (* seconds *sample-rate*)))
         (left (make-samples (/ frames *sample-rate*)))
         (right (make-samples (/ frames *sample-rate*)))
         (block-left (make-array block :element-type 'single-float))
         (block-right (make-array block :element-type 'single-float)))
    (loop for start from 0 below frames by block
          for count = (min block (- frames start))
          do (think player)
             (take-frames player block-left block-right :count count)
             (dotimes (i count)
               (setf (aref left (+ start i)) (float (aref block-left i) 1d0)
                     (aref right (+ start i)) (float (aref block-right i) 1d0))))
    (write-wav path left right)))

;;; Notes from a keyboard

(defun make-midi-reader (function)
  "Return a function of one octet, which reads MIDI a octet at a time, and calls FUNCTION with a list such as (:NOTE-ON CHANNEL KEY VELOCITY) or (:NOTE-OFF CHANNEL KEY VELOCITY) for each note that starts or stops.  It remembers the last status octet, since MIDI may leave it out when it doesn't change, and ignores anything but notes."
  (let ((status nil)
        (data '())
        (in-system-exclusive nil))
    (lambda (octet)
      (cond ((>= octet #xF8))           ; clock ticks and the like, even mid-message
            ((= octet #xF0) (setf in-system-exclusive t))
            ((= octet #xF7) (setf in-system-exclusive nil))
            (in-system-exclusive)
            ((>= octet #x80)
             (setf status (if (< octet #xF0) octet nil)
                   data '()))
            (status
             (push octet data)
             (let ((kind (ldb (byte 4 4) status))
                   (channel (ldb (byte 4 0) status)))
               (when (= (length data) (if (member kind '(#xC #xD)) 1 2))
                 (destructuring-bind (key &optional (velocity 0)) (reverse data)
                   (setf data '())
                   (case kind
                     (#x9 (funcall function (list (if (zerop velocity) :note-off :note-on)
                                                  channel key velocity)))
                     (#x8 (funcall function (list :note-off channel key velocity))))))))))))

(defun midi-devices ()
  "Return the paths of the raw MIDI devices that Linux has, one for each port of each MIDI interface or keyboard plugged in."
  (directory #p"/dev/snd/midi*"))

(defun read-midi-device (path function)
  "Read MIDI from the device or file at PATH, an octet at a time, calling FUNCTION with each note that starts or stops, until the end of the file.  Run it in a thread of its own."
  (let ((reader (make-midi-reader function)))
    (with-open-file (stream path :element-type '(unsigned-byte 8))
      (loop for octet = (read-byte stream nil)
            while octet
            do (funcall reader octet)))))

(defun cue (player sound &key (step 1/4))
  "Add SOUND to PLAYER at the next step, STEP beats long, after what's being heard: now, as nearly as the music allows.  Return the frame it starts at."
  (let* ((piece (player-piece player))
         (step-frames (round (* step (bar-frames piece)) 4))
         (at (* step-frames (ceiling (+ (player-read player) (round *sample-rate* 50)) step-frames))))
    (add-to-ring player sound at)
    at))

(defun answer (player key)
  "Answer KEY, played on a keyboard, with PLAYER: play the key, and then a few notes that follow it, as the piece's tunes would."
  (let* ((style (style (setting (player-piece player) :style)))
         (tonic (getf style :tonic))
         (mode (getf style :mode))
         (degree (loop for degree from -14 to 21
                       minimize (abs (- (degree-key degree tonic mode) key)) into distance
                       finally (return (loop for d from -14 to 21
                                             when (= distance (abs (- (degree-key d tonic mode) key)))
                                               return d))))
         (reply (follow-habits (mix-habits (list (cons *frere-jacques* 1) (cons *twinkle* 1)))
                               (list (mod degree 7)) 4))
         (octave (* 7 (floor degree 7)))
         (score (cons (note 0 1/2 key :instrument (getf style :melody))
                      (loop for d in (rest reply)
                            for i from 1
                            collect (note (/ i 2) 1/2 (degree-key (+ octave d) tonic mode)
                                          :instrument (getf style :bell) :velocity 1/2)))))
    (cue player (render score :tempo (getf style :tempo) :tail 3))))
```

Create `src/live.lisp`.  Only the Linux keyboard has been tried: TODO(verify) the WinMM and CoreMIDI code, which follows Microsoft's and Apple's documentation, with a keyboard on each.  CoreMIDI calls the read procedure on a thread of its own, so the Lisp has to accept callbacks from threads that it didn't start: TODO(verify) which of SBCL, Clozure CL and LispWorks do, on macOS.  `MIDIInputPortCreate` is deprecated since macOS 11, in favour of a version that takes MIDI 2.0's packets, but still works.

```lisp
;;;; src/live.lisp
;;;;
;;;; Out loud, through Harmony; and notes from a keyboard on macOS and
;;;; Windows, through the system's own MIDI library.

(defpackage #:joel/live
  (:use #:cl #:joel)
  (:local-nicknames (#:harmony #:org.shirakumo.fraf.harmony)
                    (#:mixed #:org.shirakumo.fraf.mixed))
  (:export
   #:start-music
   #:stop-music
   #:*music*
   #:open-keyboard
   #:close-keyboard))

(in-package #:joel/live)

;;; A Harmony source that takes its frames from a player

(defclass player-source (mixed:source)
  ((player :initarg :player :reader source-player)
   (left :reader source-left)
   (right :reader source-right))
  (:documentation "A source of sound for Harmony, which takes its frames from a player, a block at a time."))

(defmethod initialize-instance :after ((source player-source) &key)
  (let ((pack (mixed:pack source)))
    ;; Say what the frames will be: two channels of single floats, at our rate.
    (setf (mixed:samplerate pack) *sample-rate*
          (mixed:channels pack) 2
          (mixed:encoding pack) :float)
    (setf (slot-value source 'left) (make-array 4096 :element-type 'single-float)
          (slot-value source 'right) (make-array 4096 :element-type 'single-float))))

(defmethod harmony:make-source-for ((player player) &rest initargs)
  (apply #'make-instance 'player-source :player player initargs))

(defmethod mixed:start ((source player-source)))

(defmethod mixed:end ((source player-source)))

(defmethod mixed:frame-count ((source player-source))
  ;; It never ends.
  nil)

(defmethod mixed:mix ((source player-source))
  (let ((left (source-left source))
        (right (source-right source)))
    (mixed:with-buffer-tx (data start size (mixed:pack source) :direction :output)
      ;; Eight octets a frame: a single float for each ear.
      (let ((frames (min (floor size 8) (length left))))
        (when (plusp frames)
          (take-frames (source-player source) left right :count frames)
          (dotimes (i frames)
            (setf (nibbles:ieee-single-ref/le data (+ start (* 8 i))) (aref left i)
                  (nibbles:ieee-single-ref/le data (+ start (* 8 i) 4)) (aref right i)))
          (mixed:finish (* 8 frames)))))))

;;; Starting and stopping

(defvar *music* nil
  "The player that's playing out loud, if one is.")

(defvar *voice* nil
  "The Harmony voice that *MUSIC* is playing through.")

(defun start-music (piece &key (tension 1/2) (latency 1/20))
  "Play PIECE out loud, for ever, starting at TENSION, with Harmony's buffers LATENCY seconds long, and return its player.  Harmony finds the system's sound output for itself."
  (when *music* (stop-music))
  (harmony:maybe-start-simple-server :latency latency :samplerate *sample-rate*)
  (let ((player (make-player piece :tension tension)))
    (think player)
    (start-thinking player)
    (setf *voice* (harmony:play (harmony:create player :mixer :music) :mixer :music))
    (setf *music* player)))

(defun stop-music ()
  "Stop the music that's playing."
  (when *music*
    (harmony:stop *voice*)
    (stop-thinking *music*)
    (setf *music* nil
          *voice* nil)))

;;; Notes from a keyboard on Windows, through WinMM

#+windows
(progn
  (cffi:define-foreign-library winmm (t "winmm.dll"))
  (cffi:use-foreign-library winmm)

  (defvar *keyboard-function* nil
    "The function that notes from the keyboard are given to.")

  (cffi:defcallback midi-in-proc :void ((handle :pointer) (message :uint) (instance :pointer)
                                        (parameter-1 :pointer) (parameter-2 :pointer))
    (declare (ignore handle instance parameter-2))
    ;; MIM_DATA: a short message, packed into the first parameter, the status octet lowest.
    (when (and (= message #x3C3) *keyboard-function*)
      (let ((packed (cffi:pointer-address parameter-1))
            (reader (make-midi-reader *keyboard-function*)))
        (dolist (octet (list (ldb (byte 8 0) packed) (ldb (byte 8 8) packed) (ldb (byte 8 16) packed)))
          (funcall reader octet)))))

  (defun open-keyboard (function &key (device 0))
    "Open the MIDI input DEVICE, numbered from 0, and call FUNCTION with each note that starts or stops on it.  Return a handle, for CLOSE-KEYBOARD."
    (setf *keyboard-function* function)
    (cffi:with-foreign-object (handle :pointer)
      ;; CALLBACK_FUNCTION is #x30000.
      (let ((result (cffi:foreign-funcall "midiInOpen" :pointer handle :uint device
                                          :pointer (cffi:callback midi-in-proc)
                                          :pointer (cffi:null-pointer) :uint #x30000 :uint)))
        (unless (zerop result)
          (error "midiInOpen failed with ~d." result))
        (let ((handle (cffi:mem-ref handle :pointer)))
          (cffi:foreign-funcall "midiInStart" :pointer handle :uint)
          handle))))

  (defun close-keyboard (handle)
    "Stop listening to the keyboard opened as HANDLE."
    (cffi:foreign-funcall "midiInStop" :pointer handle :uint)
    (cffi:foreign-funcall "midiInClose" :pointer handle :uint)
    (setf *keyboard-function* nil)))

;;; Notes from a keyboard on macOS, through CoreMIDI

#+darwin
(progn
  (cffi:define-foreign-library core-midi
    (t (:framework "CoreMIDI")))
  (cffi:define-foreign-library core-foundation
    (t (:framework "CoreFoundation")))
  (cffi:use-foreign-library core-foundation)
  (cffi:use-foreign-library core-midi)

  (defvar *keyboard-function* nil
    "The function that notes from the keyboard are given to.")

  (defvar *keyboard-reader* nil
    "The MIDI reader for the keyboard, which remembers its status octet from packet to packet.")

  (defun cf-string (string)
    "Return a new Core Foundation string of STRING."
    ;; kCFStringEncodingUTF8 is #x08000100.
    (cffi:foreign-funcall "CFStringCreateWithCString" :pointer (cffi:null-pointer)
                          :string string :uint32 #x08000100 :pointer))

  (cffi:defcallback midi-read-proc :void ((packets :pointer) (read-reference :pointer)
                                          (source-reference :pointer))
    (declare (ignore read-reference source-reference))
    ;; A MIDIPacketList: a count of packets, then the packets, each a
    ;; 64-bit time stamp, a 16-bit length, and that many octets.  The
    ;; packets are packed to four octets, so each starts at a multiple
    ;; of four on ARM, and right after the last one on Intel.
    (let ((packet (cffi:inc-pointer packets 4)))
      (dotimes (i (cffi:mem-ref packets :uint32))
        (let ((length (cffi:mem-ref packet :uint16 8)))
          (dotimes (j length)
            (funcall *keyboard-reader* (cffi:mem-ref packet :uint8 (+ 10 j))))
          (let ((next (+ (cffi:pointer-address packet) 10 length)))
            (setf packet (cffi:make-pointer #+arm64 (* 4 (ceiling next 4)) #-arm64 next)))))))

  (defun open-keyboard (function &key (device 0))
    "Listen to MIDI source DEVICE, numbered from 0, and call FUNCTION with each note that starts or stops on it.  Return the input port, for CLOSE-KEYBOARD."
    (setf *keyboard-function* function
          *keyboard-reader* (make-midi-reader function))
    (cffi:with-foreign-objects ((client :uint32) (port :uint32))
      (let ((name (cf-string "Joel")))
        (cffi:foreign-funcall "MIDIClientCreate" :pointer name :pointer (cffi:null-pointer)
                              :pointer (cffi:null-pointer) :pointer client :int32)
        (cffi:foreign-funcall "MIDIInputPortCreate" :uint32 (cffi:mem-ref client :uint32)
                              :pointer name :pointer (cffi:callback midi-read-proc)
                              :pointer (cffi:null-pointer) :pointer port :int32)
        (let ((source (cffi:foreign-funcall "MIDIGetSource" :unsigned-long device :uint32)))
          (when (zerop source)
            (error "There's no MIDI source ~d." device))
          (cffi:foreign-funcall "MIDIPortConnectSource" :uint32 (cffi:mem-ref port :uint32)
                                :uint32 source :pointer (cffi:null-pointer) :int32))
        (cffi:mem-ref port :uint32))))

  (defun close-keyboard (port)
    "Stop listening on PORT."
    (cffi:foreign-funcall "MIDIPortDispose" :uint32 port :int32)
    (setf *keyboard-function* nil)))

;;; Notes from a keyboard on Linux, through the raw MIDI device

#+linux
(progn
  (defun open-keyboard (function &key (device (first (midi-devices))))
    "Read the MIDI device at the path DEVICE in a thread of its own, calling FUNCTION with each note that starts or stops on it.  Return the thread, for CLOSE-KEYBOARD."
    (unless device
      (error "There's no MIDI device plugged in."))
    (bt2:make-thread (lambda () (read-midi-device device function))
                     :name "Joel listening"))

  (defun close-keyboard (thread)
    "Stop listening in THREAD."
    (bt2:destroy-thread thread)))
```

Create `tests/player.lisp`, and add it to the tests' system:

```lisp
;;;; tests/player.lisp

(in-package #:joel/tests)

(def-suite player :in joel
  :description "Playing as you go, and notes from a keyboard.")

(in-suite player)

(test midi-reader
  "Notes are read from MIDI, with or without a status octet for each, with clock ticks in the middle, and a note on with no velocity is a note off."
  (let ((events '()))
    (let ((reader (make-midi-reader (lambda (event) (push event events)))))
      (map nil reader '(#x90 60 100  64 90  #xF8  67 0  #x80 60 64  #xB0 7 100  #x91 72 #xFE 50)))
    (is (equal '((:note-on 0 60 100) (:note-on 0 64 90) (:note-off 0 67 0)
                 (:note-off 0 60 64) (:note-on 1 72 50))
               (reverse events)))))

(test playing-as-you-go
  "Playing as you go gives the same sound every time, with no gaps, and moves on through rounds of the piece without keeping the ones it's played."
  (let ((piece (piece :seed 2 :bars 3 :form '(a))))
    (flet ((play ()
             (let ((player (make-player piece)))
               (values (read-wav (play-offline player 20 (temporary-file "joel-live.wav")))
                       player))))
      (multiple-value-bind (sound player) (play)
        (is (equalp sound (play)))
        (is (= 0 (player-gaps player)))
        (is (< 1 (joel::player-round player)))
        (is (<= (length (joel::player-materials player)) 1))
        (is (< 0.05d0 (reduce #'max sound :key #'abs) 1d0))))))

(test cues
  "A cue lands on the next step after what's being heard."
  (let* ((player (make-player (piece :seed 2)))
         (step (round (* 60 44100) (* 4 100))))
    (think player)
    (let ((at (cue player (joel::make-sound 1/10))))
      (is (zerop (mod at step)))
      (is (< (player-read player) at (+ (player-read player) step 2205))))))
```

##### In the REPL

Think of a bar, and play a minute offline, as the two threads would, but one after the other; then play five minutes, and watch what's kept; read some MIDI; and answer a key:

```lisp
(ql:quickload "joel")

(in-package :joel)

(defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))

(defparameter *player* (make-player (piece :seed 7)))

(time (think *player*))

(list (player-bars *player*) (player-written *player*) (player-read *player*))

(play-offline *player* 60 (merge-pathnames "as-you-go.wav" *out*))

(list (player-bars *player*) (player-gaps *player*))

(defparameter *long* (make-player (piece :seed 7 :bars 4)))

(loop for minutes from 1 to 5
      do (play-offline *long* 60 (merge-pathnames "forever.wav" *out*))
      collect (list minutes (player-bars *long*) (player-round *long*)
                    (length (player-materials *long*)) (length (player-left *long*))))

(let ((events '()))
  (map nil (make-midi-reader (lambda (event) (push event events)))
       '(#x90 60 100  64 90  #xF8  67 0  #x80 60 64))
  (reverse events))

(midi-devices)
```

##### On the Command Line

There's no keyboard on a computer that isn't plugged into one, so make a *FIFO*, a named pipe, which reads like a file, to stand in for one:

```bash
$ mkfifo out/keys
```

##### In the REPL

Listen to it in a thread:

```lisp
(defparameter *heard* '())

(defparameter *listener*
  (bt2:make-thread (lambda ()
                     (read-midi-device (merge-pathnames "keys" *out*)
                                       (lambda (event) (push event *heard*))))))
```

##### On the Command Line

Play two notes, and let them go, with the second note's status left out, as a keyboard would:

```bash
$ printf '\x90\x3c\x64\x40\x5a\x80\x3c\x40\x40\x00' > out/keys
```

##### In the REPL

See what was heard, answer a key, and then play out loud, thinking a second ahead, and then only a tenth of a second ahead:

```lisp
(bt2:join-thread *listener*)

(reverse *heard*)

(defparameter *answering* (make-player (piece :seed 7) :tension 1/5))

(think *answering*)

(answer *answering* 64)

(play-offline *answering* 8 (merge-pathnames "answer.wav" *out*))

(ql:quickload "joel/live")

(joel/live:start-music (piece :seed 7))

(sleep 15)

(list (player-bars joel/live:*music*) (player-gaps joel/live:*music*))

(joel/live:stop-music)

(setf *lookahead* 1/10)

(joel/live:start-music (piece :seed 7))

(sleep 15)

(list (player-bars joel/live:*music*) (player-gaps joel/live:*music*))

(joel/live:stop-music)

(setf *lookahead* 1)

(ql:quickload "joel/tests")

(asdf:test-system "joel")
```

##### What You Should See

```
* (ql:quickload "joel")
To load "joel":
  Load 1 ASDF system:
    joel
; Loading "joel"
[package joel].............
("joel")

* (in-package :joel)
#<PACKAGE "JOEL">

* (defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))
*OUT*

* (defparameter *player* (make-player (piece :seed 7)))
*PLAYER*

* (time (think *player*))
Evaluation took:
  0.159 seconds of real time
  0.159905 seconds of total run time (0.143926 user, 0.015979 system)
  [ Real times consist of 0.013 seconds GC time, and 0.146 seconds non-GC time. ]
  [ Run times consist of 0.013 seconds GC time, and 0.147 seconds non-GC time. ]
  100.63% CPU
  431,581,234 processor cycles
  165,325,152 bytes consed
  
NIL

* (list (player-bars *player*) (player-written *player*) (player-read *player*))
(1 105840 0)

* (play-offline *player* 60 (merge-pathnames "as-you-go.wav" *out*))
#P"/home/you/quicklisp/local-projects/joel/out/as-you-go.wav"

* (list (player-bars *player*) (player-gaps *player*))
(26 0)

* (defparameter *long* (make-player (piece :seed 7 :bars 4)))
*LONG*

* (loop for minutes from 1 to 5
        do (play-offline *long* 60 (merge-pathnames "forever.wav" *out*))
        collect (list minutes (player-bars *long*) (player-round *long*)
                      (length (player-materials *long*)) (length (player-left *long*))))
((1 26 2 1 529200) (2 51 4 1 529200) (3 76 6 1 529200) (4 101 8 2 529200)
 (5 126 10 2 529200))

* (let ((events '()))
    (map nil (make-midi-reader (lambda (event) (push event events)))
         '(#x90 60 100  64 90  #xF8  67 0  #x80 60 64))
    (reverse events))
((:NOTE-ON 0 60 100) (:NOTE-ON 0 64 90) (:NOTE-OFF 0 67 0) (:NOTE-OFF 0 60 64))

* (midi-devices)
NIL

$ mkfifo out/keys

* (defparameter *heard* '())
*HEARD*

* (defparameter *listener*
    (bt2:make-thread (lambda ()
                       (read-midi-device (merge-pathnames "keys" *out*)
                                         (lambda (event) (push event *heard*))))))
*LISTENER*

$ printf '\x90\x3c\x64\x40\x5a\x80\x3c\x40\x40\x00' > out/keys

* (bt2:join-thread *listener*)
NIL

* (reverse *heard*)
((:NOTE-ON 0 60 100) (:NOTE-ON 0 64 90) (:NOTE-OFF 0 60 64) (:NOTE-OFF 0 64 0))

* (defparameter *answering* (make-player (piece :seed 7) :tension 1/5))
*ANSWERING*

* (think *answering*)
NIL

* (answer *answering* 64)
6615

* (play-offline *answering* 8 (merge-pathnames "answer.wav" *out*))
#P"/home/you/quicklisp/local-projects/joel/out/answer.wav"

* (ql:quickload "joel/live")
To load "joel/live":
  Load 1 ASDF system:
    joel/live
; Loading "joel/live"
..................................................
[package joel/live].
("joel/live")

* (joel/live:start-music (piece :seed 7))
[Harmony] Will use ORG.SHIRAKUMO.FRAF.MIXED.PULSE:DRAIN for output (2xFLOAT @ 44100kHz)
#<PLAYER {1201A8F303}>

* (sleep 15)
NIL

* (list (player-bars joel/live:*music*) (player-gaps joel/live:*music*))
(7 0)

* (joel/live:stop-music)
NIL

* (setf *lookahead* 1/10)
1/10

* (joel/live:start-music (piece :seed 7))
#<PLAYER {1204AE0C23}>

* (sleep 15)
NIL

* (list (player-bars joel/live:*music*) (player-gaps joel/live:*music*))
(7 39690)

* (joel/live:stop-music)
NIL

* (setf *lookahead* 1)
1

* (ql:quickload "joel/tests")
To load "joel/tests":
  Load 1 ASDF system:
    joel/tests
; Loading "joel/tests"
[package joel/tests]....
("joel/tests")

* (asdf:test-system "joel")

Running test suite JOEL
 Running test suite WAV
  Running test HEADER ...
  Running test ROUND-TRIP ....
  Running test CLIPPING ..
  Running test CLICKS ..
 Running test suite WAV
 Running test suite NOTES
  Running test KEYS ....
  Running test ENVELOPES .....
  Running test PANNING ...
  Running test RENDERING ...
 Running test suite NOTES
 Running test suite INSTRUMENTS
  Running test STRINGS-IN-TUNE .
  Running test STRINGS-OUT-OF-TUNE .
  Running test INSTRUMENTS-DIE-AWAY .....
  Running test ROOM ..
 Running test suite INSTRUMENTS
 Running test suite RHYTHM
  Running test EUCLID .....
  Running test ROTATE-AND-SWING ...
 Running test suite RHYTHM
 Running test suite CHANCE
  Running test SEEDS ...
  Running test FAIRNESS ..
  Running test SCALES .....
  Running test NOISE-BY-SEED .
 Running test suite CHANCE
 Running test suite HABITS
  Running test HABITS-ONLY .
  Running test MEMORY-QUOTES ..
  Running test MIXED ...
  Running test DEGREES .
 Running test suite HABITS
 Running test suite VOICES
  Running test RULES .....
  Running test A-THOUSAND-PIECES ...
 Running test suite VOICES
 Running test suite GROWTH
  Running test FERNS ...
  Running test AUTOMATA ..
  Running test MEETINGS ......
 Running test suite GROWTH
 Running test suite SHEFFIELD
  Running test COMBINING .........
  Running test PIECES-ARE-LISTS .....
  Running test TENSION ...
  Running test REMEMBERING ....
 Running test suite SHEFFIELD
 Running test suite SONGS
  Running test FLOORS .
  Running test VOWELS .
  Running test WORDS ....
  Running test SAME-WORDS-SAME-TUNE .
  Running test QUESTIONS-AND-WORRY ...
 Running test suite SONGS
 Running test suite PLAYER
  Running test MIDI-READER .
  Running test PLAYING-AS-YOU-GO .....
  Running test CUES ..
 Running test suite PLAYER
 Did 119 checks.
    Pass: 119 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

A bar of two and a half seconds takes about a sixth of a second to think of, so a second ahead is plenty; a tenth of a second isn't, and the gaps add up to nearly a second in fifteen, as a stuttering that you'll hear.  Played for five minutes, the player went through ten rounds of its form, and kept no more than the two sections of the current round, in a ring that never grew.  `out/answer.wav` has the key, and its answer, over the music.  If you have a keyboard, plug it in and try `open-keyboard`, with `answer` as the function.

The instruments declare the types of their numbers for this stage more than any other: without the declarations, each bar made about a gigabyte of garbage, the garbage collector stopped both threads every few hundred milliseconds to clear it, and thinking of a bar took twice as long.

#### Stage 12: Somebody Else Is Conducting

A game knows things that the music doesn't: that the player is in danger, or safe, or has just opened a door.  The music should follow, but musically: a piece that lurches whenever it's told something sounds like a broken radio.

*Steering* sets the tension that the next bar is thought of at, and the bars already in the ring play as they were, so the music changes at the start of a bar, a second or two after it's asked.  *Changing pieces* waits for the end of the section, or of the bar, if the game can't wait, and then plays the new piece's first bar over the old piece's chords, dying away, at the new piece's tempo, so that the join sounds like a modulation and not a cut.  A *cue* is something that happened *now*: it's rendered at once, and added into the ring at the next step of the music, a sixteenth note at most, so that it's heard at once, and in time.

Those, with starting and stopping, are the functions that a game needs, and they're all that Chapter 3.24's director will call.

##### In the File

Add `(:file "conductor")` after `(:file "player")`, in both systems, and the new exports:

```lisp
   ;; Conducting
   #:steer
   #:change-piece
   #:*cues*
   #:signal-cue))
```

In `src/player.lisp`, give the player a piece to go on to, and let its piece change:

```lisp
(defclass player ()
  ((piece :initarg :piece :accessor player-piece
          :documentation "The piece being played.")
   (tension :initarg :tension :accessor player-tension
            :documentation "How tense things should be, from 0 to 1, from the next bar on.")
   (round :initform 0 :accessor player-round
          :documentation "How many times the piece's form has been played through.")
   (section :initform 0 :accessor player-section
            :documentation "Which section of the form is playing.")
   (bar :initform 0 :accessor player-bar
        :documentation "Which bar of the section is playing.")
   (materials :initform '() :accessor player-materials
              :documentation "This round's sections, as (LETTER . MATERIAL), made when they're first needed.")
   (left :reader player-left)
   (right :reader player-right)
   (read :initform 0 :accessor player-read
         :documentation "How many frames have been taken to be heard.")
   (written :initform 0 :accessor player-written
            :documentation "How many frames have been thought of: the start of the next bar.")
   (bars :initform 0 :accessor player-bars
         :documentation "How many bars have been thought of.")
   (gaps :initform 0 :accessor player-gaps
         :documentation "How many frames were wanted before they'd been thought of, and so played as silence.")
   (next :initform nil :accessor player-next
         :documentation "The piece to go on to, if there is one, and whether to go at the end of the bar or of the section, as (PIECE . AT).")
   (generator :accessor player-generator
              :documentation "Where the player's chance comes from, so that it plays the same every time.")
   (lock :initform (bt2:make-lock :name "Joel's player") :reader player-lock)
   (thinker :initform nil :accessor player-thinker)
   (running :initform nil :accessor player-running))
  (:documentation "A piece being played as it's composed, a bar at a time, for ever."))
```

and have `think` join the pieces when it's time:

```lisp
(defun think (player)
  "Think of bars until PLAYER is *LOOKAHEAD* seconds ahead of what's been heard.  Each bar is played in a room of its own, with all that's still ringing added in: a room is the same whether sounds go into it together or one at a time."
  (let ((*generator* (player-generator player)))
    (loop while (< (- (player-written player) (player-read player))
                   (* *lookahead* *sample-rate*))
          do (let* ((notes (if (join-due-p player)
                               (join-pieces player)
                               (next-bar-notes player)))
                    (piece (player-piece player))
                    (sound (reverberate (render notes
                                                :tempo (getf (style (setting piece :style)) :tempo)
                                                :tail 4)
                                        :wet 1/4)))
               (add-to-ring player sound (player-written player))
               (incf (player-written player) (bar-frames piece))
               (incf (player-bars player))))))
```

Create `src/conductor.lisp`:

```lisp
;;;; src/conductor.lisp
;;;;
;;;; Somebody else is conducting: steering the player while it plays.

(in-package #:joel)

(defun steer (player tension)
  "Ask PLAYER to be TENSION tense, from 0 to 1, from the next bar that it thinks of.  Return TENSION."
  (setf (player-tension player) (max 0 (min 1 tension))))

(defun change-piece (player piece &key (at :section))
  "Ask PLAYER to go on to PIECE: at the end of the section that's playing if AT is :SECTION, or of the bar if it's :BAR.  The bar where they meet has the new piece's first bar, over the chords of the old one, dying away."
  (bt2:with-lock-held ((player-lock player))
    (setf (player-next player) (cons piece at)))
  piece)

(defun join-due-p (player)
  "Return true if PLAYER has a piece to go on to, and has come to where it should."
  (let ((next (player-next player)))
    (and next
         (or (eq (cdr next) :bar)
             (zerop (player-bar player))))))

(defun join-pieces (player)
  "Return the notes of the bar where PLAYER goes from its piece to the next one, and start the next one.  The old piece's chords and bass go on at half the loudness, under the new piece's first bar."
  (let* ((old-style (style (setting (player-piece player) :style)))
         (old (remove-if-not (lambda (note)
                               (member (note-instrument note)
                                       (list (getf old-style :chords) (getf old-style :bass))))
                             (next-bar-notes player)))
         (old-tempo (getf old-style :tempo)))
    (setf (player-piece player) (car (player-next player))
          (player-next player) nil
          (player-round player) 0
          (player-section player) 0
          (player-bar player) 0
          (player-materials player) '())
    (let ((new-tempo (getf (style (setting (player-piece player) :style)) :tempo)))
      (append
       ;; The old piece's notes, in the new piece's beats, so that they last as long as they did.
       (mapcar (lambda (note)
                 (list* (* (note-start note) (/ new-tempo old-tempo))
                        (* (note-length note) (/ new-tempo old-tempo))
                        (note-key note)
                        (/ (note-velocity note) 2)
                        (nthcdr 4 note)))
               old)
       (next-bar-notes player)))))

;;; Cues

(defparameter *cues*
  '((:door . door-cue)
    (:danger . danger-cue)
    (:found . found-cue))
  "Each cue, and the function that makes its notes from a style.")

(defun door-cue (style)
  "A door that needs oil."
  (declare (ignore style))
  (list (note 0 2 48 :instrument :door :velocity 3/4 :pan 1/2)))

(defun danger-cue (style)
  "Two low drum hits, and two bells a key apart, which don't get along."
  (let ((tonic (getf style :tonic)))
    (list (note 0 1/4 (- tonic 26) :instrument :drum :velocity 1)
          (note 1/2 1/4 (- tonic 26) :instrument :drum :velocity 1)
          (note 0 2 (+ tonic 18) :instrument :bell :velocity 1/2)
          (note 0 2 (+ tonic 19) :instrument :bell :velocity 1/2))))

(defun found-cue (style)
  "The notes of the first chord of the scale, going up, on the bell."
  (let ((tonic (getf style :tonic))
        (mode (getf style :mode)))
    (loop for degree in '(0 2 4 7)
          for i from 0
          collect (note (/ i 4) 1 (degree-key degree (+ tonic 12) mode)
                        :instrument :bell :velocity 3/5))))

(defun signal-cue (player name)
  "Play the cue called NAME with PLAYER, now, or at the next step.  Return the frame it starts at."
  (let* ((style (style (setting (player-piece player) :style)))
         (function (or (cdr (assoc name *cues*)) (error "There's no cue called ~s." name))))
    (cue player (reverberate (let ((*generator* (player-generator player)))
                               (render (funcall function style) :tempo (getf style :tempo) :tail 3))
                             :wet 1/4))))
```

In `src/live.lisp`, export the functions that a game needs, and define them:

```lisp
   #:start-music
   #:stop-music
   #:*music*
   #:music-tension
   #:music-change
   #:music-cue
   #:open-keyboard
   #:close-keyboard))
```

```lisp
(defun music-tension (tension)
  "Make the music that's playing TENSION tense, from the next bar."
  (steer *music* tension))

(defun music-change (piece &key (at :section))
  "Go on from the music that's playing to PIECE, at the end of the section, or of the bar if AT is :BAR."
  (change-piece *music* piece :at at))

(defun music-cue (name)
  "Play the cue called NAME over the music that's playing, now."
  (signal-cue *music* name))
```

Create `tests/conductor.lisp`, and add it to the tests' system:

```lisp
;;;; tests/conductor.lisp

(in-package #:joel/tests)

(def-suite conductor :in joel
  :description "Steering the music while it plays.")

(in-suite conductor)

(defun bar-loudness (path bar-seconds bar)
  "Return the loudest sample of BAR, each BAR-SECONDS long, in the WAV file at PATH."
  (let ((left (read-wav path)))
    (reduce #'max left :start (round (* bar bar-seconds 44100))
                       :end (round (* (1+ bar) bar-seconds 44100))
                       :key #'abs)))

(test steering-waits-for-the-bar
  "Tension asked for in the middle of a bar is heard from the start of the bar after the next one that's been thought of."
  (let ((player (make-player (piece :seed 3 :form '(a) :bars 4) :tension 0)))
    (think player)
    (let ((thought (player-bars player)))
      (steer player 1)
      (play-offline player 24 (temporary-file "joel-steer.wav"))
      ;; Bars already thought of are as quiet as they were asked to be, and
      ;; the ones after are louder.
      (is (< (* 2 (bar-loudness (temporary-file "joel-steer.wav") 12/5 (1- thought)))
             (bar-loudness (temporary-file "joel-steer.wav") 12/5 (+ thought 2)))))))

(test changing-pieces
  "Going on to another piece waits for the end of the section, and then plays the new piece at its own tempo."
  (let ((player (make-player (piece :seed 3 :bars 4 :form '(a)))))
    (think player)
    (change-piece player (piece :seed 4 :style :night :bars 4 :form '(a)))
    (is (eq :folk (setting (player-piece player) :style)))
    (play-offline player 12 (temporary-file "joel-join.wav"))
    (is (eq :night (setting (player-piece player) :style)))
    (is (= 0 (player-gaps player)))))

(test cues-play
  "Every cue makes some sound."
  (let ((player (make-player (piece :seed 3))))
    (think player)
    (dolist (name (mapcar #'car *cues*))
      (is (integerp (signal-cue player name))))))
```

##### In the REPL

Steer a player offline, change its piece, and cue a door and danger; then do it all out loud:

```lisp
(ql:quickload "joel")

(in-package :joel)

(defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))

(defparameter *player* (make-player (piece :seed 7) :tension 1/10))

(think *player*)

(player-bars *player*)

(steer *player* 9/10)

(play-offline *player* 20 (merge-pathnames "steered.wav" *out*))

(player-bars *player*)

(defparameter *scene* (make-player (piece :seed 7 :bars 4) :tension 3/10))

(think *scene*)

(change-piece *scene* (piece :seed 12 :style :night :bars 4 :tension '((0 . 1/2) (1 . 1/2))))

(play-offline *scene* 5 (merge-pathnames "before.wav" *out*))

(setting (player-piece *scene*) :style)

(play-offline *scene* 20 (merge-pathnames "joined.wav" *out*))

(setting (player-piece *scene*) :style)

(mapcar #'car *cues*)

(defparameter *cued* (make-player (piece :seed 7) :tension 3/10))

(think *cued*)

(signal-cue *cued* :door)

(play-offline *cued* 6 (merge-pathnames "door-cue.wav" *out*))

(signal-cue *cued* :danger)

(play-offline *cued* 6 (merge-pathnames "danger-cue.wav" *out*))

(ql:quickload "joel/live")

(joel/live:start-music (piece :seed 7) :tension 1/10)

(sleep 5)

(joel/live:music-tension 1)

(sleep 8)

(joel/live:music-cue :found)

(joel/live:music-change (piece :seed 12 :style :night) :at :bar)

(sleep 8)

(list (player-bars joel/live:*music*) (player-gaps joel/live:*music*)
      (setting (player-piece joel/live:*music*) :style))

(joel/live:stop-music)

(ql:quickload "joel/tests")

(asdf:test-system "joel")
```

##### What You Should See

```
* (ql:quickload "joel")
To load "joel":
  Load 1 ASDF system:
    joel
; Loading "joel"
[package joel].............
("joel")

* (in-package :joel)
#<PACKAGE "JOEL">

* (defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))
*OUT*

* (defparameter *player* (make-player (piece :seed 7) :tension 1/10))
*PLAYER*

* (think *player*)
NIL

* (player-bars *player*)
1

* (steer *player* 9/10)
9/10

* (play-offline *player* 20 (merge-pathnames "steered.wav" *out*))
#P"/home/you/quicklisp/local-projects/joel/out/steered.wav"

* (player-bars *player*)
9

* (defparameter *scene* (make-player (piece :seed 7 :bars 4) :tension 3/10))
*SCENE*

* (think *scene*)
NIL

* (change-piece *scene* (piece :seed 12 :style :night :bars 4 :tension '((0 . 1/2) (1 . 1/2))))
(:PIECE :SEED 12 :STYLE :NIGHT :BARS 4 :FORM (A B A) :SECTIONS
 ((A :MELODY :HABITS :DRUMS :EUCLID) (B :MELODY :FERN :DRUMS :AUTOMATON))
 :TENSION ((0 . 1/2) (1 . 1/2)))

* (play-offline *scene* 5 (merge-pathnames "before.wav" *out*))
#P"/home/you/quicklisp/local-projects/joel/out/before.wav"

* (setting (player-piece *scene*) :style)
:FOLK

* (play-offline *scene* 20 (merge-pathnames "joined.wav" *out*))
#P"/home/you/quicklisp/local-projects/joel/out/joined.wav"

* (setting (player-piece *scene*) :style)
:NIGHT

* (mapcar #'car *cues*)
(:DOOR :DANGER :FOUND)

* (defparameter *cued* (make-player (piece :seed 7) :tension 3/10))
*CUED*

* (think *cued*)
NIL

* (signal-cue *cued* :door)
6615

* (play-offline *cued* 6 (merge-pathnames "door-cue.wav" *out*))
#P"/home/you/quicklisp/local-projects/joel/out/door-cue.wav"

* (signal-cue *cued* :danger)
271215

* (play-offline *cued* 6 (merge-pathnames "danger-cue.wav" *out*))
#P"/home/you/quicklisp/local-projects/joel/out/danger-cue.wav"

* (ql:quickload "joel/live")
To load "joel/live":
  Load 1 ASDF system:
    joel/live
; Loading "joel/live"
..................................................
[package joel/live].
("joel/live")

* (joel/live:start-music (piece :seed 7) :tension 1/10)
[Harmony] Will use ORG.SHIRAKUMO.FRAF.MIXED.PULSE:DRAIN for output (2xFLOAT @ 44100kHz)
#<PLAYER {1203105493}>

* (sleep 5)
NIL

* (joel/live:music-tension 1)
1

* (sleep 8)
NIL

* (joel/live:music-cue :found)
615195

* (joel/live:music-change (piece :seed 12 :style :night) :at :bar)
(:PIECE :SEED 12 :STYLE :NIGHT :BARS 8 :FORM (A B A) :SECTIONS
 ((A :MELODY :HABITS :DRUMS :EUCLID) (B :MELODY :FERN :DRUMS :AUTOMATON))
 :TENSION ((0 . 1/5) (1/2 . 4/5) (1 . 1/10)))

* (sleep 8)
NIL

* (list (player-bars joel/live:*music*) (player-gaps joel/live:*music*)
        (setting (player-piece joel/live:*music*) :style))
(9 0 :NIGHT)

* (joel/live:stop-music)
NIL

* (ql:quickload "joel/tests")
To load "joel/tests":
  Load 1 ASDF system:
    joel/tests
; Loading "joel/tests"
[package joel/tests]....
("joel/tests")

* (asdf:test-system "joel")

Running test suite JOEL
 Running test suite WAV
  Running test HEADER ...
  Running test ROUND-TRIP ....
  Running test CLIPPING ..
  Running test CLICKS ..
 Running test suite WAV
 Running test suite NOTES
  Running test KEYS ....
  Running test ENVELOPES .....
  Running test PANNING ...
  Running test RENDERING ...
 Running test suite NOTES
 Running test suite INSTRUMENTS
  Running test STRINGS-IN-TUNE .
  Running test STRINGS-OUT-OF-TUNE .
  Running test INSTRUMENTS-DIE-AWAY .....
  Running test ROOM ..
 Running test suite INSTRUMENTS
 Running test suite RHYTHM
  Running test EUCLID .....
  Running test ROTATE-AND-SWING ...
 Running test suite RHYTHM
 Running test suite CHANCE
  Running test SEEDS ...
  Running test FAIRNESS ..
  Running test SCALES .....
  Running test NOISE-BY-SEED .
 Running test suite CHANCE
 Running test suite HABITS
  Running test HABITS-ONLY .
  Running test MEMORY-QUOTES ..
  Running test MIXED ...
  Running test DEGREES .
 Running test suite HABITS
 Running test suite VOICES
  Running test RULES .....
  Running test A-THOUSAND-PIECES ...
 Running test suite VOICES
 Running test suite GROWTH
  Running test FERNS ...
  Running test AUTOMATA ..
  Running test MEETINGS ......
 Running test suite GROWTH
 Running test suite SHEFFIELD
  Running test COMBINING .........
  Running test PIECES-ARE-LISTS .....
  Running test TENSION ...
  Running test REMEMBERING ....
 Running test suite SHEFFIELD
 Running test suite SONGS
  Running test FLOORS .
  Running test VOWELS .
  Running test WORDS ....
  Running test SAME-WORDS-SAME-TUNE .
  Running test QUESTIONS-AND-WORRY ...
 Running test suite SONGS
 Running test suite PLAYER
  Running test MIDI-READER .
  Running test PLAYING-AS-YOU-GO .....
  Running test CUES ..
 Running test suite PLAYER
 Running test suite CONDUCTOR
  Running test STEERING-WAITS-FOR-THE-BAR .
  Running test CHANGING-PIECES ...
  Running test CUES-PLAY ...
 Running test suite CONDUCTOR
 Did 126 checks.
    Pass: 126 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

In `out/steered.wav`, the first bar is as calm as it was asked to be, and the rest are tense.  In `out/joined.wav`, the folk piece plays to the end of its section, and the night piece takes over, slower, over the last of its chords.  In `out/door-cue.wav` and `out/danger-cue.wav`, the cues land on the beat.  Out loud, the tension rose a bar or two after it was asked to, the found cue sounded at once, and the night piece took over at the next bar, all without a gap.

#### Stage 13: The Album

An album is ten pieces that somebody chose.  Choosing them by listening to a thousand pieces would take a month; a program can listen to a thousand in half a second, if it listens to the scores instead of the sound, and asks the questions that matter most:

* **Are they in key?**  Every pitched note in the scale of the piece's mode.
* **Do they get anywhere?**  The busiest bar away from the start and the end, and the last bar quieter than the busiest.
* **Do they repeat themselves?**  Of all the runs of four notes in the tune, how many are new: a quarter or less, and it's stuck; nine tenths or more, and it never remembers anything.
* **Are they all the same piece?**  A *fingerprint* for each, of how many notes it has, how high its tune is on average, and how often it moves by each step, and a distance between two fingerprints.  A shortlist keeps only pieces far enough from every one already on it.

Choosing ten from the shortlist is yours: listen to them, and pick.  Then make the album: a WAV file of each, to give to people; a MIDI file of each, written with **midi**, with a track for each instrument and General MIDI's nearest instrument for it, for people who'd like to play them, or hear them on a real piano; and the sleeve notes, with every piece's settings, which are all that's needed to hear it again, in any Lisp that has Joel and CL-ISAAC, in a hundred years.

##### In the File

Add `"midi"` to the `:depends-on` of both `joel` and `joel/tests`, and `(:file "album")` after `(:file "conductor")`, in both systems:

```lisp
(asdf:defsystem "joel"
  :description "A machine that makes music: instruments, rules and chance."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("cl-isaac" "bordeaux-threads" "midi")
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "wav")
                             (:file "notes")
                             (:file "instruments")
                             (:file "rhythm")
                             (:file "chance")
                             (:file "habits")
                             (:file "voices")
                             (:file "growth")
                             (:file "sheffield")
                             (:file "songs")
                             (:file "player")
                             (:file "conductor")
                             (:file "album"))))
  :in-order-to ((test-op (test-op "joel/tests"))))
```

Add the new exports:

```lisp
   ;; The album
   #:random-piece
   #:hear
   #:distance
   #:good-p
   #:shortlist
   #:*programs*
   #:write-midi
   #:score-fingerprint
   #:make-album))
```

Create `src/album.lisp`:

```lisp
;;;; src/album.lisp

(in-package #:joel)

;;; A thousand pieces

(defun random-piece (seed)
  "Return a piece made up by chance from SEED: its style, form, length, methods and tension curve."
  (with-seed (seed)
    (let ((peak (+ 2/5 (* 2/5 (chance))))
          (form (pick '((a b a) (a a b a) (a b a c a) (a b b a)))))
      (piece :seed seed
             :style (pick (mapcar #'first *styles*))
             :bars (pick '(4 6 8))
             :form form
             :sections (loop for letter in (remove-duplicates form)
                             collect (list letter
                                           :melody (pick '(:habits :walk :fern))
                                           :drums (pick '(:euclid :automaton))))
             :tension (list (cons 0 (/ (chance-below 4) 10))
                            (cons (/ (round (* 20 peak)) 20) (+ 7/10 (/ (chance-below 4) 10)))
                            (cons 1 (/ (chance-below 2) 10)))))))

;;; Listening without playing

(defparameter *pitched* '(:string :organ :bell :sine)
  "The instruments whose notes have keys that should be in the scale.")

(defun bar-busyness (score bars)
  "Return how many notes start in each of BARS bars of SCORE."
  (let ((counts (make-array bars :initial-element 0)))
    (dolist (note score (coerce counts 'list))
      (let ((bar (floor (note-start note) 4)))
        (when (< bar bars)
          (incf (aref counts bar)))))))

(defun melody-of (score piece)
  "Return the keys of the tune in SCORE, a score of PIECE, in order."
  (let ((instrument (getf (style (setting piece :style)) :melody)))
    (mapcar #'note-key
            (sort (remove-if-not (lambda (note) (and (eq (note-instrument note) instrument)
                                                     (< (note-velocity note) 1)))
                                 score)
                  #'< :key #'note-start))))

(defun hear (piece)
  "Return what PIECE sounds like, without playing it, as a plist: how much of it is in key; whether it gets anywhere, being busiest away from its start and its end, and ending quieter than it got; how much of its tune is new, as the share of its runs of four notes that aren't repeats; and a fingerprint of what it's made of, for telling pieces apart."
  (let* ((score (compose piece))
         (style (style (setting piece :style)))
         (pitched (remove-if-not (lambda (note) (member (note-instrument note) *pitched*)) score))
         (bars (ceiling (score-length score) 4))
         (busyness (bar-busyness score bars))
         (peak (position (reduce #'max busyness) busyness))
         (tune (melody-of score piece))
         (runs (loop for rest on tune
                     while (nthcdr 3 rest)
                     collect (subseq rest 0 4))))
    (list :in-key (/ (count-if (lambda (note) (in-scale-p (note-key note) (getf style :tonic)
                                                          (getf style :mode)))
                               pitched)
                     (max 1 (length pitched)))
          :goes-somewhere (and (< (/ bars 5) peak (* 4/5 bars))
                               (< (first (last busyness)) (reduce #'max busyness)))
          :new (if runs (/ (length (remove-duplicates runs :test #'equal)) (length runs)) 0)
          :fingerprint (list* (length score)
                              (/ (reduce #'+ tune) (max 1 (length tune)))
                              (mapcar (lambda (step) (count step (mapcar #'- (rest tune) tune)))
                                      '(-4 -3 -2 -1 0 1 2 3 4))))))

(defun distance (a b)
  "Return how far apart two fingerprints are, each number measured against the larger of the two."
  (loop for x in a
        for y in b
        sum (/ (abs (- x y)) (max 1 (abs x) (abs y)))))

(defun good-p (hearing)
  "Return true if HEARING, from HEAR, is of a piece worth choosing from: in key, going somewhere, and neither stuck nor never remembering."
  (and (= 1 (getf hearing :in-key))
       (getf hearing :goes-somewhere)
       (< 1/4 (getf hearing :new) 9/10)))

(defun shortlist (pieces count &key (apart 1))
  "Return up to COUNT of PIECES that are good, each at least APART from every one already on the list, so that they aren't all the same piece."
  (let ((chosen '()))
    (dolist (piece pieces (nreverse chosen))
      (let ((hearing (hear piece)))
        (when (and (good-p hearing)
                   (every (lambda (other) (>= (distance (getf hearing :fingerprint)
                                                        (getf (cdr other) :fingerprint))
                                              apart))
                          chosen))
          (push (cons piece hearing) chosen)
          (when (= (length chosen) count)
            (return (nreverse chosen))))))))

;;; MIDI files

(defparameter *programs*
  '((:string 0 24) (:organ 1 19) (:bell 2 14) (:sine 3 80)
    (:ah 4 52) (:eh 4 52) (:ee 4 52) (:oh 4 52) (:oo 4 52)
    (:drum 9 nil) (:shaker 9 nil))
  "For each instrument, its MIDI channel and its General MIDI program, numbered from 0: a nylon guitar for the strings, a church organ, tubular bells, a lead for the sine wave, and a choir for the voice.  Channel 9 is for drums, which have no program.")

(defun midi-key (note)
  "Return the key NOTE is played on in MIDI: itself, except for the shaker, which General MIDI keeps on key 82."
  (if (eq (note-instrument note) :shaker) 82 (note-key note)))

(defun write-midi (score tempo path &key (division 480))
  "Write SCORE, at TEMPO, to PATH as a MIDI file, DIVISION ticks to a beat, one track for each instrument.  Notes MIDI has no instrument for, such as rain, are left out.  Return PATH."
  (flet ((ticks (beats) (round (* beats division))))
    (let ((tracks
            (loop for (instrument channel program) in *programs*
                  for notes = (remove instrument score :key #'note-instrument :test-not #'eq)
                  when notes
                    collect (sort (append
                                   (when program
                                     (list (make-instance 'midi:program-change-message
                                                          :time 0 :status (+ #xC0 channel)
                                                          :program program)))
                                   (loop for note in notes
                                         for velocity = (max 1 (min 127 (round (* 127 (note-velocity note)))))
                                         collect (make-instance 'midi:note-on-message
                                                                :time (ticks (note-start note))
                                                                :status (+ #x90 channel)
                                                                :key (midi-key note) :velocity velocity)
                                         collect (make-instance 'midi:note-off-message
                                                                :time (ticks (+ (note-start note) (note-length note)))
                                                                :status (+ #x80 channel)
                                                                :key (midi-key note) :velocity 64)))
                                  #'< :key #'midi:message-time))))
      (midi:write-midi-file
       (make-instance 'midi:midifile
                      :format 1 :division division
                      :tracks (cons (list (make-instance 'midi:tempo-message
                                                         :time 0 :status #xFF
                                                         :tempo (round 60000000 tempo)))
                                    tracks))
       path)
      path)))

;;; The album

(defun score-fingerprint (score)
  "Return a number made from every note of SCORE, the same in every Lisp that makes the same score."
  (word-hash (with-standard-io-syntax (prin1-to-string score))))

(defun make-album (pieces directory &key (title "Joel's Songs"))
  "Perform each of PIECES into DIRECTORY, as a WAV file and a MIDI file, numbered from 1, and write the sleeve notes: every piece's settings, which are enough to make it again.  Return the sleeve notes' path."
  (let ((directory (ensure-directories-exist directory)))
    (loop for piece in pieces
          for track from 1
          for name = (format nil "~2,'0d-~(~a~)-~d" track (setting piece :style) (setting piece :seed))
          do (perform piece (merge-pathnames (format nil "~a.wav" name) directory))
             (multiple-value-bind (score tempo) (compose piece)
               (write-midi score tempo (merge-pathnames (format nil "~a.mid" name) directory))))
    (with-open-file (out (merge-pathnames "sleeve-notes.txt" directory)
                         :direction :output :if-exists :supersede)
      (with-standard-io-syntax
        (let ((*print-right-margin* 78)
              (*print-case* :downcase)
              ;; So that the sections' letters are printed without their package.
              (*package* (find-package "JOEL")))
          (format out ";;;; ~a~%;;;;~%" title)
          (format out ";;;; Made by Joel ~a, with CL-ISAAC ~a.  To hear a track again,~%"
                  (asdf:component-version (asdf:find-system "joel"))
                  (asdf:component-version (asdf:find-system "cl-isaac")))
          (format out ";;;; load Joel, and PERFORM its piece: (joel:perform '(:piece ...) \"track.wav\")~%~%")
          (loop for piece in pieces
                for track from 1
                do (format out ";;; ~d. Fingerprint ~8,'0x~%" track (score-fingerprint (compose piece)))
                   (pprint piece out)
                   (terpri out)
                   (terpri out)))))
    (merge-pathnames "sleeve-notes.txt" directory)))
```

Create `fingerprint.lisp`, in the project's folder, to print a piece's fingerprint from any Lisp with Quicklisp:

```lisp
;;;; fingerprint.lisp --- print the fingerprint of a piece in this Lisp.
;;;;
;;;; Run it with any Lisp that has Quicklisp, such as:
;;;;   sbcl --script fingerprint.lisp
;;;;   ccl --no-init --load fingerprint.lisp --eval '(quit)'
;;;;   ecl --norc --load fingerprint.lisp --eval '(quit)'

(load (merge-pathnames "quicklisp/setup.lisp" (user-homedir-pathname)))
(funcall (intern "QUICKLOAD" "QL") "joel" :silent t)
(format t "~&~a ~a: ~8,'0x~%"
        (lisp-implementation-type)
        (lisp-implementation-version)
        (funcall (intern "SCORE-FINGERPRINT" "JOEL")
                 (funcall (intern "COMPOSE" "JOEL")
                          (funcall (intern "PIECE" "JOEL") :seed 7))))
```

Create `tests/album.lisp`, and add it to the tests' system:

```lisp
;;;; tests/album.lisp

(in-package #:joel/tests)

(def-suite album :in joel
  :description "Listening to pieces without playing them, and the album.")

(in-suite album)

(test hearing
  "Pieces are in key, get somewhere, and remember some of their tune but not all of it."
  (let ((hearings (loop for seed from 1 to 100 collect (hear (random-piece seed)))))
    (is (every (lambda (hearing) (= 1 (getf hearing :in-key))) hearings))
    (is (< 90 (count-if (lambda (hearing) (getf hearing :goes-somewhere)) hearings)))
    (is (every (lambda (hearing) (< 0 (getf hearing :new) 1)) hearings))))

(test shortlisting
  "A shortlist has only good pieces, none of them too like another."
  (let ((list (shortlist (loop for seed from 1 to 200 collect (random-piece seed)) 12 :apart 2)))
    (is (= 12 (length list)))
    (is (every (lambda (entry) (good-p (cdr entry))) list))
    (is (loop for (a . others) on list
              always (every (lambda (b)
                              (<= 2 (distance (getf (cdr a) :fingerprint) (getf (cdr b) :fingerprint))))
                            others)))))

(test midi-files
  "A MIDI file has a track for the tempo and one for each instrument, and every note in it is started and stopped."
  (let* ((piece (piece :seed 3 :bars 4))
         (path (multiple-value-bind (score tempo) (compose piece)
                 (write-midi score tempo (temporary-file "joel.mid"))))
         (file (midi:read-midi-file path))
         (messages (apply #'append (midi:midifile-tracks file))))
    (is (= 480 (midi:midifile-division file)))
    (is (= 6 (length (midi:midifile-tracks file))))
    (is (= (count-if (lambda (m) (typep m 'midi:note-on-message)) messages)
           (count-if (lambda (m) (typep m 'midi:note-off-message)) messages)
           (length (compose piece))))))

(test fingerprints
  "The same piece always has the same fingerprint."
  (is (= (score-fingerprint (compose (piece :seed 7))) (score-fingerprint (compose (piece :seed 7)))))
  (is (/= (score-fingerprint (compose (piece :seed 7))) (score-fingerprint (compose (piece :seed 8))))))
```

##### In the REPL

Listen to a thousand pieces without playing any, shortlist thirty, choose ten, and make the album:

```lisp
(ql:quickload "joel")

(in-package :joel)

(defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))

(random-piece 1)

(hear (random-piece 1))

(defparameter *pieces* (loop for seed from 1 to 1000 collect (random-piece seed)))

(defparameter *hearings* (time (mapcar #'hear *pieces*)))

(list :in-key (count 1 *hearings* :key (lambda (hearing) (getf hearing :in-key)))
      :going-somewhere (count-if (lambda (hearing) (getf hearing :goes-somewhere)) *hearings*)
      :stuck (count-if (lambda (hearing) (<= (getf hearing :new) 1/4)) *hearings*)
      :never-remembering (count-if (lambda (hearing) (>= (getf hearing :new) 9/10)) *hearings*)
      :good (count-if #'good-p *hearings*))

(defparameter *shortlist* (shortlist *pieces* 30 :apart 3))

(mapcar (lambda (entry) (setting (car entry) :seed)) *shortlist*)

(defparameter *album* (mapcar #'car (loop for entry in *shortlist*
                                          for i from 0
                                          when (member i '(0 2 5 7 11 13 17 19 23 29))
                                            collect entry)))

(mapcar (lambda (piece) (list (setting piece :seed) (setting piece :style) (setting piece :form)))
        *album*)

(time (make-album *album* (merge-pathnames "album/" *out*)))
```

##### On the Command Line

```bash
$ ls out/album && head -20 out/album/sleeve-notes.txt
```

##### In the REPL

Check a MIDI file by reading it back:

```lisp
(multiple-value-bind (score tempo) (compose (first *album*))
  (write-midi score tempo (merge-pathnames "first.mid" *out*)))

(let ((file (midi:read-midi-file (merge-pathnames "first.mid" *out*))))
  (list (midi:midifile-division file) (length (midi:midifile-tracks file))))
```

##### On the Command Line

Compare the fingerprint of seed 7 in every Lisp that you have; here, SBCL, Clozure CL and ECL:

```bash
$ sbcl --script fingerprint.lisp
$ ccl --no-init --load fingerprint.lisp --eval '(quit)' 2>&1 | grep -v '^;'
$ ecl --norc --load fingerprint.lisp --eval '(quit)' 2>&1 | grep -v '^;'
```

##### In the REPL

```lisp
(ql:quickload "joel/tests")

(asdf:test-system "joel")
```

##### What You Should See

```
* (ql:quickload "joel")
To load "joel":
  Load 1 ASDF system:
    joel
; Loading "joel"
[package midi]....................................
[package joel]...............
("joel")

* (in-package :joel)
#<PACKAGE "JOEL">

* (defparameter *out* (ensure-directories-exist (asdf:system-relative-pathname "joel" "out/")))
*OUT*

* (random-piece 1)
(:PIECE :SEED 1 :STYLE :NIGHT :BARS 4 :FORM (A B A) :SECTIONS
 ((B :MELODY :FERN :DRUMS :EUCLID) (A :MELODY :HABITS :DRUMS :EUCLID)) :TENSION
 ((0 . 3/10) (1/2 . 9/10) (1 . 0)))

* (hear (random-piece 1))
(:IN-KEY 1 :GOES-SOMEWHERE T :NEW 7/9 :FINGERPRINT
 (196 2120/33 0 2 2 1 6 3 3 1 2))

* (defparameter *pieces* (loop for seed from 1 to 1000 collect (random-piece seed)))
*PIECES*

* (defparameter *hearings* (time (mapcar #'hear *pieces*)))
Evaluation took:
  0.452 seconds of real time
  0.452220 seconds of total run time (0.444194 user, 0.008026 system)
  [ Real times consist of 0.025 seconds GC time, and 0.427 seconds non-GC time. ]
  [ Run times consist of 0.025 seconds GC time, and 0.428 seconds non-GC time. ]
  100.00% CPU
  1,221,806,436 processor cycles
  578,553,808 bytes consed
  
*HEARINGS*

* (list :in-key (count 1 *hearings* :key (lambda (hearing) (getf hearing :in-key)))
        :going-somewhere (count-if (lambda (hearing) (getf hearing :goes-somewhere)) *hearings*)
        :stuck (count-if (lambda (hearing) (<= (getf hearing :new) 1/4)) *hearings*)
        :never-remembering (count-if (lambda (hearing) (>= (getf hearing :new) 9/10)) *hearings*)
        :good (count-if #'good-p *hearings*))
(:IN-KEY 1000 :GOING-SOMEWHERE 995 :STUCK 0 :NEVER-REMEMBERING 30 :GOOD 967)

* (defparameter *shortlist* (shortlist *pieces* 30 :apart 3))
*SHORTLIST*

* (mapcar (lambda (entry) (setting (car entry) :seed)) *shortlist*)
(1 2 3 4 5 6 7 8 9 10 11 14 15 16 17 18 19 20 21 22 27 28 32 34 35 37 38 39 40
 43)

* (defparameter *album* (mapcar #'car (loop for entry in *shortlist*
                                            for i from 0
                                            when (member i '(0 2 5 7 11 13 17 19 23 29))
                                              collect entry)))
*ALBUM*

* (mapcar (lambda (piece) (list (setting piece :seed) (setting piece :style) (setting piece :form)))
          *album*)
((1 :NIGHT (A B A)) (3 :FOLK (A B A)) (6 :NIGHT (A B A)) (8 :NIGHT (A B A))
 (14 :NIGHT (A A B A)) (16 :FOLK (A B B A)) (20 :NIGHT (A B A C A))
 (22 :MARCH (A B A C A)) (34 :NIGHT (A A B A)) (43 :FOLK (A B B A)))

* (time (make-album *album* (merge-pathnames "album/" *out*)))
Evaluation took:
  62.038 seconds of real time
  62.027757 seconds of total run time (60.178789 user, 1.848968 system)
  [ Real times consist of 1.667 seconds GC time, and 60.371 seconds non-GC time. ]
  [ Run times consist of 1.667 seconds GC time, and 60.361 seconds non-GC time. ]
  99.98% CPU
  2 forms interpreted
  171 lambdas converted
  167,503,823,078 processor cycles
  79,265,935,856 bytes consed
  
#P"/home/you/quicklisp/local-projects/joel/out/album/sleeve-notes.txt"

$ ls out/album && head -20 out/album/sleeve-notes.txt
01-night-1.mid
01-night-1.wav
02-folk-3.mid
02-folk-3.wav
03-night-6.mid
03-night-6.wav
04-night-8.mid
04-night-8.wav
05-night-14.mid
05-night-14.wav
06-folk-16.mid
06-folk-16.wav
07-night-20.mid
07-night-20.wav
08-march-22.mid
08-march-22.wav
09-night-34.mid
09-night-34.wav
10-folk-43.mid
10-folk-43.wav
sleeve-notes.txt
;;;; Joel's Songs
;;;;
;;;; Made by Joel 0.1.0, with CL-ISAAC 2.1.0.  To hear a track again,
;;;; load Joel, and PERFORM its piece: (joel:perform '(:piece ...) "track.wav")

;;; 1. Fingerprint E91FC20F

(:piece :seed 1 :style :night :bars 4 :form (a b a) :sections
 ((b :melody :fern :drums :euclid) (a :melody :habits :drums :euclid))
 :tension ((0 . 3/10) (1/2 . 9/10) (1 . 0)))

;;; 2. Fingerprint 43DE73E2

(:piece :seed 3 :style :folk :bars 8 :form (a b a) :sections
 ((b :melody :fern :drums :euclid) (a :melody :walk :drums :automaton))
 :tension ((0 . 0) (11/20 . 1) (1 . 0)))

;;; 3. Fingerprint 3EDCA740

(:piece :seed 6 :style :night :bars 8 :form (a b a) :sections

* (multiple-value-bind (score tempo) (compose (first *album*))
    (write-midi score tempo (merge-pathnames "first.mid" *out*)))
#P"/home/you/quicklisp/local-projects/joel/out/first.mid"

* (let ((file (midi:read-midi-file (merge-pathnames "first.mid" *out*))))
    (list (midi:midifile-division file) (length (midi:midifile-tracks file))))
(480 6)

$ sbcl --script fingerprint.lisp
SBCL 2.7.0: 95198287

$ ccl --no-init --load fingerprint.lisp --eval '(quit)' 2>&1 | grep -v '^;'
Clozure Common Lisp Version 1.13 (v1.13) LinuxX8664: 95198287

$ ecl --norc --load fingerprint.lisp --eval '(quit)' 2>&1 | grep -v '^;'
ECL 26.5.5: 95198287

* (ql:quickload "joel/tests")
To load "joel/tests":
  Load 1 ASDF system:
    joel/tests
; Loading "joel/tests"
[package joel/tests]....
("joel/tests")

* (asdf:test-system "joel")

Running test suite JOEL
 Running test suite WAV
  Running test HEADER ...
  Running test ROUND-TRIP ....
  Running test CLIPPING ..
  Running test CLICKS ..
 Running test suite WAV
 Running test suite NOTES
  Running test KEYS ....
  Running test ENVELOPES .....
  Running test PANNING ...
  Running test RENDERING ...
 Running test suite NOTES
 Running test suite INSTRUMENTS
  Running test STRINGS-IN-TUNE .
  Running test STRINGS-OUT-OF-TUNE .
  Running test INSTRUMENTS-DIE-AWAY .....
  Running test ROOM ..
 Running test suite INSTRUMENTS
 Running test suite RHYTHM
  Running test EUCLID .....
  Running test ROTATE-AND-SWING ...
 Running test suite RHYTHM
 Running test suite CHANCE
  Running test SEEDS ...
  Running test FAIRNESS ..
  Running test SCALES .....
  Running test NOISE-BY-SEED .
 Running test suite CHANCE
 Running test suite HABITS
  Running test HABITS-ONLY .
  Running test MEMORY-QUOTES ..
  Running test MIXED ...
  Running test DEGREES .
 Running test suite HABITS
 Running test suite VOICES
  Running test RULES .....
  Running test A-THOUSAND-PIECES ...
 Running test suite VOICES
 Running test suite GROWTH
  Running test FERNS ...
  Running test AUTOMATA ..
  Running test MEETINGS ......
 Running test suite GROWTH
 Running test suite SHEFFIELD
  Running test COMBINING .........
  Running test PIECES-ARE-LISTS .....
  Running test TENSION ...
  Running test REMEMBERING ....
 Running test suite SHEFFIELD
 Running test suite SONGS
  Running test FLOORS .
  Running test VOWELS .
  Running test WORDS ....
  Running test SAME-WORDS-SAME-TUNE .
  Running test QUESTIONS-AND-WORRY ...
 Running test suite SONGS
 Running test suite PLAYER
  Running test MIDI-READER .
  Running test PLAYING-AS-YOU-GO .....
  Running test CUES ..
 Running test suite PLAYER
 Running test suite CONDUCTOR
  Running test STEERING-WAITS-FOR-THE-BAR .
  Running test CHANGING-PIECES ...
  Running test CUES-PLAY ...
 Running test suite CONDUCTOR
 Running test suite ALBUM
  Running test HEARING ...
  Running test SHORTLISTING ...
  Running test MIDI-FILES ...
  Running test FINGERPRINTS ..
 Running test suite ALBUM
 Did 137 checks.
    Pass: 137 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

Of a thousand pieces, all were in key, 995 got somewhere, none was stuck, and 30 never remembered anything; 967 were good enough to choose from.  The ten in the transcript were chosen by their places on the shortlist, not by ear; yours should be.  The three Lisps agree on seed 7 to the last note.

Open the MIDI files in a notation program, such as MuseScore, to see the pieces as scores, or in a sequencer, to play them on better instruments than Joel's.

<ul class="pager">
  <li class="previous"><a href="/book/3-09-01-sound-in-software/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-09-03-joel/">Next &raquo;</a><li>
</ul>
