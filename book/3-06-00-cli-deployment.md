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

<!-- Drafted by Claude (2026-12-31) from the outline approved in commit 13591e9.  Verified in the workspace, on Ubuntu 24.04 with SBCL 2.7.0 and the 2026-12-26 Quicklisp dist: the core and its tests, the tally script, camp's command line, formats and pipes, camp watch with its socket and its signals, the Deploy binaries (one built with an SBCL 2.7.0 compiled with core compression, for comparison), the .deb, built, checked with lintian and installed, and the Extra Credit Project's man page, Zsh completions and Bash completions; the Windows build under Wine only.  Not run: systemd, launchd and WinSW as service managers, the GitHub Actions workflow, signing, LispWorks Delivery and its ntservice example, Homebrew and Scoop, all marked TODO(verify).  Two corrections to the outline: clingon does generate Zsh completions, with print-documentation :zsh-completions, but its script breaks on a description with an apostrophe in it, so the Extra Credit Project writes its own; and --file and --format are global options, before the command, since clingon's persistent options don't carry a value given before a sub-command's name to the sub-command.  Found along the way, and worked around in Stage 6: Deploy's start-up hook for source locations crashes a program started by its bare name, through PATH, from a folder other than /.  Regular chapters it builds on: 1.12 and 2.29 (systems and packaging), 2.9 (threads), 2.13 (persistence), Chapter 3.1 (its systemd unit and SIGTERM), and Chapter 3.4 (Deploy and LispWorks Delivery). -->

<!-- Code examples take their names from Tunnel in the Sky (STYLE.md, Section 4): the toolkit is the camp's, for the students stranded on the far side of the gate, with Rod Walker, Jack, Caroline Mshiyeni and Grant Cowper on its roster.  To be verified by the author: the names, against the novel. -->


Not every application you write actually needs a GUI.  There's a wide class of tools which make more sense to distribute as command-line utilities.  Generally, when designing an application, you ask yourself who or what the user is; if the intended user is a sysadmin, or another application, a daemon is a really useful type of system-utility that runs in the background and provides low-level interfaces to system-critical functionality.  Conversely, if your application only needs to do one thing at a time and exit, then a simple command-line utility will do.

Whichever one you write, it has to reach people who don't have Lisp installed, and have no reason to care what it was written in.  What they expect is a single file that they can run, with sensible arguments, a helpful message when they get one wrong, and an exit code that their own scripts can rely on.

In this chapter, you'll build a small suite of command-line utilities that share their code and their conventions, as one program with subcommands, and turn one of them into a service that keeps running in the background.  Then you'll deliver all of them as standalone binaries, with Deploy on the open-source side, which also takes care of any foreign libraries that you depend on, and with LispWorks Delivery on the commercial one, and get them into each platform's package manager.

This chapter contains:

* Case Study: [Shipping Lisp Binaries](/book/3-06-01-shipping-lisp-binaries/)
* Project: [A Suite of Command-Line Utilities](/book/3-06-02-suite-of-utilities/)
* Example Implementation: [The Camp's Toolkit](/book/3-06-03-camps-toolkit/)
* Extra Credit Project: [A Man Page and Shell Completions](/book/3-06-04-man-page-and-completions/)

<ul class="pager">
  <li class="previous"><a href="/book/3-05-04-clog-on-the-phone/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-06-01-shipping-lisp-binaries/">Next &raquo;</a><li>
</ul>
