<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-12-00-namespaces/">Namespaces, Symbols, Packages, and Systems</a></li>
  <li class="active">ASDF Systems: Serial Mode vs. Dependency Tree</li>
</ol>

## Extra Credit Exercise 1.12.16

# ASDF Systems: Serial Mode vs. Dependency Tree

`:serial t` is simple, but it says more than you might mean: every component depends on *all* the components before it.  Instead, you can give each component its own `:depends-on` list, naming only the components it really needs.  ASDF then works out an order that satisfies them all.  This *dependency tree* records why the order matters, and ASDF only rebuilds the components affected when a file changes.

Within a system, a component's `:depends-on` names other components of the same system or module, not other systems.

### In the File

Revise `my-new-project.asd` to remove both `:serial t` options and give the components dependencies instead:

```lisp
(defsystem "my-new-project"
  :description "My first ASDF system."
  :version "1.0.0"
  :license "MIT"
  :author "Your Name <you@example.org>"
  :depends-on ("uiop")
  :components ((:file "packages")
               (:module "src"
                :depends-on ("packages")
                :components ((:file "utils")
                             (:file "api" :depends-on ("utils"))))
               (:file "my-new-project" :depends-on ("packages"))))
```

### What You Should See

In a fresh Lisp session:

```lisp
* (asdf:load-system "my-new-project")
T

* (my-new-project:greet-loudly "Frank")
"HELLO, FRANK!"

* (asdf:component-sideway-dependencies
   (asdf:find-component "my-new-project" "my-new-project"))
("packages")
```

Now move `(:file "my-new-project" :depends-on ("packages"))` to the front of the `:components` list, take out its `:depends-on ("packages")`, save the file, and in a fresh session:

```lisp
* (asdf:load-system "my-new-project")
; 
; compilation unit aborted
;   caught 1 fatal ERROR condition
;; Error (PACKAGE-ERROR): The name "MY-NEW-PROJECT" does not designate any package.
```

The system builds just as before, but now each dependency is stated where it's needed: the `src` module and `my-new-project.lisp` both need the package from `packages.lisp`, and `api.lisp` needs `shout` from `utils.lisp`.  `asdf:component-sideway-dependencies` shows the dependencies you gave a component.

The counterexample shows what the dependencies were for.  With no dependency to say otherwise, ASDF built `my-new-project.lisp` first, as listed, and its `in-package` form found no package `MY-NEW-PROJECT`, so the build stopped with a `PACKAGE-ERROR`.  SBCL may report two errors instead of one if it compiles the file afresh.  Put the dependency back before you go on.

Which style should you choose?  For a small project, `:serial t` is easy to read and hard to get wrong.  As a project grows, explicit dependencies document how its parts fit together, and let ASDF rebuild only what it has to.

<ul class="pager">
  <li class="previous"><a href="/book/1-12-15-modules/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-12-17-quicklisp/">Next &raquo;</a><li>
</ul>
