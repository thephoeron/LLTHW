<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-16-00-command-line-utility/">Command-Line Utilities</a></li>
  <li class="active">Shell Completions with Clingon</li>
</ol>

## Extra Credit Exercise 1.16.17

# Shell Completions with Clingon

In most shells, pressing Tab partway through a word completes it: a file name, a command, and, for programs that support it, an option or a sub-command.  The shell can't know your program's options by itself, so the program has to tell it.  Bash asks through a *completion function*, a small shell function registered for one command, which works out the possible completions and hands them back.

Clingon does most of the work.  Every Clingon command has a hidden `--bash-completions` option, which prints the sub-commands and options that can come next, one per line.  Clingon's source comes with a completion function, in `extras/completions.bash`, that runs your program with that option and offers the results.  It needs the `bash-completion` package, which most Linux systems install with Bash; on macOS, you can install it with Homebrew.

The completion function is registered for a command name, so the shell has to find `lwc` by that name: copy it to a folder on your `PATH`, such as `~/.local/bin`, as Exercise 1.16.11 suggested.

### In the REPL

Find the completion script in your Quicklisp folder:

```lisp
(ql:quickload "clingon" :silent t)

(asdf:system-relative-pathname "clingon" "extras/completions.bash")
```

### On the Command Line

Copy the script somewhere that won't change when Quicklisp updates Clingon, replacing the path with the one your REPL printed, and register it for `lwc`:

```
$ mkdir -p ~/.local/bin
$ cp lwc ~/.local/bin/
$ ./lwc --bash-completions
$ ./lwc longest --bash-completions
$ mkdir -p ~/.local/share/lwc
$ cp ~/quicklisp/dists/quicklisp/software/clingon-20261129-git/extras/completions.bash ~/.local/share/lwc/
$ APP=lwc source ~/.local/share/lwc/completions.bash
$ complete -p lwc
```

### What You Should See

```lisp
* (ql:quickload "clingon" :silent t)
("clingon")

* (asdf:system-relative-pathname "clingon" "extras/completions.bash")
#P"/home/you/quicklisp/dists/quicklisp/software/clingon-20261129-git/extras/completions.bash"
```

```
$ mkdir -p ~/.local/bin
$ cp lwc ~/.local/bin/
$ ./lwc --bash-completions
longest
--version
--help
-l
--lines
-w
--words
-c
--chars
$ ./lwc longest --bash-completions
--version
--help
$ mkdir -p ~/.local/share/lwc
$ cp ~/quicklisp/dists/quicklisp/software/clingon-20261129-git/extras/completions.bash ~/.local/share/lwc/
$ APP=lwc source ~/.local/share/lwc/completions.bash
$ complete -p lwc
complete -o bashdefault -o default -o nospace -F _clingon_app_completions lwc
```

Now type `lwc --w` and press Tab: Bash completes it to `lwc --words`.  Type `lwc lo` and press Tab, and it completes to `lwc longest`; type `lwc --` and press Tab twice, and it lists `--version`, `--help`, `--lines`, `--words` and `--chars`.  After `lwc longest`, only `--version` and `--help` are offered, because the completion function runs `lwc longest --bash-completions`, which answers for the sub-command.  The path to Clingon, and the date in it, will be different on your computer.

`source` runs a shell script in your current shell, so the function it defines lasts until you close the shell; to keep it, add the same `source` line, with `APP=lwc` in front, to your `~/.bashrc`.  `complete -p lwc` shows the registration: `-F` names the function that Bash calls when you press Tab after `lwc`.  The function itself is short enough to read, and worth reading: it runs your program with the words typed so far and `--bash-completions`, and offers the options when the word you're completing starts with a dash, and the sub-commands when it doesn't.

Clingon's README also explains how to add a sub-command that writes a completion script for Zsh, using `clingon:print-documentation` with `:zsh-completions`.

<!-- To be verified by the author (2026-12-11): the Tab completions above were checked by calling the completion function with Bash's completion variables set, in a non-interactive shell; Zsh completion was not tested. -->

### Your Own Utility

Register Bash completions for your own utility, and try completing each of its options and sub-commands.  If you use Zsh, follow Clingon's README to add a Zsh completion sub-command instead.

<ul class="pager">
  <li class="previous"><a href="/book/1-16-16-clon/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-16-18-deploy/">Next &raquo;</a><li>
</ul>
