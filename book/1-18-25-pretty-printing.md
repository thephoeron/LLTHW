<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-format/">Format Strings</a></li>
  <li class="active">Pretty-Printing Basics</li>
</ol>

## Exercise 1.18.25

# Pretty-Printing Basics

The *pretty printer* is the part of the Lisp printer that decides where to break long output across lines, and how far to indent each line.  It's what lays out long lists and forms neatly at the REPL.  `format` has directives that give you the same control over your own output.

The heart of it is the *logical block*: `~<` and `~:>` surround a body, and the block's argument---a list---supplies the arguments for the body.  Inside the block, `~_` marks a *conditional newline*: a place where the line may be broken.  By default, if the whole block fits on the line, none of its conditional newlines break; if it doesn't fit, they all do.  `~nI` sets the indentation of the lines after a break: `n` columns further in than the start of the block's body, which is just after its prefix.

With the colon modifier, `~:<` puts parentheses around the block, like a list.  And a logical block can have a prefix and a suffix of its own, separated from the body with `~;`, as in `~<[~;body~;]~:>`.

The layout depends on two printer variables.  `*print-pretty*` must be true for the pretty printer to break lines at all, and `*print-right-margin*` sets the width of the line.  If it's `nil`, its default, the width is taken from the output stream if that's possible, and is otherwise up to the implementation, so each example in this exercise binds both variables, to get the same output in every Lisp.

### In the REPL

```lisp
(let ((*print-pretty* t)
      (*print-right-margin* 50))
  (format nil "~:<~A ~_~A ~_~A~:>" '(dak-broadbent rog-broadbent penny-and-capek)))

(let ((*print-pretty* t)
      (*print-right-margin* 30))
  (format nil "~:<~A ~_~A ~_~A~:>" '(dak-broadbent rog-broadbent penny-and-capek)))

(let ((*print-pretty* t)
      (*print-right-margin* 30))
  (format nil "~:<~A ~2I~_~A ~_~A~:>" '(launch dak-broadbent penny-and-capek)))

(let ((*print-pretty* t)
      (*print-right-margin* 30))
  (format nil "~<[~;~A ~_~A ~_~A~;]~:>" '(dak-broadbent rog-broadbent penny-and-capek)))

(let ((*print-pretty* nil)
      (*print-right-margin* 30))
  (format nil "~:<~A ~_~A ~_~A~:>" '(dak-broadbent rog-broadbent penny-and-capek)))
```

### What You Should See

```lisp
* (let ((*print-pretty* t)
        (*print-right-margin* 50))
    (format nil "~:<~A ~_~A ~_~A~:>" '(dak-broadbent rog-broadbent penny-and-capek)))
"(DAK-BROADBENT ROG-BROADBENT PENNY-AND-CAPEK)"

* (let ((*print-pretty* t)
        (*print-right-margin* 30))
    (format nil "~:<~A ~_~A ~_~A~:>" '(dak-broadbent rog-broadbent penny-and-capek)))
"(DAK-BROADBENT
 ROG-BROADBENT
 PENNY-AND-CAPEK)"

* (let ((*print-pretty* t)
        (*print-right-margin* 30))
    (format nil "~:<~A ~2I~_~A ~_~A~:>" '(launch dak-broadbent penny-and-capek)))
"(LAUNCH
   DAK-BROADBENT
   PENNY-AND-CAPEK)"

* (let ((*print-pretty* t)
        (*print-right-margin* 30))
    (format nil "~<[~;~A ~_~A ~_~A~;]~:>" '(dak-broadbent rog-broadbent penny-and-capek)))
"[DAK-BROADBENT
 ROG-BROADBENT
 PENNY-AND-CAPEK]"

* (let ((*print-pretty* nil)
        (*print-right-margin* 30))
    (format nil "~:<~A ~_~A ~_~A~:>" '(dak-broadbent rog-broadbent penny-and-capek)))
"(DAK-BROADBENT ROG-BROADBENT PENNY-AND-CAPEK)"
```

In the first form, the whole block fits in fifty columns, so it's printed on one line.  In the second, the line is only thirty columns wide, the block doesn't fit, and every `~_` breaks; the lines after the first are indented to line up with the start of the block's body, just inside the parenthesis.

The third form adds `~2I` before the first break, so the lines after it are indented two columns further in than they were in the second form.  The fourth uses a prefix and suffix of its own instead of parentheses.  And the last turns `*print-pretty*` off: the conditional newlines are ignored, and the block is printed on one line however long it is.

A logical block's argument is meant to be a list, but the pretty printer handles anything you give it: if the argument isn't a list, it's printed as if with `~W`.  Inside the block, `~^` stops the body when the list runs out, as you'd expect from Exercise 1.18.21.  There's much more the pretty printer can do, and Extra Credit Exercise 1.18.28 shows you more of it.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-24-function-calls/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-26-formatter/">Next &raquo;</a><li>
</ul>
