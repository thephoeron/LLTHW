<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-03-00-getting-input/">Getting Input From Users</a></li>
  <li class="active">Splitting</li>
</ol>

## Exercise 1.3.10

# Splitting

Going the other way, you will often need to split a line of input into pieces, like the fields of a comma-separated line.  There is no function in the ANSI Standard that does this for you, but you already know everything you need to write one: `position` finds the delimiter, and `subseq` copies the parts on either side of it.

To split a string into *all* of its pieces, the function below splits off the first piece and then calls itself on the rest of the string, until there are no delimiters left.  A function that calls itself like this is called *recursive*.  It returns a list of strings, built with `cons` and `list`; you will learn all about lists and functions in later chapters, so for now, just type it in carefully and watch what it does.

### In the REPL

```lisp
(defparameter *input* "Waldo,Gramps,Stevens")

(position #\, *input*)

(subseq *input* 0 (position #\, *input*))

(subseq *input* (1+ (position #\, *input*)))

(defun split-string (string delimiter)
  (let ((end (position delimiter string)))
    (if end
        (cons (subseq string 0 end)
              (split-string (subseq string (1+ end)) delimiter))
        (list string))))

(split-string *input* #\,)

(split-string "no delimiters here" #\,)

(split-string "a,,b," #\,)
```

### What You Should See

```lisp
* (defparameter *input* "Waldo,Gramps,Stevens")
*INPUT*

* (position #\, *input*)
5

* (subseq *input* 0 (position #\, *input*))
"Waldo"

* (subseq *input* (1+ (position #\, *input*)))
"Gramps,Stevens"

* (defun split-string (string delimiter)
    (let ((end (position delimiter string)))
      (if end
          (cons (subseq string 0 end)
                (split-string (subseq string (1+ end)) delimiter))
          (list string))))
SPLIT-STRING

* (split-string *input* #\,)
("Waldo" "Gramps" "Stevens")

* (split-string "no delimiters here" #\,)
("no delimiters here")

* (split-string "a,,b," #\,)
("a" "" "b" "")
```

`(position #\, *input*)` finds the first comma at index 5.  Everything before it, `(subseq *input* 0 5)`, is the first field, and everything after it, starting at index 6, is the rest of the line.

`split-string` does the same thing over and over.  Each time it finds a delimiter, it keeps the part before it and splits the rest; when there are no more delimiters, the rest of the string is the last piece.  So `"Waldo,Gramps,Stevens"` becomes a list of three strings, and a string with no delimiters at all becomes a list of one.

Did you notice what happened with `"a,,b,"`?  Two delimiters in a row produce an empty string between them, and a delimiter at the end produces an empty string after it.  Whether that is what you want depends on your program, but either way, you need to decide how to handle empty fields before a user sends you some.

Later in the book, once you have learned about ASDF, you will meet libraries that provide ready-made splitting functions.  It is still worth knowing how to build one yourself from standard parts.

<ul class="pager">
  <li class="previous"><a href="/book/1-03-09-concatenation/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-03-11-replacing/">Next &raquo;</a><li>
</ul>
