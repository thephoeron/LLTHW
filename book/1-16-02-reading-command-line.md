<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-16-00-command-line-utility/">Command-Line Utilities</a></li>
  <li class="active">Reading the Command-Line</li>
</ol>

## Exercise 1.16.2

# Reading the Command-Line

When you run a program, the shell splits your command into words, called *arguments*, and hands them to the program as a list of strings.  The ANSI Standard doesn't say how a Lisp program gets that list, so every implementation has its own way: in SBCL, it's the variable `sb-ext:*posix-argv*`, which you met as a counterexample in Exercise 1.13.9.  Code that reads it directly only works in SBCL.

UIOP, the portable utility library that comes with ASDF, which you met in Exercise 1.13.13, smooths over the differences.  `uiop:raw-command-line-arguments` returns the whole list, starting with the name of the program, and `uiop:command-line-arguments` returns only the arguments meant for your program.  A script run with `--script` doesn't load your init file, so Quicklisp isn't there; but `(require :asdf)` loads the ASDF that comes with SBCL, and UIOP with it.

### In the File

Create `args.lisp`:

```lisp
(require :asdf)

(format t "Arguments: ~S~%" (uiop:command-line-arguments))
(format t "Raw: ~S~%" (uiop:raw-command-line-arguments))
```

### On the Command Line

```
$ sbcl --script args.lisp -w radiogram.txt "two words"
$ sbcl --script args.lisp
$ sbcl --noinform --non-interactive --load args.lisp --end-toplevel-options -l radiogram.txt
```

### What You Should See

```
$ sbcl --script args.lisp -w radiogram.txt "two words"
Arguments: ("-w" "radiogram.txt" "two words")
Raw: ("sbcl" "-w" "radiogram.txt" "two words")
$ sbcl --script args.lisp
Arguments: NIL
Raw: ("sbcl")
$ sbcl --noinform --non-interactive --load args.lisp --end-toplevel-options -l radiogram.txt
Arguments: ("-l" "radiogram.txt")
Raw: ("sbcl" "-l" "radiogram.txt")
```

Each argument arrives as a string, exactly as the shell split it.  The quotation marks around `"two words"` tell the shell to keep them together, so your program gets one argument with a space in it, rather than two; the quotation marks themselves are gone.  Nothing checks whether `radiogram.txt` exists, or what `-w` means: arguments are only strings, and deciding what they mean is your program's job.

With no arguments, `uiop:command-line-arguments` returns `NIL`, the empty list---a case every command-line program has to handle.  In the raw list, SBCL has already removed the options it used itself, such as `--script args.lisp`, so only the program name, `sbcl`, is left in front of your arguments; other implementations may leave more there, which is one more reason to let UIOP sort it out.

The last command shows the other way to pass arguments to a program that you load into SBCL.  `--end-toplevel-options` marks the end of SBCL's options, so everything after it is yours, even an argument such as `--help` that SBCL would otherwise read as one of its own.  You'll use it to test your program from the shell in Exercise 1.16.8.

### Your Own Utility

Decide what arguments your utility will take.  Write a script that prints its arguments, and run it with a few different command-lines, including one with no arguments and one with an argument that has a space in it.

<ul class="pager">
  <li class="previous"><a href="/book/1-16-01-running-lisp/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-16-03-parsing-by-hand/">Next &raquo;</a><li>
</ul>
