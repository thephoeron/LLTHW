<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-16-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">The Parser</li>
</ol>

## Exercise 2.16.5

# The Parser


The player types a line, such as `take the pass card`, and the engine has to work out which command it means and what it's about.  This engine's parser is simple, in the tradition of the earliest adventures: it splits the line into words, turns each word into a keyword, leaves out *noise words* such as "the" and "with", and takes the first remaining word as the command, and the rest as its arguments.  Names of things are single words, with hyphens for longer names, such as `pass-card`, so the player types `take pass-card`.

Keywords make the words comparable with the names of things and commands, whatever package the engine is loaded in, and `intern` makes them, as in Exercise 1.12.6.

Add to the end of `engine.lisp`:

```lisp
(defparameter *noise-words* '(:the :a :an :to :at :with :on :in :into :from)
  "Words the parser ignores.")

(defun words (line)
  "Return the words of LINE as keywords, leaving out noise words."
  (remove-if (lambda (word) (member word *noise-words*))
             (mapcar (lambda (word) (intern (string-upcase word) :keyword))
                     (remove "" (uiop:split-string (string-trim " " line) :separator " ") :test #'string=))))

(defun parse (line)
  "Return the command LINE asks for and the words after it, as two values, or NIL if there's no such command."
  (let ((words (words line)))
    (values (and words (find-command (first words)))
            (rest words))))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "engine.lisp")

(make-command :take '(:get) "Pick something up."
              (lambda (&rest words) (format nil "Taking ~{~(~A~)~^ and ~}." words)))

(words "  Take the pass-card  ")

(multiple-value-list (parse "get the pass-card"))

(multiple-value-bind (command arguments) (parse "take spanner and thermos")
  (apply command arguments))

(multiple-value-list (parse "dance"))

(multiple-value-list (parse ""))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "engine.lisp")
T

* (make-command :take '(:get) "Pick something up."
                (lambda (&rest words) (format nil "Taking ~{~(~A~)~^ and ~}." words)))
#<COMMAND TAKE>

* (words "  Take the pass-card  ")
(:TAKE :PASS-CARD)

* (multiple-value-list (parse "get the pass-card"))
(#<COMMAND TAKE> (:PASS-CARD))

* (multiple-value-bind (command arguments) (parse "take spanner and thermos")
    (apply command arguments))
"Taking spanner and and and thermos."

* (multiple-value-list (parse "dance"))
(NIL NIL)

* (multiple-value-list (parse ""))
(NIL NIL)
```

The parser turned the words into keywords, dropped "the", and found the `take` command under its synonym `get`, with the card as its argument.  "And" isn't a noise word, so it was passed along as an argument like the others, and the test command, which joins its arguments with "and", made an awkward sentence of it; a real command decides for itself what to do with every word it's given.  A word that isn't a command, such as "dance", gives no command, and an empty line gives no words.

This parser understands much less than Infocom's, which knew adjectives, pronouns and sentences with several objects, but it's enough for the commands a game needs, and it keeps the commands in charge of their own arguments: `use pass-card on pressure-door` arrives at the `use` command as the card and the door, with "on" removed.

### Your Own Game

Try `words` on a few commands your players might type, and check that each comes out as a command and the names of things.  If you need more noise words, add them to `*noise-words*`; if your game needs a multi-word name, give the thing a hyphenated name, and mention it that way in its description.

<ul class="pager">
  <li class="previous"><a href="/book/2-16-04-commands/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-06-actions/">Next &raquo;</a><li>
</ul>
