<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-05-00-lookups-trees/">Look-up Lists and Trees</a></li>
  <li class="active">Efficiency, and Alternatives to ALISTs and PLISTs</li>
</ol>

## Exercise 1.5.8

# Efficiency, and Alternatives to ALISTs and PLISTs

Every time you call `assoc` or `getf`, Lisp starts at the front of the list and checks each entry in turn until it finds a match.  That makes alists and plists *linear-time* lookups: the time a lookup takes grows with the length of the list.

For a few dozen entries, that doesn't matter at all---walking a short list is very fast, and the simplicity of alists and plists often outweighs everything else.  For thousands of entries that you look up over and over again, it starts to add up.

### In the REPL

```lisp
(defparameter *colours* (list (cons :sky "blue") (cons :grass "green") (cons :sky "grey")))

(assoc :sky *colours*)

(count :sky *colours* :key #'car)

(position :grass *colours* :key #'car)

(position :sky *colours* :key #'car :from-end t)
```

### What You Should See

```lisp
* (defparameter *colours* (list (cons :sky "blue") (cons :grass "green") (cons :sky "grey")))
*COLOURS*

* (assoc :sky *colours*)
(:SKY . "blue")

* (count :sky *colours* :key #'car)
2

* (position :grass *colours* :key #'car)
1

* (position :sky *colours* :key #'car :from-end t)
2
```

`*colours*` contains two entries for `:sky`, and `assoc` returns the first, `"blue"`; the second entry is hidden, as you saw in Exercise 1.5.6.  `count` with `:key #'car` confirms that there are two of them.

`position` shows you how far into the list each key is, which is also how many entries `assoc` has to check before it finds it.  `:grass` is at position 1, and the hidden `:sky` entry is at position 2, which `position` only found because `:from-end t` told it to search from the back.  In a list of a thousand entries, a key near the end means checking a thousand pairs.

When your lookup tables get large, Common Lisp has better tools.  *Hash tables* find a key in roughly the same time no matter how many entries they hold; you will learn about them in Chapter 1.14.  For records with a fixed set of fields, like the one in Exercise 1.5.1, *structures* and *classes* give each field a name and a fast accessor function of its own; they are covered later in this book.  Until then, alists and plists will serve you well.

<ul class="pager">
  <li class="previous"><a href="/book/1-05-07-even-more-alists/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-05-09-trees/">Next &raquo;</a><li>
</ul>
