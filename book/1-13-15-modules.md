<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-13-00-namespaces/">Namespaces, Symbols, Packages, and Systems</a></li>
  <li class="active">ASDF Systems: Modules</li>
</ol>

## Exercise 1.13.15

# ASDF Systems: Modules

A *module* is a group of components inside a system, and by default each module corresponds to a subfolder of your project, with the same name.  A module has its own `:components` list, and it can have its own `:serial` option.

Modules are only about where files are and in what order to build them.  They don't have to match your packages: you can put a whole project in one package, give every file its own package, or anything in between.  That's quite different from languages where the folder structure fixes the namespaces.

### In the File

In the `my-new-project` folder, create a subfolder named `src`, and in it, create a file named `utils.lisp`:

```lisp
(in-package :my-new-project)

(defun shout (string)
  (string-upcase string))
```

Then create `src/api.lisp`:

```lisp
(in-package :my-new-project)

(defun greet-loudly (name)
  (shout (greet name)))
```

Add `greet-loudly` to the exports in `packages.lisp`:

```lisp
(defpackage :my-new-project
  (:use :cl)
  (:export #:greet #:greet-loudly))
```

And revise `my-new-project.asd`:

```lisp
(defsystem "my-new-project"
  :description "My first ASDF system."
  :version "1.0.0"
  :license "MIT"
  :author "Your Name <you@example.org>"
  :depends-on ("uiop")
  :serial t
  :components ((:file "packages")
               (:module "src"
                :serial t
                :components ((:file "utils")
                             (:file "api")))
               (:file "my-new-project")))
```

### What You Should See

In a fresh Lisp session:

```lisp
* (asdf:load-system "my-new-project")
T

* (my-new-project:greet-loudly "Willis")
"HELLO, WILLIS!"

* (mapcar #'asdf:component-name
          (asdf:component-children (asdf:find-component "my-new-project" "src")))
("utils" "api")

* (asdf:component-pathname (asdf:find-component "my-new-project" '("src" "utils")))
#P"/home/you/quicklisp/local-projects/my-new-project/src/utils.lisp"
```

The system now builds in this order: `packages.lisp`, then the module's files, `utils.lisp` and `api.lisp`, then `my-new-project.lisp`.  `greet-loudly` calls `shout`, from `utils.lisp`, and `greet`, from `my-new-project.lisp`, so when you call it with `"Willis"`, you get the greeting in capitals.

Did you notice that `greet-loudly` calls `greet`, which is defined in a file built *after* `api.lisp`?  That's fine, because a function call is only looked up when it runs, and by then the whole system is loaded.  It's the definitions you need while *compiling* a file, like its package, that have to come first.

The last two forms ask ASDF about the module.  `asdf:find-component` finds a component by its path through the system, the module has two children, and the pathname of `utils` is inside the `src` folder: the module's name gave ASDF the folder to look in.  The pathname it prints will show your own home folder.

In the same spirit as the rest of this chapter: ASDF doesn't care about your packages, only about where your files are and in what order to build them.

<ul class="pager">
  <li class="previous"><a href="/book/1-13-14-files/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-13-16-serial/">Next &raquo;</a><li>
</ul>
