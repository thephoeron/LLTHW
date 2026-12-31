<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Command-Line Utilities and Deployment</li>
</ol>

## Chapter 3.6

# Command-Line Utilities and Deployment

> TODO(epigraph): <em>Tunnel in the Sky</em>, Ch. 6, p. 93, "Shaving, the common cold, and taxes".
> <footer>Robert A. Heinlein, <em>Tunnel in the Sky</em></footer>

<!-- Outline current as of 2026-12-31, in the Case Study and Project format (STYLE.md, Section 9).  Revised on 2026-12-31 (Step A): one program with subcommands, as git and busybox are, instead of several separate ones, so that the utilities share their code and their conventions; the conventions themselves (standard input and output, standard error, exit codes, environment variables, signals) get a stage of their own before any library; the service runs under systemd, launchd and as a Windows service, building on Chapter 3.1's systemd unit instead of repeating it; packaging goes past Chapter 3.4's Stage 9, to small, fast-starting binaries, built for each platform in CI and installed through each platform's package manager; and a new Extra Credit Project 3.6.4 generates a man page and shell completions from the same definitions as the parser. -->

<!-- Libraries, checked on 2026-12-31 in the 2026-12-26 Quicklisp dist, loading on SBCL 2.7.0: clingon 0.5.0 (BSD 2-Clause), with subcommands, generated help, Bash completions and Markdown documentation (print-documentation), but no Zsh completions or man pages; Adopt 1.2.0 (MIT), which also generates man pages; unix-opts 0.1.7 (MIT); Clon (BSD), by Didier Verna; command-line-arguments (MIT); Deploy (zlib), as in Chapter 3.4; UIOP (MIT), for the environment, processes and exiting; log4cl (Apache 2.0); and FiveAM (BSD).  LispWorks: Delivery, with :console on Windows, sys:*line-arguments-list* for the arguments, and the ntservice example among LispWorks' delivery examples for a Windows service.  What can be verified in the workspace: everything on Linux, including a systemd user service; Windows only under Wine, without its service manager; launchd and macOS signing are TODO(verify), and so is everything that needs LispWorks. -->

<!-- Regular chapters it builds on: 1.12 and 2.29 (systems and packaging), 2.9 (threads, for the service), 2.13 (persistence, for the camp's records), Chapter 3.1 (its systemd unit and its handling of SIGTERM), and Chapter 3.4 (Deploy and LispWorks Delivery, which this chapter takes further). -->

<!-- Code examples take their names from Tunnel in the Sky (STYLE.md, Section 4): the suite is the camp's toolkit for the students stranded on the far side of the gate, with Rod Walker, Jack, Caroline Mshiyeni and Grant Cowper as its users; it keeps the roster and the rations, and its service watches for the gate to reopen.  To be verified by the author: the names, against the novel. -->

Not every application you write actually needs a GUI.  There's a wide class of tools which make more sense to distribute as command-line utilities.  Generally, when designing an application, you ask yourself who or what the user is; if the intended user is a sysadmin, or another application, a daemon is a really useful type of system-utility that runs in the background and provides low-level interfaces to system-critical functionality.  Conversely, if your application only needs to do one thing at a time and exit, then a simple command-line utility will do.

Whichever one you write, it has to reach people who don't have Lisp installed, and have no reason to care what it was written in.  What they expect is a single file that they can run, with sensible arguments, a helpful message when they get one wrong, and an exit code that their own scripts can rely on.

In this chapter, you'll build a small suite of command-line utilities that share their code and their conventions, as one program with subcommands, and turn one of them into a service that keeps running in the background.  Then you'll deliver all of them as standalone binaries, with Deploy on the open-source side, which also takes care of any foreign libraries that you depend on, and with LispWorks Delivery on the commercial one, and get them into each platform's package manager.

This chapter contains:

* Case Study 3.6.1: Shipping Lisp Binaries
* Project 3.6.2: A Suite of Command-Line Utilities
* Example Implementation 3.6.3: The Camp's Toolkit
* Extra Credit Project 3.6.4: A Man Page and Shell Completions

## Case Study 3.6.1

**Shipping Lisp Binaries**

* The problem: a Lisp program is normally an image that runs inside an implementation, and a user expects one file that starts at once, is a reasonable size, finds its own libraries, and behaves like every other program in a shell
* How other languages ship command-line tools, briefly: Go and Rust, with one static binary; Python and Node.js, which need their runtime installed, or bundle it; and the Java world's GraalVM native images, which, like a Lisp image, start from a snapshot of a program that's already loaded
* Open source: saving an image (`sb-ext:save-lisp-and-die` and its equivalents), compressed or not; ASDF's `program-op`; **Deploy**, which also gathers foreign libraries and keeps the program from looking for its sources; and the command-line parsers in Quicklisp: **clingon**, **Adopt**, **unix-opts**, **Clon** and **command-line-arguments**, with what each is best at
* Commercial: **LispWorks Delivery**, whose tree shaking makes much smaller programs than a saved image, and its options for console programs, dynamic libraries and Windows services
* In the second half, in the first person: why a command-line tool's interface is a contract with scripts as much as with people, and what that means for exit codes, standard error and backward compatibility; and when an image's size and start-up time matter, and when they don't

## Project 3.6.2

**A Suite of Command-Line Utilities**

### Requirements

* The camp's toolkit, `camp`: one program with subcommands, for the roster of the camp's members, the stores and how many days they'll last, and a log of the camp's days
* The conventions of a good command-line program: arguments and options as other programs take them, `--help` and `--version`, data on standard output and messages on standard error, exit codes that a script can rely on, settings from the environment and a configuration file, and reading from standard input in a pipe
* One subcommand, `camp watch`, that runs as a service: it keeps running in the background, logs what it does, answers on a local socket, and stops cleanly when it's told to
* The core tested without a terminal, and the command line tested by running the program
* Delivered as standalone binaries for Linux, macOS and Windows, small and quick to start, and installable through each platform's package manager

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp, and LispWorks 8.1 for Stage 8.
* Open source: **clingon** (BSD 2-Clause), for the command line; **UIOP** (MIT), for the environment, processes and exiting; **Deploy** (zlib), for the binaries; **log4cl** (Apache 2.0), for the service's log; **bordeaux-threads** (MIT) and **usocket** (MIT), for the service; **FiveAM** (BSD), for the tests.
* Commercial: **LispWorks** 8.1 with **LispWorks Delivery**, in its HobbyistDV, Professional or Enterprise edition.
* Each platform's service manager: **systemd** on Linux, **launchd** on macOS, and the **Service Control Manager** on Windows.

### Building It

#### Stage 1: The Core

* The camp's records as plain Lisp, with no command line in them: members, stores and their rate of use, and the log, saved as readable Lisp data, as in Chapter 2.13
* Tests that need no terminal

#### Stage 2: Useful Command-Line Interfaces

* What a user and a script expect of a command-line program, before any library: standard input, output and error, exit codes, the environment, and signals, with UIOP, from the REPL and from a script
* Why data goes to standard output and everything else to standard error, so that a pipe carries only the data

#### Stage 3: Parsing Arguments

* `camp` with clingon: subcommands, options and arguments, generated help, and an error and a usage message for every mistake, with its exit code
* Settings in order of precedence: the defaults, a configuration file, the environment, and the command line
* Testing the command line by running the program, and checking its output and its exit code

#### Stage 4: Pipes and Formats

* Reading from standard input and writing to standard output, so that `camp` works in a pipe with `grep`, `sort` and `jq`
* Plain text for people, and JSON or tab-separated lines for other programs, chosen with an option, and never a mixture

#### Stage 5: Running as a Service

* `camp watch` as a long-running process: a thread that does the work, a local socket that answers status requests, and a log
* Stopping cleanly on `SIGTERM` and reloading the configuration on `SIGHUP`
* A systemd user unit on Linux, which builds on Chapter 3.1's system unit, and a launchd agent on macOS

#### Stage 6: Standalone Binaries with Deploy

* `camp` as one binary with Deploy, and what Deploy does that a saved image doesn't: foreign libraries, and a program that doesn't look for its sources
* Size and start-up time: a compressed core against an uncompressed one, measured, and what each costs

#### Stage 7: Building for Every Platform

* Building on Linux, macOS and Windows in CI, with GitHub Actions, since an SBCL binary only runs on the platform it was built on
* A Windows service with SBCL, through a service wrapper, and what that means for stopping cleanly
* Signing on macOS and Windows, and why an unsigned binary is a problem for its users

#### Stage 8: Delivery in LispWorks

* The same program delivered with LispWorks Delivery, at increasing levels, with `:console` on Windows, measured against Deploy's binary
* `camp watch` as a native Windows service, following LispWorks' ntservice example

#### Stage 9: Packaging

* A tarball and a `.deb` for Linux, a Homebrew formula for macOS, and a Scoop manifest for Windows, so that users install and update `camp` the way they install everything else

## Example Implementation 3.6.3

**The Camp's Toolkit**

* A walkthrough of the finished `camp`, from its core to its packages
* A table of the binaries: SBCL with Deploy, compressed and not, and LispWorks Delivery at each level, by size and start-up time on each platform
* Suggestions for improving it: an interactive mode with line editing, colours that switch off when the output isn't a terminal, localized messages, and a client for the service on another computer

## Extra Credit Project 3.6.4

**A Man Page and Shell Completions**

* A man page and Zsh completions, generated by walking clingon's own command objects, the same definitions that parse `camp`'s command line, so that its documentation can't fall behind its options; Bash completions come from clingon itself
* How Adopt, which writes man pages itself, does the same job differently
* Installing them with each package from Stage 9

<ul class="pager">
  <li class="previous"><a href="/book/3-05-04-clog-on-the-phone/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-07-00-binary-analysis/">Next &raquo;</a><li>
</ul>
