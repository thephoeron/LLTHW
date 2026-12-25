<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-29-00-packaging-libs/">Packaging Lisp Libraries</a></li>
  <li class="active">System Metadata</li>
</ol>

## Exercise 2.29.3

# System Metadata


A system definition says what to load, and it also says what the system is: a one-line description, who wrote it and who maintains it, its license, its version, and where its home page, bug tracker and source are.  ASDF keeps all of it, with a function to read each, and tools use it: Quicklisp's own documentation pages, and anything that lists libraries, read it from the system, not from your web page.  Quicklisp asks every library it includes for a README, and for a `:description`, an `:author` and a `:license` in its system definition, and a library without a license can't be redistributed at all, by Quicklisp or anyone else, since copyright law leaves every right with its author unless a license grants it.

The license is MIT here, the usual choice for Lisp libraries that want to be used as widely as possible, with its text in a `LICENSE` file beside the system; `:license` names it, and the file grants it.  Put your own name where the examples say `Your Name`, and your own repository's address where they say `you`.

The version is a string of three numbers, *major*, *minor* and *patch*, in the style of *Semantic Versioning*, which Exercise 2.29.13 takes up.  A library starts at `0.1.0`: working, but not yet promising its interface won't change.

Replace `"durations"` in `durations.asd` with:

```lisp
(defsystem "durations"
  :description "Read and write lengths of time as configuration files write them, such as 1h30m."
  :author "Your Name <you@example.com>"
  :maintainer "Your Name <you@example.com>"
  :license "MIT"
  :version "0.1.0"
  :homepage "https://github.com/you/durations"
  :bug-tracker "https://github.com/you/durations/issues"
  :source-control (:git "https://github.com/you/durations.git")
  :serial t
  :components ((:file "package")
               (:file "durations")))
```

Create `LICENSE`:

```text
MIT License

Copyright (c) 2026 Your Name

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

### In the REPL

```lisp
(asdf:load-system "durations")

(let ((system (asdf:find-system "durations")))
  (list :description (asdf:system-description system)
        :author (asdf:system-author system)
        :license (asdf:system-license system)
        :version (asdf:component-version system)
        :homepage (asdf:system-homepage system)
        :bug-tracker (asdf:system-bug-tracker system)
        :source-control (asdf:system-source-control system)))

(asdf:system-license (asdf:find-system "cl-ppcre"))

(asdf:component-version (asdf:find-system "cl-ppcre"))

(probe-file (asdf:system-relative-pathname "durations" "LICENSE"))
```

### What You Should See

```lisp
* (asdf:load-system "durations")
T

* (let ((system (asdf:find-system "durations")))
    (list :description (asdf:system-description system)
          :author (asdf:system-author system)
          :license (asdf:system-license system)
          :version (asdf:component-version system)
          :homepage (asdf:system-homepage system)
          :bug-tracker (asdf:system-bug-tracker system)
          :source-control (asdf:system-source-control system)))
(:DESCRIPTION
 "Read and write lengths of time as configuration files write them, such as 1h30m."
 :AUTHOR "Your Name <you@example.com>" :LICENSE "MIT" :VERSION "0.1.0"
 :HOMEPAGE "https://github.com/you/durations" :BUG-TRACKER
 "https://github.com/you/durations/issues" :SOURCE-CONTROL
 (:GIT "https://github.com/you/durations.git"))

* (asdf:system-license (asdf:find-system "cl-ppcre"))
"BSD"

* (asdf:component-version (asdf:find-system "cl-ppcre"))
"2.1.2"

* (probe-file (asdf:system-relative-pathname "durations" "LICENSE"))
#P"/home/you/common-lisp/durations/LICENSE"
```

ASDF noticed that `durations.asd` had changed, and read it again before loading, so the system it knows has its new metadata.  Every field reads back as written, and every library in Quicklisp has the same fields to read: `cl-ppcre`, which the next exercises use, is BSD-licensed, at version 2.1.2.

`asdf:system-relative-pathname` names a file relative to a system's own directory, wherever that system was installed, which is how a library finds its own files without assuming where they are; here it found the `LICENSE` file.

<ul class="pager">
  <li class="previous"><a href="/book/2-29-02-writing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-29-04-asdf/">Next &raquo;</a><li>
</ul>
