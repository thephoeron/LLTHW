<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-29-00-packaging-libs/">Packaging Lisp Libraries</a></li>
  <li class="active">Writing the Library</li>
</ol>

## Exercise 2.29.2

# Writing the Library


ASDF finds systems in a few standard places without being told: `~/common-lisp/`, searched as a tree, so a project in any directory under it is found, and `~/.local/share/common-lisp/source/`, as well as Quicklisp's `~/quicklisp/local-projects/`.  A library you're developing belongs in one of them, so that `asdf:load-system` and `ql:quickload` find it by name, from any directory, without pushing paths onto `asdf:*central-registry*`.  This chapter's library lives in `~/common-lisp/durations/`.  ASDF searches its places once, the first time it needs to, and remembers what it found, so a system created after that is found only once `asdf:clear-source-registry` makes it search again.

The library starts as a package, its code, and a system that loads them in order.  A *package*, in Lisp, is a namespace for symbols, and the library's interface is the symbols its package exports; a *system* is what ASDF loads; and a *library* is what you publish, one or more systems, which Quicklisp calls a project.  Keeping the three words apart will save a lot of confusion in this chapter.

`parse-duration` reads whole numbers, each followed by a unit, `w`, `d`, `h`, `m` or `s`, from longest to shortest, each unit once, with spaces between them allowed, and signals a `duration-error`, a kind of `parse-error`, saying where and why it stopped, for anything else.  `format-duration` writes the shortest string `parse-duration` reads as the same number.

Create `package.lisp`:

```lisp
(defpackage :durations
  (:use :cl)
  (:documentation "Read and write lengths of time as configuration files write them, such as 1h30m.")
  (:export #:parse-duration
           #:format-duration
           #:duration-error
           #:duration-error-string
           #:duration-error-position
           #:duration-error-problem))
```

Create `durations.lisp`:

```lisp
(in-package :durations)

(defparameter *units*
  '((#\w . 604800) (#\d . 86400) (#\h . 3600) (#\m . 60) (#\s . 1))
  "Each unit's letter and its length in seconds, from longest to shortest.")

(define-condition duration-error (parse-error)
  ((string :initarg :string :reader duration-error-string
           :documentation "The string that couldn't be read as a duration.")
   (position :initarg :position :reader duration-error-position
             :documentation "The index in the string where reading stopped.")
   (problem :initarg :problem :reader duration-error-problem
            :documentation "What was wrong there."))
  (:report (lambda (condition stream)
             (format stream "Can't read ~S as a duration, at position ~D: ~A."
                     (duration-error-string condition)
                     (duration-error-position condition)
                     (duration-error-problem condition))))
  (:documentation "A string that couldn't be read as a duration."))

(defun parse-duration (string)
  "Return the number of seconds STRING describes: whole numbers, each followed by a unit, w, d, h, m or s, from longest to shortest, such as \"1h30m\"."
  (let ((total 0)
        (index 0)
        (size (length string))
        (previous nil))
    (flet ((fail (problem)
             (error 'duration-error :string string :position index :problem problem)))
      (loop
        (loop while (and (< index size) (char= (char string index) #\Space))
              do (incf index))
        (when (= index size)
          (return))
        (multiple-value-bind (number end) (parse-integer string :start index :junk-allowed t)
          (unless number
            (fail "expected a whole number"))
          (when (minusp number)
            (fail "a duration can't be negative"))
          (setf index end)
          (let ((unit (and (< index size) (assoc (char-downcase (char string index)) *units*))))
            (unless unit
              (fail "expected a unit, w, d, h, m or s"))
            (when (and previous (>= (cdr unit) (cdr previous)))
              (fail "units go from longest to shortest, each once"))
            (setf previous unit)
            (incf total (* number (cdr unit)))
            (incf index))))
      (unless previous
        (fail "expected a number and a unit"))
      total)))

(defun format-duration (seconds)
  "Return the shortest string PARSE-DURATION reads as SECONDS, a non-negative integer, such as \"1h30m\" for 5400."
  (check-type seconds (integer 0))
  (if (zerop seconds)
      "0s"
      (with-output-to-string (out)
        (loop for (letter . size) in *units*
              do (multiple-value-bind (count rest) (floor seconds size)
                   (when (plusp count)
                     (format out "~D~C" count letter))
                   (setf seconds rest))))))
```

Create `durations.asd`:

```lisp
(defsystem "durations"
  :serial t
  :components ((:file "package")
               (:file "durations")))
```

### In the REPL

```lisp
(asdf:find-system "durations" nil)

(asdf:clear-source-registry)

(asdf:find-system "durations" nil)

(asdf:system-source-directory "durations")

(asdf:load-system "durations")

(durations:parse-duration "1h30m")

(durations:parse-duration "2d 4h")

(durations:format-duration 5400)

(durations:format-duration 90061)

(durations:format-duration (durations:parse-duration "36h"))

(durations:parse-duration "30m1h")

(durations:parse-duration "5 minutes")

(handler-case (durations:parse-duration "-5s")
  (parse-error (condition) (princ-to-string condition)))
```

### What You Should See

```lisp
* (asdf:find-system "durations" nil)
#<ASDF/SYSTEM:SYSTEM "durations">

* (asdf:clear-source-registry)

* (asdf:find-system "durations" nil)
#<ASDF/SYSTEM:SYSTEM "durations">

* (asdf:system-source-directory "durations")
#P"/home/you/common-lisp/durations/"

* (asdf:load-system "durations")
T

* (durations:parse-duration "1h30m")
5400

* (durations:parse-duration "2d 4h")
187200

* (durations:format-duration 5400)
"1h30m"

* (durations:format-duration 90061)
"1d1h1m1s"

* (durations:format-duration (durations:parse-duration "36h"))
"1d12h"

* (durations:parse-duration "30m1h")
;; Error (PARSE-ERROR): Can't read "30m1h" as a duration, at position 4: units go from longest to shortest, each once.

* (durations:parse-duration "5 minutes")
;; Error (PARSE-ERROR): Can't read "5 minutes" as a duration, at position 1: expected a unit, w, d, h, m or s.

* (handler-case (durations:parse-duration "-5s")
    (parse-error (condition) (princ-to-string condition)))
"Can't read \"-5s\" as a duration, at position 0: a duration can't be negative."
```

ASDF hadn't seen the new system at first, since it had already searched `~/common-lisp/` before the directory existed; once told to search again, it found it, in the directory you put it in, and loaded it.

An hour and a half is 5400 seconds, and two days and four hours is 187200, and the other direction gives back the shortest strings for them: 36 hours writes as `1d12h`, which reads back as the same 129600 seconds.  `30m1h` puts its units out of order, and `5 minutes` has a unit `parse-duration` doesn't know, and each error says where it stopped, counting from 0.  Because `duration-error` is a `parse-error`, a caller can handle it as one, without knowing this library's conditions, as the last form did.

<ul class="pager">
  <li class="previous"><a href="/book/2-29-01-useful/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-29-03-metadata/">Next &raquo;</a><li>
</ul>
