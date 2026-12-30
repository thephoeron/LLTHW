<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-29-00-packaging-libs/">Packaging Lisp Libraries</a></li>
  <li class="active">Components and Modules</li>
</ol>

## Exercise 2.29.6

# Components and Modules


A system with more than a few files keeps its source in a directory of its own, so that the top of the project holds what a visitor looks for first: the system definition, the README, the license, and the tests.  ASDF calls a directory of components a *module*: `(:module "src" :components (...))` loads the components inside it from `src/`, in whatever order they say, and a module can have a `:pathname` of its own when its directory's name differs from the module's.  Files that are part of the library but aren't Lisp, like the README and the license, are `:static-file` components, which ASDF doesn't compile or load, but knows about, so that tools that package or check a system can find them.

The three source files move into `src/`, as a module, with Lisp's own `rename-file`; `ensure-directories-exist` makes the directory first, since `rename-file` won't.  The README starts here, short; Exercise 2.29.13 finishes it.

Create `README.md`:

```markdown
# durations

Read and write lengths of time as configuration files write them, such as `1h30m`.
```

Replace `"durations"` in `durations.asd` with:

```lisp
(defsystem "durations"
  :description "Read and write lengths of time as configuration files write them, such as 1h30m."
  :author "Your Name <you@example.com>"
  :maintainer "Your Name <you@example.com>"
  :license "MIT"
  :version "0.1.0"
  :homepage "https://github.com/you/durations"
  :bug-tracker "https://github.com/you/durations/issues"
  :source-control (:git "https://github.com/you/durations.git")
  :depends-on ((:version "cl-ppcre" "2.0"))
  :components ((:module "src"
                :serial t
                :components ((:file "package")
                             (:file "durations")
                             (:file "iso")))
               (:static-file "README.md")
               (:static-file "LICENSE")))
```

### In the REPL

```lisp
(let ((directory (asdf:system-source-directory "durations")))
  (ensure-directories-exist (merge-pathnames "src/" directory))
  (dolist (name '("package.lisp" "durations.lisp" "iso.lisp"))
    (rename-file (merge-pathnames name directory) (merge-pathnames (concatenate 'string "src/" name) directory)))
  (mapcar (lambda (path) (enough-namestring path directory))
          (directory (merge-pathnames "**/*.*" directory))))

(asdf:load-system "durations")

(mapcar #'asdf:component-name (asdf:component-children (asdf:find-system "durations")))

(mapcar #'asdf:component-name (asdf:component-children (asdf:find-component "durations" "src")))

(asdf:component-pathname (asdf:find-component "durations" '("src" "iso")))

(mapcar #'type-of (asdf:component-children (asdf:find-system "durations")))

(durations:format-duration (durations:parse-duration "1w2d"))
```

### What You Should See

```lisp
* (let ((directory (asdf:system-source-directory "durations")))
    (ensure-directories-exist (merge-pathnames "src/" directory))
    (dolist (name '("package.lisp" "durations.lisp" "iso.lisp"))
      (rename-file (merge-pathnames name directory) (merge-pathnames (concatenate 'string "src/" name) directory)))
    (mapcar (lambda (path) (enough-namestring path directory))
            (directory (merge-pathnames "**/*.*" directory))))
("LICENSE" "README.md" "durations.asd" "src/" "src/durations.lisp"
 "src/iso.lisp" "src/package.lisp")

* (asdf:load-system "durations")
T

* (mapcar #'asdf:component-name (asdf:component-children (asdf:find-system "durations")))
("src" "README.md" "LICENSE")

* (mapcar #'asdf:component-name (asdf:component-children (asdf:find-component "durations" "src")))
("package" "durations" "iso")

* (asdf:component-pathname (asdf:find-component "durations" '("src" "iso")))
#P"/home/you/common-lisp/durations/src/iso.lisp"

* (mapcar #'type-of (asdf:component-children (asdf:find-system "durations")))
(ASDF/COMPONENT:MODULE ASDF/COMPONENT:STATIC-FILE ASDF/COMPONENT:STATIC-FILE)

* (durations:format-duration (durations:parse-duration "1w2d"))
"1w2d"
```

The project's top level now holds the system definition, the README and the license, and the source is under `src/`.  The system's children are the module and the two static files, and the module's children are the three source files, found by a list of names, from the module to the file, which `asdf:find-component` follows down the tree.  Each child is an instance of a CLOS class, `module` or `static-file` here, and `cl-source-file` for the module's files, and that's how ASDF decides what each operation does to it: the operations are generic functions, with methods for each kind of component, which is how you'd add a kind of your own.

The library works as before, from its new home; nothing about where its files live shows through its interface.

<ul class="pager">
  <li class="previous"><a href="/book/2-29-05-dependencies/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-29-07-interdependency/">Next &raquo;</a><li>
</ul>
