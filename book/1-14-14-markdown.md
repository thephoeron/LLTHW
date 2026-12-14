<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-simple-web-app/">A Simple Web Application</a></li>
  <li class="active">3bmd: Markdown in Lisp</li>
</ol>

## Exercise 1.14.14

# 3bmd: Markdown in Lisp

Not everything on a site should be written in Lisp.  The words on a page, a member's record, say, are easier to write and edit as plain text.  *Markdown* is a plain-text format for exactly that: a line starting with `#` is a heading, `**two asterisks**` make text bold, `*one*` makes it italic, and lines starting with `*` form a list.  The book you're reading is written in Markdown.

3bmd converts Markdown into HTML.  Its `parse-string-and-print-to-stream` function reads Markdown from a string and writes the HTML to a stream.  To get the HTML back as a string, give it a string output stream with `with-output-to-string`, which you met in Exercise 1.2.15.

### In the REPL

Type the `defparameter` form with its string exactly as shown, starting each line of Markdown at the left margin:

```lisp
(ql:quickload "3bmd" :silent t)

(defparameter *record*
  "# Mary Sperling

A member of the **Howard Families**.

* Family: Sperling
* Records kept by: *the Howard Foundation*
")

(with-output-to-string (out)
  (3bmd:parse-string-and-print-to-stream *record* out))

(with-output-to-string (out)
  (3bmd:parse-string-and-print-to-stream "Tea & <cakes>" out))
```

### What You Should See

```lisp
* (ql:quickload "3bmd" :silent t)
("3bmd")

* (defparameter *record*
    "# Mary Sperling

A member of the **Howard Families**.

* Family: Sperling
* Records kept by: *the Howard Foundation*
")
*RECORD*

* (with-output-to-string (out)
    (3bmd:parse-string-and-print-to-stream *record* out))
"<h1>Mary Sperling</h1>

<p>A member of the <strong>Howard Families</strong>.</p>

<ul>
<li>Family: Sperling</li>
<li>Records kept by: <em>the Howard Foundation</em></li>
</ul>
"

* (with-output-to-string (out)
    (3bmd:parse-string-and-print-to-stream "Tea & <cakes>" out))
"<p>Tea &amp; <cakes></p>
"
```

Each piece of Markdown became the HTML tag it stands for: the `#` line an `<h1>`, the paragraph a `<p>`, the bold and italic text `<strong>` and `<em>`, and the starred lines a `<ul>` list.  Markdown cares about where lines start, which is why the string's lines have to begin at the left margin; a line indented by four spaces is a block of code in Markdown, not a heading or a list.

The counterexample shows an important difference between 3bmd and Spinneret.  3bmd escapes a lone `&`, but it passes `<cakes>` straight through, because Markdown allows HTML inside it on purpose, so writers can use tags Markdown has no syntax for.  That's fine for Markdown you write yourself.  But never convert Markdown that comes from your visitors with 3bmd alone, or they can put their own HTML and scripts into your pages, the cross-site scripting attack from Exercise 1.14.9.

3bmd follows the original Markdown syntax, with extensions you can load as separate systems: `3bmd-ext-code-blocks`, for instance, adds the fenced code blocks this book uses for its examples.

### Your Own Web App

Write a short Markdown file for one of the pages on your own site, read it into a string, and convert it to HTML at the REPL.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-13-parenscript/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-15-web-application/">Next &raquo;</a><li>
</ul>
