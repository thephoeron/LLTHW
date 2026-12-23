<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-conditions/">Conditions and Error Handling</a></li>
  <li class="active">Families of Conditions</li>
</ol>

## Exercise 1.19.15

# Families of Conditions

A condition type can have another one of yours as its parent.  Give all the conditions in a program one common ancestor, and whoever uses your program can choose how much detail they want: catch one problem by name, or catch everything that your program could signal, and nothing else.

### In the REPL

```lisp
(define-condition camp-trouble (error)
  ((place :initarg :place :reader camp-trouble-place))
  (:documentation "The parent of everything that can go wrong at camp.")
  (:report (lambda (condition stream)
             (format stream "There's trouble at ~A."
                     (camp-trouble-place condition)))))

(define-condition stobor-attack (camp-trouble)
  ()
  (:documentation "Signalled when stobor get in."))

(define-condition flood (camp-trouble)
  ((depth :initarg :depth :reader flood-depth))
  (:documentation "Signalled when the creek rises."))

(subtypep 'flood 'camp-trouble)

(defun check-camp (sign)
  (case sign
    (:tracks (error 'stobor-attack :place "the gate"))
    (:rain (error 'flood :place "the cave" :depth 2))
    (t :all-quiet)))

(defun night-watch (sign)
  (handler-case (check-camp sign)
    (flood (condition)
      (list :climb (1+ (flood-depth condition))))
    (camp-trouble (condition)
      (format nil "Wake up!  ~A" condition))))

(night-watch :stars)

(night-watch :rain)

(night-watch :tracks)

(define-condition sunset ()
  ()
  (:documentation "Not trouble at all, but worth announcing."))

(signal 'sunset)

(handler-case (signal 'sunset)
  (error () :trouble)
  (sunset () :light-the-fire))
```

### What You Should See

```lisp
* (define-condition camp-trouble (error)
    ((place :initarg :place :reader camp-trouble-place))
    (:documentation "The parent of everything that can go wrong at camp.")
    (:report (lambda (condition stream)
               (format stream "There's trouble at ~A."
                       (camp-trouble-place condition)))))
CAMP-TROUBLE

* (define-condition stobor-attack (camp-trouble)
    ()
    (:documentation "Signalled when stobor get in."))
STOBOR-ATTACK

* (define-condition flood (camp-trouble)
    ((depth :initarg :depth :reader flood-depth))
    (:documentation "Signalled when the creek rises."))
FLOOD

* (subtypep 'flood 'camp-trouble)
T
T

* (defun check-camp (sign)
    (case sign
      (:tracks (error 'stobor-attack :place "the gate"))
      (:rain (error 'flood :place "the cave" :depth 2))
      (t :all-quiet)))
CHECK-CAMP

* (defun night-watch (sign)
    (handler-case (check-camp sign)
      (flood (condition)
        (list :climb (1+ (flood-depth condition))))
      (camp-trouble (condition)
        (format nil "Wake up!  ~A" condition))))
NIGHT-WATCH

* (night-watch :stars)
:ALL-QUIET

* (night-watch :rain)
(:CLIMB 3)

* (night-watch :tracks)
"Wake up!  There's trouble at the gate."

* (define-condition sunset ()
    ()
    (:documentation "Not trouble at all, but worth announcing."))
SUNSET

* (signal 'sunset)
NIL

* (handler-case (signal 'sunset)
    (error () :trouble)
    (sunset () :light-the-fire))
:LIGHT-THE-FIRE
```

`stobor-attack` and `flood` inherit everything from `camp-trouble`: its `place` slot, the reader for it, and its report.  `stobor-attack` adds nothing at all, and it's still worth having, because its name is what a handler will look for.  `flood` adds a slot of its own.

`night-watch` knows what to do about a flood, so it asks for that first.  Its second clause takes any other camp trouble.  If you add a new kind of trouble next month, `night-watch` will handle it without a change.  Compare that with a clause for `error`, which would also catch the kind of misspelling that you learned to let go in Exercise 1.19.6.

The parent you choose tells people how seriously to take your condition:

* `error`, for a problem that the program can't ignore.
* `warning`, for something that a person should know about, though the program can carry on without them.
* `condition`, the default when you leave the list empty, for something that isn't a problem.

`sunset` is the last kind.  `signal` announces it, and if nobody's interested, life goes on.  A handler for `error` never sees it, because it isn't one.  Conditions like this let a long-running function report what it's doing, without knowing or caring who's listening.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-14-define-condition/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-16-error-or-value/">Next &raquo;</a><li>
</ul>
