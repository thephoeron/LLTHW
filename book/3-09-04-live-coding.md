<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-09-00-audio/">Generative Audio</a></li>
  <li class="active">Changing It While It Plays</li>
</ol>

## Extra Credit Project 3.9.4

# Changing It While It Plays

<!-- Replayed on 2026-12-31 with SBCL 2.7.0 and the 2026-12-26 Quicklisp dist, with SuperCollider 3.13.0 and JACK 1.9.21, as Ubuntu 24.04 packages them, as an ordinary user, against a snapshot of the finished project.  The workspace has no sound card, so JACK ran with its dummy driver, started by a hidden shell command, and the session was recorded from SuperCollider's outputs with jack_rec, started by another; the recording was 34 seconds long, and its loudest sample was about 0.6.  SuperCollider's messages about memory locking and real-time scheduling are the dummy driver's, as an ordinary user without real-time privileges, and won't appear on a system set up for audio.  Not tried: SuperCollider on macOS and Windows, where CL-Collider finds scsynth in its usual place, and doesn't need JACK; TODO(verify). -->

*Live coding* turns the program into the instrument and the REPL into the stage: you write the code that's playing while it plays, and the audience watches you do it, mistakes and all, since the code is usually projected behind you.  Lisp, where you can redefine anything without stopping, is made for it, and people have played concerts in it for decades.

The catch is the deadline from the Case Study.  If the Lisp that you're typing into is also the one making the sound, then everything you do, every compile and every garbage collection, competes with the sound card, as Stage 11 found.  **SuperCollider** (GPL), by James McCartney, solves that by splitting in two: an audio server, `scsynth`, that does nothing but make sound, in C++, from instruments that it's been sent as *synth definitions*, and a client, which sends it messages saying what to play, and when.  The client can be anything that speaks Open Sound Control, and **CL-Collider** makes Lisp one: it compiles synth definitions written in Lisp, starts the server, and sends it messages; **CL-Patterns** describes sequences as patterns, in the style of SuperCollider's own, and plays them on a clock, in time with each other.  Nothing you do in the REPL can make the server stutter.

In this Extra Credit Project, you'll send Joel's rhythms, habits and harmonies to SuperCollider, and change them while they play.

You'll need SuperCollider installed, as Ubuntu's `supercollider-server`, or from its website on macOS and Windows.  On Linux, it talks to the sound card through **JACK**, a sound server for music, which has to be running first; QjackCtl starts it, or `jackd` on the command line, and `sc:jack-connect` connects SuperCollider to your speakers.

### In the File

The live-coding system is a system of its own, since nothing else in Joel needs SuperCollider.  Add it to `joel.asd`:

```lisp
(asdf:defsystem "joel/collider"
  :description "Joel's rhythms, habits and harmonies, played live by SuperCollider."
  :depends-on ("joel" "cl-collider" "cl-patterns/supercollider")
  :components ((:module "src"
                :components ((:file "collider")))))
```

Create `src/collider.lisp`.  The three synths are Joel's string, bell and drum again, written as SuperCollider's unit generators instead of Lisp loops: SuperCollider's `Pluck` is Karplus and Strong's string, with its own tuning, and the others are the same ideas as Stage 3's, with SuperCollider's envelopes, which free each synth when it's done.  The functions after them turn Joel's ideas into lists that CL-Patterns can play: a Euclidean rhythm as the time from each beat to the next, a tune from habits as keys, and chords that keep the rules as lists of keys, which CL-Patterns plays as chords.

```lisp
;;;; src/collider.lisp
;;;;
;;;; Changing it while it plays: Joel's rhythms, habits and harmonies,
;;;; sent to SuperCollider with CL-Collider and CL-Patterns.

(defpackage #:joel/collider
  (:use #:cl)
  (:local-nicknames (#:sc #:cl-collider)
                    (#:p #:cl-patterns))
  (:export
   #:start-collider
   #:stop-collider
   #:euclid-durations
   #:tune-keys
   #:chord-keys))

(in-package #:joel/collider)

;;; Instruments, as SuperCollider synths

(defun define-synths ()
  "Define Joel's instruments on the SuperCollider server: a plucked string, a bell and a drum, each freeing itself when it's done."
  (sc:defsynth joel-string ((freq 440) (amp 0.3) (pan 0) (out 0))
    ;; SuperCollider's own Karplus-Strong string.
    (let* ((env (sc:env-gen.kr (sc:env-perc 0.001 4) :act :free))
           (sig (sc:pluck.ar (sc:white-noise.ar amp) 1 0.2 (/ 1 freq) 4 0.3)))
      (sc:out.ar out (sc:pan2.ar (* env sig) pan))))
  (sc:defsynth joel-bell ((freq 440) (amp 0.2) (pan 0) (out 0))
    ;; A sine wave whose phase is bent by another at 1.4 times its frequency.
    (let* ((env (sc:env-gen.kr (sc:env-perc 0.005 3) :act :free))
           (sig (sc:sin-osc.ar freq (* 4 env (sc:sin-osc.ar (* 1.4 freq))) (* amp env))))
      (sc:out.ar out (sc:pan2.ar sig pan))))
  (sc:defsynth joel-drum ((freq 50) (amp 0.5) (pan 0) (out 0))
    ;; A sine wave falling from three times its pitch.
    (let* ((env (sc:env-gen.kr (sc:env-perc 0.001 0.5) :act :free))
           (pitch (* freq (+ 1 (* 2 (sc:env-gen.kr (sc:env-perc 0 0.05))))))
           (sig (sc:sin-osc.ar pitch 0 (* amp env))))
      (sc:out.ar out (sc:pan2.ar sig pan)))))

(defun start-collider (&key (tempo 100))
  "Start the SuperCollider server, define Joel's instruments, and start CL-Patterns' clock at TEMPO beats a minute."
  ;; CL-Collider writes the synths' definitions here, and SuperCollider reads them.
  (ensure-directories-exist sc:*sc-synthdefs-path*)
  (p:backend-start 'p:supercollider)
  (define-synths)
  (p:start-clock-loop :tempo (/ tempo 60)))

(defun stop-collider ()
  "Stop every pattern, and the SuperCollider server."
  (p:stop t)
  (p:backend-stop 'p:supercollider))

;;; Joel's ideas, as patterns

(defun euclid-durations (beats steps &key (step 1/4))
  "Return how long each beat of Joel's even rhythm of BEATS in STEPS lasts, each step STEP beats long, as CL-Patterns wants a rhythm: the time from one beat to the next."
  (let ((places (loop for hit in (joel:euclid beats steps)
                      for i from 0
                      unless (zerop hit) collect i)))
    (mapcar (lambda (here next) (* step (- next here)))
            places
            (append (rest places) (list (+ steps (first places)))))))

(defun tune-keys (count &key (seed 1) (tonic 62) (mode :dorian) (tunes (list (cons joel:*frere-jacques* 2)
                                                                             (cons joel:*twinkle* 1))))
  "Return the keys of COUNT notes of a tune made from the habits of TUNES, a list of (TUNE . WEIGHT), from SEED, starting as the first of them starts."
  (joel:with-seed (seed)
    (mapcar (lambda (degree) (joel:degree-key degree tonic mode))
            (joel:follow-habits (joel:mix-habits tunes :memory 2) (subseq (car (first tunes)) 0 2)
                                count))))

(defun chord-keys (count &key (seed 1) (tonic 62) (mode :dorian))
  "Return COUNT chords in four voices that keep the rules, from SEED, each a list of keys."
  (joel:with-seed (seed)
    (nth-value 1 (joel:harmonize count :tonic tonic :mode mode :end '(4 0)))))
```

### In the REPL

Start SuperCollider, and connect it to your speakers.  Then, one form at a time, with a pause to listen after each, start the drums; add a tune; add chords; and, while they play, change the tune to one made from *Twinkle, Twinkle* alone, twice as fast, and the drums to five beats in eight.  A changed pattern waits for its current loop to end, and then plays its new definition, so everything stays in time.  Then end each pattern at the end of its loop, and stop the server:

```lisp
(ql:quickload "joel/collider")

(in-package :joel/collider)

(start-collider :tempo 100)

(sc:jack-connect)

(euclid-durations 3 8)

(tune-keys 8)

(first (chord-keys 8))

(p:pb :drums :instrument :joel-drum :freq 55 :amp 0.6
      :dur (p:pseq (euclid-durations 3 8) :inf) :play-quant 4)

(p:play :drums)

(sleep 4)

(p:pb :tune :instrument :joel-string :amp 0.3 :pan 0.2 :dur 1/2
      :midinote (p:pseq (tune-keys 16) :inf)
      :play-quant 4)

(p:play :tune)

(sleep 6)

(p:pb :chords :instrument :joel-bell :amp 0.04 :pan -0.3 :dur 4
      :midinote (p:pseq (chord-keys 8) :inf)
      :play-quant 4)

(p:play :chords)

(sleep 6)

(p:pb :tune :instrument :joel-string :amp 0.3 :pan 0.2 :dur 1/4
      :midinote (p:pseq (tune-keys 32 :seed 2 :tunes (list (cons joel:*twinkle* 1))) :inf)
      :play-quant 4)

(p:pb :drums :instrument :joel-drum :freq 55 :amp 0.6
      :dur (p:pseq (euclid-durations 5 8) :inf) :play-quant 4)

(sleep 10)

(mapcar #'p:end '(:drums :tune :chords))

(sleep 4)

(stop-collider)
```

### What You Should See

```
* (ql:quickload "joel/collider")
To load "joel/collider":
  Load 1 ASDF system:
    joel/collider
; Loading "joel/collider"
..................................................
[package joel]....................................
[package ieee-floats].............................
[package osc].....................................
[package split-sequence]..........................
[package usocket].................................
[package sc-osc]..................................
[package pileup]..................................
[package flexi-streams]...........................
..................................................
..................................................
..................................................
[package dref-ext]................................
[package dref]....................................
[package dref-ext]................................
[package dref]....................................
[package mgl-pax-pln].............................
[package mgl-pax].................................
[package mgl-pax].................................
[package editor-hints.named-readtables]...........
[package cl-ppcre]................................
..................................................
[package org.shirakumo.precise-time]..............
[package cl-collider].............................
[package sc-user].................................
..................................................
..................................................
[package trivial-types]...........................
[package local-time]..............................
..................................................
[package trivial-do]..............................
..................................................
[package joel/collider]
("joel/collider")

* (in-package :joel/collider)
#<PACKAGE "JOEL/COLLIDER">

* (start-collider :tempo 100)
Cannot lock down 107341340 byte memory area (Cannot allocate memory)
JackDriver: client name is 'SuperCollider'
SC_AudioDriver: sample rate = 44100.000000, driver's block size = 1024
Cannot use real-time scheduling (RR/5) (1: Operation not permitted)
JackClient::AcquireSelfRealTime error
SuperCollider 3 server ready.
Zeroconf: failed to create client: Daemon not running
#<P::CLOCK :TEMPO 5/3 (100 BPM) :BEAT 0.1>

* (sc:jack-connect)
JackDriver: max output latency 46.4 ms
NIL

* (euclid-durations 3 8)
(3/4 3/4 1/2)

* (tune-keys 8)
(62 64 65 62 65 67 69 65)

* (first (chord-keys 8))
(74 65 57 50)

* (p:pb :drums :instrument :joel-drum :freq 55 :amp 0.6
        :dur (p:pseq (euclid-durations 3 8) :inf) :play-quant 4)
(P:PDEF :DRUMS)

* (p:play :drums)
#<P::TASK :ITEM #<P:PDEF-PSTREAM :DRUMS>>

* (sleep 4)
NIL

* (p:pb :tune :instrument :joel-string :amp 0.3 :pan 0.2 :dur 1/2
        :midinote (p:pseq (tune-keys 16) :inf)
        :play-quant 4)
(P:PDEF :TUNE)

* (p:play :tune)
#<P::TASK :ITEM #<P:PDEF-PSTREAM :TUNE>>

* (sleep 6)
NIL

* (p:pb :chords :instrument :joel-bell :amp 0.04 :pan -0.3 :dur 4
        :midinote (p:pseq (chord-keys 8) :inf)
        :play-quant 4)
(P:PDEF :CHORDS)

* (p:play :chords)
#<P::TASK :ITEM #<P:PDEF-PSTREAM :CHORDS>>

* (sleep 6)
NIL

* (p:pb :tune :instrument :joel-string :amp 0.3 :pan 0.2 :dur 1/4
        :midinote (p:pseq (tune-keys 32 :seed 2 :tunes (list (cons joel:*twinkle* 1))) :inf)
        :play-quant 4)
(P:PDEF :TUNE)

* (p:pb :drums :instrument :joel-drum :freq 55 :amp 0.6
        :dur (p:pseq (euclid-durations 5 8) :inf) :play-quant 4)
(P:PDEF :DRUMS)

* (sleep 10)
NIL

* (mapcar #'p:end '(:drums :tune :chords))
(NIL NIL NIL)

* (sleep 4)
NIL

* (stop-collider)
#<P:SUPERCOLLIDER {1201319063}>
```

In the REPL, a pattern's definition returns at once, and the music changes at the end of its loop: the drums after three beats or so, the tune after eight.  The two sleeps of six seconds are where you'd be listening, and thinking about what to change next.

Now do it for real: start from an empty file, record five minutes, with QjackCtl or your sound card's own recorder, and listen back.  Some things to try:

* Write a fourth pattern, of the fern from Stage 8, on the bell, an octave up.
* Change the tempo while it plays, with `(setf (p:tempo p:*clock*) 120/60)`.
* Define a new synth while it plays, say a wind from Stage 10 with SuperCollider's `lpf.ar` on `white-noise.ar`, and add a pattern that plays it.

<ul class="pager">
  <li class="previous"><a href="/book/3-09-03-joel/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-09-05-breeding-an-instrument/">Next &raquo;</a><li>
</ul>
