<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-06-00-cli-deployment/">Command-Line Utilities and Deployment</a></li>
  <li class="active">A Man Page and Shell Completions</li>
</ol>

## Extra Credit Project 3.6.4

# A Man Page and Shell Completions

<!-- Replayed on 2026-12-31 with SBCL 2.7.0 and the 2026-12-26 Quicklisp dist, on Ubuntu 24.04 with man-db 2.12.0, Zsh 5.9 and bash-completion, as an ordinary user, against a snapshot of the finished project.  The Zsh completions were checked by Zsh's parser, with zsh -n, but not tried interactively: TODO(verify) in an interactive Zsh, with camp <Tab>. -->

`camp --help` documents every command and option, but Unix users look for two more things: a man page, which `man camp` shows, and completions, so that pressing Tab after `camp ` offers its commands, and after `camp stores add --` its options.  Both are usually written by hand, and fall behind the program as soon as it changes.  `camp` already has a complete description of itself, though, in the clingon commands that parse its command line; so in this Extra Credit Project, you'll generate both from them, and package them with the program, so that they can't fall behind.

### The Shells and Their Completions

Bash and Zsh each have a system of their own for completion:

* **Bash** completes a command with a function, which `complete -F` registers for it, and which bash-completion loads from `/usr/share/bash-completion/completions/`, the first time you press Tab after the command's name.  clingon has a function for any clingon program, in its `extras/completions.bash`, which calls the program itself with the hidden option `--bash-completions` to ask what comes next, so it never falls behind.
* **Zsh** completes a command with a function too, in a file whose first line is `#compdef` and the command's name, on Zsh's `fpath`, such as `/usr/share/zsh/vendor-completions/` on Debian and Ubuntu.  clingon can write one, with `print-documentation :zsh-completions`, but it puts each description in single quotes as it is, so a description with an apostrophe in it, such as "show or change the camp's roster", closes the quotes early, and Zsh can't read the file.  So `camp` writes its own.

### In the File

Add a system for the documentation to `camp.asd`, after `camp/app`:

```lisp
(asdf:defsystem "camp/manual"
  :description "camp's man page and Zsh completions, from its commands."
  :depends-on ("camp")
  :components ((:module "src"
                :components ((:file "manual")))))
```

Create `src/manual.lisp`:

```lisp
;;;; src/manual.lisp

(defpackage #:camp/manual
  (:use #:cl)
  (:export #:write-manual #:write-documentation))

(in-package #:camp/manual)

;;; camp's man page, written from the same clingon commands that parse
;;; its command line, so that it can't fall behind them.  A man page is
;;; written in troff, with requests such as .TH, the title, .SH, a
;;; section, .SS, a subsection, and .TP, a paragraph with a hanging tag,
;;; one to a line.

(defun troff (text)
  "Return TEXT escaped for troff: backslashes doubled, hyphens made into
minus signs, and a line that starts with a dot or a quote protected."
  (let ((escaped (with-output-to-string (out)
                   (loop for char across text
                         do (case char
                              (#\\ (write-string "\\e" out))
                              (#\- (write-string "\\-" out))
                              (t (write-char char out)))))))
    (if (and (plusp (length escaped)) (find (char escaped 0) ".'"))
        (concatenate 'string "\\&" escaped)
        escaped)))

(defun option-tag (option)
  "Return OPTION as a man page shows it, such as \\fB\\-f\\fR, \\fB\\-\\-file\\fR \\fIVALUE\\fR."
  (format nil "~@[\\fB\\-~C\\fR, ~]\\fB\\-\\-~A\\fR~@[ \\fI~A\\fR~]"
          (clingon:option-short-name option)
          (troff (clingon:option-long-name option))
          (let ((parameter (clingon:option-parameter option)))
            (and parameter (troff parameter)))))

(defun visible (options)
  "Return the options in OPTIONS that aren't hidden."
  (remove-if #'clingon:option-hidden-p options))

(defun write-options (options stream)
  "Write a tagged paragraph for each option in OPTIONS to STREAM."
  (dolist (option (visible options))
    (format stream ".TP~%~A~%~A~@[ (environment: \\fB~{~A~^\\fR, \\fB~}\\fR)~]~%"
            (option-tag option)
            (troff (clingon:option-description option))
            (clingon:option-env-vars option))))

(defun write-commands (command stream)
  "Write a subsection for each of COMMAND's sub-commands to STREAM, and for
theirs in turn."
  (dolist (sub (clingon:command-sub-commands command))
    (format stream ".SS ~A~{ \\fI~A\\fR~}~%~A.~%"
            (troff (clingon:command-full-name sub))
            (mapcar (lambda (argument)
                      (troff (clingon:argument-name argument)))
                    (clingon:command-named-arguments sub))
            (troff (clingon:command-description sub)))
    ;; Every command has --help and --version, which OPTIONS lists
    ;; already, so each command lists only its own options.
    (let ((options (remove-if (lambda (option)
                                (member (clingon:option-long-name option)
                                        '("help" "version")
                                        :test #'equal))
                              (clingon:command-options sub))))
      (when (visible options)
        (write-options options stream)))
    (write-commands sub stream)))

(defun all-options (command)
  "Return every option of COMMAND and of its sub-commands."
  (append (clingon:command-options command)
          (mapcan #'all-options (clingon:command-sub-commands command))))

(defun exit-codes ()
  "Return camp's exit codes, from the constants in CAMP/CLI whose names
start with +EXIT-, as a list of each code and its documentation."
  (let ((codes '()))
    (do-symbols (symbol :camp/cli)
      (when (and (eq (symbol-package symbol) (find-package :camp/cli))
                 (uiop:string-prefix-p "+EXIT-" (symbol-name symbol))
                 (constantp symbol))
        (push (list (symbol-value symbol) (documentation symbol 'variable))
              codes)))
    (sort codes #'< :key #'first)))

(defun write-manual (stream &key (date "2026-12-31"))
  "Write camp's man page, in troff, to STREAM, dated DATE."
  (let ((camp (camp/cli:top-level/command)))
    (format stream ".TH CAMP 1 ~S \"camp ~A\" \"User Commands\"~%"
            date (clingon:command-version camp))
    (format stream ".SH NAME~%camp \\- ~A~%"
            (troff (clingon:command-description camp)))
    (format stream ".SH SYNOPSIS~%.B camp~%[\\fIoptions\\fR] ~
                    \\fIcommand\\fR [\\fIcommand-options\\fR] [\\fIarguments\\fR ...]~%")
    (format stream ".SH DESCRIPTION~%~A~%"
            (troff "camp keeps a camp's roster, its stores and how many days they'll last, and a log of its days.  Listings go to standard output, as aligned columns, JSON, or tab-separated values; messages go to standard error."))
    (format stream ".SH OPTIONS~%These options apply to every command, and come before it.~%")
    (write-options (clingon:command-options camp) stream)
    (format stream ".SH COMMANDS~%")
    (write-commands camp stream)
    (format stream ".SH ENVIRONMENT~%")
    (loop for (variable description)
            in (remove-duplicates
                (loop for option in (all-options camp)
                      append (loop for variable in (clingon:option-env-vars option)
                                   collect (list variable
                                                 (clingon:option-description option))))
                :key #'first :test #'string= :from-end t)
          do (format stream ".TP~%.B ~A~%~A~%" variable (troff description)))
    (format stream ".SH FILES~%.TP~%.I ~A~%~A~%.TP~%.I ~A~%~A~%"
            (troff "$XDG_CONFIG_HOME/camp/config.sexp")
            (troff "The configuration file: a property list, such as (:file \"/srv/camp.sexp\" :port 4747).")
            (troff "$XDG_DATA_HOME/camp/camp.sexp")
            (troff "The camp's records, unless --file or CAMP_FILE says otherwise."))
    (format stream ".SH EXIT STATUS~%.TP~%.B 0~%Success.~%")
    (loop for (code documentation) in (exit-codes)
          do (format stream ".TP~%.B ~D~%~A~%" code (troff documentation)))
    (format stream ".SH AUTHORS~%~{~A~^, ~}.~%"
            (mapcar #'troff (clingon:command-authors camp)))))

;;; Zsh completions.  clingon can write them too, with
;;; print-documentation :zsh-completions, but it puts each description
;;; in single quotes as it is, so a description with an apostrophe in it,
;;; such as "the camp's roster", ends the quotes early, and Zsh can't
;;; read the script.  So camp writes its own, in the usual form: a
;;; function for each command, which completes its options with
;;; _arguments, and either its sub-commands, with _describe, or hands
;;; the rest of the line to the function of the sub-command typed.

(defun zsh-quote (text)
  "Return TEXT in single quotes for Zsh, with each quote in it closed,
escaped and reopened."
  (with-output-to-string (out)
    (write-char #\' out)
    (loop for char across text
          do (if (char= char #\')
                 (write-string "'\\''" out)
                 (write-char char out)))
    (write-char #\' out)))

(defun zsh-spec-text (text)
  "Return TEXT made safe inside an _arguments specification, where a colon
or a closing bracket would end a field."
  (with-output-to-string (out)
    (loop for char across text
          do (when (find char ":]\\")
               (write-char #\\ out))
             (write-char char out))))

(defun zsh-function-name (command)
  "Return the name of the Zsh function that completes COMMAND, such as
_camp_roster_add."
  (format nil "_~{~A~^_~}"
          (uiop:split-string (clingon:command-full-name command) :separator " ")))

(defun zsh-option-spec (option)
  "Return the _arguments specification of OPTION, quoted for Zsh."
  (let* ((short (clingon:option-short-name option))
         (long (clingon:option-long-name option))
         (names (if short
                    (format nil "(-~C --~A)'{-~C,--~A}'" short long short long)
                    (format nil "--~A" long)))
         (description (zsh-spec-text (clingon:option-description option)))
         (parameter (clingon:option-parameter option))
         (action (typecase option
                   (clingon:option-choice
                    (format nil "(~{~A~^ ~})" (clingon:option-choices option)))
                   (clingon:option-enum
                    (format nil "(~{~A~^ ~})"
                            (mapcar #'car (clingon:option-enum-items option))))
                   ;; --file names a file, so Zsh can complete it as one.
                   (t (if (equal long "file") "_files" "")))))
    (format nil "'~A[~A]~@[:~A:~A~]'"
            names
            (substitute-string description)
            (and parameter (string-downcase parameter))
            action)))

(defun substitute-string (text)
  "Return TEXT with each single quote closed, escaped and reopened, for a
string that's already inside single quotes."
  (let ((quoted (zsh-quote text)))
    (subseq quoted 1 (1- (length quoted)))))

(defun write-zsh-function (command stream)
  "Write the Zsh function that completes COMMAND to STREAM, then those of
its sub-commands."
  (let ((subs (clingon:command-sub-commands command)))
    (format stream "~A() {~%  local context state state_descr line~%  typeset -A opt_args~%  _arguments -C -s \\~%"
            (zsh-function-name command))
    (dolist (option (visible (clingon:command-options command)))
      (format stream "    ~A \\~%" (zsh-option-spec option)))
    (if subs
        (format stream "    '1: :->command' \\~%    '*:: :->argument'~%~
                         ~2&  case $state in~%    command)~%      local -a commands=(~%~
                         ~{        ~A~%~}      )~%      _describe command commands~%      ;;~%~
                         ~4@Targument)~%      case $line[1] in~%~
                         ~{~A~}      esac~%      ;;~%  esac~%}~2%"
                (mapcar (lambda (sub)
                          (zsh-quote (format nil "~A:~A" (clingon:command-name sub)
                                             (clingon:command-description sub))))
                        subs)
                (mapcar (lambda (sub)
                          (format nil "        ~A) ~A ;;~%"
                                  (clingon:command-name sub) (zsh-function-name sub)))
                        subs))
        (format stream "    '*: :_default'~%}~2%"))
    (dolist (sub subs)
      (write-zsh-function sub stream))))

(defun write-zsh-completions (stream)
  "Write camp's Zsh completions to STREAM."
  (format stream "#compdef camp~%~%# camp's Zsh completions, written by camp/manual from its commands.~%~%")
  (write-zsh-function (camp/cli:top-level/command) stream)
  (format stream "_camp \"$@\"~%"))

(defun write-documentation (directory)
  "Write camp's man page, camp.1, and its Zsh completions, _camp, in
DIRECTORY, and return their pathnames."
  (let ((manual (merge-pathnames "camp.1" (uiop:ensure-directory-pathname directory)))
        (completions (merge-pathnames "_camp" (uiop:ensure-directory-pathname directory))))
    (ensure-directories-exist manual)
    (with-open-file (out manual :direction :output :if-exists :supersede
                                :external-format :utf-8)
      (write-manual out))
    (with-open-file (out completions :direction :output :if-exists :supersede
                                     :external-format :utf-8)
      (write-zsh-completions out))
    (list manual completions)))
```

The man page is written in troff, the typesetting language of Unix's manual since the 1970s, with the conventional sections: NAME, SYNOPSIS, DESCRIPTION, OPTIONS, then one of its own for the commands, ENVIRONMENT, FILES, EXIT STATUS and AUTHORS.  Every section except DESCRIPTION and FILES comes from the commands: each command's name, arguments, description and options, each option's environment variables, and the exit codes, which `exit-codes` finds among the constants in `camp/cli` whose names start with `+exit-`, with their docstrings.  A new exit code in `cli.lisp` is in the man page the next time it's built.

The Zsh completions follow the usual pattern for a command with subcommands: a function for each command, which completes its options with `_arguments`, and either offers its subcommands, with `_describe`, or passes the rest of the line to the function for the subcommand that was typed.  The quoting is the whole difficulty, and `zsh-quote` does it the standard way: inside single quotes, a quote is written as `'\''`, which ends the quotes, adds an escaped quote, and starts them again.

The Debian package from Stage 9 needs a stanza in `packaging/debian/copyright` for clingon's Bash completion script, which it will now include:

```
Files: usr/share/bash-completion/completions/camp
Copyright: 2021-2023 Marin Atanasov Nikolov <dnaeon@gmail.com>
Comment: clingon's extras/completions.bash, without its first line, #!/usr/bin/env bash,
 which a file that's only ever sourced doesn't need.
License: BSD-2-Clause
 Redistribution and use in source and binary forms, with or without
 modification, are permitted provided that the following conditions
 are met:
 .
  1. Redistributions of source code must retain the above copyright
     notice, this list of conditions and the following disclaimer
     in this position and unchanged.
  2. Redistributions in binary form must reproduce the above copyright
     notice, this list of conditions and the following disclaimer in the
     documentation and/or other materials provided with the distribution.
 .
 THIS SOFTWARE IS PROVIDED BY THE AUTHOR(S) ``AS IS'' AND ANY EXPRESS OR
 IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES
 OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED.
 IN NO EVENT SHALL THE AUTHOR(S) BE LIABLE FOR ANY DIRECT, INDIRECT,
 INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT
 NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
 DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
 THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
 (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF
 THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```

### On the Command Line

From `~/quicklisp/local-projects/camp`, write the documentation, look at it, and build the package again, with the man page and both completions in it:

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "camp/manual" :silent t)' --eval '(print (camp/manual:write-documentation "doc/"))'
$ man -l doc/camp.1 | head -n 32
$ zsh -n doc/_camp && echo "Zsh can read it."
$ sbcl --noinform --non-interactive --eval '(ql:quickload "camp/app" :silent t)' --eval '(asdf:make "camp/app")' > /dev/null
$ umask 022
$ lintian pkg/camp_0.1.0-1_amd64.deb
$ sudo apt-get install -y ./pkg/camp_0.1.0-1_amd64.deb 2>&1 | tail -n 2
$ man -w camp
$ camp stores --bash-completions
$ man camp | sed -n '/^EXIT STATUS/,/^AUTHORS/p'
```

### What You Should See

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "camp/manual" :silent t)' --eval '(print (camp/manual:write-documentation "doc/"))'

(#P"doc/camp.1" #P"doc/_camp") 

$ man -l doc/camp.1 | head -n 32
CAMP(1)                          User Commands                         CAMP(1)

NAME
       camp - the camp's toolkit: a roster, the stores, and a log

SYNOPSIS
       camp [options] command [command-options] [arguments ...]

DESCRIPTION
       camp  keeps a camp's roster, its stores and how many days they'll last,
       and a log of its days.  Listings go  to  standard  output,  as  aligned
       columns, JSON, or tab-separated values; messages go to standard error.

OPTIONS
       These options apply to every command, and come before it.

       --version
              display version and exit

       --help display usage information and exit

       -f, --file VALUE
              the file of the camp's records (environment: CAMP_FILE)

       --format VARIANT
              how to print listings (environment: CAMP_FORMAT)

COMMANDS
   camp roster
       show or change the camp's roster.

   camp roster add name

$ zsh -n doc/_camp && echo "Zsh can read it."
Zsh can read it.
```

```
$ umask 022
P=pkg/camp_0.1.0-1_amd64
mkdir -p $P/DEBIAN $P/usr/bin $P/usr/lib/systemd/user $P/usr/share/doc/camp \
         $P/usr/share/lintian/overrides $P/usr/share/man/man1 \
         $P/usr/share/zsh/vendor-completions $P/usr/share/bash-completion/completions
cp packaging/debian/control $P/DEBIAN/
install -m 755 bin/camp $P/usr/bin/
sed 's|%h/.local/bin/camp|/usr/bin/camp|' service/camp-watch.service \
    > $P/usr/lib/systemd/user/camp-watch.service
cp packaging/debian/copyright $P/usr/share/doc/camp/
gzip -9n -c packaging/debian/changelog > $P/usr/share/doc/camp/changelog.Debian.gz
cp packaging/debian/lintian-overrides $P/usr/share/lintian/overrides/camp
gzip -9n -c doc/camp.1 > $P/usr/share/man/man1/camp.1.gz
cp doc/_camp $P/usr/share/zsh/vendor-completions/
CLINGON=$(sbcl --noinform --non-interactive --eval '(ql:quickload "clingon" :silent t)' \
               --eval '(princ (ql:where-is-system "clingon"))')
tail -n +2 "$CLINGON/extras/completions.bash" > $P/usr/share/bash-completion/completions/camp
dpkg-deb --build --root-owner-group $P
dpkg-deb: building package 'camp' in 'pkg/camp_0.1.0-1_amd64.deb'.

$ lintian pkg/camp_0.1.0-1_amd64.deb
W: camp: initial-upload-closes-no-bugs [usr/share/doc/camp/changelog.Debian.gz:1]

$ sudo apt-get install -y ./pkg/camp_0.1.0-1_amd64.deb 2>&1 | tail -n 2
Setting up camp (0.1.0-1) ...
Processing triggers for man-db (2.12.0-4build2) ...

$ man -w camp
/usr/share/man/man1/camp.1.gz

$ camp stores --bash-completions
add
draw
--version
--help

$ man camp | sed -n '/^EXIT STATUS/,/^AUTHORS/p'
EXIT STATUS
       0      Success.

       1      The records refused what was asked.

       64     The command line was wrong (EX_USAGE).

       65     An argument or an input wasn't valid (EX_DATAERR).

       69     A service wasn't available (EX_UNAVAILABLE).

       74     A file couldn't be read or written (EX_IOERR).

       78     The configuration file was wrong (EX_CONFIG).

AUTHORS
```

The `no-manual-page` warning is gone from `lintian`'s report, and `man camp` finds the page, as every user will.  `camp stores --bash-completions` is what clingon's Bash script asks the program, when you press Tab after `camp stores `: its two subcommands, and its options.  The exit codes in the man page are the constants from `cli.lisp`, docstrings and all.

### Adopt's Way

Adopt, which the Case Study mentions, takes the opposite approach to the same problem: an interface is defined as data in the first place, with its options, their help and their groups, and Adopt prints that data as the program's help, or as a man page, with `adopt:print-manual`.  Its documentation describes a program as one command and its options, with nothing about subcommands, which is why the Project uses clingon; but for a program with one command, it gives you the man page for nothing.

<ul class="pager">
  <li class="previous"><a href="/book/3-06-03-camps-toolkit/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-07-00-binary-analysis/">Next &raquo;</a><li>
</ul>
