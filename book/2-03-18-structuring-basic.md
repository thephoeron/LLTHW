<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-03-00-structured/">Structured Programming</a></li>
  <li class="active">Structuring Mike's BASIC</li>
</ol>

## Exercise 2.3.18

# Structuring Mike's BASIC


Exercise 2.3.14 rewrote one state machine by hand with the method of Böhm and Jacopini.  This exercise writes a function that applies the method to any program in Mike's BASIC from Chapter 2.2, and translates it into Dora's language: one `while` loop, which runs while a variable called `line-number` has a value, with an `if` for each line inside it.  Each `if` runs its line's statement and sets `line-number` to the line that comes next, so each `goto` becomes a `set`, and `gosub` and `return` keep their return addresses in a list called `return-stack`.

The ifs aren't chained with `:else`.  When one line sets `line-number` to a line further down, the `if` for that line runs later in the same pass, which is what the BASIC program would have done next anyway, and a jump backwards waits for the next pass.

Add to the end of `dora.lisp`:

```lisp
(defun basic-to-dora (lines)
  "Translate LINES, a program in Mike's BASIC, into Dora's language, as one
WHILE loop over a variable that holds the next line's number."
  (flet ((next (number)
           (first (second (member number lines :key #'first)))))
    `((set line-number ,(first (first lines)))
      (set return-stack '())
      (while line-number
        ,@(loop for (number keyword . arguments) in lines
                for next = (next number)
                collect `(if (eql line-number ,number)
                             ,@(ecase keyword
                                 (let `((set ,(first arguments) ,(second arguments))
                                        (set line-number ,next)))
                                 (print `((print ,@arguments)
                                          (set line-number ,next)))
                                 (if `((if ,(first arguments)
                                           (set line-number ,(third arguments))
                                           :else (set line-number ,next))))
                                 (goto `((set line-number ,(first arguments))))
                                 (gosub `((set return-stack (cons ,next return-stack))
                                          (set line-number ,(first arguments))))
                                 (return `((set line-number (first return-stack))
                                           (set return-stack (rest return-stack))))
                                 (end `((set line-number nil))))))))))

(defmacro structured-basic (&body lines)
  "Run LINES, a program in Mike's BASIC, by translating it into Dora's language."
  `(dora ,@(basic-to-dora lines)))
```

### In the REPL

```lisp
(load "dora.lisp")

(basic-to-dora '((10 let x 1)
                 (20 gosub 100)
                 (30 let x 5)
                 (40 gosub 100)
                 (50 end)
                 (100 print "x is" x)
                 (110 return)))

(structured-basic
  (10 let x 1)
  (20 gosub 100)
  (30 let x 5)
  (40 gosub 100)
  (50 end)
  (100 print "x is" x)
  (110 return))

(structured-basic
  (10 let i 3)
  (20 print "Count" i)
  (30 let i (- i 1))
  (40 if (> i 0) goto 20)
  (50 print "Liftoff")
  (60 end))

(structured-basic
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
  (120 end))

(structured-basic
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
* (load "dora.lisp")
T

* (basic-to-dora '((10 let x 1)
                   (20 gosub 100)
                   (30 let x 5)
                   (40 gosub 100)
                   (50 end)
                   (100 print "x is" x)
                   (110 return)))
((SET LINE-NUMBER 10) (SET RETURN-STACK 'NIL)
 (WHILE LINE-NUMBER
  (IF (EQL LINE-NUMBER 10)
      (SET X 1)
      (SET LINE-NUMBER 20))
  (IF (EQL LINE-NUMBER 20)
      (SET RETURN-STACK (CONS 30 RETURN-STACK))
      (SET LINE-NUMBER 100))
  (IF (EQL LINE-NUMBER 30)
      (SET X 5)
      (SET LINE-NUMBER 40))
  (IF (EQL LINE-NUMBER 40)
      (SET RETURN-STACK (CONS 50 RETURN-STACK))
      (SET LINE-NUMBER 100))
  (IF (EQL LINE-NUMBER 50)
      (SET LINE-NUMBER NIL))
  (IF (EQL LINE-NUMBER 100)
      (PRINT "x is" X)
      (SET LINE-NUMBER 110))
  (IF (EQL LINE-NUMBER 110)
      (SET LINE-NUMBER (FIRST RETURN-STACK))
      (SET RETURN-STACK (REST RETURN-STACK)))))

* (structured-basic
    (10 let x 1)
    (20 gosub 100)
    (30 let x 5)
    (40 gosub 100)
    (50 end)
    (100 print "x is" x)
    (110 return))
x is 1
x is 5
NIL

* (structured-basic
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

* (structured-basic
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
    (120 end))
Primes: 17984
NIL

* (structured-basic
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

Every one of Mike's programs from Exercise 2.2.18 runs again, with the same output, and none of them goes through `tagbody`: each became a structured program, and `dora`'s checks passed it, before it compiled into Lisp.  The translation of the subroutine program shows the method at work.  `gosub 100` at line 20 became two statements, one that pushes 30 on the stack and one that sets the line number to 100, and `return` became a `set` from the top of the stack.

That's the structured program theorem, carried out by a function of thirty lines.  It also shows what the theorem doesn't promise: the translated programs are structured, but they aren't any easier to read than the BASIC they came from, because the jumps are still there, as assignments to `line-number`.  The structure that matters for reading is the one that matches the problem, and a mechanical translation can't find that.  Extra Credit Exercise 2.3.20 tries to do better, and the next exercise counts the cost.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-17-checking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-19-costs/">Next &raquo;</a><li>
</ul>
