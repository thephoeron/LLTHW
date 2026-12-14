<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-16-00-command-line-utility/">Command-Line Utilities</a></li>
  <li class="active">Shipping Foreign Libraries with Deploy</li>
</ol>

## Extra Credit Exercise 1.16.18

# Shipping Foreign Libraries with Deploy

The daemon from Exercise 1.16.14 only runs on the computer that built it, for two reasons: it remembers where your source folder was, and it expects to find OpenSSL there.  Libraries like OpenSSL, written in C and loaded into Lisp through a *foreign function interface*, are called *foreign libraries*, and plenty of useful Lisp libraries depend on one.  Copying the executable to another computer leaves them behind.

Deploy, written by Yukari Hafner, solves both problems.  Its ASDF operation builds the executable into a `bin` folder in your system's folder, copies every foreign library the program has loaded into the same folder, and loads them from there when the program starts.  For your own files, `deploy:define-resource-directory` copies a folder into `bin` as well, and `deploy:data-directory` finds it again at run time.  So `bin` becomes the thing you ship: a folder with everything your program needs.

Your code has to know where to look in both cases, because during development, the records are still in your source folder.  `deploy:deployed-p` returns true only in a deployed program, so `resource-folder` uses it to choose.  And the records folder has to be found when the program runs, not when the system is loaded, so `*records-folder*` becomes a function.

### In the File

In `howard-records.asd`, add the `:defsystem-depends-on` line, add `(:file "resources")` after `(:file "package")`, and change the build operation to `"deploy-console-op"`:

```lisp
(defsystem "howard-records"
  :description "Records of the Howard Families, a first web application."
  :version "1.0.0"
  :license "MIT"
  :author "Your Name <you@example.org>"
  :defsystem-depends-on ("deploy")
  :depends-on ("hunchentoot" "spinneret" "lass" "parenscript" "3bmd" "clingon")
  :serial t
  :components ((:file "package")
               (:file "resources")
               (:file "records")
               (:file "pages")
               (:file "server")
               (:file "daemon"))
  :build-operation "deploy-console-op"
  :build-pathname "howard-records"
  :entry-point "howard-records:main")
```

Create `resources.lisp`:

```lisp
(in-package :howard-records)

(deploy:define-resource-directory records "records/")
(deploy:define-resource-directory static "static/")

(defun resource-folder (name)
  (if (deploy:deployed-p)
      (merge-pathnames name (deploy:data-directory))
      (asdf:system-relative-pathname "howard-records" name)))
```

In `records.lisp`, replace `*records-folder*` with a function:

```lisp
(defun records-folder ()
  (resource-folder "records/"))
```

And replace each use of `*records-folder*` in `record-slugs` and `record-html` with `(records-folder)`.  Then, in `start`, in `server.lisp`, replace `(asdf:system-relative-pathname "howard-records" "static/")` with `(resource-folder "static/")`.

### On the Command Line

Build it, copy the `bin` folder somewhere else, and run it from there:

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "deploy" :silent t)' --eval '(ql:quickload "howard-records" :silent t)' --eval '(asdf:make "howard-records")'
$ cp -r ~/quicklisp/local-projects/howard-records/bin ~/howard-site
$ ls -1 ~/howard-site ~/howard-site/records
$ LD_LIBRARY_PATH=~/howard-site ~/howard-site/howard-records --port 8080
```

### What You Should See

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "deploy" :silent t)' --eval '(ql:quickload "howard-records" :silent t)' --eval '(asdf:make "howard-records")'
 ==> Running load hooks.
 ==> Gathering system information.
   -> Will load the following foreign libs on boot:
      (#<DEPLOY:LIBRARY CL+SSL/CONFIG::LIBSSL>
       #<DEPLOY:LIBRARY CL+SSL/CONFIG::LIBCRYPTO>)
 ==> Deploying files to /home/you/quicklisp/local-projects/howard-records/bin/
   -> Running DEPLOY/HOWARD-RECORDS::STATIC
   -> Running DEPLOY/HOWARD-RECORDS::RECORDS
   -> Running DEPLOY/DEPLOY:FOREIGN-LIBRARIES
   -> Copying library #<LIBRARY CL+SSL/CONFIG::LIBSSL>
   -> Copying library #<LIBRARY CL+SSL/CONFIG::LIBCRYPTO>
   -> Running DEPLOY/DEPLOY:PATCH-SONAMES
   -> Patching soname of #<LIBRARY CL+SSL/CONFIG::LIBSSL>
   -> Patching soname of #<LIBRARY CL+SSL/CONFIG::LIBCRYPTO>
 ==> Running build hooks.
   -> Running BUILD/DEPLOY::UIOP
   -> Running BUILD/DEPLOY:SOURCE-CHECKSUM
   -> Running BUILD/DEPLOY::FINALIZE-CLOS
   -> Running BUILD/DEPLOY:FOREIGN-LIBRARIES
   -> Closing foreign library #<LIBRARY CL+SSL/CONFIG::LIBSSL>.
   -> Closing foreign library #<LIBRARY CL+SSL/CONFIG::LIBCRYPTO>.
   -> Running BUILD/DEPLOY:CLEAR-ASDF
 ==> Dumping image to /home/you/quicklisp/local-projects/howard-records/bin/howard-records
$ cp -r ~/quicklisp/local-projects/howard-records/bin ~/howard-site
$ ls -1 ~/howard-site ~/howard-site/records
/home/you/howard-site:
howard-records
libcrypto.so.3
libssl.so.3
records
static

/home/you/howard-site/records:
lazarus-long.md
mary-sperling.md
zaccur-barstow.md
$ LD_LIBRARY_PATH=~/howard-site ~/howard-site/howard-records --port 8080
Serving the Howard Families on port 8080.
127.0.0.1 - [2026-12-11 11:53:13] "GET /static/founding.txt HTTP/1.1" 200 73 "-" "curl/8.5.0"
127.0.0.1 - [2026-12-11 11:53:13] "GET /member/mary-sperling HTTP/1.1" 200 665 "-" "curl/8.5.0"
^CReceived SIGINT, exiting.
```

Deploy reports each step as it builds.  It found the two OpenSSL libraries that CL+SSL had loaded, copied them into `bin`, and adjusted the copies' *sonames*, the names the libraries give themselves.  It ran your two resource hooks, which copied the `records` and `static` folders; and before saving the image, it cleared ASDF's list of systems, since none of their source folders will exist where the program goes.  The paths in its report will be different on your computer.

`deploy-console-op` is the operation for a command-line program: it leaves out the start-up messages that `deploy-op` prints, and on Windows, it sets the mode a console program needs.  `:defsystem-depends-on` loads Deploy before the rest of the `.asd` file is read, because the `deploy-console-op` operation it names is defined by Deploy; loading Deploy with Quicklisp first makes sure it's been downloaded.

`LD_LIBRARY_PATH` tells Linux to look in `~/howard-site` for shared libraries before its usual places.  Deploy loads its copy of `libssl` from the folder by itself, but `libssl` needs `libcrypto` in turn, and the operating system finds that one on its own, in the usual places, unless `LD_LIBRARY_PATH` says otherwise.  On a computer with OpenSSL 3 installed, it would quietly use the system's copy; on one without, the program would stop as soon as it started.  Tested with the system's OpenSSL hidden, the folder above serves its pages only with `LD_LIBRARY_PATH` set.  To run it as a service, add it to the unit file from Exercise 1.16.15, with another `Environment=` line.

### Your Own Web App

Make your own web app's files resources, build it with Deploy, and run it from a copy of its `bin` folder.  If you can, copy the folder to another computer with the same operating system, and run it there.

<ul class="pager">
  <li class="previous"><a href="/book/1-16-17-completions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-16-19-lispworks-delivery/">Next &raquo;</a><li>
</ul>
