<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-02-00-imperative/">Imperative Programming</a></li>
  <li class="active">A Tiny BASIC</li>
</ol>

## Exercise 2.2.14

# A Tiny BASIC


Every paradigm chapter in Part Two builds a small language for its frame, and this chapter's language is the one that made the imperative frame famous: BASIC, the language of numbered lines and `GOTO`.  In *The Moon Is a Harsh Mistress*, Mike runs everything in Luna, from the phone system to the Authority's accounts, and the programs he's given are exactly this kind: short, imperative, and written one numbered line at a time.

Before writing any code, design the language on paper, as you did in Exercise 1.29.16, starting from the programs it has to run.  Mike's BASIC has five statements, each written as a Lisp list that starts with its line number:

* `(10 let x expression)` sets the variable `x` to the value of a Lisp expression;
* `(20 print expression ...)` prints the values of the expressions on one line;
* `(30 if test goto 50)` jumps to line 50 when the test is true;
* `(40 goto 10)` jumps to line 10;
* `(50 end)` stops the program.

The expressions are ordinary Lisp, so `(+ i 1)` and `(zerop (mod n d))` need no parser of their own.  Writing the statements as lists means a program is data before it's code, so the first thing to write is a function that lists one, the way a BASIC system would.

### In the REPL

```lisp
(defparameter *countdown*
  '((10 let i 3)
    (20 print "Count" i)
    (30 let i (- i 1))
    (40 if (> i 0) goto 20)
    (50 print "Liftoff")
    (60 end))
  "A countdown, in Mike's BASIC.")

(defun list-program (lines)
  "Print LINES, a program in Mike's BASIC, the way a BASIC system would list it."
  (dolist (line lines)
    (destructuring-bind (number keyword &rest arguments) line
      (format t "~&~4D ~A~{ ~S~}~%" number (string-upcase keyword) arguments))))

(list-program *countdown*)

(mapcar #'first *countdown*)

(remove-if-not (lambda (line) (member (second line) '(if goto))) *countdown*)
```

### What You Should See

```lisp
* (defparameter *countdown*
    '((10 let i 3)
      (20 print "Count" i)
      (30 let i (- i 1))
      (40 if (> i 0) goto 20)
      (50 print "Liftoff")
      (60 end))
    "A countdown, in Mike's BASIC.")
*COUNTDOWN*

* (defun list-program (lines)
    "Print LINES, a program in Mike's BASIC, the way a BASIC system would list it."
    (dolist (line lines)
      (destructuring-bind (number keyword &rest arguments) line
        (format t "~&~4D ~A~{ ~S~}~%" number (string-upcase keyword) arguments))))
LIST-PROGRAM

* (list-program *countdown*)
  10 LET I 3
  20 PRINT "Count" I
  30 LET I (- I 1)
  40 IF (> I 0) GOTO 20
  50 PRINT "Liftoff"
  60 END
NIL

* (mapcar #'first *countdown*)
(10 20 30 40 50 60)

* (remove-if-not (lambda (line) (member (second line) '(if goto))) *countdown*)
((40 IF (> I 0) GOTO 20))
```

`list-program` prints the countdown with its line numbers, and the rest of the REPL session asks the program questions as data: which lines it has, and which lines can jump.  That's the advantage of designing the language as lists: before you've written a single line of the compiler, you can read, list and check programs with the list functions from Part One.

There's no input statement, no arrays and no strings beyond what `print` needs, because Mike's programs don't need them, and every feature left out is one less thing to get wrong.  There are no subroutines yet either; they come in Exercise 2.2.16, once the core of the language works.

The next exercise turns this design into a macro, `basic`, that compiles a program into a `tagbody`: each line number becomes a tag, each `goto` a `go`, and each variable a binding in a `let`.  The design makes that translation almost mechanical, which is a sign that the language fits the frame it's meant to teach.

<ul class="pager">
  <li class="previous"><a href="/book/2-02-13-global/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-02-15-compiling/">Next &raquo;</a><li>
</ul>
