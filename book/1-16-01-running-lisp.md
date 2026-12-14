<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-16-00-command-line-utility/">Command-Line Utilities</a></li>
  <li class="active">Running Lisp from the Shell</li>
</ol>

## Exercise 1.16.1

# Running Lisp from the Shell

You've been starting Lisp from your shell since Chapter 1.1, and in Exercise 1.12.12 you used SBCL's command-line options to load your game and start it in one go.  A Lisp implementation is a command-line program itself, and its options decide what it does when it starts: load files, evaluate forms, start a REPL, and quit.  Every implementation has options like these, but their names differ, so this exercise uses SBCL's; if you're using another Lisp, look them up in its manual.

The most useful of them for this chapter is `--script`.  It loads one file without printing SBCL's banner, without loading your init files, and with the debugger turned off, and then it quits.  A file meant to be run that way is called a *script*.

Make a folder for this chapter's work, named `cli`, and work in it from now on.

### In the File

Create `hello.lisp`:

```lisp
#!/usr/bin/env -S sbcl --script
(format t "Hello from Lisp!~%")
```

### On the Command Line

```
$ sbcl --script hello.lisp
$ chmod +x hello.lisp
$ ./hello.lisp
$ sbcl --noinform --non-interactive --eval '(format t "~A~%" (* 6 7))'
$ sbcl --non-interactive --load hello.lisp
```

### What You Should See

```
$ sbcl --script hello.lisp
Hello from Lisp!
$ chmod +x hello.lisp
$ ./hello.lisp
Hello from Lisp!
$ sbcl --noinform --non-interactive --eval '(format t "~A~%" (* 6 7))'
42
```

The first line of `hello.lisp` is a *shebang* line.  On Linux, macOS, and other Unix-like systems, when you run a file that starts with `#!`, the operating system runs the program named on that line and hands it your file.  Here, `env` finds `sbcl` wherever it is on your `PATH`, and its `-S` option splits the rest of the line into separate arguments, so the file runs as `sbcl --script hello.lisp`.  `chmod +x` marks the file as executable, so you can run it by name.  Windows doesn't read shebang lines, so on Windows, run scripts with `sbcl --script` instead.

`--script` knows to skip the shebang line, but `--load` doesn't: the last command, which loads `hello.lisp` the ordinary way, stops with a `READ error`, because `#!` means nothing to the Lisp reader.  Look at its output, and you'll find SBCL's banner first, then the error, then a backtrace.  `--noinform` hides the banner, and `--non-interactive` turns the debugger off and quits when it's done, which is why the `--eval` command prints `42` and exits without leaving you in a REPL.

SBCL's options come in two groups, which must be given in order: *runtime options*, such as `--noinform`, which the program that starts the Lisp image reads, and *toplevel options*, such as `--eval` and `--load`, which the Lisp image itself reads.  Anything after those belongs to your program, as you'll see in the next exercise.  `sbcl --help` lists them all.

### Your Own Utility

Think of a small, useful job for a command-line program of your own: counting something, converting a file from one format to another, or printing a report about a folder.  Write it down in one sentence, and make a script that prints that sentence when you run it.

<ul class="pager">
  <li class="previous"><a href="/book/1-16-00-command-line-utility/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-16-02-reading-command-line/">Next &raquo;</a><li>
</ul>
