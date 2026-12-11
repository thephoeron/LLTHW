<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-16-00-command-line-utility/">Command-Line Utilities</a></li>
  <li class="active">Delivering Applications with LispWorks (Commercial)</li>
</ol>

## Extra Credit Exercise 1.16.19

# Delivering Applications with LispWorks (Commercial)

<div class="alert alert-info">
  <p><strong>Note:</strong> LispWorks is a commercial Common Lisp implementation.  This exercise needs an edition of LispWorks that includes Delivery; check what your licence includes.</p>
</div>

Commercial Lisp implementations have their own tools for turning a program into an executable, and LispWorks calls its tool *Delivery*.  Like `program-op`, it saves an image as an executable, but it can also do something SBCL can't: it can *tree shake* the image as it saves it, throwing away the parts of LispWorks that your program never uses, so the executable is much smaller.  How hard it shakes is set by the *delivery level*, an integer from 0, which removes the least, to 5, which removes the most.

You deliver a program by writing a *build script*, a Lisp file that loads your program and then calls `deliver`.  Its arguments are the symbol naming the function to call when the program starts, a function of no arguments like `main`; the file name to save; and the level.  LispWorks runs the script when you start it with its `-build` option, and quits when the script is done.

To keep the build script short, this exercise delivers the counting part of `lwc` without Clingon, using the `package.lisp` and `count.lisp` files you already have, and a small `main` of its own.  In a LispWorks program, the command-line is in the list `sys:*line-arguments-list*`, starting with the program's own name, and `lw:quit` ends the program with an exit code, given as `:status`.

### In the File

In `~/quicklisp/local-projects/lwc/`, create `lw-main.lisp`:

```lisp
(in-package :lwc)

(defun lw-main ()
  (let ((files (rest sys:*line-arguments-list*))
        (total (list 0 0 0))
        (status 0))
    (dolist (file files)
      (handler-case
          (let ((counts (with-open-file (stream file)
                          (count-stream stream))))
            (format t "~8D~8D~8D ~A~%"
                    (first counts) (second counts) (third counts) file)
            (setf total (mapcar #'+ total counts)))
        (error (condition)
          (format *error-output* "lwc: ~A: ~A~%" file condition)
          (setf status 1))))
    (when (> (length files) 1)
      (format t "~8D~8D~8D total~%" (first total) (second total) (third total)))
    (lw:quit :status status)))
```

And create the build script, `deliver-lwc.lisp`:

```lisp
(in-package "CL-USER")

(load-all-patches)

(dolist (name '("package" "count" "lw-main"))
  (load (compile-file (concatenate 'string name ".lisp"))))

(deliver 'lwc::lw-main "lwc-lw" 0)
```

### On the Command Line

From the `lwc` folder, run the build script with your LispWorks executable, whose name depends on your platform: on 64-bit Windows, it's `lispworks-8-1-0-x64-windows.exe`, and on 64-bit Linux, `lispworks-8-1-0-amd64-linux`.  Then copy the program to your `cli` folder and try it:

```
> lispworks-8-1-0-x64-windows.exe -build deliver-lwc.lisp
> copy lwc-lw.exe %USERPROFILE%\cli
> cd %USERPROFILE%\cli
> lwc-lw radiogram.txt packing-list.txt
> echo %ERRORLEVEL%
> lwc-lw radiogram.txt nosuch.txt
> echo %ERRORLEVEL%
```

### What You Should See

<!-- To be verified by the author (2026-12-11): Claude could not run LispWorks, so this exercise has not been run, and this section needs a transcript from LispWorks 8.1 on Windows.  Also check: whether a program delivered with no :interface keyword is a console program on Windows, or needs a :console keyword (the 8.1 Delivery User Guide says :console works as it does for hcl:save-image); whether deliver adds the .exe type; and the sizes of lwc-lw at delivery levels 0 and 5. -->

The counts should match `lwc`'s, a missing file should be reported on standard error with exit code `1`, and the build should leave `lwc-lw.exe` in the `lwc` folder.

`deliver` is called in `CL-USER` without a package prefix, as the LispWorks Delivery User Guide does, and `load-all-patches` makes sure the image includes every patch your LispWorks has installed before it's saved.  The build script compiles and loads the files itself, in order, rather than through ASDF, because with nothing to manage but three files, that's all it needs.  `sys:*line-arguments-list*` includes the program's own name, so `lw-main` takes its `rest`.

Start at level 0, as the manual recommends, and get the program working there; then try level 5, and compare the sizes.  The higher the level, the more Delivery removes, and the more chance there is that it removes something your program needed after all, such as a function you only call through a symbol at run time.  When that happens, Delivery has keyword arguments to keep what it would otherwise throw away; the Delivery User Guide lists them, along with its advice on writing code that delivers well.

The open-source tools in this chapter and LispWorks Delivery solve the same problem from two directions.  SBCL saves everything and relies on fast start-up to make up for the size; Delivery spends more effort at build time to ship less.  In Extra Credit Chapter 2.14, you'll write a tree shaker of your own, and see what that effort involves.

### Your Own Utility

If you have LispWorks, deliver your own utility at level 0 and at level 5, and compare the sizes and start-up times with the executable you built with SBCL.

<ul class="pager">
  <li class="previous"><a href="/book/1-16-18-deploy/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-0-map-loop/">Next &raquo;</a><li>
</ul>
