<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Extra Credit: Command-Line Utilities</li>
</ol>

## Chapter 1.23 --- Extra Credit

# Command-Line Utilities

> TODO(epigraph): <em>The Pursuit of the Pankera</em>, "Don't bang your head against a stone wall" (chapter unknown).
> <footer>Robert A. Heinlein, <em>The Pursuit of the Pankera</em></footer>

<!-- To be verified by the author (2026-12-30): the names taken from The Pursuit of the Pankera, written from memory: Zeb Carter and Deety (Exercises 1.23.3 and 1.23.13). -->

Every modern operating system gives you a command-line, and long before there were windows and mice to point with, it was the only way to talk to a computer at all.  The graphical desktop isn't built on top of it---both are clients of the same operating system underneath---but the command-line is still the interface programmers come back to, because it's the one programs can use, too.  You can type a command, or put it in a script, or pipe its output into another command, and the same program works the same way in all three.

That's what makes a well-made command-line utility so useful: it does one job, takes its instructions from its arguments, writes its results to standard output, complains on standard error, and tells whoever ran it whether it succeeded with its exit code.  Up to now, every Lisp program you've written has lived inside a Lisp session.  In this chapter, you'll write programs that don't need one: you type their names in your terminal, and they run, like any other program on your computer.

Command-line interfaces may not seem like a big deal at first glance.  You enter a few words in the terminal, and you get your output.  Where's the challenge in that?  In my experience, though, designing a good command-line interface is harder than designing a graphical one: when the only thing your users have to guide them is the output of `--help`, every option name, default, and error message has to be right, because there's nothing else on the screen to help them.

We'll start by reading the command-line by hand, with the string functions from Chapter 1.3 and the conditionals from Chapter 1.13, so you know exactly what an options library does for you, and use the error handling from Chapter 1.19 to cope with files that can't be read.  Then we'll hand the job over to Clingon, a library that parses options, generates help text, and organizes a program into commands and sub-commands.  Finally, we'll use ASDF, which you learned in Chapter 1.12, to build a standalone executable---a single file you can copy to another computer with the same operating system and run there, with no Lisp installed.

My example is a small word counter, `lwc`, in the spirit of the Unix `wc` utility.  You'll build your own command-line utility alongside it, one step at a time, and at the end of the chapter you'll turn two earlier projects into programs, too: your text adventure from Chapter 1.15 becomes a game you can start from your shell, and your web application from Chapter 1.22 becomes a *daemon*, a background service that keeps running after you close your terminal.

<div class="alert alert-info">
  <p><strong>Before you begin:</strong> This chapter builds on Chapter 1.22, <em>A Simple Web Application</em>, which is also Extra Credit.</p>
</div>

This chapter contains:

* [Running Lisp from the Shell](/book/1-23-01-running-lisp/)
* [Reading the Command-Line](/book/1-23-02-reading-command-line/)
* [Parsing Arguments by Hand](/book/1-23-03-parsing-by-hand/)
* [Standard Output, Error Output, and Exit Codes](/book/1-23-04-exit-codes/)
* [Handling Errors at the Top Level](/book/1-23-05-top-level-errors/)
* [Scripts, and Why They Shouldn't Load Quicklisp](/book/1-23-06-scripts-quicklisp/)
* [Introducing Clingon: Options](/book/1-23-07-clingon-options/)
* [Clingon: Commands and Handlers](/book/1-23-08-clingon-handlers/)
* [Clingon: Usage and Help](/book/1-23-09-clingon-help/)
* [Clingon: Sub-commands](/book/1-23-10-sub-commands/)
* [Building an Executable with ASDF](/book/1-23-11-executables/)
* [What's Inside an Executable](/book/1-23-12-inside-executables/)
* [Your Text Adventure as a Command-Line Program](/book/1-23-13-text-adventure/)
* [Your Web App as a Daemon](/book/1-23-14-daemon/)
* [Running Your Daemon as a Service](/book/1-23-15-services/)
* Extra Credit: [Clon: The Command-Line Options Nuker](/book/1-23-16-clon/)
* Extra Credit: [Shell Completions with Clingon](/book/1-23-17-completions/)
* Extra Credit: [Shipping Foreign Libraries with Deploy](/book/1-23-18-deploy/)
* Extra Credit: [Delivering Applications with LispWorks (Commercial)](/book/1-23-19-lispworks-delivery/)

<ul class="pager">
  <li class="previous"><a href="/book/1-22-18-clack/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-23-01-running-lisp/">Next &raquo;</a><li>
</ul>
