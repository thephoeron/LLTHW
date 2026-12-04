<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-01-00-lisp-bootcamp/">Common Lisp Bootcamp</a></li>
  <li class="active">Common Lisp in VS Code</li>
</ol>

## Exercise 1.1.9

# Common Lisp in VS Code

If you already write code in Visual Studio Code, you don't have to give it up to learn Lisp.  With the right extension, VS Code gives you most of the interactive workflow Lispers know from Emacs and SLIME: a REPL inside the editor, evaluating a single form with one keystroke, and loading a whole file into your running Lisp image without leaving the window where you write it.

The extension this exercise uses is **Alive**, which is free and open source.  Alive works with SBCL only for now, so you'll need SBCL and Quicklisp installed exactly as described in the previous exercise, including the step that loads Quicklisp from your init file.

<div class="alert alert-warning">
  <p><strong>Note:</strong> Alive is still a work in progress, and its authors haven't tagged a formal release yet, although it's under active development.  One difference from SBCL's own REPL matters for this book: Alive runs every form you evaluate in its own thread, which changes how a few REPL interactions behave.  If something in a later exercise doesn't match what the book shows, try it at the command-line REPL from the previous exercise.</p>
</div>

## Installing VS Code

Download VS Code for Windows, macOS or Linux from [code.visualstudio.com](https://code.visualstudio.com/), and install it as you would any other application.  For Linux, the download page offers `.deb` and `.rpm` packages.

## Installing Alive's Dependencies

Alive's language server, the program that does its work behind the scenes, is written in Common Lisp and runs in SBCL.  It needs four libraries from Quicklisp.  Start SBCL at the command line and load them once, so that Quicklisp downloads them.

### In the REPL

```lisp
(ql:quickload '(:bordeaux-threads :usocket :cl-json :flexi-streams))
```

### What You Should See

The first time, Quicklisp downloads each library and its own dependencies, printing progress as it goes, so you'll see a lot more than this.  After that, loading them looks like this:

```lisp
* (ql:quickload '(:bordeaux-threads :usocket :cl-json :flexi-streams))
To load "bordeaux-threads":
  Load 1 ASDF system:
    bordeaux-threads
; Loading "bordeaux-threads"

To load "usocket":
  Load 1 ASDF system:
    usocket
; Loading "usocket"
............
To load "cl-json":
  Load 1 ASDF system:
    cl-json
; Loading "cl-json"

To load "flexi-streams":
  Load 1 ASDF system:
    flexi-streams
; Loading "flexi-streams"

(:BORDEAUX-THREADS :USOCKET :CL-JSON :FLEXI-STREAMS)
```

`ql:quickload` accepts a single library name, or a list of them as here, and returns the list of what it loaded.  Exit SBCL when it's done; Alive starts its own.

## Installing Alive

In VS Code, open the Extensions view from the Activity Bar on the left, search for **Alive**, and install the extension published by `rheller` (its identifier is `rheller.alive`).  Alternatively, press <kbd>Ctrl</kbd>+<kbd>P</kbd> (<kbd>Cmd</kbd>+<kbd>P</kbd> on macOS), type the following, and press <kbd>Enter</kbd>:

```
ext install rheller.alive
```

Two VS Code settings make Lisp editing more comfortable.  Open your settings as JSON with the command palette, <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>P</kbd> then "Preferences: Open User Settings (JSON)", and add:

```json
"editor.formatOnType": true,
"editor.wordSeparators": "`|;:'\",()"
```

The first re-indents each new line as you press <kbd>Enter</kbd>, following Lisp conventions.  The second lets a double-click select a whole Lisp symbol, such as `roll-call`, instead of stopping at the hyphen.

## Using Alive

Open the folder you made for this book in VS Code, with <kbd>File</kbd> &rarr; <kbd>Open Folder...</kbd>, and open `roll-call.lisp` from the previous exercise.  The first time you open a Lisp file, Alive downloads its language server and starts SBCL in the background, which takes a moment.  A **REPL** view appears in the panel at the bottom of the window, with an input area where you can type forms, just as at the command line.

These are the keyboard shortcuts you'll use most.  On macOS, <kbd>Alt</kbd> is the <kbd>Option</kbd> key:

* <kbd>Alt</kbd>+<kbd>Shift</kbd>+<kbd>L</kbd>: load the current file into the REPL, like `load` at the command line
* <kbd>Alt</kbd>+<kbd>Shift</kbd>+<kbd>Enter</kbd>: save your files, send the form at the cursor to the REPL, and show the result there
* <kbd>Alt</kbd>+<kbd>Shift</kbd>+<kbd>E</kbd>: evaluate the form at the cursor and show the result right next to it in the editor
* <kbd>Alt</kbd>+<kbd>Shift</kbd>+<kbd>C</kbd>: clear those inline results
* <kbd>Alt</kbd>+<kbd>Shift</kbd>+<kbd>Up</kbd>: select the form at the cursor

Every other Alive command is in the command palette, under names starting with "Alive:", such as "Alive: Macro Expand 1" and "Alive: Inspect Symbol".  Alive also adds a Lisp view to the Activity Bar, showing your REPL history, running threads, packages and ASDF systems.

### In the File

Add a call to the end of `roll-call.lisp`, below the function definition, and save the file:

```lisp
(roll-call (list "Rico" "Zim" "Jelal"))
```

Load the file with <kbd>Alt</kbd>+<kbd>Shift</kbd>+<kbd>L</kbd>.  Loading runs the call at the end of the file, so the same three lines you saw at the command line in the previous exercise---`Rico, present!`, `Zim, present!` and `Jelal, present!`---appear in the REPL view.  Then put your cursor on the new line and press <kbd>Alt</kbd>+<kbd>Shift</kbd>+<kbd>Enter</kbd> to evaluate just that form, and the three lines appear again.  Exactly how Alive lays out its REPL view, and how it shows return values such as the `NIL` from `roll-call`, depends on the version you have installed.

That is the whole workflow: edit, save, load or evaluate, and check the result, without leaving VS Code.  Alive is not the only Common Lisp extension for VS Code---the Common Lisp Cookbook lists others, including OLIVE, a newer extension that talks to Lisp through Swank, the same server SLIME uses.

<ul class="pager">
  <li class="previous"><a href="/book/1-01-08-configuration/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-01-10-emacs-slime/">Next &raquo;</a><li>
</ul>
