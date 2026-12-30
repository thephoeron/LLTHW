<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-29-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">Write Your Own DSL: Finding the Domain's Natural Expression</li>
</ol>

## Exercise 1.29.18

# Write Your Own DSL: Finding the Domain's Natural Expression

Once you've chosen a domain, study how the people in it already write about it.  Don't invent a notation; find the one that's there, and work out which parts of it are ideas and which are only punctuation.

Picture the card pinned up in the Stuarts' kitchen.  It might say: *Watch: John, Betty, Mrs. Stuart, in turn, from Monday.  Nobody on Saturday or Sunday.  This week, Mrs. Stuart takes Thursday.*  Three sentences, and each one is a different kind of statement: who takes the turns, which days are skipped, and a swap.  Those three kinds of statement are the ideas.  The commas, the full stops and the words *in turn* and *nobody on* are the punctuation, and Lisp has its own.

So each statement becomes a list that starts with a word for what kind of statement it is, as Datalog's atoms start with their predicate.  Before you write a single function, write the card down as Lisp data, and look at it.

### In the REPL

```lisp
(defparameter *watch-card*
  '((turns john betty mrs-stuart)
    (skip saturday sunday)
    (swap thursday mrs-stuart)))

(mapcar #'first *watch-card*)

(rest (assoc 'turns *watch-card*))

(assoc 'swap *watch-card*)
```

### What You Should See

```lisp
* (defparameter *watch-card*
    '((turns john betty mrs-stuart)
      (skip saturday sunday)
      (swap thursday mrs-stuart)))
*WATCH-CARD*

* (mapcar #'first *watch-card*)
(TURNS SKIP SWAP)

* (rest (assoc 'turns *watch-card*))
(JOHN BETTY MRS-STUART)

* (assoc 'swap *watch-card*)
(SWAP THURSDAY MRS-STUART)
```

The card fits in three short lists, and only one thing on the real card is missing: *from Monday*.  Every rota in this house starts on Monday, so that can be part of the language instead of part of each rota.  Each statement's kind is its first element, so a `case` on `first` can tell them apart, exactly as `holds-p` did in Exercise 1.29.2; and `assoc` can find a statement by its kind, because a list of lists like this one is an association list.

Writing it down also raises questions the card didn't answer, and each one is a decision about meaning.  If the turns skip Saturday and Sunday, does Saturday use up somebody's turn, or does the next weekday simply go to the next person?  When Mrs. Stuart takes Thursday, does that move the rest of the week along by one, or does Friday stay with whoever it would have been?  The card on the wall leaves those to common sense.  A program can't, so you decide: skipped days don't use up a turn, and a swap changes only its own day.  Write decisions like these down as you make them, next to the notation, because they're as much a part of the language as its syntax.

### Your Own DSL

Find two or three real examples of how your domain is written down---on paper, on the web, or in your own notes---and pick out the different kinds of statement in them.  Then write one example as quoted Lisp data, one list per statement, with a word for the kind of statement first.  Check that nothing the original said has been lost, and write down every question about meaning that the original left to common sense, with your answer to each.

<ul class="pager">
  <li class="previous"><a href="/book/1-29-17-choosing-a-domain/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-29-19-desired-usage/">Next &raquo;</a><li>
</ul>
