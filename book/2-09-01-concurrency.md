<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-09-00-concurrency/">Concurrency</a></li>
  <li class="active">Concurrency and Parallelism</li>
</ol>

## Exercise 2.9.1

# Concurrency and Parallelism


Two words are often used as if they meant the same thing.  *Concurrency* is about the structure of a program: it's made of several threads of control, whose steps can interleave in any order, like a lawyer who works on several cases in the same week.  *Parallelism* is about execution: steps running at the same moment, on different processors, like several lawyers working at once.  A concurrent program can run on one processor, taking turns; a parallel one needs several.  The bugs of concurrency come from the interleaving, so they can happen on one processor too, which is why a program that only has one core to run on still has to get concurrency right.

The ANSI Standard says nothing about either.  When it was written, multiprocessor machines were rare, and Richard Gabriel and John McCarthy's Qlisp, proposed in 1984, was a research language.  Every implementation since has added threads of its own, and Bordeaux Threads, which the next exercise introduces, gives them one portable interface.

### In the REPL

```lisp
(ql:quickload "bordeaux-threads" :silent t)

(member :sb-thread *features*)

(sb-alien:alien-funcall (sb-alien:extern-alien "sysconf" (function sb-alien:long sb-alien:int)) 84)

(bt:current-thread)

(length (bt:all-threads))

(bt:thread-name (bt:current-thread))
```

### What You Should See

```lisp
* (ql:quickload "bordeaux-threads" :silent t)
("bordeaux-threads")

* (member :sb-thread *features*)
(:SB-THREAD :SB-UNICODE :SBCL :UNIX)

* (sb-alien:alien-funcall (sb-alien:extern-alien "sysconf" (function sb-alien:long sb-alien:int)) 84)
2

* (bt:current-thread)
#<SB-THREAD:THREAD tid=25274 RUNNING {120BC1DA33}>

* (length (bt:all-threads))
2

* (bt:thread-name (bt:current-thread))
NIL
```

`:sb-thread` on `*features*` says that this SBCL was built with threads, which is the default on every platform SBCL supports today.  The `sysconf` call asks the operating system how many processors are online, through SBCL's foreign function interface, which Chapters 2.27 and 2.28 cover; 84 is the number of that question on Linux, and the transcript's computer has 2.  Yours will probably have more, and the number is different on other systems, which is one reason the next exercises use a library to ask for it instead.

The REPL itself runs in a thread, called "main thread" in SBCL, and the image already has other threads, such as the one that runs finalizers, so `bt:all-threads` counts more than one.  Bordeaux Threads' functions, like `bt:current-thread`, work the same on SBCL, CCL, LispWorks, ECL and the other implementations with threads, which is the reason to use them instead of `sb-thread` directly.

The rest of this chapter starts with threads, the lowest level, and works upwards to tools that hide them.  Concurrency is one of the places where the higher-level tools are worth a great deal, because the lowest level is where the hardest bugs live.

<ul class="pager">
  <li class="previous"><a href="/book/2-09-00-concurrency/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-09-02-threads/">Next &raquo;</a><li>
</ul>
