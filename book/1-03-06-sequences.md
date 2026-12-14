<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-03-00-getting-input/">Getting Input From Users</a></li>
  <li class="active">Sequences</li>
</ol>

## Exercise 1.3.6

# Sequences

Strings, as you learned in Chapter 1.2, are vectors of characters---and vectors are one kind of *sequence*.  Common Lisp has a large family of functions that work on any sequence at all, which makes them very handy for working with text a user has typed.  Lists are sequences too; you will meet them properly in the next chapter.

`length` tells you how many elements a sequence has, `elt` gets the element at an index (counting from zero), `subseq` copies part of a sequence, and `reverse` returns a reversed copy.

### In the REPL

```lisp
(length "waldoes")

(elt "waldoes" 0)

(elt "waldoes" 3)

(subseq "waldoes" 5)

(subseq "waldoes" 0 5)

(reverse "stressed")

(length #(1 2 3))

(elt "abc" 3)

(subseq "abc" 2 5)
```

### What You Should See

```lisp
* (length "waldoes")
7

* (elt "waldoes" 0)
#\w

* (elt "waldoes" 3)
#\d

* (subseq "waldoes" 5)
"es"

* (subseq "waldoes" 0 5)
"waldo"

* (reverse "stressed")
"desserts"

* (length #(1 2 3))
3

* (elt "abc" 3)
;; Error (TYPE-ERROR): Invalid index 3 for (SIMPLE-ARRAY CHARACTER (3)), should be a non-negative integer below 3.

* (subseq "abc" 2 5)
;; Error (TYPE-ERROR): The bounding indices 2 and 5 are bad for a sequence of length 3.
```

`length`, `elt`, `subseq`, and `reverse` all work on the string `"waldoes"` just as you would expect, returning characters when you ask for one element and strings when you ask for several.  `subseq` takes a start index and an optional end index; the end index is *exclusive*, so `(subseq "waldoes" 0 5)` gives you the five characters from index 0 up to, but not including, index 5.  The same functions work on any vector, like `#(1 2 3)`.  A *waldo*, by the way, is a remotely controlled mechanical hand, named after the inventor in Heinlein's *Waldo*; engineers still use the word.

The last two forms are counterexamples.  Asking for an element beyond the end of a sequence signals a `TYPE-ERROR`, as the Standard requires of `elt`.  For a subsequence beyond the end, the Standard strictly leaves the consequences undefined; SBCL signals a `TYPE-ERROR` there too.  Unlike `nth`, a list function you will meet in the next chapter, neither quietly returns `NIL`.  When you are working with user input, you never know how long it will be, so check the length first.

<ul class="pager">
  <li class="previous"><a href="/book/1-03-05-warnings-errors/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-03-07-more-sequences/">Next &raquo;</a><li>
</ul>
