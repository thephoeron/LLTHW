<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-16-00-command-line-utility/">Command-Line Utilities</a></li>
  <li class="active">What's Inside an Executable</li>
</ol>

## Exercise 1.16.12

# What's Inside an Executable

A word counter that takes up 44 megabytes may come as a surprise, when the Unix `wc` takes up less than one.  The difference is in what an executable built from a Lisp image contains: not only your program, but the whole Lisp it was running in.  That includes the compiler, the debugger, the Lisp reader, the condition system, and every function in the Standard, whether your program calls it or not.  It's worth knowing what you're shipping, and what the executable does and doesn't need from the computer it runs on.

### In the REPL

```lisp
(lisp-implementation-type)

(lisp-implementation-version)

(software-type)

(machine-type)

sb-ext:*core-pathname*

(member :sb-core-compression *features*)
```

### On the Command Line

```
$ du -h lwc /usr/local/lib/sbcl/sbcl.core
$ time ./lwc -l radiogram.txt
$ time lwc-dev -l radiogram.txt
$ ldd ./lwc
```

### What You Should See

```lisp
* (lisp-implementation-type)
"SBCL"

* (lisp-implementation-version)
"2.6.11"

* (software-type)
"Linux"

* (machine-type)
"X86-64"

* sb-ext:*core-pathname*
#P"/usr/local/bin/../lib/sbcl/sbcl.core"

* (member :sb-core-compression *features*)
NIL
```

```
$ du -h lwc /usr/local/lib/sbcl/sbcl.core
44M	lwc
36M	/usr/local/lib/sbcl/sbcl.core
$ time ./lwc -l radiogram.txt
       4 radiogram.txt

real	0m0.067s
user	0m0.036s
sys	0m0.018s
$ time lwc-dev -l radiogram.txt
       4 radiogram.txt

real	0m0.555s
user	0m0.457s
sys	0m0.072s
$ ldd ./lwc
	linux-vdso.so.1 (0x00007f93030bf000)
	libm.so.6 => /lib/x86_64-linux-gnu/libm.so.6 (0x00007f9302f22000)
	libc.so.6 => /lib/x86_64-linux-gnu/libc.so.6 (0x00007f9302c00000)
	/lib64/ld-linux-x86-64.so.2 (0x00007f93030c1000)
```

`sb-ext:*core-pathname*` is the file SBCL loaded its image from when it started, the *core*: 36 megabytes of Lisp, before you've loaded anything into it.  Use the path your own REPL prints in the `du` command, since SBCL may be installed somewhere else on your computer.  `lwc` is that core, plus Clingon and your code, plus SBCL's small runtime program, which is what starts the image.  Your sizes will be a little different, and so will the times.

The size buys you speed.  `lwc` starts about eight times faster than the development command, because there's nothing left to load, and its start-up time hardly grows as your program does.  Some SBCL builds can compress the image to make the file smaller, at the cost of a slower start; but `:sb-core-compression` isn't in `*features*` here, so this SBCL wasn't built with it.  Throwing away the parts of an image your program never uses is called *tree shaking*, which SBCL doesn't do, and which you'll write yourself in Extra Credit Chapter 2.14.

`ldd` lists the shared libraries an executable on Linux needs from the operating system: for `lwc`, only the C library and its maths library, which every Linux system has.  On macOS, `otool -L` does the same job.  But the image itself was built for one operating system and one kind of processor---the `software-type` and `machine-type` above---so the executable runs only there.  To give `lwc` to someone using Windows, or a Mac with a different processor, build it again on that kind of computer.  Even between two Linux systems, an executable built on a newer one may not run on an older one, so build it on the oldest system you want to support.

### Your Own Utility

Find the size of your utility's executable, and of your own Lisp's core.  Copy the executable to another computer with the same operating system, or ask a friend to try it, and check that it runs where no Lisp is installed.

<ul class="pager">
  <li class="previous"><a href="/book/1-16-11-executables/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-16-13-text-adventure/">Next &raquo;</a><li>
</ul>
