<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-30-00-review/">Term Project: Part Two in Review</a></li>
  <li class="active">The Crew as Agents</li>
</ol>

## Exercise 2.30.14

# The Crew as Agents


This is the first exercise of Challenge Three, The Ship Underway.  A watch bill is a plan; standing the watches is the crew's work, and each trooper does it on their own, which makes each of them an *agent*, in Chapter 2.14's sense: something that perceives its situation, decides, and acts, on its own thread of control.  A trooper's agent here is simple, a reactive agent with one rule, but it's a real one: it stands its watch, adding the watch's hours to its own, perceives how tired it is now, and decides what to report, all quiet, or a request for relief.

Each trooper on a watch stands it in a thread of their own, with Bordeaux Threads, from Chapter 2.9, and `stand-watches` joins each watch's threads before starting the next, since the next watch begins when this one ends.  `join-thread` returns each thread's value, its report, in the order the threads were made, which is the order of the stations, so the reports come back in a fixed order however the threads were scheduled.  Each trooper's hours are touched only by their own thread, and the log they all write to has its lock, from Exercise 2.30.4.

Create `watch.lisp`:

```lisp
(in-package :watch-bill)

(defun stand-watch (member station)
  "Stand one watch at STATION as MEMBER, an agent: add the watch's hours, then decide what to report."
  (incf (hours member) *watch-hours*)
  (if (>= (hours member) *fatigue-limit*)
      (format nil "~(~A~) at ~(~A~): requesting relief, ~D hours on watch" (name member) station (hours member))
      (format nil "~(~A~) at ~(~A~): all quiet" (name member) station)))

(defun stand-watches (bill)
  "Stand each watch of BILL in turn, with a thread for each crew member on it, and return their reports, in order."
  (loop for watch in *watches*
        nconc (mapcar #'bt:join-thread
                      (loop for (station) in *stations*
                            for member = (find-crew (on-duty bill watch station))
                            collect (let ((member member)
                                          (station station))
                                      (bt:make-thread (lambda () (stand-watch member station))
                                                      :name (format nil "~(~A~)" (name member))))))))
```

Add the component `watch` to `watch-bill.asd`, after `plan`.

Add to the exports in `package.lisp`:

```lisp
#:stand-watches
```

### In the REPL

```lisp
(ql:quickload "watch-bill" :silent t)

(in-package :watch-bill)

(load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))

(defparameter *today* (plan-day))

(stand-watches *today*)

(mapcar (lambda (member) (list (name member) (hours member))) *crew*)

(standing-candidates 'bridge)

(plan-day)

(count 'hours *changes* :key #'second)
```

### What You Should See

```lisp
* (ql:quickload "watch-bill" :silent t)
("watch-bill")

* (in-package :watch-bill)
#<PACKAGE "WATCH-BILL">

* (load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))
T

* (defparameter *today* (plan-day))
*TODAY*

* (stand-watches *today*)
("carmen at bridge: all quiet" "ace at engines: all quiet"
 "rasczak at bridge: all quiet" "flores at engines: all quiet"
 "carmen at bridge: requesting relief, 8 hours on watch"
 "ace at engines: requesting relief, 8 hours on watch"
 "rico at bridge: all quiet"
 "flores at engines: requesting relief, 8 hours on watch"
 "rasczak at bridge: requesting relief, 8 hours on watch"
 "jelal at engines: all quiet"
 "rico at bridge: requesting relief, 8 hours on watch"
 "shujumi at engines: all quiet")

* (mapcar (lambda (member) (list (name member) (hours member))) *crew*)
((RASCZAK 8) (JELAL 4) (CARMEN 8) (ACE 8) (SHUJUMI 4) (RICO 8) (FLORES 8))

* (standing-candidates 'bridge)
NIL

* (plan-day)
NIL

* (count 'hours *changes* :key #'second)
19
```

Twelve reports, two for each watch, in the watch bill's order: each trooper reported all quiet after their first watch, and asked to be relieved after their second, at eight hours, the fatigue limit.  The crew's hours afterwards are the plan's hours, eight for the five who stood two watches, and four for Jelal and Shujumi, who stood one each.  With the pilots who stood today tired, nobody can stand the bridge, and there's no plan for another day until the hours are reset, which a new day would do.

Every one of those changes to the troopers' hours is in the log: nineteen entries for hours, seven from mustering the crew, and twelve made by twelve threads, one at a time under the log's lock.

### Your Own Schedule

Make your people agents that carry out your plan, each in a thread, perceiving what the work does to them and reporting it.  Decide what each should do when a rule is about to be broken.

<ul class="pager">
  <li class="previous"><a href="/book/2-30-13-day/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-30-15-board/">Next &raquo;</a><li>
</ul>
