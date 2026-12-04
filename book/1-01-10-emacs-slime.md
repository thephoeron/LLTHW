<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-01-00-lisp-bootcamp/">Common Lisp Bootcamp</a></li>
  <li class="active">Extra Credit: Emacs and SLIME</li>
</ol>

## Extra Credit Exercise 1.1.10

# Emacs and SLIME

<div class="alert alert-success">
  <strong>Tip:</strong>
  <p>This is your first Extra Credit exercise.  Extra Credits are not mandatory---they provide additional material and challenges to deepen your understanding of the preceding exercises, and often focus on libraries that extend the Common Lisp standard or tools that might help you improve your workflow.  If you find them too hard or distracting, you can skip over them for now and come back to tackle them later.</p>
</div>

If you already have some familiarity with Emacs, Vim, or advanced IDEs for other programming languages, or you're not afraid of a little extra challenge, you can take advantage of the full interactive approach to development that Lispers have enjoyed for decades: Emacs with SLIME, the Superior Lisp Interaction Mode for Emacs.

While some people find the learning curve to Emacs a little steep, a number of budding Lispers found that learning Emacs first allowed them to dive deeper into Lisp, and experience the language more fully while learning.  Emacs only looks intimidating these days because of the emphasis on point-and-click and touch-based interfaces.  Not very long ago, the keyboard was the only input device for a computer, and even after the invention of the mouse, power users found it held back their productivity.  Emacs perfected the art of keyboard-only input---there is a keyboard shortcut for virtually everything in Emacs, so your hands never have to stop and reach for the mouse, and your mind never has to break out of the flow.

SLIME connects Emacs to your running Lisp image.  You can compile a single function or a whole file with one keystroke, run, test and debug code in a REPL buffer alongside the file you're editing, jump to the definition of any function, and look up any standard symbol in the Common Lisp HyperSpec.  SLIME is free and open source, and actively maintained.

To complete this exercise, you will need SBCL and Quicklisp installed, as described in Exercise 1.1.8.

## Installing Emacs

You need Emacs 28 or later, whose default settings include both NonGNU ELPA, the package archive SLIME is installed from, and GNU ELPA, which supplies the packages SLIME depends on.  If Emacs is already on your computer, check its version with <kbd>M-x</kbd> `emacs-version`.

* **Windows:** download the latest installer, `emacs-VERSION-installer.exe`, from a GNU mirror listed at [gnu.org/software/emacs/download.html](https://www.gnu.org/software/emacs/download.html), and run it.
* **macOS:** install it with Homebrew: `brew install --cask emacs`.
* **Linux:** install the `emacs` package with your distribution's package manager.

A word about Emacs key notation before you go on: `C-x` means hold <kbd>Ctrl</kbd> and press <kbd>x</kbd>; `M-x` means hold <kbd>Alt</kbd> (the *Meta* key; <kbd>Option</kbd> on a Mac, depending on how your terminal or Emacs is set up) and press <kbd>x</kbd>.  `C-c C-k` means press `C-c`, let go, then press `C-k`.

## Configuring Emacs for SLIME

Emacs reads its configuration from an *init file*, written in Emacs Lisp---a different dialect of Lisp from Common Lisp, but one you'll find you can already half-read.

### In the File

Create the file `init.el` in the folder `.emacs.d` in your home folder.  On Windows, Emacs usually treats your `AppData\Roaming` folder as home; to see exactly where Emacs looks, press <kbd>M-:</kbd>, type `(expand-file-name "~/.emacs.d/")`, and press <kbd>Enter</kbd>.  If you already have an init file, add these lines to it instead:

```lisp
;; Install SLIME from NonGNU ELPA, the first time Emacs starts
(require 'package)
(unless (package-installed-p 'slime)
  (package-refresh-contents)
  (package-install 'slime))

;; Tell SLIME which Common Lisp to run
(setq inferior-lisp-program "sbcl")
```

Save the file and restart Emacs.  The first time, Emacs downloads the list of available packages and installs SLIME, along with two small packages it depends on, which takes a moment; after that, it starts as fast as ever.  If `sbcl` isn't on your `PATH`, give its full path in `inferior-lisp-program` instead.

Look at the shape of that code: `unless`, `setq` and quoted symbols all work in Emacs Lisp much as they do in Common Lisp.  The ideas you learn in this book carry over to Emacs Lisp, and Emacs Lisp is how you customize every part of Emacs.

## Using SLIME

Start SLIME with <kbd>M-x</kbd> `slime`.  Emacs starts SBCL in the background, connects to it, and opens a REPL buffer with the prompt `CL-USER>`.  The prompt shows the current package: `CL-USER` is the standard nickname of the COMMON-LISP-USER package.  You can type forms there just as at the command line, with history (<kbd>M-p</kbd> and <kbd>M-n</kbd>), completion (<kbd>Tab</kbd>), and the arguments of the function you're calling shown at the bottom of the window as you type.

These are the SLIME commands you'll use most, in any buffer editing a Lisp file:

* `C-c C-k`: compile and load the whole file
* `C-c C-c`: compile the top-level form the cursor is in, such as one `defun`
* `C-x C-e`: evaluate the form just before the cursor, and show the result at the bottom of the window
* `C-c C-z`: switch to the REPL buffer
* `C-c C-d h`: look up the symbol at the cursor in the HyperSpec, in your web browser
* `C-c C-d d`: describe the symbol at the cursor
* `M-.`: jump to the definition of the symbol at the cursor; `M-,` jumps back

To quit, type a comma at the start of the REPL prompt, then `quit`, and press <kbd>Enter</kbd>.  The comma brings up SLIME's REPL shortcuts; `quit` shuts down your Lisp image and closes the connection.

### In the File

Open `roll-call.lisp` from Exercise 1.1.8 with `C-x C-f`.  Make sure it ends with the call you added in Exercise 1.1.9; if it doesn't, add it:

```lisp
(defun roll-call (names)
  (dolist (name names)
    (format t "~a, present!~%" name)))

(roll-call (list "Rico" "Zim" "Jelal"))
```

Then try each of these in turn:

1. Press `C-c C-k` to compile and load the file.  Switch to the REPL with `C-c C-z`: the three lines `Rico, present!`, `Zim, present!` and `Jelal, present!` are there, printed by the call at the end of the file.
2. Switch back with `C-x o`.  Put the cursor just after the closing parenthesis of the last line and press `C-x C-e`.  The three lines appear in the REPL again, and `NIL`, the return value, appears at the bottom of the window.
3. Put the cursor on `dolist` and press `C-c C-d h`.  Your browser opens the HyperSpec's entry for `dolist`.
4. Put the cursor on `roll-call` in the last line and press `M-.`.  The cursor jumps to the `defun`.

That is the heart of the SLIME workflow: change a definition, recompile just that definition with `C-c C-c`, and try it at the REPL, while the rest of your program keeps running.  You'll lean on it more and more as your programs grow, and each time you see a function in this book you don't know, `C-c C-d h` is the fastest way to read its entry in the Standard.

If you would like to go further, SLIME's own manual, at [slime.common-lisp.dev](https://slime.common-lisp.dev/), covers its debugger, inspector and cross-referencing commands.  SLY, a fork of SLIME with a different set of features, and Paredit, which keeps your parentheses balanced as you edit, are both worth a look once you're comfortable.

<ul class="pager">
  <li class="previous"><a href="/book/1-01-09-vscode/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-02-00-input-output/">Next &raquo;</a><li>
</ul>
