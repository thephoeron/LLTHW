<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-format/">Format Strings</a></li>
  <li class="active">Destinations</li>
</ol>

## Exercise 1.19.2

# Destinations

The first argument to `format` is its destination, and the Standard allows four kinds: `nil`, `t`, a stream, or a string with a fill pointer.

### In the REPL

```lisp
(format nil "~A and ~A" "Tom" "Pat")

(format t "~A and ~A" "Tom" "Pat")

(with-output-to-string (stream)
  (format stream "~A and ~A" "Tom" "Pat"))

(defparameter *log*
  (make-array 0 :element-type 'character :adjustable t :fill-pointer 0))

(format *log* "Tom: ready. ")

(format *log* "Pat: ready.")

*log*

(fill-pointer *log*)
```

### What You Should See

```lisp
* (format nil "~A and ~A" "Tom" "Pat")
"Tom and Pat"

* (format t "~A and ~A" "Tom" "Pat")
Tom and Pat
NIL

* (with-output-to-string (stream)
    (format stream "~A and ~A" "Tom" "Pat"))
"Tom and Pat"

* (defparameter *log*
    (make-array 0 :element-type 'character :adjustable t :fill-pointer 0))
*LOG*

* (format *log* "Tom: ready. ")
NIL

* (format *log* "Pat: ready.")
NIL

* *log*
"Tom: ready. Pat: ready."

* (fill-pointer *log*)
23
```

A destination of `nil` makes a new string and returns it.  A destination of `t` is shorthand for `*standard-output*`, which at the REPL is your terminal, so the text appears on the screen and `format` returns `NIL`.  Any other stream works the same way: in the third form, `format` writes to the string output stream made by `with-output-to-string`, from Exercise 1.2.15, and `with-output-to-string` returns everything written to it.

The last destination is the least familiar.  In Exercise 1.7.5 you learned that a vector's fill pointer marks how much of it is in use.  When the destination is a string with a fill pointer, `format` adds its output to the end of the string and moves the fill pointer along, returning `NIL` as it does for every destination except `nil`.  Two calls, two pieces of text, one string: `*log*` now holds both messages, and its fill pointer is 23, the length of the text so far.  The string in this example is also adjustable, from Exercise 1.7.6, so it can grow as you add text to it.

Which destination should you use?  Use `nil` when you want the text as a value to pass around, `t` when you want to print it, a stream when you're already writing to one, and a string with a fill pointer when you want to build up one string over many calls.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-01-format-revisited/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-03-prefix-parameters/">Next &raquo;</a><li>
</ul>
