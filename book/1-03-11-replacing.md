<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-03-00-getting-input/">Getting Input From Users</a></li>
  <li class="active">Replacing</li>
</ol>

## Exercise 1.3.11

# Replacing

To replace characters in a string, use `substitute`, which takes the new item, the old item, and the sequence, and returns a copy with every occurrence replaced.  `substitute-if` replaces every element that satisfies a test function instead.

Replacing a *word* is a different job, since a word is a subsequence rather than a single element.  There is no standard function for it, but `search`, `subseq`, and `concatenate` will do it between them.

### In the REPL

```lisp
(substitute #\_ #\Space "hello Waldo")

(substitute-if #\* #'digit-char-p "PIN 1234")

(substitute #\a #\A "Abracadabra")

(defparameter *greeting* "Hello, world!")

(search "world" *greeting*)

(let ((start (search "world" *greeting*)))
  (concatenate 'string
               (subseq *greeting* 0 start)
               "Waldo"
               (subseq *greeting* (+ start (length "world")))))

(substitute "_" #\Space "hello Waldo")
```

### What You Should See

```lisp
* (substitute #\_ #\Space "hello Waldo")
"hello_Waldo"

* (substitute-if #\* #'digit-char-p "PIN 1234")
"PIN ****"

* (substitute #\a #\A "Abracadabra")
"abracadabra"

* (defparameter *greeting* "Hello, world!")
*GREETING*

* (search "world" *greeting*)
7

* (let ((start (search "world" *greeting*)))
    (concatenate 'string
                 (subseq *greeting* 0 start)
                 "Waldo"
                 (subseq *greeting* (+ start (length "world")))))
"Hello, Waldo!"

* (substitute "_" #\Space "hello Waldo")
;; Error (TYPE-ERROR): The value "_" is not of type CHARACTER when setting an element of (ARRAY CHARACTER)
```

`substitute` replaces every space with an underscore, and `substitute-if` uses `#'digit-char-p` to mask out every digit of the PIN.  Did you notice that only the first letter of `"Abracadabra"` changed?  It is the only capital `A`; the others are already lower case, and `substitute` compares characters exactly.

To replace the word `"world"`, the `let` form finds where it starts, then glues together three pieces: everything before the word, the replacement, and everything after it.  This only replaces the first occurrence---replacing them all is a good exercise to try once you have finished this chapter.

The last form is a counterexample.  A string can only hold characters, so trying to put the string `"_"` into one signals a `TYPE-ERROR`.  Be careful to use `#\_`, the character, when substituting into a string.

For more complicated patterns, you will want *regular expressions*, which you will learn about in Chapter 1.21.

<ul class="pager">
  <li class="previous"><a href="/book/1-03-10-splitting/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-03-12-numbers/">Next &raquo;</a><li>
</ul>
