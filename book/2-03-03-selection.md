<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-03-00-structured/">Structured Programming</a></li>
  <li class="active">Selection</li>
</ol>

## Exercise 2.3.3

# Selection


Selection chooses one path from several, and then comes back.  Chapter 1.13 gave you the operators: `if` for two paths, `when` and `unless` for one, `cond` for a chain of tests, `case` for a choice by value, and `typecase` for a choice by type.  As structures, they share one property: whichever path runs, control comes out at the same place, after the whole form, with the value of the path that ran.

The variants with an `e` in front, `ecase` and `etypecase`, add a promise: one of the paths will run, or there's an error.  A `case` with no matching key quietly returns `NIL`, which is a path nobody wrote; an `ecase` makes the choice complete.

### In the REPL

```lisp
(defun hull-status (pressure)
  "Return a word for the hull's PRESSURE, in kilopascals."
  (cond ((< pressure 50) :breach)
        ((< pressure 95) :leaking)
        (t :sealed)))

(mapcar #'hull-status '(20 80 101))

(defun crew-duty (role)
  "Return the pre-flight duty of the crew member with ROLE."
  (ecase role
    (:pilot "Check the controls")
    (:engineer "Check the drive")
    (:computer "Check everything else")))

(crew-duty :pilot)

(case :cook
  (:pilot "Check the controls")
  (:engineer "Check the drive"))

(crew-duty :cook)

(defun describe-reading (reading)
  "Describe READING by its type."
  (etypecase reading
    (integer (format nil "~D, an exact count" reading))
    (float (format nil "~,2F, a measurement" reading))
    (string (format nil "a note: ~A" reading))))

(mapcar #'describe-reading '(3 98.6 "all clear"))
```

### What You Should See

```lisp
* (defun hull-status (pressure)
    "Return a word for the hull's PRESSURE, in kilopascals."
    (cond ((< pressure 50) :breach)
          ((< pressure 95) :leaking)
          (t :sealed)))
HULL-STATUS

* (mapcar #'hull-status '(20 80 101))
(:BREACH :LEAKING :SEALED)

* (defun crew-duty (role)
    "Return the pre-flight duty of the crew member with ROLE."
    (ecase role
      (:pilot "Check the controls")
      (:engineer "Check the drive")
      (:computer "Check everything else")))
CREW-DUTY

* (crew-duty :pilot)
"Check the controls"

* (case :cook
    (:pilot "Check the controls")
    (:engineer "Check the drive"))
NIL

* (crew-duty :cook)
;; Error (TYPE-ERROR): :COOK fell through ECASE expression. Wanted one of (:PILOT :ENGINEER :COMPUTER).

* (defun describe-reading (reading)
    "Describe READING by its type."
    (etypecase reading
      (integer (format nil "~D, an exact count" reading))
      (float (format nil "~,2F, a measurement" reading))
      (string (format nil "a note: ~A" reading))))
DESCRIBE-READING

* (mapcar #'describe-reading '(3 98.6 "all clear"))
("3, an exact count" "98.60, a measurement" "a note: all clear")
```

`hull-status` has three paths and one way out, and its `t` clause makes sure one of them always runs.  `crew-duty` uses `ecase` because every role on the ship should have a duty: when one doesn't, the error names the key and the keys it expected, and that error is a bug report about the program, not a silent `NIL` three functions later.  The plain `case` beside it shows the silent version.

A selection that covers every case is easier to reason about, because there's no hidden path where nothing happens.  When you write a `cond`, end it with a `t` clause, even one that signals an error; when you write a `case` or a `typecase` over a fixed set of possibilities, prefer the `e` version.  Either way, the structure has exactly the paths you can see.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-02-sequence/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-04-iteration/">Next &raquo;</a><li>
</ul>
