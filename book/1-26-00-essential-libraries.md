<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Essential Lisp Libraries</li>
</ol>

## Chapter 1.26

# Essential Lisp Libraries

> "He seeks order, not truth. Suppose truth defies order, will he accept it? Will you? I think not."
> <footer>Robert A. Heinlein, <em>Life-Line</em></footer>

<!-- To be verified by the author (2026-12-23): this epigraph's wording, and the names taken from the story (Dr. Pinero, Hugo Pinero, Bidwell, Baird, Rogers and Pratt, and the sealed predictions), have not been checked against it. -->

The ANSI Standard was finished in 1994, and it hasn't changed since---in principle, this means that you can take well-written code from that year and run it today, on any implementation that conforms to the Standard.  In practice, it also means that you only get minimal support for time zones and the file-system, and have to look outside the language for anything that has come along in the meantime, such as JSON, modern cryptography, or talking to a web server.

The Lisp community has filled in these gaps with libraries, some of them so widely used that you will find them in nearly every serious Lisp project.  We have already covered a few: ASDF, Quicklisp, and UIOP in Chapter 1.12, FiveAM in Chapter 1.20, and CL-PPCRE in Chapter 1.21.  In this chapter, we will be working through the rest of the ones you are most likely to need.

There are thousands of libraries available, far more than any book could cover.  We will start with how to choose a library, and how to find your way around one you have never used before, and finish with how to keep the rest of your program from depending too closely on any one of them.

The easiest way to discover new libraries is [Quickdocs](https://quickdocs.org/), a website that lists everything in Quicklisp.  You can search it, or browse it by category, and every library has a page of its own, with its README, its licence, and the other libraries that use it.  For the details of each function, there is also [Quickref](https://quickref.common-lisp.net/), which has an automatically generated reference manual for every library.

This chapter contains:

* [Choosing a Library](/book/1-26-01-choosing/)
* [Getting to Know a Library](/book/1-26-02-getting-to-know/)
* [Alexandria: Small Conveniences](/book/1-26-03-alexandria/)
* [Alexandria: Lists and Hash Tables](/book/1-26-04-more-alexandria/)
* [Alexandria: Writing Macros](/book/1-26-05-alexandria-macros/)
* [UIOP: Files and Folders](/book/1-26-06-uiop-files/)
* [UIOP: Running Other Programs](/book/1-26-07-uiop-programs/)
* [Dates and Times](/book/1-26-08-dates/)
* [More Dates and Times](/book/1-26-09-more-dates/)
* [Reading JSON](/book/1-26-10-reading-json/)
* [Writing JSON](/book/1-26-11-writing-json/)
* [Encodings with Babel](/book/1-26-12-babel/)
* [Streams in Memory](/book/1-26-13-flexi-streams/)
* [Bits, Octets and Hexadecimal](/book/1-26-14-bit-smasher/)
* [Digests](/book/1-26-15-digests/)
* [Storing Passwords](/book/1-26-16-passwords/)
* [Keeping a Library at Arm's Length](/book/1-26-17-arms-length/)
* [Putting Them Together](/book/1-26-18-manifest/)
* Extra Credit: [Serapeum](/book/1-26-19-serapeum/)
* Extra Credit: [Talking to the Web](/book/1-26-20-web/)
* Extra Credit: [Better Random Numbers](/book/1-26-21-random/)

<ul class="pager">
  <li class="previous"><a href="/book/1-25-21-disassemble/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-26-01-choosing/">Next &raquo;</a><li>
</ul>
