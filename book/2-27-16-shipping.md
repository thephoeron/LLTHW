<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-27-00-foreign-libs/">Foreign Libraries in Lisp</a></li>
  <li class="active">Shipping Foreign Libraries</li>
</ol>

## Exercise 2.27.16

# Shipping Foreign Libraries


On your computer, every foreign library your program uses is installed, because you installed it.  On a user's, any of them may be missing, or present in a different version, or installed somewhere the system doesn't look.  There are three ways to ship a program that needs them.  Declare them as requirements, and ask users to install them through their system's package manager, which is what this chapter's exercises have asked of you; ship the library files with the program, in a folder of its own, and tell CFFI to look there first; or, for an executable, rely on the operating system's own rules for finding libraries beside it, which differ on Linux, macOS and Windows.

CFFI looks for a library first by the name given, through the operating system's own search, and then in the directories in `cffi:*foreign-library-directories*`, so adding a program's own folder to that list, at start-up, before any library is loaded, is how a program finds libraries shipped with it.  A saved image remembers which libraries were loaded, and SBCL opens them again when the image starts, by the paths it opened them from, which is the most common reason an executable that works on the computer that built it fails on another.  Licences matter too: SQLite is in the public domain, and libyaml under the MIT licence, so both can be shipped with anything, which isn't true of every library.

### In the REPL

```lisp
(ql:quickload '("cffi" "sqlite" "cl-yaml") :silent t)

(remove-if-not #'cffi:foreign-library-loaded-p (cffi:list-foreign-libraries))

(mapcar (lambda (library) (list (cffi:foreign-library-name library) (cffi:foreign-library-pathname library)))
        (remove-if-not #'cffi:foreign-library-loaded-p (cffi:list-foreign-libraries)))

cffi:*foreign-library-directories*

(let ((cffi:*foreign-library-directories* (list (merge-pathnames "lib/" *default-pathname-defaults*))))
  (mapcar #'namestring cffi:*foreign-library-directories*))
```

### What You Should See

```lisp
* (ql:quickload '("cffi" "sqlite" "cl-yaml") :silent t)
("cffi" "sqlite" "cl-yaml")

* (remove-if-not #'cffi:foreign-library-loaded-p (cffi:list-foreign-libraries))
(#<CFFI:FOREIGN-LIBRARY YAML "libyaml-0.so.2">
 #<CFFI:FOREIGN-LIBRARY SQLITE "libsqlite3.so.0">
 #<CFFI:FOREIGN-LIBRARY LIBYAML "libyaml.so">
 #<CFFI:FOREIGN-LIBRARY SQLITE3-LIB "libsqlite3.so.0">
 #<CFFI:FOREIGN-LIBRARY LIBM "libm.so.6">)

* (mapcar (lambda (library) (list (cffi:foreign-library-name library) (cffi:foreign-library-pathname library)))
          (remove-if-not #'cffi:foreign-library-loaded-p (cffi:list-foreign-libraries)))
((YAML #P"libyaml-0.so.2") (SQLITE #P"libsqlite3.so.0")
 (LIBYAML.LIB::LIBYAML #P"libyaml.so")
 (SQLITE-FFI::SQLITE3-LIB #P"libsqlite3.so.0") (LIBM #P"libm.so.6"))

* cffi:*foreign-library-directories*
NIL

* (let ((cffi:*foreign-library-directories* (list (merge-pathnames "lib/" *default-pathname-defaults*))))
    (mapcar #'namestring cffi:*foreign-library-directories*))
("/home/you/foreign/lib/")
```

The loaded libraries are the ones the bindings defined and loaded, `sqlite`'s and `cl-yaml`'s, each with the file the operating system found for it, by the short name the binding gave, along with any your own code defined and loaded in the same image, as the last exercises did for `libm`, SQLite and libyaml.  An application's start-up can print the same list into its log, which makes a report from a user's computer far easier to read.  The search list starts out empty, and binding it to a folder of the program's own, here `lib` beside it, makes CFFI look there for any library it can't find by name.

Test a program that depends on foreign libraries on a computer that has never had them installed, which is the only way to find out what it really needs; a fresh virtual machine, or a container, is the usual way to have one.

<ul class="pager">
  <li class="previous"><a href="/book/2-27-15-checking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-27-17-embedding/">Next &raquo;</a><li>
</ul>
