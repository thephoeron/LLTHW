<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-03-00-structured/">Structured Programming</a></li>
  <li class="active">Finding the Loops in BASIC</li>
</ol>

## Extra Credit Exercise 2.3.20

# Finding the Loops in BASIC


The translation in Exercise 2.3.18 works on every program, because it never looks at what a program does.  A better translator looks for the structures that a BASIC programmer had in mind and wrote with jumps.  The commonest is the loop that tests at the bottom: a run of lines, starting at some line `L`, that ends with `if test goto L`.  That's a `repeat` loop in Dora's language, which runs until the test is false, and when the lines inside it are free of other jumps, or are loops of the same kind themselves, the whole program comes out as a person would have written it.

The function here works from the top of the program down.  For each line, it looks for the last line that jumps back to it; if there is one, the lines between become the body of a `repeat`, translated the same way.  Any jump it can't explain as the end of a loop stops it with an error.

Add to the end of `dora.lisp`:

```lisp
(defun structure-lines (lines)
  "Return LINES, a program in Mike's BASIC, as statements in Dora's language,
with each backward IF ... GOTO turned into a REPEAT loop.  Signal an error
for a jump that this method can't untangle."
  (if (null lines)
      '()
      (destructuring-bind (number keyword &rest arguments) (first lines)
        (let ((closing (find-if (lambda (line)
                                  (and (eq (second line) 'if)
                                       (eql (fifth line) number)))
                                (rest lines) :from-end t)))
          (if closing
              (cons `(repeat ,@(structure-lines (subseq lines 0 (position closing lines)))
                             :until (not ,(third closing)))
                    (structure-lines (rest (member closing lines))))
              (append (ecase keyword
                        (let `((set ,@arguments)))
                        (print `((print ,@arguments)))
                        (end (if (rest lines)
                                 (error "Line ~D ends the program before its last line."
                                        number)
                                 '()))
                        ((if goto gosub return)
                         (error "Line ~D jumps in a way this method can't untangle."
                                number)))
                      (structure-lines (rest lines))))))))
```

### In the REPL

```lisp
(load "dora.lisp")

(structure-lines '((10 let i 3)
                   (20 print "Count" i)
                   (30 let i (- i 1))
                   (40 if (> i 0) goto 20)
                   (50 print "Liftoff")
                   (60 end)))

(defparameter *table*
  '((10 let i 1)
    (20 let j 1)
    (30 print i "times" j "is" (* i j))
    (40 let j (+ j 1))
    (50 if (<= j 3) goto 30)
    (60 let i (+ i 1))
    (70 if (<= i 2) goto 20)
    (80 end))
  "A small multiplication table, in Mike's BASIC.")

(structure-lines *table*)

(eval `(dora ,@(structure-lines *table*)))

(structure-lines '((10 let n 2)
                   (20 if (> n 5) goto 50)
                   (30 let n (+ n 1))
                   (40 goto 20)
                   (50 end)))
```

### What You Should See

```lisp
* (load "dora.lisp")
T

* (structure-lines '((10 let i 3)
                     (20 print "Count" i)
                     (30 let i (- i 1))
                     (40 if (> i 0) goto 20)
                     (50 print "Liftoff")
                     (60 end)))
((SET I 3) (REPEAT (PRINT "Count" I) (SET I (- I 1)) :UNTIL (NOT (> I 0)))
 (PRINT "Liftoff"))

* (defparameter *table*
    '((10 let i 1)
      (20 let j 1)
      (30 print i "times" j "is" (* i j))
      (40 let j (+ j 1))
      (50 if (<= j 3) goto 30)
      (60 let i (+ i 1))
      (70 if (<= i 2) goto 20)
      (80 end))
    "A small multiplication table, in Mike's BASIC.")
*TABLE*

* (structure-lines *table*)
((SET I 1)
 (REPEAT (SET J 1)
  (REPEAT (PRINT I "times" J "is" (* I J)) (SET J (+ J 1)) :UNTIL
   (NOT (<= J 3)))
  (SET I (+ I 1)) :UNTIL (NOT (<= I 2))))

* (eval `(dora ,@(structure-lines *table*)))
1 times 1 is 1
1 times 2 is 2
1 times 3 is 3
2 times 1 is 2
2 times 2 is 4
2 times 3 is 6
NIL

* (structure-lines '((10 let n 2)
                     (20 if (> n 5) goto 50)
                     (30 let n (+ n 1))
                     (40 goto 20)
                     (50 end)))
;; Error (SIMPLE-ERROR): Line 20 jumps in a way this method can't untangle.
```

The countdown comes out as a `set`, a `repeat` and a `print`, exactly as Exercise 2.3.15 wrote it by hand, and the multiplication table comes out as two nested `repeat` loops, the inner one found inside the body of the outer one by the same function.  Run through `dora`, the table prints its six lines.

The last program defeats the method.  Its loop tests at the top, with a forward jump out at line 20 and a `goto` back at line 40, so there's no backward `if` to find, and line 20 is reported.  A cleverer translator would recognize that pattern as a `while` loop too, and the next pattern after that, and so on; real tools for this job build the program's flow graph and look for regions with one way in and one way out, which is the definition of a structure turned into an algorithm.  Some programs have no such regions, because their jumps cross each other, and for those, the method of Böhm and Jacopini from Exercise 2.3.18 is the only way, which is why the theorem needed it.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-19-costs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-21-guarded/">Next &raquo;</a><li>
</ul>
