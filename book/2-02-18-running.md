<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-02-00-imperative/">Imperative Programming</a></li>
  <li class="active">Running Mike's Programs</li>
</ol>

## Exercise 2.2.18

# Running Mike's Programs


The BASIC is finished: five statements, subroutines, and a check before anything runs.  Here it is running three of Mike's programs: the countdown from Exercise 2.2.14, a count of the primes below 200,000, and a tally of a vote of the kind Wyoh might take at a meeting.  The primes are counted twice, once in BASIC and once in ordinary Lisp, both inside a `defun` so that SBCL compiles them, and `time` measures each.

### In the REPL

```lisp
(load "basic.lisp")

(basic
  (10 let i 3)
  (20 print "Count" i)
  (30 let i (- i 1))
  (40 if (> i 0) goto 20)
  (50 print "Liftoff")
  (60 end))

(defun count-primes-basic ()
  "Print the number of primes below 200,000, counted in Mike's BASIC."
  (basic
    (10 let count 0)
    (20 let n 2)
    (30 let d 2)
    (40 if (> (* d d) n) goto 80)
    (50 if (zerop (mod n d)) goto 90)
    (60 let d (+ d 1))
    (70 goto 40)
    (80 let count (+ count 1))
    (90 let n (+ n 1))
    (100 if (< n 200000) goto 30)
    (110 print "Primes:" count)
    (120 end)))

(defun count-primes-lisp ()
  "Print the number of primes below 200,000, counted in ordinary Lisp."
  (format t "~&Primes: ~D~%"
          (loop for n from 2 below 200000
                count (loop for d from 2
                            while (<= (* d d) n)
                            never (zerop (mod n d))))))

(time (count-primes-basic))

(time (count-primes-lisp))

(basic
  (10 let votes '(yes no yes yes no yes))
  (20 let total 0)
  (30 let yes 0)
  (40 if (null votes) goto 100)
  (50 let total (+ total 1))
  (60 if (eq (first votes) 'yes) goto 80)
  (70 goto 90)
  (80 let yes (+ yes 1))
  (90 let votes (rest votes))
  (95 goto 40)
  (100 print "Yes:" yes "of" total)
  (110 if (> (* 2 yes) total) goto 130)
  (120 print "The motion fails.")
  (125 end)
  (130 print "The motion carries."))
```

### What You Should See

```lisp
* (load "basic.lisp")
T

* (basic
    (10 let i 3)
    (20 print "Count" i)
    (30 let i (- i 1))
    (40 if (> i 0) goto 20)
    (50 print "Liftoff")
    (60 end))
Count 3
Count 2
Count 1
Liftoff
NIL

* (defun count-primes-basic ()
    "Print the number of primes below 200,000, counted in Mike's BASIC."
    (basic
      (10 let count 0)
      (20 let n 2)
      (30 let d 2)
      (40 if (> (* d d) n) goto 80)
      (50 if (zerop (mod n d)) goto 90)
      (60 let d (+ d 1))
      (70 goto 40)
      (80 let count (+ count 1))
      (90 let n (+ n 1))
      (100 if (< n 200000) goto 30)
      (110 print "Primes:" count)
      (120 end)))
COUNT-PRIMES-BASIC

* (defun count-primes-lisp ()
    "Print the number of primes below 200,000, counted in ordinary Lisp."
    (format t "~&Primes: ~D~%"
            (loop for n from 2 below 200000
                  count (loop for d from 2
                              while (<= (* d d) n)
                              never (zerop (mod n d))))))
COUNT-PRIMES-LISP

* (time (count-primes-basic))
Primes: 17984
Evaluation took:
  0.064 seconds of real time
  0.063616 seconds of total run time (0.063551 user, 0.000065 system)
  100.00% CPU
  133,579,152 processor cycles
  0 bytes consed

NIL

* (time (count-primes-lisp))
Primes: 17984
Evaluation took:
  0.060 seconds of real time
  0.061173 seconds of total run time (0.060908 user, 0.000265 system)
  101.67% CPU
  128,447,968 processor cycles
  0 bytes consed

NIL

* (basic
    (10 let votes '(yes no yes yes no yes))
    (20 let total 0)
    (30 let yes 0)
    (40 if (null votes) goto 100)
    (50 let total (+ total 1))
    (60 if (eq (first votes) 'yes) goto 80)
    (70 goto 90)
    (80 let yes (+ yes 1))
    (90 let votes (rest votes))
    (95 goto 40)
    (100 print "Yes:" yes "of" total)
    (110 if (> (* 2 yes) total) goto 130)
    (120 print "The motion fails.")
    (125 end)
    (130 print "The motion carries."))
Yes: 4 of 6
The motion carries.
NIL
```

Both versions find the same 17,984 primes, and the two times are close, because they're the same kind of code: SBCL compiled the BASIC program's `tagbody` the same way it compiled the `loop`, and both do their arithmetic on untyped numbers.  The timings on your computer will differ, but the two should stay close to each other.  There's no interpreter between Mike's program and the machine, so a program in the little language costs nothing extra to run.

The vote tally shows the language handling data as well as numbers: `votes` is a list, set with a quoted constant, and the program walks it with `first` and `rest`, all of which are just Lisp expressions to the compiler.  Notice line 95, slipped in between 90 and 100, which is why BASIC programmers numbered their lines in tens; and notice that the program ends by falling off its last line, which the `(go end)` in the macro handles.

Read the three programs again beside the ordinary Lisp, and the cost of the frame shows.  The Lisp version of the primes says what it computes; the BASIC version says what the machine does, one step at a time, with the structure of the loops in the jumps.  The next exercise looks at that cost directly.

<ul class="pager">
  <li class="previous"><a href="/book/2-02-17-checking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-02-19-costs/">Next &raquo;</a><li>
</ul>
