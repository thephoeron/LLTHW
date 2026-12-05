<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Extra Credit: Getting Input From Users</li>
</ol>

## Chapter 1.3 --- Extra Credit

# Getting Input From Users

<!-- To be verified by the author (2026-12-05): this epigraph is attributed to Waldo & Magic, Inc.; some sources place it in The Notebooks of Lazarus Long (Time Enough for Love). -->

> "Never worry about theory as long as the machinery does what it's supposed to do."
> <footer>Robert A. Heinlein, <em>Waldo &amp; Magic, Inc.</em></footer>

Often, as a programmer you'll need to handle unpredictable user input.  You have no way of knowing what a user might try to enter when you give them a prompt or a form, whether because of unfamiliarity with the system, ignorance of some arbitrary convention, or in the worst case, malicious intent.  Not all programs *need* a way to handle data entry or text commands---but when your program does, it's important to consider in advance how you will validate all user input before it is parsed, read, evaluated, or stored by Lisp---because as a programmer you have made certain assumptions about how your program will be used, and both your users and future-you will thank you for validating input and handling issues in a sensible and interactive way that can be easily understood.

Lisp has some particularly powerful tools for handling all these possibilities.  You can even give your users a complete Lisp REPL that allow them to live-hack your application for customizability---but it could also allow them to easily break everything.  Given a few best practices, however, you can implement a validated, sandboxed shell; prevent SQL injection attacks; and more.

We won't be going over every aspect of this task here, but this Extra Credit chapter should be enough to get you thinking about validating every possible interaction a user might have with your program, to keep it secure and stable.

This chapter contains:

* [READ: An Introduction to the Lisp Reader](/book/1-03-01-read/)
* [EVAL: An Introduction to the Lisp Evaluator](/book/1-03-02-eval/)
* [The Debugger](/book/1-03-03-debugger/)
* [Restarts](/book/1-03-04-restarts/)
* [Warnings and Errors](/book/1-03-05-warnings-errors/)
* [Sequences](/book/1-03-06-sequences/)
* [More Sequences](/book/1-03-07-more-sequences/)
* [Sequence Operations](/book/1-03-08-sequence-operations/)
* [Concatenation](/book/1-03-09-concatenation/)
* [Splitting](/book/1-03-10-splitting/)
* [Replacing](/book/1-03-11-replacing/)
* [Numbers](/book/1-03-12-numbers/)
* [Input and Output Streams](/book/1-03-13-streams/)
* [Simple Prompts](/book/1-03-14-simple-prompts/)
* [Custom Prompts](/book/1-03-15-custom-prompts/)
* [Handling Input From Custom Prompts](/book/1-03-16-handling-input/)

<ul class="pager">
  <li class="previous"><a href="/book/1-02-19-pretty-printing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-03-01-read/">Next &raquo;</a><li>
</ul>
