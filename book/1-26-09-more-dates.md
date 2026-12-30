<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-26-00-essential-libraries/">Essential Lisp Libraries</a></li>
  <li class="active">More Dates and Times</li>
</ol>

## Exercise 1.26.9

# More Dates and Times

Calendars and clocks are full of exceptions.  A calculation that seems simple enough, such as adding one month to a date, can have a different answer depending on the month, the year, and the time zone.  In this exercise, we will be looking at some of the most common exceptions, using the time in Toronto.

### In the REPL

```lisp
(ql:quickload "local-time" :silent t)

(local-time:reread-timezone-repository)

(defparameter *toronto*
  (local-time:find-timezone-by-location-name "America/Toronto"))

(defun show (timestamp)
  "Return TIMESTAMP as text, in Toronto's time."
  (local-time:format-timestring
   nil timestamp
   :format '(:year "-" (:month 2) "-" (:day 2) " "
             (:hour 2) ":" (:min 2) " " :timezone)
   :timezone *toronto*))

(defun toronto (year month day &optional (hour 0) (minute 0))
  "Return the timestamp for a time on a clock in Toronto."
  (local-time:encode-timestamp 0 0 minute hour day month year
                               :timezone *toronto*))

(show (local-time:timestamp+ (toronto 2026 1 31) 1 :month *toronto*))

(show (local-time:timestamp+
       (local-time:timestamp+ (toronto 2026 1 31) 1 :month *toronto*)
       1 :month *toronto*))

(defun hours-in (year month day)
  "Return how many hours there are in a day in Toronto."
  (/ (local-time:timestamp-difference
      (local-time:timestamp+ (toronto year month day) 1 :day *toronto*)
      (toronto year month day))
     3600))

(hours-in 2026 6 1)

(hours-in 2026 3 8)

(hours-in 2026 11 1)

(show (local-time:parse-timestring "2026-11-01T05:30:00Z"))

(show (local-time:parse-timestring "2026-11-01T06:30:00Z"))

(show (toronto 2026 3 8 2 30))
```

### What You Should See

```lisp
* (ql:quickload "local-time" :silent t)
("local-time")

* (local-time:reread-timezone-repository)
NIL

* (defparameter *toronto*
    (local-time:find-timezone-by-location-name "America/Toronto"))
*TORONTO*

* (defun show (timestamp)
    "Return TIMESTAMP as text, in Toronto's time."
    (local-time:format-timestring
     nil timestamp
     :format '(:year "-" (:month 2) "-" (:day 2) " "
               (:hour 2) ":" (:min 2) " " :timezone)
     :timezone *toronto*))
SHOW

* (defun toronto (year month day &optional (hour 0) (minute 0))
    "Return the timestamp for a time on a clock in Toronto."
    (local-time:encode-timestamp 0 0 minute hour day month year
                                 :timezone *toronto*))
TORONTO

* (show (local-time:timestamp+ (toronto 2026 1 31) 1 :month *toronto*))
"2026-02-28 00:00 EST"

* (show (local-time:timestamp+
         (local-time:timestamp+ (toronto 2026 1 31) 1 :month *toronto*)
         1 :month *toronto*))
"2026-03-28 00:00 EDT"

* (defun hours-in (year month day)
    "Return how many hours there are in a day in Toronto."
    (/ (local-time:timestamp-difference
        (local-time:timestamp+ (toronto year month day) 1 :day *toronto*)
        (toronto year month day))
       3600))
HOURS-IN

* (hours-in 2026 6 1)
24

* (hours-in 2026 3 8)
23

* (hours-in 2026 11 1)
25

* (show (local-time:parse-timestring "2026-11-01T05:30:00Z"))
"2026-11-01 01:30 EDT"

* (show (local-time:parse-timestring "2026-11-01T06:30:00Z"))
"2026-11-01 01:30 EST"

* (show (toronto 2026 3 8 2 30))
"2026-03-08 03:30 EDT"
```

There is no 31st of February, so when you add one month to January 31st, you get the last day of February.  When you add another month to that, you get March 28th, and not March 31st, because there is nothing left in the timestamp to say which day you originally started from.  For anything that repeats every month, such as a bill, you can avoid this by always adding the total number of months to the first date.

Most days have 24 hours, but the day that Toronto switches to daylight saving time in March only has 23, and the day it switches back in November has 25.  By adding `1 :day` and specifying the time zone, you get the same time on the next day in either case.  If you were to add 86,400 seconds instead, the result would be off by an hour twice a year.

The day in November also has two different times that look the same on a clock.  Even though the two timestamps in the example are an hour apart, you get 1:30 in the morning for both of them, with only the abbreviation of the time zone to tell you which is which.  On the day in March, there is no 2:30 in the morning at all, and when you ask for it, `local-time` gives you 3:30.

All of these exceptions come from local time, and none of them affect UTC.  By keeping your times as timestamps, and only converting them to a local time zone in order to display them, you can leave nearly all of this to the library.

<ul class="pager">
  <li class="previous"><a href="/book/1-26-08-dates/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-26-10-reading-json/">Next &raquo;</a><li>
</ul>
