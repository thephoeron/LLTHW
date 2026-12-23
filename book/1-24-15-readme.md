<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-24-00-documentation-introspection/">Documentation and Introspection</a></li>
  <li class="active">Writing a README</li>
</ol>

## Exercise 1.24.15

# Writing a README

Docstrings are for people who already know which function they want.  Someone who's just found your library doesn't know that.  They don't even know if they want your library.  The first thing that they'll see is a file named `README`, or `README.md`, and you have about a minute of their time.

There are four questions that they need answered, in this order:

1. **What is it for?**  One or two sentences, in plain words, before anything else.  Say what somebody can *do* with it.
2. **How do I get it?**  The exact form to type, such as the call to `ql:quickload`, and anything else that has to be installed first.
3. **What does it look like?**  One short example that does something real, with its result.
4. **Where do I go next?**  The rest of the documentation, how to report a problem, who wrote it, and its licence.

Everything else can wait.  The history of the project, and how clever the design is, belong further down, or somewhere else.

### In the File

Create `README.md` in your `diary` folder, and write one for the `diary` library, with those four parts.  For the example, use the forms below.

### In the REPL

Start a *new* Lisp session in the folder, and type in the example, exactly as it is in your `README.md`:

```lisp
(load "diary.lisp")

(diary:write-entry "Poddy" "I am going to be a captain.")

(diary:with-invisible-ink
  (diary:write-entry "Clark" "Not on my ship."))

(diary:read-diary)

(diary:read-diary :secrets t)
```

### What You Should See

```lisp
* (load "diary.lisp")
T

* (diary:write-entry "Poddy" "I am going to be a captain.")
1

* (diary:with-invisible-ink
    (diary:write-entry "Clark" "Not on my ship."))
2

* (diary:read-diary)
(("Poddy" "I am going to be a captain."))

* (diary:read-diary :secrets t)
(("Poddy" "I am going to be a captain.") ("Clark" "Not on my ship."))
```

Why a new session?  Because yours has all sorts of things in it by now: packages that you've loaded, and variables that you've set, and you've long since forgotten about them.  Your reader hasn't got any of those.  An example that doesn't work is worse than no example at all, because it's the first thing that they'll try, and it'll be the last.

As a library grows, you'll want more than a README, and it helps to know that there are different kinds of documentation, for different kinds of day:

* A *tutorial* takes a beginner by the hand, from start to finish, and everything in it works.  This book is one.
* A *guide* helps somebody who knows the basics to get one particular job done.
* A *reference* lists everything, completely and drily, for people who know what they're looking for.  Your docstrings are most of the way to being one.
* An *explanation* is about why it's like that.

Trouble starts when one page tries to do two of these jobs.  A tutorial that stops to list every option will lose its beginner, and nobody wants to be told a story when they're looking something up.

<ul class="pager">
  <li class="previous"><a href="/book/1-24-14-undocumented/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-24-16-manual/">Next &raquo;</a><li>
</ul>
