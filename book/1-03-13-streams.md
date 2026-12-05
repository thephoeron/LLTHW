<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-03-00-getting-input/">Getting Input From Users</a></li>
  <li class="active">Input and Output Streams</li>
</ol>

## Exercise 1.3.13

# Input and Output Streams

As you learned in Chapter 1.2, Lisp reads and writes through *streams*.  Your Lisp provides some standard streams in special variables: `*standard-output*` is where output normally goes, `*standard-input*` is where input normally comes from, and `*query-io*` is a two-way stream meant for asking the user questions and reading their answers.

When you evaluate `(read-line *query-io*)` below, type `Waldo` and press <kbd>Enter</kbd>.

### In the REPL

```lisp
(format *standard-output* "Hello, Waldo!~%")

(input-stream-p *query-io*)

(output-stream-p *query-io*)

(format *query-io* "What is your name? ")

(read-line *query-io*)

(finish-output *query-io*)
```

### What You Should See

```lisp
* (format *standard-output* "Hello, Waldo!~%")
Hello, Waldo!
NIL

* (input-stream-p *query-io*)
T

* (output-stream-p *query-io*)
T

* (format *query-io* "What is your name? ")
What is your name? NIL

* (read-line *query-io*)
Waldo
"Waldo"
NIL

* (finish-output *query-io*)
NIL
```

`format` with `*standard-output*` as its destination prints to the REPL, just like `format t`.  `input-stream-p` and `output-stream-p` confirm that `*query-io*` goes both ways: you can write a question to it and read the answer back from it.

The last form is easy to overlook, but it matters.  Output streams are often *buffered*: the characters you write are collected and sent to the screen in batches, for efficiency.  If you write a question without a newline and then wait for input, your user might see nothing at all, because the question is still sitting in the buffer.  `finish-output` does its best to make sure that everything in the buffer has reached its destination before your program carries on.  At the REPL, you probably saw the question either way, but in a compiled program, or in another implementation, you might not---so always call `finish-output` after writing a prompt.

<ul class="pager">
  <li class="previous"><a href="/book/1-03-12-numbers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-03-14-simple-prompts/">Next &raquo;</a><li>
</ul>
