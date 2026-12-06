<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-12-00-text-adventure/">A Simple Text Adventure</a></li>
  <li class="active">ASCII Art and Title Screens</li>
</ol>

## Exercise 1.12.1

# ASCII Art and Title Screens

Every game needs a title screen.  A text adventure draws its own with *ASCII art*: pictures made of ordinary characters, which look the same on any terminal.  Start a new file called `drop.lisp`, in the directory your Lisp starts in, and put the code below in it.  You'll add to this file in every exercise of the chapter, and load it into a fresh REPL with `load`, which you met in Exercise 1.1.8.  The game reads and writes through `*query-io*`, the stream for talking to the user that you used in Exercise 1.3.14.

### In the File

```lisp
(defparameter *title* "
+--------------------------------------------------+
|   *        .          *          .        *      |
|        .        *          .         *       .  |
|                                                  |
|              K E R R O W   D R O P               |
|                                                  |
|     An original homage to Robert A. Heinlein     |
|                                                  |
|   .      *         .         *        .     *    |
+--------------------------------------------------+
")

(defun title-screen ()
  (write-string *title* *query-io*)
  (finish-output *query-io*))
```

### What You Should See

```lisp
* (load "drop.lisp")
T

* (title-screen)

+--------------------------------------------------+
|   *        .          *          .        *      |
|        .        *          .         *       .  |
|                                                  |
|              K E R R O W   D R O P               |
|                                                  |
|     An original homage to Robert A. Heinlein     |
|                                                  |
|   .      *         .         *        .     *    |
+--------------------------------------------------+
NIL

* (format nil "|~20:@<~A~>|" "KERROW DROP")
"|    KERROW DROP     |"
```

`*title*` holds the whole picture in one string, line breaks and all.  `title-screen` writes it to `*query-io*` with `write-string`, which prints a string exactly as it is, and `finish-output` makes sure it's all been shown before the function returns, as in Exercise 1.3.14.  The title begins with a newline, which is why there's a blank line before it.

Getting the box to line up means counting characters, and `format` can do some of the counting for you.  The last form uses the `~:@<...~>` directive to centre a title in a field 20 characters wide; you'll learn the rest of `format`'s layout directives in Chapter 1.19.

Many terminals also understand *ANSI escape codes*, sequences beginning with the escape character, `(code-char 27)` in practice, which change colours or move the cursor: `(format t "~C[1mBold~C[0m" (code-char 27) (code-char 27))` prints a word in bold on such a terminal.  They aren't part of Common Lisp, though, and not every terminal understands them; the REPL in your editor may print them as gibberish.  This chapter sticks to plain characters, which work everywhere.

### Your Own Game

Give your own game a name, and draw its title screen in a file of its own.  Keep the picture to plain characters, about 50 columns wide, and check that its right-hand edge lines up when you call your `title-screen`.

<ul class="pager">
  <li class="previous"><a href="/book/1-12-00-text-adventure/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-12-02-game-loop/">Next &raquo;</a><li>
</ul>
