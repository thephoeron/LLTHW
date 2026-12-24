<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Agent-Oriented Programming</li>
</ol>

## Exercise 2.1.19

# Agent-Oriented Programming


An *agent* is a part of a program that perceives its environment, decides what to do, and acts, over and over, with state and goals of its own.  *Agent-oriented programming* builds a program out of agents, the way object-oriented programming builds it out of objects, and the difference is who's in charge: you call an object's methods, but an agent decides for itself what to do next, from what it perceives and what it wants.

The simplest agent is a thermostat.  It perceives one thing, the temperature, wants one thing, a target, and can do two things: turn the heater on or off.  Here is one, with a tiny simulated room for it to live in.

### In the REPL

```lisp
(defstruct thermostat
  "An agent that wants the room at TARGET, and remembers whether its
heater is on."
  (target 20) (heater-on nil))

(defun decide (agent temperature)
  "Return what AGENT wants to do, given the TEMPERATURE it perceives."
  (cond ((< temperature (- (thermostat-target agent) 1)) :heat)
        ((> temperature (+ (thermostat-target agent) 1)) :rest)
        (t (if (thermostat-heater-on agent) :heat :rest))))

(defun act (agent action)
  "Carry out ACTION, and remember it."
  (setf (thermostat-heater-on agent) (eq action :heat))
  action)

(defun simulate (agent temperature steps)
  "Run AGENT in a room that starts at TEMPERATURE for STEPS steps, and
return what it perceived and did at each step."
  (loop repeat steps
        for action = (act agent (decide agent temperature))
        collect (list temperature action)
        do (incf temperature (if (eq action :heat) 3/2 -1))))

(simulate (make-thermostat :target 20) 16 10)
```

### What You Should See

```lisp
* (defstruct thermostat
    "An agent that wants the room at TARGET, and remembers whether its
heater is on."
    (target 20) (heater-on nil))
THERMOSTAT

* (defun decide (agent temperature)
    "Return what AGENT wants to do, given the TEMPERATURE it perceives."
    (cond ((< temperature (- (thermostat-target agent) 1)) :heat)
          ((> temperature (+ (thermostat-target agent) 1)) :rest)
          (t (if (thermostat-heater-on agent) :heat :rest))))
DECIDE

* (defun act (agent action)
    "Carry out ACTION, and remember it."
    (setf (thermostat-heater-on agent) (eq action :heat))
    action)
ACT

* (defun simulate (agent temperature steps)
    "Run AGENT in a room that starts at TEMPERATURE for STEPS steps, and
return what it perceived and did at each step."
    (loop repeat steps
          for action = (act agent (decide agent temperature))
          collect (list temperature action)
          do (incf temperature (if (eq action :heat) 3/2 -1))))
SIMULATE

* (simulate (make-thermostat :target 20) 16 10)
((16 :HEAT) (35/2 :HEAT) (19 :HEAT) (41/2 :HEAT) (22 :REST) (21 :REST)
 (20 :REST) (19 :REST) (18 :HEAT) (39/2 :HEAT))
```

The thermostat heats from 16 until it's more than a degree above its target, rests until the room has cooled to more than a degree below, and heats again, so the room swings around 20 without the agent ever being told when to switch.  The middle case of `decide` is what keeps it from flicking the heater on and off at every step: inside the band around its target, it keeps doing what it was doing, which is why it needs to remember its state.

Every agent, from a thermostat to a team of robots, has the same loop at its heart, perceive, decide, act, and the interesting part is always the decision.  Chapter 2.14 covers agent-oriented programming in full: agents with beliefs, desires and intentions, agents that plan, and many agents that cooperate by sending each other messages, up to, but not including, the agents built on large language models, which Part Three takes up.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-18-logic/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-20-constraints/">Next &raquo;</a><li>
</ul>
