<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-11):</strong> Chapter 1.23 has been written as one file per exercise, starting at <code>1-23-00-command-line-utility.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Extra Credit: Command-Line Utilities</li>
</ol>

## Chapter 1.23 --- Extra Credit

# Command-Line Utilities

> "My old man says when it's time to be counted, the important thing is to be man enough to stand up."
> <footer>Robert A. Heinlein, <em>Between Planets</em></footer>

<!-- To be verified by the author (2026-12-11): this epigraph's wording and its attribution to Between Planets have not been checked against the book. -->

Every modern operating system gives you a command-line, and long before there were windows and mice to point with, it was the only way to talk to a computer at all.  The graphical desktop isn't built on top of it---both are clients of the same operating system underneath---but the command-line is still the interface programmers come back to, because it's the one programs can use, too.  You can type a command, or put it in a script, or pipe its output into another command, and the same program works the same way in all three.

That's what makes a well-made command-line utility so useful: it does one job, takes its instructions from its arguments, writes its results to standard output, complains on standard error, and tells whoever ran it whether it succeeded with its exit code.  Up to now, every Lisp program you've written has lived inside a Lisp session.  In this chapter, you'll write programs that don't need one: you type their names in your terminal, and they run, like any other program on your computer.

Command-line interfaces may not seem like a big deal at first glance.  You enter a few words in the terminal, and you get your output.  Where's the challenge in that?  In my experience, though, designing a good command-line interface is harder than designing a graphical one: when the only thing your users have to guide them is the output of `--help`, every option name, default, and error message has to be right, because there's nothing else on the screen to help them.

We'll start by reading the command-line by hand, with the string functions from Chapter 1.3 and the conditionals from Chapter 1.13, so you know exactly what an options library does for you.  Then we'll hand the job over to Clingon, a library that parses options, generates help text, and organizes a program into commands and sub-commands.  Finally, we'll use ASDF, which you learned in Chapter 1.12, to build a standalone executable---a single file you can copy to another computer with the same operating system and run there, with no Lisp installed.

My example is a small word counter, `lwc`, in the spirit of the Unix `wc` utility.  You'll build your own command-line utility alongside it, one step at a time, and at the end of the chapter you'll turn two earlier projects into programs, too: your text adventure from Chapter 1.15 becomes a game you can start from your shell, and your web application from Chapter 1.22 becomes a *daemon*, a background service that keeps running after you close your terminal.

<div class="alert alert-info">
  <p><strong>Before you begin:</strong> This chapter builds on Chapter 1.22, <em>A Simple Web Application</em>, which is also Extra Credit.</p>
</div>

This chapter will contain exercises on:

* Running Lisp from the Shell
* Reading the Command-Line
* Parsing Arguments by Hand
* Standard Output, Error Output, and Exit Codes
* Handling Errors at the Top Level
* Scripts, and Why They Shouldn't Load Quicklisp
* Introducing Clingon: Options
* Clingon: Commands and Handlers
* Clingon: Usage and Help
* Clingon: Sub-commands
* Building an Executable with ASDF
* What's Inside an Executable
* Your Text Adventure as a Command-Line Program
* Your Web App as a Daemon
* Running Your Daemon as a Service

Extra Credit exercises on:

* Clon: The Command-Line Options Nuker
* Shell Completions with Clingon
* Shipping Foreign Libraries with Deploy
* Delivering Applications with LispWorks (Commercial)

## Exercise 1.23.1

**Running Lisp from the Shell**

## Exercise 1.23.2

**Reading the Command-Line**

## Exercise 1.23.3

**Parsing Arguments by Hand**

## Exercise 1.23.4

**Standard Output, Error Output, and Exit Codes**

## Exercise 1.23.5

**Handling Errors at the Top Level**

## Exercise 1.23.6

**Scripts, and Why They Shouldn't Load Quicklisp**

## Exercise 1.23.7

**Introducing Clingon: Options**

## Exercise 1.23.8

**Clingon: Commands and Handlers**

## Exercise 1.23.9

**Clingon: Usage and Help**

## Exercise 1.23.10

**Clingon: Sub-commands**

## Exercise 1.23.11

**Building an Executable with ASDF**

## Exercise 1.23.12

**What's Inside an Executable**

## Exercise 1.23.13

**Your Text Adventure as a Command-Line Program**

## Exercise 1.23.14

**Your Web App as a Daemon**

## Exercise 1.23.15

**Running Your Daemon as a Service**

## Extra Credit Exercise 1.23.16

**Clon: The Command-Line Options Nuker**

## Extra Credit Exercise 1.23.17

**Shell Completions with Clingon**

## Extra Credit Exercise 1.23.18

**Shipping Foreign Libraries with Deploy**

## Extra Credit Exercise 1.23.19

**Delivering Applications with LispWorks (Commercial)**

<ul class="pager">
  <li class="previous"><a href="/book/1-13-21-destructuring-case/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-16-map-loop/">Next &raquo;</a><li>
</ul>
