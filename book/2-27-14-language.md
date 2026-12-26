<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-27-00-foreign-libs/">Foreign Libraries in Lisp</a></li>
  <li class="active">Bonafides: A Language for Foreign Dependencies</li>
</ol>

## Exercise 2.27.14

# Bonafides: A Language for Foreign Dependencies


An application that uses foreign libraries depends on files it doesn't ship and can't install itself, with different names on every platform.  If one is missing, a user finds out when the program first calls into it, which may be long after it started, with an error from deep inside a binding.  Bonafides, the chapter's language, is `foreign-requirements`, a form that declares every foreign library an application needs, in one place: a name for each, its file on each platform, and a C function that returns its version, as a string.

The form expands into a `cffi:define-foreign-library` for each library, and records the requirements, so that `check-foreign-requirements`, called when the program starts, can load each one and ask its version, and report every library, found or missing, before the program does anything else.  A version function that the library doesn't have is reported too, rather than called: calling a null pointer would crash the image.  Missing libraries are reported together, with what was tried, so a user fixes them all at once.

Create `requirements.lisp`:

```lisp
;;;; requirements.lisp --- Bonafides: FOREIGN-REQUIREMENTS, a declaration of an application's foreign libraries

(defvar *foreign-requirements* '()
  "The foreign libraries the application needs: a list of each one's name and its version function.")

(defmacro foreign-requirements (&body libraries)
  "Declare LIBRARIES, each (name &key unix darwin windows version), the foreign libraries this
application needs, with their files on each platform and a C function returning their version."
  `(progn
     ,@(loop for (name . options) in libraries
             collect `(cffi:define-foreign-library ,name
                        ,@(loop for platform in '(:darwin :unix :windows)
                                for file = (getf options platform)
                                when file collect (list platform file))))
     (setf *foreign-requirements*
           ',(loop for (name . options) in libraries
                   collect (list name (getf options :version))))))

(defun check-foreign-requirements ()
  "Load every library in *FOREIGN-REQUIREMENTS*, and return a list of each one's name and its
version, or :MISSING and the reason."
  (loop for (name version-function) in *foreign-requirements*
        collect (handler-case (progn (cffi:load-foreign-library name)
                                     (let ((pointer (cffi:foreign-symbol-pointer version-function :library name)))
                                       (if pointer
                                           (list name (cffi:foreign-funcall-pointer pointer () :string))
                                           (list name :no-such-function version-function))))
                  (cffi:load-foreign-library-error (condition)
                    (list name :missing (princ-to-string condition))))))
```

### In the REPL

```lisp
(ql:quickload "cffi" :silent t)

(load "requirements.lisp")

(macroexpand-1 '(foreign-requirements
                 (sqlite :unix "libsqlite3.so.0" :darwin "libsqlite3.dylib" :windows "sqlite3.dll"
                         :version "sqlite3_libversion")))

(foreign-requirements
  (sqlite :unix "libsqlite3.so.0" :darwin "libsqlite3.dylib" :windows "sqlite3.dll"
          :version "sqlite3_libversion")
  (yaml :unix "libyaml-0.so.2" :darwin "libyaml.dylib" :windows "yaml.dll"
        :version "yaml_get_version_string")
  (zebra :unix "libzebra.so.9" :darwin "libzebra.dylib" :windows "zebra.dll"
         :version "zebra_version"))

*foreign-requirements*

(mapcar (lambda (report) (subseq report 0 2)) (check-foreign-requirements))
```

### What You Should See

```lisp
* (ql:quickload "cffi" :silent t)
("cffi")

* (load "requirements.lisp")
T

* (macroexpand-1 '(foreign-requirements
                   (sqlite :unix "libsqlite3.so.0" :darwin "libsqlite3.dylib" :windows "sqlite3.dll"
                           :version "sqlite3_libversion")))
(PROGN
 (CFFI:DEFINE-FOREIGN-LIBRARY SQLITE
   (:DARWIN "libsqlite3.dylib")
   (:UNIX "libsqlite3.so.0")
   (:WINDOWS "sqlite3.dll"))
 (SETF *FOREIGN-REQUIREMENTS* '((SQLITE "sqlite3_libversion"))))
T

* (foreign-requirements
    (sqlite :unix "libsqlite3.so.0" :darwin "libsqlite3.dylib" :windows "sqlite3.dll"
            :version "sqlite3_libversion")
    (yaml :unix "libyaml-0.so.2" :darwin "libyaml.dylib" :windows "yaml.dll"
          :version "yaml_get_version_string")
    (zebra :unix "libzebra.so.9" :darwin "libzebra.dylib" :windows "zebra.dll"
           :version "zebra_version"))
((SQLITE "sqlite3_libversion") (YAML "yaml_get_version_string")
 (ZEBRA "zebra_version"))

* *foreign-requirements*
((SQLITE "sqlite3_libversion") (YAML "yaml_get_version_string")
 (ZEBRA "zebra_version"))

* (mapcar (lambda (report) (subseq report 0 2)) (check-foreign-requirements))
((SQLITE "3.45.1") (YAML "0.2.5") (ZEBRA :MISSING))
```

The expansion defines each library for CFFI, one clause per platform, and records the requirement; three libraries declared gave three requirements.  Checking loaded SQLite and libyaml and asked each its version, through the version function named in the declaration, and reported the zebra library missing, with CFFI's reason as the third element, left out here.

A program would call `check-foreign-requirements` first thing, and stop with a message listing everything missing, before a user had done any work that a missing library could lose.  What the declaration can't catch at run time, a misspelt platform or option, it should catch earlier, which is the next exercise.

<ul class="pager">
  <li class="previous"><a href="/book/2-27-13-python-libraries/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-27-15-checking/">Next &raquo;</a><li>
</ul>
