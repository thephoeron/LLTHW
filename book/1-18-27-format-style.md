<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-format/">Format Strings</a></li>
  <li class="active">Format Style</li>
</ol>

## Exercise 1.18.27

# Format Style

You've now seen every directive `format` has, and you can probably already tell that a control string can be as clear as a sentence or as cryptic as line noise.  A few habits keep yours on the clear side.

**Use simpler functions when they say enough.**  If you're printing a string as it is, `write-string` or `write-line` says so directly; `princ` prints any object the way `~A` would; and `terpri` and `fresh-line` print newlines the way `~%` and `~&` do.  Save `format` for when you're mixing text and values.

**Pick one case for directive characters, and stick to it.**  `~a` and `~A` are the same directive, so this is only a convention, but mixing them makes a control string harder to scan.  This book uses upper case, which makes directives stand out from the text around them.

**Break long control strings with Tilde-Newline.**  As you saw in Exercise 1.18.23, a tilde at the end of a line lets you split a control string wherever its meaning breaks, and indent it to match your code.

**Give control strings you use often a name.**  A function made with `formatter`, from Exercise 1.18.26, can be stored in a variable or wrapped in a function with a name that says what it prints.

**Move logic out of deeply nested directives.**  Conditionals and iteration inside a control string are fine when they're small, but once you have a `~[` inside a `~{` inside a `~:[`, the logic is hard to read and harder to change.  Do the deciding in Lisp, where you have names and functions, and let `format` do the printing.

### In the REPL

```lisp
(defparameter *crew* '(("Tom" t) ("Pat" nil)))

(format nil "~:{~A~:[ (on Earth)~; (aboard)~]~:^, ~}" *crew*)

(defun crew-member-status (aboard)
  (if aboard "aboard" "on Earth"))

(format nil "~{~A (~A)~^, ~}"
        (loop for (name aboard) in *crew*
              collect name
              collect (crew-member-status aboard)))

(defun print-crew (stream crew)
  (format stream "Crew of the Lewis and Clark:~%~
                  ~:{  ~10A~A~%~}"
          (mapcar (lambda (member)
                    (list (first member)
                          (crew-member-status (second member))))
                  crew)))

(print-crew t *crew*)
```

### What You Should See

```lisp
* (defparameter *crew* '(("Tom" t) ("Pat" nil)))
*CREW*

* (format nil "~:{~A~:[ (on Earth)~; (aboard)~]~:^, ~}" *crew*)
"Tom (aboard), Pat (on Earth)"

* (defun crew-member-status (aboard)
    (if aboard "aboard" "on Earth"))
CREW-MEMBER-STATUS

* (format nil "~{~A (~A)~^, ~}"
          (loop for (name aboard) in *crew*
                collect name
                collect (crew-member-status aboard)))
"Tom (aboard), Pat (on Earth)"

* (defun print-crew (stream crew)
    (format stream "Crew of the Lewis and Clark:~%~
                    ~:{  ~10A~A~%~}"
            (mapcar (lambda (member)
                      (list (first member)
                            (crew-member-status (second member))))
                    crew)))
PRINT-CREW

* (print-crew t *crew*)
Crew of the Lewis and Clark:
  Tom       aboard
  Pat       on Earth
NIL
```

The first `format` form does everything in the control string: it iterates over the crew, uses a conditional to describe each member, and escapes early to place the commas.  It works, but even with only two levels of nesting, you have to work through it directive by directive to see what it does, and the words it prints are buried in the middle of the directives.  The second form does the deciding in Lisp, with a small function and the `loop` from Chapter 1.16, and leaves `format` with a simple list to print.  The last example brings the habits together: a function with a clear name, a control string broken across lines with Tilde-Newline, uppercase directives, and the logic in Lisp.

None of these habits makes a control string shorter.  They make it easier to read in six months' time, by you or by someone else, which is worth more.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-26-formatter/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-28-advanced-pretty-printing/">Next &raquo;</a><li>
</ul>
