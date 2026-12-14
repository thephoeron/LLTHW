<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-02-00-input-output/">Printing, Strings, and Streams</a></li>
  <li class="active">Pathnames</li>
</ol>

## Exercise 1.2.14

# Pathnames

Lisp has a special way of handling files from your computer: *pathname* objects.  They allow Lisp to handle file-names, for the most part, in a platform-agnostic manner.  If they seem like overkill, just keep in mind how many different platforms and file-systems Lisp supports.

Pathname objects are printed using the reader macro syntax `#P"..."`; they look like strings preceded by a Sharpsign-P, but they have a lot of internal structure you have to know about.  Let's take a look at what you can get out of a seemingly simple pathname.

### In the REPL

```lisp
(truename ".")

(pathname-directory (truename "."))

(pathname-host (truename "."))

(pathname-name (truename "."))

(pathname-type (truename "."))

(truename "llthw-ex-1-2-14.lisp")
```

### What You Should See

Obviously, the exact pathnames you see will be personalized for your system.  The ones below are just for the sake of example, so don't panic if you don't see *exactly* the same pathname objects.

```lisp
* (truename ".")
#P"/home/you/"

* (pathname-directory (truename "."))
(:ABSOLUTE "home" "you")

* (pathname-host (truename "."))
#<SB-IMPL::UNIX-HOST {1200040BB3}>

* (pathname-name (truename "."))
NIL

* (pathname-type (truename "."))
NIL

* (truename "llthw-ex-1-2-14.lisp")
;; Error (FILE-ERROR): Failed to find the TRUENAME of /home/you/llthw-ex-1-2-14.lisp: No such file or directory
```

`truename` gives you the full pathname of the folder you started Lisp from, which will be your own folder rather than `/home/you/`, and the other functions take that pathname apart: its directory, as a list; its host, which SBCL prints as one of its own objects, with an address that will be different on your computer; and its name and type, which are both `NIL` because this pathname names a folder, not a file.  The last form fails, because `truename` only works for files that exist, and `llthw-ex-1-2-14.lisp` doesn't---yet.

### In the File

Create a new file with your text editor named `llthw-ex-1-2-14.lisp`, and save it in the folder you got back from `(truename ".")`.  In it, enter the following code and save it again:

```lisp
;; an empty Common Lisp file
```

### In the REPL

```lisp
(truename "llthw-ex-1-2-14.lisp")

(pathname-name (truename "llthw-ex-1-2-14.lisp"))

(pathname-type (truename "llthw-ex-1-2-14.lisp"))

(file-namestring (truename "llthw-ex-1-2-14.lisp"))

(pathname-name "no-such-file.lisp")

(file-namestring (truename "."))
```

### What You Should See

```lisp
* (truename "llthw-ex-1-2-14.lisp")
#P"/home/you/llthw-ex-1-2-14.lisp"

* (pathname-name (truename "llthw-ex-1-2-14.lisp"))
"llthw-ex-1-2-14"

* (pathname-type (truename "llthw-ex-1-2-14.lisp"))
"lisp"

* (file-namestring (truename "llthw-ex-1-2-14.lisp"))
"llthw-ex-1-2-14.lisp"

* (pathname-name "no-such-file.lisp")
"no-such-file"

* (file-namestring (truename "."))
""
```

Do you understand what's going on here?  Take a moment to review, to see if you can guess what everything is doing, and that all the code is returning what you think should be returned.

Let's start with the function `truename`.  You can see that it takes a regular string that represents, but isn't, a pathname object.  In fact, `truename` accepts any *pathname designator*, which can be a namestring, *i.e.*, a string naming a file, either relative or in full; a file stream; or an actual pathname object.  It returns the full pathname of the file that really exists on your computer, which is why it signalled an error before you created the file.

The other pathname functions accept pathname designators too, as `(pathname-name "no-such-file.lisp")` shows: they take the name apart without ever looking for the file.  Calling `truename` first, as most of these examples do, is what makes the results describe a real file.

Notice the `file-namestring` function in the examples above?  It gives you back just the file's namestring for a pathname to a file.  If you give it a pathname to a folder, it just returns an empty string, `""`.  There are some other, similar functions related to it: `namestring`, `directory-namestring`, `host-namestring`, and `enough-namestring`.  Can you guess what they do?

### Extra Credit

Try out the extra namestring functions, `namestring`, `directory-namestring`, `host-namestring`, and `enough-namestring`.  Can you get them to run?  Can you predict the results you get from them?

<ul class="pager">
  <li class="previous"><a href="/book/1-02-13-more-format/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-02-15-streams/">Next &raquo;</a><li>
</ul>
