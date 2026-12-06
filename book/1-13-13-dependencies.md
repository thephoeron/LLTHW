<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-13-00-namespaces/">Namespaces, Symbols, Packages, and Systems</a></li>
  <li class="active">ASDF Systems: Dependencies</li>
</ol>

## Extra Credit Exercise 1.13.13

# ASDF Systems: Dependencies

Most programs use other people's libraries, and a system lists the systems it needs in its `:depends-on` option.  Before ASDF compiles or loads your system, it loads every system in that list, and every system *they* depend on, in an order that puts each dependency before the systems that need it.

If any package in your project *uses* a library, or your code calls one, list that library's system in `:depends-on`, so that it is always loaded first, wherever your project is installed.

### In the File

Revise `my-new-project.asd` to add a dependency on UIOP, the portability library that comes with ASDF:

```lisp
(defsystem "my-new-project"
  :description "My first ASDF system."
  :version "1.0.0"
  :license "MIT"
  :author "Your Name <you@example.org>"
  :depends-on ("uiop"))
```

### What You Should See

In a fresh Lisp session:

```lisp
* (asdf:load-system "my-new-project")
T

* (asdf:system-depends-on (asdf:find-system "my-new-project"))
("uiop")
```

Now change the dependency list to `("uiop" "uoip")`, save the file, and in a fresh session:

```lisp
* (asdf:load-system "my-new-project")
;; Error (ERROR): Component "uoip" not found, required by #<SYSTEM "my-new-project">
```

UIOP is always available wherever ASDF is, so the system loads, and `asdf:system-depends-on` returns the list of dependencies you declared.  You'll use UIOP in your own code in the next exercise.

The counterexample is a typing mistake.  ASDF can't find a system named `uoip`, so it refuses to load your system at all, and the error tells you which system needed the missing one.  You get the same error for a real library you simply haven't downloaded yet: ASDF only loads what is already on your computer.  Downloading dependencies is Quicklisp's job, as you'll see in Exercise 1.13.17.  Change the list back to `("uiop")` before you go on.

<ul class="pager">
  <li class="previous"><a href="/book/1-13-12-asdf/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-13-14-files/">Next &raquo;</a><li>
</ul>
