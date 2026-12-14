<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-format/">Format Strings</a></li>
  <li class="active">Newlines, Fresh Lines, and Tildes</li>
</ol>

## Exercise 1.19.7

# Newlines, Fresh Lines, and Tildes

Three of the directives from Exercise 1.2.13 take a prefix parameter that you haven't used yet: a count.  `~n%` prints *n* newlines, `~n~` prints *n* tildes, and `~n&` starts a fresh line and then prints *n* - 1 more newlines.

### In the REPL

```lisp
(format t "Tom~2%Pat")

(format t "~3~")

(format t "~&Tom~3&Pat")

(format t "~0&Tom")
```

### What You Should See

```lisp
* (format t "Tom~2%Pat")
Tom

Pat
NIL

* (format t "~3~")
~~~
NIL

* (format t "~&Tom~3&Pat")
Tom


Pat
NIL

* (format t "~0&Tom")
Tom
NIL
```

The first form prints `Tom`, two newlines, and `Pat`, leaving one blank line between them.  The second prints three tildes.

The third form is the interesting one.  `~&` prints a newline only if the output isn't already at the beginning of a line, as you learned in Exercise 1.2.13.  When you type a form at the REPL and press Enter, the output starts at the beginning of a line, so the first `~&` prints nothing.  Then, after `Tom`, `~3&` starts a fresh line and adds two more newlines---three newlines in all, leaving two blank lines before `Pat`.  If the output had already been at the beginning of a line, it would have printed only two.  That's what makes `~&` and `~n&` safe to use when you don't know where the last output left off: you get the blank lines you asked for, without an extra one.

A count of zero is allowed too.  `~0&` prints nothing at all, and so do `~0%` and `~0~`.  On its own that's not very useful, but with a `V` parameter from Exercise 1.19.3, it lets you choose at run time how many newlines to print, including none.

One more directive belongs with these: `~|`, which prints a page separator character, or *n* of them with `~n|`, if it can.  What a page separator does depends on where the text ends up---a printer may start a new sheet of paper, while a terminal may show a strange symbol or nothing at all---so try it yourself, rather than relying on how it looks in this book.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-06-characters/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-08-printer-padding/">Next &raquo;</a><li>
</ul>
