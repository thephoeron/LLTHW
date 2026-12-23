<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-26-00-essential-libraries/">Essential Lisp Libraries</a></li>
  <li class="active">Choosing a Library</li>
</ol>

## Exercise 1.26.1

# Choosing a Library

There are thousands of libraries available through Quicklisp, which means that a lot of the code you need for a new program has already been written, tested, and put to use by other Lispers.  The difficult part is finding the right library, and learning enough about it to trust it with your own work.

The easiest place to start looking is [Quickdocs](https://quickdocs.org/), a website that lists everything in Quicklisp.  When you search for a word such as `json`, you get every library that has something to do with it, each with a page of its own showing its README, its author, its licence, the date of its last release, the libraries it depends on, and the libraries that depend on it.  Take a look at the page for Alexandria before you continue, since we will be using that library in the next few exercises.

For the lambda list and docstring of every function in a library, there is also [Quickref](https://quickref.common-lisp.net/).  Its reference manuals are generated from the libraries themselves by a program called Declt, much like the manual you generated from your own docstrings in Exercise 1.24.16.

<!-- To be verified by the author (2026-12-23): Quickref's address and its contents.  The site couldn't be read from where this exercise was written.  Quickdocs was checked on the same day, and shows READMEs, but no generated API documentation. -->

You can also get some of the same information directly from Quicklisp at the REPL.

### In the REPL

```lisp
(ql:system-apropos "jzon")

(length (ql:who-depends-on "alexandria"))

(ql-dist:prefix (ql-dist:release "alexandria"))

(asdf:system-license (asdf:find-system "alexandria"))

(ql-dist:required-systems (ql-dist:find-system "com.inuoe.jzon"))

(defun everything-needed (name &optional (seen '()))
  "Return NAME, and all the systems that it needs, directly or not."
  (let ((system (ql-dist:find-system name)))
    (if (or (null system) (member name seen :test #'string=))
        seen
        (reduce (lambda (seen name) (everything-needed name seen))
                (ql-dist:required-systems system)
                :initial-value (cons name seen)))))

(length (everything-needed "alexandria"))

(length (everything-needed "com.inuoe.jzon"))

(length (everything-needed "dexador"))
```

### What You Should See

```lisp
* (ql:system-apropos "jzon")
#<SYSTEM com.inuoe.jzon / jzon-v1.1.4 / quicklisp 2026-11-29>
#<SYSTEM com.inuoe.jzon-tests / jzon-v1.1.4 / quicklisp 2026-11-29>
#<SYSTEM fset/jzon / fset-v2.5.0 / quicklisp 2026-11-29>
#<SYSTEM njson/jzon / njson-20250622-git / quicklisp 2026-11-29>
#<SYSTEM transducers/jzon / cl-transducers-20261129-git / quicklisp 2026-11-29>

* (length (ql:who-depends-on "alexandria"))
1611

* (ql-dist:prefix (ql-dist:release "alexandria"))
"alexandria-20261129-git"

* (asdf:system-license (asdf:find-system "alexandria"))
"Public Domain / 0-clause MIT"

* (ql-dist:required-systems (ql-dist:find-system "com.inuoe.jzon"))
("asdf" "closer-mop" "flexi-streams" "float-features" "trivial-gray-streams"
 "uiop")

* (defun everything-needed (name &optional (seen '()))
    "Return NAME, and all the systems that it needs, directly or not."
    (let ((system (ql-dist:find-system name)))
      (if (or (null system) (member name seen :test #'string=))
          seen
          (reduce (lambda (seen name) (everything-needed name seen))
                  (ql-dist:required-systems system)
                  :initial-value (cons name seen)))))
EVERYTHING-NEEDED

* (length (everything-needed "alexandria"))
1

* (length (everything-needed "com.inuoe.jzon"))
9

* (length (everything-needed "dexador"))
30
```

Your numbers will be different, because they depend on which release of Quicklisp you have installed.

With `ql:system-apropos`, you can search for systems by name, and with `ql:who-depends-on`, you get a list of every system that depends on the one you ask about.  More than a thousand of them depend on Alexandria, so a serious mistake in it is likely to be noticed long before it reaches your own program.

The `everything-needed` function follows the dependencies of a system all the way down, and returns a list of everything you would be loading along with it.  Alexandria needs nothing but itself, while `dexador`, a library for talking to web servers that appears in an Extra Credit exercise at the end of this chapter, comes to thirty systems in total.  A longer list isn't a mark against a library, but it does mean relying on the work of more people, and having more places to look when something goes wrong.

When several libraries do the same job, you can usually narrow them down from their Quickdocs pages and their source code:

* The README tells you what the library is for, and how much care its author has taken to explain it.
* The licence tells you what you are allowed to do with it.  Most Common Lisp libraries have a short, permissive licence, such as MIT or BSD, but a library without any licence at all gives you no permission to use it.
* The date of the last release tells you less in Common Lisp than it does in other languages.  Since the Standard doesn't change, a library can go for years without needing an update, and unanswered bug reports are a better sign that it has been abandoned.
* The list of dependents tells you how many other people have found the library reliable enough to build on.
* The test suite, when there is one, tells you what behaviour its author has committed to.

It's rare to find a library that does well on every one of these points, but by going through them, you will know what to expect before your own program depends on it.

<ul class="pager">
  <li class="previous"><a href="/book/1-26-00-essential-libraries/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-26-02-getting-to-know/">Next &raquo;</a><li>
</ul>
