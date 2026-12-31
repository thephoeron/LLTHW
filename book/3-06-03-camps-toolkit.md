<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-06-00-cli-deployment/">Command-Line Utilities and Deployment</a></li>
  <li class="active">The Camp's Toolkit</li>
</ol>

## Example Implementation 3.6.3

# The Camp's Toolkit

<!-- Figures measured on 2026-12-31, on Ubuntu 24.04 with SBCL 2.7.0, as in the Project; the LispWorks rows are TODO(verify). -->

The finished `camp` is about 1,250 lines of Lisp, in four parts that each depend only on the ones before:

* **The records,** `src/records.lisp`, about 250 lines, which know nothing about a command line, and which six tests check without a terminal.
* **The command line,** `src/cli.lisp`, about 400 lines: the exit codes, the settings and the configuration file, the three formats, and a function for each command, built on clingon.  Two tests run the program itself.
* **The service,** `src/watch.lisp`, about 200 lines: a loop that checks the stores, a thread that answers on the status socket, and handlers that only set flags, for `SIGTERM`, `SIGINT` and `SIGHUP`.
* **The packaging,** around the code: Deploy's system and its workaround, the LispWorks delivery script, a systemd unit, a launchd agent, a WinSW service, a GitHub Actions workflow, the files of a Debian package, a Homebrew formula and a Scoop manifest, and, from the Extra Credit Project, a man page and completions generated from the commands.

The parts are kept apart for the same reason that the ledger's core was in Chapter 3.5: almost everything about `camp` can be tested from the REPL, without building anything, and the command line is the only part that needs the program to be built to test.

### The Binaries, Compared

| Build | Size | 100 starts | Ships with |
|---|---|---|---|
| SBCL, `program-op` | 53 MB | 2.3 s | Nothing else |
| SBCL with Deploy, uncompressed | 64 MB | 0.46 s | Any foreign libraries, in `bin/` |
| SBCL with Deploy, compressed | 16 MB | 6.0 to 6.5 s | `libzstd`, 740 KB |
| SBCL with Deploy, for Windows | 63 MB | not measured | Nothing else |
| The `.deb`, with the uncompressed program | 12 MB | 0.46 s | The systemd unit, and the man page and completions from the Extra Credit Project |
| LispWorks, delivered at level 0 | TODO(verify) | TODO(verify) | Nothing else |
| LispWorks, delivered at level 5 | TODO(verify) | TODO(verify) | Nothing else |

`program-op`'s program starts five times more slowly than Deploy's uncompressed one, although it's smaller.  Where the time goes hasn't been measured; the obvious difference is that Deploy clears ASDF before it saves the image, and switches off the boot hook from Stage 6, while `program-op` keeps all of ASDF, which UIOP prepares again whenever a saved image starts.  The Windows program was built and run under Wine, where timing it would measure Wine more than `camp`.

### Suggestions for Improving It

* **An interactive mode.**  `camp shell` could read commands at a prompt, with line editing and history, through **cl-readline**, which binds GNU Readline, so that a member of the camp could keep it open all day.
* **Colour, when it's wanted.**  Warnings in red, and days left in red, yellow or green, but only when standard output is a terminal, and never when the `NO_COLOR` variable is set, which a growing number of programs respect; a pipe must never receive escape sequences.
* **Localized messages.**  The members of the camp come from everywhere.  The messages are all in one place per condition, in the core's `:report` functions, so they could be looked up in a table by the `LANG` variable; the exit codes, which scripts use, stay the same in every language.
* **A client for another computer.**  The status socket only listens on `127.0.0.1`, which is right for a service that has no authentication.  To ask a camp's status from another computer, put it behind TLS and a token, as the notice board in Chapter 3.1 did behind its reverse proxy, or reach it through SSH.
* **A lock on the records.**  Two commands run at once, from two terminals or from `camp watch` and a script, could each load the records, change them, and save them, so that one change is lost.  A lock file, created with `:if-exists nil` before loading and deleted after saving, would make the second command wait or refuse.
* **Releases from CI.**  The workflow in Stage 7 keeps each build as an artifact; with a few more steps, it could create a GitHub release from a tag, with the three archives, their checksums, the `.deb`, and an updated Homebrew formula and Scoop manifest.

<ul class="pager">
  <li class="previous"><a href="/book/3-06-02-suite-of-utilities/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-06-04-man-page-and-completions/">Next &raquo;</a><li>
</ul>
