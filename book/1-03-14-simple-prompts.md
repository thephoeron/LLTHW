<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-03-00-getting-input/">Getting Input From Users</a></li>
  <li class="active">Simple Prompts</li>
</ol>

## Exercise 1.3.14

# Simple Prompts

In Exercise 1.2.18, you used `y-or-n-p` and `yes-or-no-p` to ask yes-or-no questions.  Now you have everything you need to write a prompt that asks any question at all: write the question to `*query-io*`, call `finish-output`, and read a line back.

When you evaluate the forms below, answer each question as shown in the transcript.  For the third question, just press <kbd>Enter</kbd> without typing anything.

### In the REPL

```lisp
(defun prompt (message)
  (format *query-io* "~A " message)
  (finish-output *query-io*)
  (let ((answer (read-line *query-io*)))
    answer))

(prompt "What is your name?")

(prompt "What do you need the waldoes for?")

(prompt "Any message for Gramps Schneider?")

(y-or-n-p "Ready to move on?")
```

### What You Should See

```lisp
* (defun prompt (message)
    (format *query-io* "~A " message)
    (finish-output *query-io*)
    (let ((answer (read-line *query-io*)))
      answer))
PROMPT

* (prompt "What is your name?")
What is your name? Waldo
"Waldo"

* (prompt "What do you need the waldoes for?")
What do you need the waldoes for? Repairing the power receptors.
"Repairing the power receptors."

* (prompt "Any message for Gramps Schneider?")
Any message for Gramps Schneider? 
""

* (y-or-n-p "Ready to move on?")

Ready to move on? (y or n) y
T
```

`prompt` writes its message followed by a space, makes sure it's visible, and returns whatever the user types as a string.  You can see the question and the answer on the same line in the transcript, just as they would appear on your screen.

Did you notice what happened when you pressed <kbd>Enter</kbd> without typing anything?  `prompt` returned an empty string, `""`.  It didn't fail, but your program probably can't do much with an empty answer, so you'll need to check for it.

The last form shows `y-or-n-p` again for comparison: it adds its own hint, `(y or n)`, and returns true or false---`T` or `NIL` in SBCL---instead of a string.  The exact hint it prints varies between implementations.  SBCL also starts its question on a fresh line, and because it can't see the newline your terminal echoed when you pressed <kbd>Enter</kbd> after the last answer, you get a blank line first.

<ul class="pager">
  <li class="previous"><a href="/book/1-03-13-streams/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-03-15-custom-prompts/">Next &raquo;</a><li>
</ul>
