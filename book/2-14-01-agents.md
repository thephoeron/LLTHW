<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-14-00-agent-oriented/">Agent-Oriented Programming</a></li>
  <li class="active">Agent-Oriented Programming</li>
</ol>

## Exercise 2.14.1

# Agent-Oriented Programming


An object, in Chapter 2.5's sense, has state and methods, and does something only when one of its methods is called.  In 1993, Yoav Shoham proposed a specialization: an *agent* is an object whose state is described in mental terms, as *beliefs* about the world, *capabilities*, the things it can do, and *commitments*, the things it has undertaken to do, and which runs on its own, deciding what to do next from its own state, rather than waiting to be called.  He called programming with such objects *agent-oriented programming*.

The difference is where control lives.  A thermostat object that's told "the temperature is 15 degrees" and returns "turn on the heat" is an object; a thermostat agent that watches the temperature, believes the house is cold, has the goal of keeping it warm, and turns on the heat itself, is an agent.  Minerva, who runs Lazarus Long's household on Secundus, is the second kind.

### In the REPL

```lisp
(defclass thermostat ()
  ((target :initarg :target :reader target :documentation "The temperature to keep, in degrees."))
  (:documentation "An object that answers questions about heating."))

(defmethod advice ((thermostat thermostat) temperature)
  "Return what THERMOSTAT advises at TEMPERATURE."
  (if (< temperature (target thermostat)) :heat :nothing))

(advice (make-instance 'thermostat :target 20) 15)

(defparameter *temperature* 15
  "The temperature in Lazarus Long's house.")

(defparameter *minerva*
  (let ((believes-cold nil) (actions '()))
    (lambda ()
      (setf believes-cold (< *temperature* 20))
      (when believes-cold
        (incf *temperature*)
        (push :heat actions))
      (reverse actions)))
  "A very small agent: each time it runs, it looks at the temperature, forms a belief, and acts on it.")

(loop repeat 8 do (funcall *minerva*))

*temperature*

(funcall *minerva*)
```

### What You Should See

```lisp
* (defclass thermostat ()
    ((target :initarg :target :reader target :documentation "The temperature to keep, in degrees."))
    (:documentation "An object that answers questions about heating."))
#<STANDARD-CLASS THERMOSTAT>

* (defmethod advice ((thermostat thermostat) temperature)
    "Return what THERMOSTAT advises at TEMPERATURE."
    (if (< temperature (target thermostat)) :heat :nothing))
#<STANDARD-METHOD ADVICE (THERMOSTAT T) {120C0B41B3}>

* (advice (make-instance 'thermostat :target 20) 15)
:HEAT

* (defparameter *temperature* 15
    "The temperature in Lazarus Long's house.")
*TEMPERATURE*

* (defparameter *minerva*
    (let ((believes-cold nil) (actions '()))
      (lambda ()
        (setf believes-cold (< *temperature* 20))
        (when believes-cold
          (incf *temperature*)
          (push :heat actions))
        (reverse actions)))
    "A very small agent: each time it runs, it looks at the temperature, forms a belief, and acts on it.")
*MINERVA*

* (loop repeat 8 do (funcall *minerva*))
NIL

* *temperature*
20

* (funcall *minerva*)
(:HEAT :HEAT :HEAT :HEAT :HEAT)
```

The thermostat object gave advice when it was asked, and did nothing else.  The agent, run eight times, looked at the world each time, formed its own belief about whether the house was cold, and acted, five times, until the house reached its target; after that, it believed the house was warm, and did nothing.  No one told it to heat the house: that came from its own belief and the goal built into it.  Each call returns the agent's actions so far, which is why the last one shows all five.

This agent is a closure, the smallest thing that has state and runs, and its "beliefs" are one variable.  The rest of the chapter makes each part real: an agent class with beliefs as data, a loop that runs it, goals and plans that are separate from the code that pursues them, and other agents to talk to.

<ul class="pager">
  <li class="previous"><a href="/book/2-14-00-agent-oriented/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-14-02-agents-as-objects/">Next &raquo;</a><li>
</ul>
