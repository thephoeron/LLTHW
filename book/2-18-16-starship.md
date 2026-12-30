<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-18-00-probabilistic/">Probabilistic Programming</a></li>
  <li class="active">Diagnosing a Starship</li>
</ol>

## Exercise 2.18.16

# Diagnosing a Starship


Gay Deceiver has two alarms and a thrust gauge.  When something goes wrong, the crew sees which alarms are sounding and what the gauge reads, and wants to know what's broken.  The causes and their effects are known, roughly, from experience: how often each part fails, how often each alarm sounds for each fault, and what thrust each fault leaves.  That's a generative model, from fault to evidence, and inference turns it round, from evidence to fault, which is *diagnosis*, one of the oldest uses of probabilistic reasoning.

The numbers are this exercise's invention, not the book's.  A healthy ship is by far the most likely state, and false alarms happen; a failing fuel pump usually sets off the pressure alarm and cuts thrust; a failing drive usually sets off the temperature alarm and cuts thrust more; and a failing sensor sets off alarms at random, without touching thrust at all.

Create `gay-deceiver.lisp`:

```lisp
;;;; gay-deceiver.lisp --- diagnosing Gay Deceiver, stated in Hindsight, from model.lisp

(defparameter *faults* '(none fuel-pump sensor drive)
  "The states the ship can be in.")

(defparameter *fault-chances* '(90/100 4/100 4/100 2/100)
  "How likely each of *FAULTS* is, before anything is observed.")

(defparameter *alarm-chances*
  '((none (pressure 1/50) (temperature 1/50))
    (fuel-pump (pressure 9/10) (temperature 1/5))
    (sensor (pressure 3/5) (temperature 1/2))
    (drive (pressure 3/10) (temperature 4/5)))
  "For each fault, how likely each alarm is to sound.")

(defparameter *thrust* '((none 100) (fuel-pump 70) (sensor 100) (drive 50))
  "For each fault, the thrust it leaves, as a percentage of normal.")

(defun alarm-chance (fault alarm)
  "Return how likely ALARM is to sound when the ship has FAULT."
  (second (assoc alarm (rest (assoc fault *alarm-chances*)))))

(defun expected-thrust (fault)
  "Return the thrust the ship has with FAULT, as a percentage of normal."
  (second (assoc fault *thrust*)))

(defun diagnosis (pressure temperature thrust)
  "Return a model of the ship's fault, given whether the PRESSURE and TEMPERATURE alarms are
sounding, and the THRUST the gauge reads, which is accurate to within about 10."
  (model ((fault (categorical *faults* *fault-chances*))
          (pressure-alarm (flip (alarm-chance fault 'pressure)))
          (temperature-alarm (flip (alarm-chance fault 'temperature))))
    (:weigh (gaussian-density thrust (expected-thrust fault) 10))
    (:observe (eq pressure-alarm pressure))
    (:observe (eq temperature-alarm temperature))
    (:return fault)))
```

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "prob.lisp")

(load "model.lisp")

(load "gay-deceiver.lisp")

(rounded (query (diagnosis nil nil 100)))

(rounded (query (diagnosis t nil 100)))

(rounded (query (diagnosis t nil 72)))

(rounded (query (diagnosis t t 55)))

(rounded (query (diagnosis t t 98)))

(rounded (query (diagnosis t nil 72) :method :weighting :samples 5000))
```

### What You Should See

```lisp
* (ql:quickload "cl-isaac" :silent t)
("cl-isaac")

* (load "prob.lisp")
T

* (load "model.lisp")
T

* (load "gay-deceiver.lisp")
T

* (rounded (query (diagnosis nil nil 100)))
((NONE . 0.991) (SENSOR . 0.009) (FUEL-PUMP . 0.0) (DRIVE . 0.0))

* (rounded (query (diagnosis t nil 100)))
((NONE . 0.589) (SENSOR . 0.401) (FUEL-PUMP . 0.011) (DRIVE . 0.0))

* (rounded (query (diagnosis t nil 72)))
((FUEL-PUMP . 0.976) (NONE . 0.012) (SENSOR . 0.008) (DRIVE . 0.004))

* (rounded (query (diagnosis t t 55)))
((DRIVE . 0.644) (FUEL-PUMP . 0.356) (SENSOR . 0.0) (NONE . 0.0))

* (rounded (query (diagnosis t t 98)))
((SENSOR . 0.96) (NONE . 0.029) (FUEL-PUMP . 0.012) (DRIVE . 0.0))

* (rounded (query (diagnosis t nil 72) :method :weighting :samples 5000))
((FUEL-PUMP . 0.975) (NONE . 0.014) (SENSOR . 0.008) (DRIVE . 0.003))
```

With no alarms and full thrust, the ship is almost certainly healthy.  The pressure alarm alone, with full thrust, is still most likely a false alarm on a healthy ship, because healthy ships are so common, but it raises a failing sensor from 4% to about 40%; it's hardly ever the fuel pump, which would have cut the thrust.  The same alarm with thrust at 72 is a fuel pump, almost beyond doubt.  Both alarms with thrust at 55 is probably the drive, though a fuel pump that set off the temperature alarm too is a real possibility; both alarms with full thrust is the sensor.

The program answers questions nobody wrote rules for.  There's no rule saying "pressure alarm and full thrust means check the sensor": that follows from the model, by inference, and if the fault rates or the gauge change, the diagnosis changes with them, by changing one number.  Weighting, with 5,000 runs, came close to the exact answer here; the evidence isn't rare, so most runs counted for something.

The `:weigh` clause is written first, and the observations after it, but the compiled model checks them in the order their variables are bound: the weight right after `fault`, then each observation after its alarm.

<ul class="pager">
  <li class="previous"><a href="/book/2-18-15-checking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-18-17-testing/">Next &raquo;</a><li>
</ul>
