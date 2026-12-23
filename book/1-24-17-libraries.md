<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-24-00-documentation-introspection/">Documentation and Introspection</a></li>
  <li class="active">Documentation Libraries</li>
</ol>

## Extra Credit Exercise 1.24.17

# Documentation Libraries

Lispers have been writing programs like `manual` for a long time, and there are several good ones to choose from.  This exercise uses *MGL-PAX*, by Gábor Melis, which has an idea in it that you won't see everywhere: the documentation is written in Lisp, beside the code, and it can check its own examples.

### In the REPL

```lisp
(ql:quickload "mgl-pax/full" :silent t)

(load "diary.lisp")

(pax:defsection diary::@diary (:title "The Diary" :export nil)
  "Start with DIARY:WRITE-ENTRY, and read it all back
with DIARY:READ-DIARY."
  (diary:write-entry function)
  (diary:with-invisible-ink pax:macro)
  (diary:read-diary function))

(pax:document diary::@diary :format :plain)

(pax:transcribe "(diary:write-entry \"Poddy\" \"Clark is up to something.\")" nil)

(pax:transcribe "(* 6 7)
=> 43" nil :check-consistency t)
```

### What You Should See

```lisp
* (ql:quickload "mgl-pax/full" :silent t)
("mgl-pax/full")

* (load "diary.lisp")
T

* (pax:defsection diary::@diary (:title "The Diary" :export nil)
    "Start with DIARY:WRITE-ENTRY, and read it all back
with DIARY:READ-DIARY."
    (diary:write-entry function)
    (diary:with-invisible-ink pax:macro)
    (diary:read-diary function))
DIARY::@DIARY

* (pax:document diary::@diary :format :plain)
# The Diary

###### [in package COMMON-LISP-USER with nicknames CL-USER]

Start with DIARY:WRITE-ENTRY, and read it all back
with DIARY:READ-DIARY.

- [function] DIARY:WRITE-ENTRY AUTHOR TEXT

    Add an entry by AUTHOR to the diary, and return the number of entries.
    Signal an ENTRY-TOO-LONG error if TEXT has over +LONGEST-ENTRY+ characters.

- [macro] DIARY:WITH-INVISIBLE-INK &BODY BODY

    Evaluate BODY, writing any new entries in invisible ink.

- [function] DIARY:READ-DIARY &KEY SECRETS

    Return the entries, oldest first, as lists of author and text.
    Leave out the ones in invisible ink, unless SECRETS is true.
NIL

* (pax:transcribe "(diary:write-entry \"Poddy\" \"Clark is up to something.\")" nil)
"(diary:write-entry \"Poddy\" \"Clark is up to something.\")
=> 1
"
T

* (pax:transcribe "(* 6 7)
=> 43" nil :check-consistency t)
;; Error (ERROR): Transcription error: Readable value "43" in source is not EQUAL to "42". Form: "(* 6 7)"
```

`defsection` makes a section of a manual.  It holds text, and the names of the things that the text is about, in the order that you'd explain them, and not in the order of the alphabet.  PAX fills in the lambda lists and the docstrings for itself, as `manual` did.  `:format` can be `:markdown` or `:html`, too, among others.

`transcribe` takes some code, evaluates it, and writes the results in after it, just like the transcripts in this book.  With `:check-consistency`, it reads the results that are already there, and signals an error if they've changed.  Somebody wrote that six times seven is 43, and PAX wouldn't stand for it.  That's the same service that your FiveAM test did for missing docstrings, but for examples that have gone bad.

These two do the job in other ways:

* *Staple* builds a web page from your system, starting from the README and the docstrings that you already have.  You don't have to change your code at all.
* *Declt* writes a complete reference manual, with every definition cross-referenced to all the others, in the Texinfo format that the GNU project uses.  It finds all of it by introspection, in the same way that you did.

Which one is best depends on where your documentation lives.  If you'd like it to be next to the code, choose PAX.  If you've already written good docstrings and a README, try Staple first.

<ul class="pager">
  <li class="previous"><a href="/book/1-24-16-manual/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-24-18-slime/">Next &raquo;</a><li>
</ul>
