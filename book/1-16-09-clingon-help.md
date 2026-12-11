<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-16-00-command-line-utility/">Command-Line Utilities</a></li>
  <li class="active">Clingon: Usage and Help</li>
</ol>

## Exercise 1.16.9

# Clingon: Usage and Help

When someone meets your program for the first time, they'll type its name and `--help`, and what comes back is all the guidance they'll get.  A help page that's worth reading has a few parts that people have come to expect: the program's name and what it does, a *synopsis* of how to call it, every option with a short description, a few examples, and who wrote it.

Clingon builds the help page from the command itself.  You've already given each option a description; now give the command a description, a usage line for the synopsis, a version, its authors and licence, and a list of examples, each one a pair of an explanation and a command-line.  The `--help` and `--version` options, which every command got automatically in Exercise 1.16.7, use them.

### In the File

In `main.lisp`, replace `lwc/command`:

```lisp
(defun lwc/command ()
  (clingon:make-command
   :name "lwc"
   :description "count the lines, words, and characters in files"
   :version "1.0.0"
   :authors (list "Your Name <you@example.org>")
   :license "MIT"
   :usage "[-lwc] [FILE]..."
   :examples (list (cons "Count the words in a file:" "lwc -w radiogram.txt")
                   (cons "Count the lines in two files:" "lwc -l radiogram.txt packing-list.txt"))
   :options (lwc/options)
   :handler #'lwc/handler))
```

### On the Command Line

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "lwc" :silent t)' --eval '(lwc:main)' --end-toplevel-options --help
$ sbcl --noinform --non-interactive --eval '(ql:quickload "lwc" :silent t)' --eval '(lwc:main)' --end-toplevel-options --version
$ sbcl --noinform --non-interactive --eval '(ql:quickload "lwc" :silent t)' --eval '(lwc:main)' --end-toplevel-options --lin radiogram.txt
```

### What You Should See

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "lwc" :silent t)' --eval '(lwc:main)' --end-toplevel-options --help
NAME:
  lwc - count the lines, words, and characters in files

USAGE:
  lwc [-lwc] [FILE]...

OPTIONS:
      --help     display usage information and exit
      --version  display version and exit
  -c, --chars    count characters
  -l, --lines    count lines
  -w, --words    count words

EXAMPLES:

  Count the words in a file:

    lwc -w radiogram.txt

  Count the lines in two files:

    lwc -l radiogram.txt packing-list.txt

AUTHORS:
  Your Name <you@example.org>

LICENSE:
  MIT

$ sbcl --noinform --non-interactive --eval '(ql:quickload "lwc" :silent t)' --eval '(lwc:main)' --end-toplevel-options --version
lwc version 1.0.0
$ sbcl --noinform --non-interactive --eval '(ql:quickload "lwc" :silent t)' --eval '(lwc:main)' --end-toplevel-options --lin radiogram.txt
Unknown option --lin of kind LONG
```

Clingon lays out the sections in the order a Unix manual page would, and lines up the option names in one column and their descriptions in another, with your own options sorted by name after the two that every command gets.  The usage line comes from `:usage`, after the program's name: square brackets mark the parts that can be left out, and `...` marks a part that can be repeated, which is the usual way to write a synopsis.  Clingon doesn't check it against your options, so keep it up to date yourself.

The examples are worth the most of anything here.  People skim the option list, but they copy an example, change one word, and run it; so make your examples real command-lines that work as written, with file names that look like the ones your users will have.

`--help` and `--version` both exit with code `0`, since they did what was asked.  Clingon doesn't guess at partial option names, so `--lin` is an unknown option, as it would be for most Unix programs; in Extra Credit Exercise 1.16.16, you'll meet a library that does.

### Your Own Utility

Write a description, a usage line, and at least two examples for your utility, and read its help page as if you'd never seen the program before.  Is there anything you'd still have to ask the author?  Fix the help page until there isn't.

<ul class="pager">
  <li class="previous"><a href="/book/1-16-08-clingon-handlers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-16-10-sub-commands/">Next &raquo;</a><li>
</ul>
