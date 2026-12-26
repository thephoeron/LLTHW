<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-format/">Format Strings</a></li>
  <li class="active">Iteration</li>
</ol>

## Exercise 1.18.20

# Iteration

`~{` and `~}` surround a control string to be processed over and over, like the body of a loop.  Plain `~{` consumes one argument, a list, and uses the elements of that list as the arguments for the body, as many as each pass needs, until the list runs out.  There are four forms, depending on the modifiers:

* `~{` iterates over the elements of one list argument.
* `~:{` iterates over a list of sublists, using one sublist as the arguments for each pass.
* `~@{` iterates over all the remaining arguments to `format`, so you don't need to pass a list.
* `~:@{` iterates over all the remaining arguments, each of which must be a list, using one for each pass.

### In the REPL

```lisp
(format nil "~{<~A>~}" '(tom pat lewis-and-clark))

(format nil "~{~A is ~D. ~}" '(tom 16 pat 16))

(format nil "~:{~A is ~D. ~}" '((tom 16) (pat 16)))

(format nil "~@{~A~}" "Tom" " and " "Pat")

(format nil "~:@{~A is ~D. ~}" '(tom 16) '(pat 16))

(format nil "~2{<~A>~}" '(tom pat lewis-and-clark))

(format nil "[~{<~A>~}]" '())

(format nil "[~{~#[none~:;~A~]~:}]" '())
```

### What You Should See

```lisp
* (format nil "~{<~A>~}" '(tom pat lewis-and-clark))
"<TOM><PAT><LEWIS-AND-CLARK>"

* (format nil "~{~A is ~D. ~}" '(tom 16 pat 16))
"TOM is 16. PAT is 16. "

* (format nil "~:{~A is ~D. ~}" '((tom 16) (pat 16)))
"TOM is 16. PAT is 16. "

* (format nil "~@{~A~}" "Tom" " and " "Pat")
"Tom and Pat"

* (format nil "~:@{~A is ~D. ~}" '(tom 16) '(pat 16))
"TOM is 16. PAT is 16. "

* (format nil "~2{<~A>~}" '(tom pat lewis-and-clark))
"<TOM><PAT>"

* (format nil "[~{<~A>~}]" '())
"[]"

* (format nil "[~{~#[none~:;~A~]~:}]" '())
"[none]"
```

The first form prints each element of the list.  The second takes two elements on each pass, so the list holds names and ages in turn.  The third holds the same data as a list of pairs, which is how you'd usually keep it, and `~:{` takes one pair for each pass.  The fourth and fifth do the same jobs with the remaining arguments to `format`, instead of a list.

A prefix parameter limits the number of passes, so the sixth form stops after two.  The seventh shows that an empty list means no passes at all.  But if you end the body with `~:}` instead of `~}`, the body is processed at least once, even with an empty list---as long as it doesn't try to consume an argument that isn't there.  The last form uses `~#[` from Exercise 1.18.19 to print `none` in that one pass.

Iteration in `format` covers the same ground as the simplest uses of `dolist`, `loop` and Iterate from Chapters 1.16 and 1.17, but only for producing text.  When the body of a loop needs to compute something, rather than just print it, do the computing in Lisp, and give `format` a list of the results.

You may have noticed something missing from the first form: commas between the items.  Adding a comma after each item is easy, but then you get one after the last item too.  The next exercise shows you how to stop early, so the separators come out right.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-19-conditionals/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-21-escaping-early/">Next &raquo;</a><li>
</ul>
