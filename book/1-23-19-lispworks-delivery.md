<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-23-00-command-line-utility/">Command-Line Utilities</a></li>
  <li class="active">Delivering Applications with LispWorks (Commercial)</li>
</ol>

## Extra Credit Exercise 1.23.19

# Delivering Applications with LispWorks (Commercial)

<div class="alert alert-info">
  <p><strong>Note:</strong> LispWorks is a commercial Common Lisp implementation.  This exercise needs an edition of LispWorks that includes Delivery; check what your licence includes.  The transcripts come from LispWorks 8.1 on Windows, in PowerShell.</p>
</div>

Commercial Lisp implementations have their own tools for turning a program into an executable, and LispWorks calls its tool *Delivery*.  Like `program-op`, it saves an image as an executable, but it can also do something SBCL can't: it can *tree shake* the image as it saves it, throwing away the parts of LispWorks that your program never uses, so the executable is much smaller.  How hard it shakes is set by the *delivery level*, an integer from 0, which removes the least, to 5, which removes the most.  The tree-shaker itself only runs from level 2 upward, unless you ask for it; below that, Delivery leaves out what a finished program has no use for, such as the development tools, and collects the garbage.

You deliver a program by writing a *build script*, a Lisp file that loads your program and then calls `deliver`.  Its arguments are the symbol naming the function to call when the program starts, a function of no arguments like `main`; the file name to save; the level; and keyword arguments.  On Windows, one keyword matters for every command-line program: Windows has to know before a program starts whether it's a console program or a windowed one, and `:console t` makes it a console program, which reads and writes the terminal it was started from.  LispWorks runs the build script when you start it with its `-build` option, and quits when the script is done.

To keep the build script short, this exercise delivers the counting part of `lwc` without Clingon, using the `package.lisp` and `count.lisp` files you already have, and a small `main` of its own.  In a LispWorks program, the command-line is in the list `sys:*line-arguments-list*`, starting with the program's own name, and `lw:quit` ends the program with an exit code, given as `:status`.

### In the File

In `~/quicklisp/local-projects/lwc/`, create `lw-main.lisp`:

```lisp
(in-package :lwc)

(defun lw-main ()
  (let ((*error-output* (sys:make-stderr-stream))
        (files (rest sys:*line-arguments-list*))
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
    (finish-output *error-output*)
    (lw:quit :status status)))
```

Create the build script, `deliver-lwc.lisp`:

```lisp
(in-package "CL-USER")

(load-all-patches)

(dolist (name '("package" "count" "lw-main"))
  (load (compile-file (concatenate 'string name ".lisp"))))

(deliver 'lwc::lw-main "lwc-lw" 0 :console t)
```

And make a copy of it named `deliver-lwc-5.lisp`, with its last line changed to deliver at level 5, under another name:

```lisp
(deliver 'lwc::lw-main "lwc-lw5" 5 :console t)
```

### On the Command Line

In PowerShell, from the `lwc` folder, run both build scripts with your LispWorks executable, whose name depends on your platform and how you installed it: the installer names the 64-bit Windows one `lispworks-8-1-0-x64-windows.exe`.  Then copy both programs to your `cli` folder, compare their sizes, and try them:

```
PS> lispworks-8-1-0-x64-windows.exe -build deliver-lwc.lisp
PS> lispworks-8-1-0-x64-windows.exe -build deliver-lwc-5.lisp
PS> Copy-Item lwc-lw.exe, lwc-lw5.exe ~\cli
PS> Set-Location ~\cli
PS> Get-ChildItem lwc-lw*.exe | Format-Table Name, Length
PS> .\lwc-lw radiogram.txt packing-list.txt
PS> $LASTEXITCODE
PS> .\lwc-lw radiogram.txt nosuch.txt 2> errors.txt
PS> $LASTEXITCODE
PS> Get-Content errors.txt
PS> .\lwc-lw5 radiogram.txt packing-list.txt
```

### What You Should See

```
PS> lispworks-8-1-0-x64-windows.exe -build deliver-lwc.lisp
...
Delivery successful - lwc-lw.exe
PS> lispworks-8-1-0-x64-windows.exe -build deliver-lwc-5.lisp
...
Delivery successful - lwc-lw5.exe
PS> Copy-Item lwc-lw.exe, lwc-lw5.exe ~\cli
PS> Set-Location ~\cli
PS> Get-ChildItem lwc-lw*.exe | Format-Table Name, Length

Name          Length
----          ------
lwc-lw.exe  39854080
lwc-lw5.exe  8658944

PS> .\lwc-lw radiogram.txt packing-list.txt
       4      21     108 radiogram.txt
       4       9      66 packing-list.txt
       8      30     174 total
PS> $LASTEXITCODE
0
PS> .\lwc-lw radiogram.txt nosuch.txt 2> errors.txt
       4      21     108 radiogram.txt
       4      21     108 total
PS> $LASTEXITCODE
1
PS> Get-Content errors.txt
lwc: nosuch.txt: The file #P"C:/Users/you/cli/nosuch.txt" does not exist.
PS> .\lwc-lw5 radiogram.txt packing-list.txt
       4      21     108 radiogram.txt
       4       9      66 packing-list.txt
       8      30     174 total
```

Each build prints a long log, cut short above, as Delivery compiles and loads your files and then makes the image smaller; at level 5, where it also shakes the tree, it lists the packages and classes it removed, `CAPI` and the compiler among them.  `deliver` added the `.exe` type to each file name.  The counts match `lwc`'s exactly, and the level 5 program does the same job in less than a quarter of the space: about 8 megabytes, against about 38 for level 0 and 44 for the SBCL executable.  Your sizes will be a little different, and the path in the error message will be your own `cli` folder.

Without `:console t`, the build still works, but the result is a windowed program: run from PowerShell, it prints nothing that you can see, and PowerShell doesn't wait for it to finish, so `$LASTEXITCODE` doesn't report its exit code.

The other change from `lwc` is the first binding in `lw-main`.  In SBCL, `*error-output*` starts out connected to the operating system's standard error, which is why `2>` worked for `lwc` in Exercise 1.23.4.  The Standard leaves the initial value of `*error-output*` up to the implementation, and in LispWorks, it starts out as a synonym for the same default stream as `*standard-output*`; without the binding, the complaint about `nosuch.txt` lands among the counts, and `errors.txt` stays empty.  `sys:make-stderr-stream` returns a stream connected to the real standard error, and the LispWorks manual says to call it when the program runs, not in the build script, because it holds Windows' handle for standard error.  `finish-output` makes sure the message has been written before `lw:quit` ends the program.

`deliver` is called in `CL-USER` without a package prefix, as the LispWorks Delivery User Guide does, and `load-all-patches` makes sure the image includes every patch your LispWorks has installed before it's saved.  The build script compiles and loads the files itself, in order, rather than through ASDF, because with nothing to manage but three files, that's all it needs.

Start at level 0, as the manual recommends, and get the program working there before you try a higher level.  The higher the level, the more Delivery removes, and the more chance there is that it removes something your program needed after all, such as a function you only call through a symbol at run time.  When that happens, Delivery has keyword arguments to keep what it would otherwise throw away; the Delivery User Guide lists them, along with its advice on writing code that delivers well.

The open-source tools in this chapter and LispWorks Delivery solve the same problem from two directions.  SBCL saves everything and relies on fast start-up to make up for the size; Delivery spends more effort at build time to ship less.  In Extra Credit Chapter 2.26, you'll write a tree shaker of your own, and see what that effort involves.

### Your Own Utility

If you have LispWorks, deliver your own utility at level 0 and at level 5, and compare the sizes and start-up times with the executable you built with SBCL.  Make sure its error messages reach standard error.

<ul class="pager">
  <li class="previous"><a href="/book/1-23-18-deploy/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-24-00-documentation-introspection/">Next &raquo;</a><li>
</ul>
