<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-01-00-lisp-bootcamp/">Common Lisp Bootcamp</a></li>
  <li class="active">Configuring Your Development Environment</li>
</ol>

## Exercise 1.1.8

# Configuring Your Development Environment

Now that you've gotten yourself a feel for Common Lisp, you'll want to spend a little time configuring your development environment so that you can dive right into the code.  You need three things: a Common Lisp implementation, the Quicklisp library manager, and a text editor.  Everything else is a matter of personal taste---and as long as nothing interferes with your ability to learn and hack in Lisp, you can't really go wrong.

This exercise sets up the simplest environment that works: any plain-text editor in one window, and the Lisp REPL at the command line in another.  The next exercise sets up VS Code, and the Extra Credit exercise after it sets up Emacs with SLIME.  You can move to either of those whenever you like, but everything in this book can be done with the setup in this exercise alone.

## The In-Browser REPL

You can start hacking in Lisp right away with the in-browser REPL under the "Try Lisp" section of this site, listed in the navigation bar at the top of each page.  It takes you through a quick tour of Common Lisp so you can get your feet wet without installing anything.

To continue with this book, however, you will need to install Common Lisp on your computer.  Not all the exercises in this book will run in the in-browser REPL, so make sure you get SBCL installed and working correctly before moving on to the next exercise.

## Installing SBCL

Steel Bank Common Lisp is one of the easiest Lisp implementations to get up and running---it supports a wide selection of platforms out of the box, and it is actively maintained, with a new release roughly every month.  It compiles everything you enter at the REPL to native machine code, so even your experiments at the prompt run fast.  The transcripts in this book come from the latest SBCL; any conforming Common Lisp implementation will run the code, but some printed output may look a little different in yours.

### Windows

Download the Windows installer for the latest release from the official downloads page at [sbcl.org/platform-table.html](https://www.sbcl.org/platform-table.html).  There are separate `.msi` installers for x86-64 and ARM64 systems.

Once installed, you can run SBCL from the Start menu, or call it from a terminal window.  Windows Terminal with PowerShell offers better features than the old command prompt.

### macOS

On macOS, install SBCL with the Homebrew package manager, along with `rlwrap` (see below):

```sh
$ brew install sbcl rlwrap
```

### Linux

Most Linux distributions package SBCL, but how recent their version is varies a lot.  Install it with your package manager and check the version:

```sh
$ sbcl --version
```

Ubuntu 24.04 LTS, for example, ships SBCL 2.2.9, a release from 2022.  If your distribution's version is that old, download the latest Linux binary from the official downloads page instead, unpack it, and run its installer, which puts SBCL under `/usr/local`.  Replace `2.6.11` below with the version you downloaded:

```sh
$ tar xjf sbcl-2.6.11-x86-64-linux-binary.tar.bz2
$ cd sbcl-2.6.11-x86-64-linux
$ sudo sh install.sh
```

Then install the `rlwrap` package from your distribution.

<div class="alert alert-info">
  <p>
    <strong>Note:</strong> the SBCL REPL is minimal by design: it has no history, no line editing beyond what your terminal provides, and no completion.  On macOS and Linux, a separate tool called <code>rlwrap</code>, a readline wrapper, adds evaluation history and line editing to any command-line program, and can be configured for completions.  You can read more about it at <a href="https://github.com/hanslub42/rlwrap" target="_blank">github.com/hanslub42/rlwrap</a>.  On Windows, the terminal's own history is the closest equivalent.
  </p>
</div>

## Launching the REPL

Open a terminal and start SBCL---through `rlwrap` on macOS and Linux:

```sh
$ rlwrap sbcl
```

or on its own on Windows:

```sh
> sbcl
```

### What You Should See

```
This is SBCL 2.6.11, an implementation of ANSI Common Lisp.
More information about SBCL is available at <http://www.sbcl.org/>.

SBCL is free software, provided as is, with absolutely no warranty.
It is mostly in the public domain; some portions are provided under
BSD-style licenses.  See the CREDITS and COPYING files in the
distribution for more information.
* 
```

The `*` at the end is SBCL's prompt, waiting for you to type a form.  Your version number will probably be different.  To leave the REPL, evaluate `(exit)`, or press <kbd>Ctrl</kbd>+<kbd>D</kbd> on macOS and Linux.  The `exit` function is SBCL's own, not part of the ANSI Standard, and other implementations name it differently, but every one of them has some way to quit.

## Installing Quicklisp

Once you have SBCL up and running, the first thing you should do is install Quicklisp.  It's a library manager for Lisp, and will allow you to download community-supported libraries (which are distributed as ASDF systems, with their associated Lisp packages) and load them into your running Lisp image.  It also automatically resolves the dependencies of the libraries you load, and of your own Lisp projects.

From the command line, download the Quicklisp installer and load it into SBCL:

```sh
$ curl -O https://beta.quicklisp.org/quicklisp.lisp
$ rlwrap sbcl --load quicklisp.lisp
```

On Windows, download `https://beta.quicklisp.org/quicklisp.lisp` with your browser into the folder you're working in, then run `sbcl --load quicklisp.lisp` from there.

### What You Should See

After SBCL's banner, you will find yourself at the REPL, with some instructions:

```
  ==== quicklisp quickstart 2015-01-28 loaded ====

    To continue with installation, evaluate: (quicklisp-quickstart:install)

    For installation options, evaluate: (quicklisp-quickstart:help)

* 
```

### In the REPL

Do as the instructions say, and then tell Quicklisp to load itself automatically every time you start SBCL:

```lisp
(quicklisp-quickstart:install)

(ql:add-to-init-file)
```

### What You Should See

The first form prints a screenful of download progress while Quicklisp fetches its own code and the list of available libraries, and then confirms the installation:

```
  ==== quicklisp installed ====

    To load a system, use: (ql:quickload "system-name")

    To find systems, use: (ql:system-apropos "term")

    To load Quicklisp every time you start Lisp, use: (ql:add-to-init-file)

    For more information, see http://www.quicklisp.org/beta/

NIL
```

The second form tells you exactly what it's about to change in your SBCL init file, `.sbclrc` in your home folder, before it changes anything:

```
* (ql:add-to-init-file)
I will append the following lines to #P"/home/you/.sbclrc":

  ;;; The following lines added by ql:add-to-init-file:
  #-quicklisp
  (let ((quicklisp-init (merge-pathnames "quicklisp/setup.lisp"
                                         (user-homedir-pathname))))
    (when (probe-file quicklisp-init)
      (load quicklisp-init)))

Press Enter to continue.
#P"/home/you/.sbclrc"
```

Press <kbd>Enter</kbd> when it asks.  Your path will show your own home folder.  Notice the download progress lines, too: the installer itself came over HTTPS, but the Quicklisp client still fetches libraries over plain HTTP.

That's it!  You can now use `ql:system-apropos` to search for libraries, and `ql:quickload` to download and load them.  You can put your own Lisp projects under `~/quicklisp/local-projects/` so that Quicklisp can find them automatically; then you will be able to quickload your own projects just like the libraries distributed with Quicklisp.  Quicklisp isn't the only way to get Lisp libraries---Exercise 1.12.17 introduces two others, ocicl and Ultralisp---but it's the one this book uses by default.

## Choosing a Text Editor

If you ask any Lisp programmer what editor you should be using, a lot of them will tell you: Emacs, with SLIME.  That combination is powerful, but the learning curve is steep, and learning Lisp and Emacs at the same time as a newbie can slow you down on both.  So the policy of this book is: use what you know, and make it work until you know Lisp well enough to get comfortable with a dedicated Lisp environment.

All you really need at the moment is a plain-text editor---one that saves exactly the characters you type, with no formatting.  A word processor won't do.  The features worth looking for are:

* **Parenthesis matching**, which highlights the partner of the parenthesis next to your cursor.  This is the one feature you'll miss most if you don't have it.
* **Syntax highlighting** for Lisp, which colours strings, comments and symbols differently.
* **Automatic indentation**, so that your code follows the style in Exercise 1.1.7 without you counting spaces.

Notepad++ on Windows and Sublime Text on Windows, macOS and Linux both highlight Lisp out of the box; Sublime Text is free to evaluate, but needs a paid licence for continued use.  If you already use Vim, Slimv and Vlime both bring most of SLIME's features to it.

## Working From the Command Line

With a text editor and the REPL side by side, you can write code in a file, load it into your running Lisp image, and try it out at the prompt.  This is the basic edit-load-test loop of Lisp development, and the more advanced environments in the next two exercises do exactly the same thing, just with fewer keystrokes.

### In the File

Make a folder for your work in this book, and save the following code in it as `roll-call.lisp`:

```lisp
(defun roll-call (names)
  (dolist (name names)
    (format t "~a, present!~%" name)))
```

### In the REPL

Start SBCL from that same folder, so it can find the file by name, then load the file and call the function it defines:

```lisp
(load "roll-call.lisp")

(roll-call (list "Rico" "Zim" "Jelal"))
```

### What You Should See

```lisp
* (load "roll-call.lisp")
T

* (roll-call (list "Rico" "Zim" "Jelal"))
Rico, present!
Zim, present!
Jelal, present!
NIL
```

`load` reads and evaluates every form in the file, in order, as if you had typed them at the REPL, and returns `T` when it succeeds.  Once it has, `roll-call` is defined in your Lisp image, and you can call it as often as you like.  If you change the file, load it again, and the new definition replaces the old one---you don't have to restart Lisp.

Notice that `roll-call` printed three lines and *then* returned `NIL`.  The printed lines are output, a side-effect of `format`; `NIL` is the return value of the `dolist` form, which is also the return value of the function.

### Running Lisp Files as Scripts

You don't always need the REPL.  SBCL can load a file and quit when it's done, which lets you run Lisp code like any other command-line program.  These command-line options are SBCL's own; other implementations offer the same abilities, under different names.

To run one file and exit, use `--script`:

```sh
$ sbcl --script roll-call.lisp
```

That loads `roll-call.lisp` and exits, printing nothing---because the file only *defines* `roll-call`, it never calls it.  To make a file that does something when run, save this as `muster.lisp`:

```lisp
#!/usr/local/bin/sbcl --script
(defun roll-call (names)
  (dolist (name names)
    (format t "~a, present!~%" name)))

(roll-call (list "Rico" "Zim" "Jelal"))
```

The first line is a *shebang* line: on macOS and Linux it tells the shell which program should run the file, and SBCL skips it when it loads a script.  If `which sbcl` shows SBCL somewhere other than `/usr/local/bin/sbcl`, change the line to match.  Then make the file executable and run it:

```sh
$ chmod +x muster.lisp
$ ./muster.lisp
```

On Windows, which ignores shebang lines, run `sbcl --script muster.lisp` instead.

### What You Should See

```
Rico, present!
Zim, present!
Jelal, present!
```

`--script` turns off SBCL's init files---so Quicklisp is not loaded automatically---and its interactive debugger, so a script that hits an error prints a message and exits instead of waiting for you.  When you want your init file, and a file loaded before you start working, combine `--load` and `--eval` instead:

```sh
$ rlwrap sbcl --load roll-call.lisp
```

loads the file and leaves you at the REPL, ready to call `roll-call`, while

```sh
$ sbcl --non-interactive --load roll-call.lisp --eval '(roll-call (list "Rico"))'
```

loads the file, evaluates the form, and quits.  Shells differ in how they quote, and the single quotes above suit macOS and Linux; on Windows, the simplest route is to put the form at the end of a file and run it with `--script`.

<ul class="pager">
  <li class="previous"><a href="/book/1-01-07-style-guide/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-01-09-vscode/">Next &raquo;</a><li>
</ul>
