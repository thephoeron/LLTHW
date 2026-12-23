<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-regex/">Regular Expressions and Pattern Matching</a></li>
  <li class="active">A Command Parser</li>
</ol>

## Exercise 1.21.14

# A Command Parser

Put the two kinds of matching together, and you can read almost anything: a regex cuts the text into words, and a pattern works out what the words mean.  Your text adventure from Chapter 1.15 took the first word as the command, and passed the others along.  Here's a parser for a more demanding player.

### In the REPL

```lisp
(ql:quickload '("cl-ppcre" "trivia" "fiveam") :silent t)

(defpackage :command-parser
  (:use :cl :trivia))

(in-package :command-parser)

(defun words (line)
  (remove-if (lambda (word)
               (member word '("the" "a" "an" "") :test #'string=))
             (ppcre:split "[^a-z]+" (string-downcase line))))

(defun parse-command (line)
  (match (words line)
    (nil '(:nothing))
    ((or (list "go" direction) (list "walk" direction))
     (list :go direction))
    ((list (guard direction
                  (ppcre:scan "^(north|south|east|west|up|down)$"
                              direction)))
     (list :go direction))
    ((or (list "take" item) (list "pick" "up" item)
         (list "pick" item "up"))
     (list :take item))
    ((or (list "give" item "to" person) (list "give" person item))
     (list :give item person))
    ((list (or "talk" "speak") (or "to" "with") person)
     (list :talk person))
    (words (list :unknown words))))

(words "Pick up the cat!")

(mapcar #'parse-command
        '("go north" "North!" "pick the cat up"
          "Give the medkit to Lind." "give Lind the medkit"
          "speak with Okafor" "" "dance a jig"))

(5am:test taking-things
  (dolist (line '("take the medkit" "TAKE MEDKIT" "pick up a medkit"
                  "Pick the medkit up."))
    (5am:is (equal '(:take "medkit") (parse-command line)))))

(5am:run! 'taking-things)

(in-package :cl-user)
```

### What You Should See

```lisp
* (ql:quickload '("cl-ppcre" "trivia" "fiveam") :silent t)
("cl-ppcre" "trivia" "fiveam")

* (defpackage :command-parser
    (:use :cl :trivia))
#<PACKAGE "COMMAND-PARSER">

* (in-package :command-parser)
#<PACKAGE "COMMAND-PARSER">

* (defun words (line)
    (remove-if (lambda (word)
                 (member word '("the" "a" "an" "") :test #'string=))
               (ppcre:split "[^a-z]+" (string-downcase line))))
WORDS

* (defun parse-command (line)
    (match (words line)
      (nil '(:nothing))
      ((or (list "go" direction) (list "walk" direction))
       (list :go direction))
      ((list (guard direction
                    (ppcre:scan "^(north|south|east|west|up|down)$"
                                direction)))
       (list :go direction))
      ((or (list "take" item) (list "pick" "up" item)
           (list "pick" item "up"))
       (list :take item))
      ((or (list "give" item "to" person) (list "give" person item))
       (list :give item person))
      ((list (or "talk" "speak") (or "to" "with") person)
       (list :talk person))
      (words (list :unknown words))))
PARSE-COMMAND

* (words "Pick up the cat!")
("pick" "up" "cat")

* (mapcar #'parse-command
          '("go north" "North!" "pick the cat up"
            "Give the medkit to Lind." "give Lind the medkit"
            "speak with Okafor" "" "dance a jig"))
((:GO "north") (:GO "north") (:TAKE "cat") (:GIVE "medkit" "lind")
 (:GIVE "medkit" "lind") (:TALK "okafor") (:NOTHING) (:UNKNOWN ("dance" "jig")))

* (5am:test taking-things
    (dolist (line '("take the medkit" "TAKE MEDKIT" "pick up a medkit"
                    "Pick the medkit up."))
      (5am:is (equal '(:take "medkit") (parse-command line)))))
TAKING-THINGS

* (5am:run! 'taking-things)

Running test TAKING-THINGS ....
 Did 4 checks.
    Pass: 4 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
NIL
NIL

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">
```

`words` does the work that's about text.  It makes everything lower case, splits the line wherever there's something other than a letter, and throws away the little words that don't matter.  By the time it's done, "Pick up the cat!" and "pick up cat" are the same list.

`parse-command` does the work that's about meaning.  Each clause is a kind of command, and the `or` patterns gather all of the ways to say it.  You can read the whole language of the game straight down the page.  Notice that both of the ways to give something bind the same two variables, `item` and `person`, but in a different order, so the body doesn't need to know which one the player used.

The result is a short list, such as `(:take "medkit")`, that says what the player wants, and nothing about how they said it.  That makes a clean line between understanding a command and carrying it out.  It also makes the parser very easy to test, as you saw in Exercise 1.20.15: it takes a string, and returns a list.

This doesn't replace `define-command`, from Exercise 1.15.7.  There, each command was defined on its own, and you could add a new one without touching the others.  Here, all of the sentences are in one place, where you can see how they fit together.  A bigger game would use both, with the parser in front.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-13-more-trivia/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-15-esrap/">Next &raquo;</a><li>
</ul>
