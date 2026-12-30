<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-24-00-documentation-introspection/">Documentation and Introspection</a></li>
  <li class="active">DESCRIBE, Revisited</li>
</ol>

## Exercise 1.24.5

# DESCRIBE, Revisited

You used `describe` in Exercise 1.8.2 to see what a variable was.  It works on anything, though, and it's at its best with somebody else's functions.

### In the REPL

```lisp
(load "diary.lisp")

(describe 'diary:write-entry)

(describe 'diary:with-invisible-ink)

(describe (find-package :diary))

(describe 'diary:read-diary)

(length (with-output-to-string (out)
          (describe "Peewee" out)))
```

### What You Should See

```lisp
* (load "diary.lisp")
T

* (describe 'diary:write-entry)
DIARY:WRITE-ENTRY
  [symbol]

WRITE-ENTRY names a compiled function:
  Lambda-list: (AUTHOR TEXT)
  Derived type: (FUNCTION (T T) (VALUES (UNSIGNED-BYTE 44) &OPTIONAL))
  Documentation:
    Add an entry by AUTHOR to the diary, and return the number of entries.
    Signal an ENTRY-TOO-LONG error if TEXT has over +LONGEST-ENTRY+ characters.
  Source file: /home/you/diary/diary.lisp

* (describe 'diary:with-invisible-ink)
DIARY:WITH-INVISIBLE-INK
  [symbol]

WITH-INVISIBLE-INK names a macro:
  Lambda-list: (&BODY BODY)
  Documentation:
    Evaluate BODY, writing any new entries in invisible ink.
  Source file: /home/you/diary/diary.lisp

* (describe (find-package :diary))
#<PACKAGE "DIARY">
  [package]


Documentation:
  Keep a diary, and hide secret notes in it.
Use-list: COMMON-LISP
Exports: *ENTRIES*, +LONGEST-ENTRY+, ENTRY-TOO-LONG, ENTRY-TOO-LONG-SIZE, INK,
         READ-DIARY, WITH-INVISIBLE-INK, WRITE-ENTRY
9 internal symbols.

* (describe 'diary:read-diary)
DIARY:READ-DIARY
  [symbol]

READ-DIARY names a compiled function:
  Lambda-list: (&KEY SECRETS)
  Derived type: (FUNCTION (&KEY (:SECRETS T)) (VALUES LIST &OPTIONAL))
  Source file: /home/you/diary/diary.lisp

* (length (with-output-to-string (out)
            (describe "Peewee" out)))
62
```

When you describe a symbol, you get everything that it names, all in one place.  For a function, SBCL shows its lambda list, which is how you call it; its docstring, if it has one; and the file that it came from, which will be different on your computer.  It also shows a *derived type*.  That's what the compiler worked out for itself about the arguments and the return value, and it's sometimes more honest than the docstring.

`read-diary` hasn't got a docstring, and yet you can still find out a good deal.  It takes one keyword argument, called `secrets`.  A clear name for an argument is documentation, too.

A package shows you what it exports, and which other packages it uses.  When you load a library for the first time, describe its package before you do anything else.

`describe` prints its answer, and returns no values.  If you want the text, give it a stream as a second argument, as in the last form.  Don't try to take that text apart in a program, though.  The Standard says that `describe` must describe the object, and not much more, so every implementation writes something different, and changes it whenever it likes.  It's for people.  In the next few exercises, you'll meet the functions that give the same answers to a program.

<ul class="pager">
  <li class="previous"><a href="/book/1-24-04-apropos/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-24-06-inspect/">Next &raquo;</a><li>
</ul>
