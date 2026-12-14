<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-03-00-getting-input/">Getting Input From Users</a></li>
  <li class="active">More Sequences</li>
</ol>

## Exercise 1.3.7

# More Sequences

Once a user has typed something in, you will often want to look for something in it.  `find` returns the first element that matches an item, `position` returns its index, `count` tells you how many times it appears, and `search` looks for a whole subsequence, like a word in a string.

By default, these functions compare elements exactly, so `#\d` and `#\D` are different characters.  You can change how they compare by passing a different test function with `:test`.

### In the REPL

```lisp
(find #\d "waldoes")

(find #\z "waldoes")

(position #\d "waldoes")

(position #\D "waldoes")

(position #\D "waldoes" :test #'char-equal)

(search "does" "waldoes")

(search "Does" "waldoes")

(search "Does" "waldoes" :test #'char-equal)

(count #\o "Waldo Jones")
```

### What You Should See

```lisp
* (find #\d "waldoes")
#\d

* (find #\z "waldoes")
NIL

* (position #\d "waldoes")
3

* (position #\D "waldoes")
NIL

* (position #\D "waldoes" :test #'char-equal)
3

* (search "does" "waldoes")
3

* (search "Does" "waldoes")
NIL

* (search "Does" "waldoes" :test #'char-equal)
3

* (count #\o "Waldo Jones")
2
```

`find` returns the character it found, or `NIL` if it isn't there.  `position` returns the index `3` for `#\d`, but `NIL` for `#\D`---Lisp is case-sensitive about characters.  Passing `:test #'char-equal`, which compares characters without regard to case, finds it.  The same goes for `search`: `"does"` is found at index 3, but `"Does"` isn't, until you tell `search` to ignore case.  And `count` finds two `o`s in `"Waldo Jones"`.

Users don't type consistently, so case-insensitive matching is often exactly what you want when you're checking their input.

<ul class="pager">
  <li class="previous"><a href="/book/1-03-06-sequences/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-03-08-sequence-operations/">Next &raquo;</a><li>
</ul>
