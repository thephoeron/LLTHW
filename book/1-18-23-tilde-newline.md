<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-format/">Format Strings</a></li>
  <li class="active">Tilde-Newline</li>
</ol>

## Exercise 1.18.23

# Tilde-Newline

A long control string can be hard to read on one line, but you can't simply break it across lines, because every newline in the string would be printed.  A tilde at the very end of a line fixes that: the tilde, the newline after it, and any whitespace at the start of the next line are all ignored, so you can break the string wherever you like and indent the next line to suit your code.

The modifiers keep part of what's ignored.  With the colon, `~:` followed by a newline ignores only the newline, and keeps the whitespace on the next line.  With the at-sign, `~@` followed by a newline keeps the newline, and ignores the whitespace after it.

### In the REPL

```lisp
(format t "Dak and Rog ~
           were partners.")

(format t "Dak and Rog~:
           were partners.")

(format t "Dak and Rog~@
           were partners.")

(format t "~A was ~
           assigned to the ~A, ~
           and ~A stayed behind."
        "Dak" "Go For Broke" "Rog")
```

### What You Should See

```lisp
* (format t "Dak and Rog ~
             were partners.")
Dak and Rog were partners.
NIL

* (format t "Dak and Rog~:
             were partners.")
Dak and Rog           were partners.
NIL

* (format t "Dak and Rog~@
             were partners.")
Dak and Rog
were partners.
NIL

* (format t "~A was ~
             assigned to the ~A, ~
             and ~A stayed behind."
          "Dak" "Go For Broke" "Rog")
Dak was assigned to the Go For Broke, and Rog stayed behind.
NIL
```

In the first form, the line break and the indentation of the next line disappear, leaving the single space that was typed before the tilde.  In the second, the newline disappears but the indentation stays, which is rarely what you want; and in the third, the newline stays but the indentation goes, so `were partners.` starts at the beginning of its own line.  The transcript shows the continuation lines of each form indented by two extra spaces, to line up under the prompt, so count the spaces in the second form's output against what you typed, not against what you see after the prompt.

The last form is the everyday use.  A sentence with several directives is broken into short lines, each ending with a space and a tilde, and the arguments follow, lined up under each other.  Notice that the space goes before the tilde, so it's kept; any space after the newline would be ignored.

`~@` with a newline is a tidy way to end a line of output and start the next at the left margin, while keeping your code indented.  But it's easy to miss when you read a control string later, so this book prefers an explicit `~%` followed by a plain tilde and newline; you'll see that style in Exercise 1.18.27.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-22-recursive-processing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-24-function-calls/">Next &raquo;</a><li>
</ul>
