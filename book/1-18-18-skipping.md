<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-format/">Format Strings</a></li>
  <li class="active">Skipping and Backing Up</li>
</ol>

## Exercise 1.18.18

# Skipping and Backing Up

Normally, `format` uses its arguments in order, one after another.  `~*` lets you move its place in the argument list yourself.  `~n*` skips the next *n* arguments, or one if you leave *n* out; `~n:*` backs up *n* arguments, or one, so you can use an argument again; and `~n@*` jumps to argument number *n*, counting from zero, so `~@*` goes back to the very first one.

### In the REPL

```lisp
(format nil "~A ~*~A" "Dak" "Rog" "Penny")

(format nil "~A ~2*~A" "Dak" "Rog" "Penny" "Capek")

(format nil "~A, or ~:*~(~A~)" "DAK")

(format nil "~A and ~A; ~@*~A again" "Dak" "Rog")

(format nil "~A and ~A; ~1@*~A again" "Dak" "Rog")

(format nil "~D double~:*~[s~;~:;s~]" 1)
```

### What You Should See

```lisp
* (format nil "~A ~*~A" "Dak" "Rog" "Penny")
"Dak Penny"

* (format nil "~A ~2*~A" "Dak" "Rog" "Penny" "Capek")
"Dak Capek"

* (format nil "~A, or ~:*~(~A~)" "DAK")
"DAK, or dak"

* (format nil "~A and ~A; ~@*~A again" "Dak" "Rog")
"Dak and Rog; Dak again"

* (format nil "~A and ~A; ~1@*~A again" "Dak" "Rog")
"Dak and Rog; Rog again"

* (format nil "~D double~:*~[s~;~:;s~]" 1)
"1 double"
```

The first two forms skip arguments, and the third backs up to print the same argument twice, once as it is and once in lower case.  `~:*` is how you use one argument in two directives without passing it twice.  The fourth and fifth forms jump: `~@*` goes back to the first argument, and `~1@*` to the second.

The last form backs up after printing a number with `~D`, so that a conditional---which you'll meet properly in the next exercise---can look at the same number and choose between `s` for 0, nothing for 1, and `s` for anything else.  That's exactly what `~:P` from Exercise 1.18.14 does for you, but the same trick works for any choice you want to make based on a number you've already printed.

`~:*` and `~@*` are powerful, but they make a control string harder to follow, because you can no longer read the arguments from left to right.  When you find yourself jumping around a lot, consider passing the same value twice instead, or building the string in Lisp, as you'll see in Exercise 1.18.27.

Inside the iteration directives you'll meet in Exercise 1.18.20, the same directives move around within the list being iterated over, not the whole argument list.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-17-justification/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-19-conditionals/">Next &raquo;</a><li>
</ul>
