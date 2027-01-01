<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-06-00-cli-deployment/">Command-Line Utilities and Deployment</a></li>
  <li class="active">Shipping Lisp Binaries</li>
</ol>

## Case Study 3.6.1

# Shipping Lisp Binaries

<!-- Sources checked on 2026-12-31: the system definitions, licences and documentation of clingon 0.5.0, Adopt 1.2.0, unix-opts 0.1.7, Clon (the cl-clon release of 2023-10-21) and command-line-arguments 2.0.0 in the 2026-12-26 Quicklisp dist, and Deploy 3.1.0's README and source; SBCL 2.7.0's source, for --with-sb-core-compression; the LispWorks 8.1 Delivery User Guide; and BSD's sysexits.h, for the exit codes.  The descriptions of Go, Rust, Python, Node.js and GraalVM are of their design, and weren't checked against their latest releases. -->

A Lisp program is usually something that runs inside Lisp.  You start an implementation, load your system, and call a function, and everything that you defined stays there, in the image, for the next thing that you do: that's what makes the REPL so good for writing a program.  A user of a command-line tool expects something else entirely.  They expect one file, which they can put anywhere on their `PATH` and run by its name; which starts at once, since a script may run it hundreds of times; which is a reasonable size to download; which finds any library that it needs on its own; and which behaves like every other program in a shell, with options that work as they expect, messages where they expect them, and exit codes that their scripts can rely on.

Other languages have settled this in different ways:

* **Go and Rust** compile a program to one executable, usually linked statically, so it runs on any computer with the same operating system and processor, with nothing else installed.  That's the model that users of command-line tools have come to expect.
* **Python and Node.js** need their runtime installed, and the program's libraries with it, unless a bundler packs all of them into one file, which then unpacks them every time it starts.
* **GraalVM's native images**, for Java, compile a program ahead of time, and start it from a snapshot of its heap that was taken while it was built, with everything already initialized.

A Lisp program saved as an image is closest to the last of these: it's the implementation's runtime, with a snapshot of the heap, with everything already loaded, appended to it.  That's why a saved Lisp program can start quickly, since there's nothing left to load, and why it's large, since the whole implementation, its compiler included, is in the snapshot.

Open source:

* **Saving an image.**  Every implementation can save its heap as a program: SBCL with `sb-ext:save-lisp-and-die`, Clozure CL with `save-application`, ECL by linking, as Chapter 3.5 showed.  ASDF's `program-op` calls whichever one is right, from a system definition, so `(asdf:make "system")` builds a program portably.  SBCL can compress the image, with zstd, if it was built to.
* **Deploy** (zlib), by Yukari Hafner, does what `program-op` doesn't: it copies every foreign library that the program has loaded into a folder beside it, and makes the program load them from there; it clears what ASDF knows about the computer the program was built on; it runs hooks of its own when the program is built and when it starts; and it has a mode for console programs, and builders for an app on macOS and an AppImage on Linux.
* **Command-line parsers.**  Quicklisp has several, each with its own strengths:
    * **clingon** (BSD 2-Clause), by Marin Atanasov Nikolov, is built around commands, each an object with its options, arguments, handler and subcommands, and generates help, Bash completions, Zsh completions and Markdown documentation from them.  It's the best fit for a program with subcommands, like `git`, and it's the one that the Project uses.
    * **Adopt** (MIT), by Steve Losh, defines an interface as data, and can print it as help or as a man page, which makes it a good fit for a single command that needs documentation.
    * **unix-opts** (MIT), by Mark Karpov, is small and simple: a list of options, parsed into a property list.
    * **Clon** (BSD), the Command-Line Options Nuker, by Didier Verna, is the most elaborate, with help that adapts to the terminal's width and colours.
    * **command-line-arguments** (MIT), by François-René Rideau, is a small parser of options described as a list, with a function to print their help.
* **UIOP** (MIT), which comes with ASDF, has the portable basics: the program's arguments, the environment, running other programs, and exiting with a code.

Commercial:

* **LispWorks Delivery** makes a program from a running LispWorks, and first removes everything that the program can't reach from its main function, more of it at each level from 0 to 5.  That *tree shaking* can make a delivered program much smaller than a saved image, which keeps everything.  It can deliver a console program or a windowed one on Windows, a dynamic library, and, with the example that comes with LispWorks for Windows, a real Windows service.

I think that a command-line tool's interface is a contract, and that it's a contract with scripts at least as much as with people.  A person reads a message and works out what went wrong; a script only sees an exit code and whatever was on standard output, and it does exactly the same thing every time, so a change that a person would hardly notice, a column moved, a message moved from standard error to standard output, an exit code changed from 1 to 2, breaks it.  That's why the Project keeps data and messages strictly apart, gives every kind of failure its own exit code, and offers JSON and tab-separated output for programs, with the text for people left free to change.  In my experience, a tool's options, output and exit codes should be treated like the API of a library, with the same care about backward compatibility.

Size and start-up time are the two things people notice first about a Lisp binary, and I think they're worth measuring before they're worried about.  A program that's started once, and runs for hours, like a service, can be any size and start as slowly as it likes.  A program that a script runs in a loop has to start in a few milliseconds, which a Lisp image can, as the Project measures, as long as nothing walks the whole heap when it starts.  And a large binary costs much less than it seems, since it compresses well for a download, and a package manager compresses it anyway.

<ul class="pager">
  <li class="previous"><a href="/book/3-06-00-cli-deployment/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-06-02-suite-of-utilities/">Next &raquo;</a><li>
</ul>
