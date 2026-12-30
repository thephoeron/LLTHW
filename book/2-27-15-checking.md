<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-27-00-foreign-libs/">Foreign Libraries in Lisp</a></li>
  <li class="active">Checking at Macroexpansion Time</li>
</ol>

## Exercise 2.27.15

# Checking at Macroexpansion Time


`foreign-requirements` is a declaration, and a declaration is only useful if it's right.  Most of what can be wrong with one is visible in the form itself: a library without a name, a platform other than the three families that Bonafides uses, such as `:linux`, a file name that isn't a string, a library with no files at all, a missing version function, and the same library declared twice.  `check-requirements` checks each, at macroexpansion time, and signals a `requirements-error` naming the library at fault, so a mistake in the declaration stops the build, where a programmer sees it, instead of reaching a user as a library that seems to be missing.

Add to the end of `requirements.lisp`:

```lisp
(define-condition requirements-error (error)
  ((form :initarg :form :reader requirements-error-form
         :documentation "The part of the declaration that's wrong.")
   (problem :initarg :problem :reader requirements-error-problem
            :documentation "What's wrong with it."))
  (:report (lambda (condition stream)
             (format stream "~A: ~S" (requirements-error-problem condition) (requirements-error-form condition)))))

(defun check-requirements (libraries)
  "Check LIBRARIES, the body of a FOREIGN-REQUIREMENTS form, signalling a REQUIREMENTS-ERROR for the
first problem found."
  (flet ((complain (form problem) (error 'requirements-error :form form :problem problem)))
    (when (null libraries)
      (complain libraries "Declare at least one library"))
    (dolist (library libraries)
      (unless (and (consp library) (symbolp (first library)) (first library) (evenp (length (rest library))))
        (complain library "A library is a name and a list of options and values"))
      (loop for (option value) on (rest library) by #'cddr
            do (unless (member option '(:unix :darwin :windows :version))
                 (complain library (format nil "~S isn't :UNIX, :DARWIN, :WINDOWS or :VERSION" option)))
               (unless (stringp value)
                 (complain library (format nil "The value of ~S must be a string" option))))
      (unless (some (lambda (platform) (getf (rest library) platform)) '(:unix :darwin :windows))
        (complain library "Give the library's file for at least one platform"))
      (unless (getf (rest library) :version)
        (complain library "Name the C function that returns the library's version")))
    (let ((names (mapcar #'first libraries)))
      (unless (= (length names) (length (remove-duplicates names)))
        (complain names "A library is declared twice")))))
```

Replace `foreign-requirements` in `requirements.lisp` with:

```lisp
(defmacro foreign-requirements (&body libraries)
  "Declare LIBRARIES, each (name &key unix darwin windows version), the foreign libraries this
application needs, with their files on each platform and a C function returning their version.
The declaration is checked at macroexpansion time, signalling a REQUIREMENTS-ERROR if it's malformed."
  (check-requirements libraries)
  `(progn
     ,@(loop for (name . options) in libraries
             collect `(cffi:define-foreign-library ,name
                        ,@(loop for platform in '(:darwin :unix :windows)
                                for file = (getf options platform)
                                when file collect (list platform file))))
     (setf *foreign-requirements*
           ',(loop for (name . options) in libraries
                   collect (list name (getf options :version))))))
```

### In the REPL

```lisp
(ql:quickload "cffi" :silent t)

(load "requirements.lisp")

(macroexpand-1 '(foreign-requirements))

(macroexpand-1 '(foreign-requirements (sqlite :linux "libsqlite3.so.0" :version "sqlite3_libversion")))

(macroexpand-1 '(foreign-requirements (sqlite :unix libsqlite3 :version "sqlite3_libversion")))

(macroexpand-1 '(foreign-requirements (sqlite :version "sqlite3_libversion")))

(macroexpand-1 '(foreign-requirements (sqlite :unix "libsqlite3.so.0")))

(macroexpand-1 '(foreign-requirements (sqlite :unix "libsqlite3.so.0" :version)))

(macroexpand-1 '(foreign-requirements (sqlite :unix "libsqlite3.so.0" :version "v")
                                      (sqlite :unix "libsqlite3.so" :version "v")))

(handler-case (macroexpand-1 '(foreign-requirements ("sqlite" :unix "x" :version "v")))
  (requirements-error (condition) (list :form (requirements-error-form condition))))
```

### What You Should See

```lisp
* (ql:quickload "cffi" :silent t)
("cffi")

* (load "requirements.lisp")
T

* (macroexpand-1 '(foreign-requirements))
;; Error (ERROR): Declare at least one library: NIL

* (macroexpand-1 '(foreign-requirements (sqlite :linux "libsqlite3.so.0" :version "sqlite3_libversion")))
;; Error (ERROR): :LINUX isn't :UNIX, :DARWIN, :WINDOWS or :VERSION: (SQLITE :LINUX "libsqlite3.so.0" :VERSION "sqlite3_libversion")

* (macroexpand-1 '(foreign-requirements (sqlite :unix libsqlite3 :version "sqlite3_libversion")))
;; Error (ERROR): The value of :UNIX must be a string: (SQLITE :UNIX LIBSQLITE3 :VERSION "sqlite3_libversion")

* (macroexpand-1 '(foreign-requirements (sqlite :version "sqlite3_libversion")))
;; Error (ERROR): Give the library's file for at least one platform: (SQLITE :VERSION "sqlite3_libversion")

* (macroexpand-1 '(foreign-requirements (sqlite :unix "libsqlite3.so.0")))
;; Error (ERROR): Name the C function that returns the library's version: (SQLITE :UNIX "libsqlite3.so.0")

* (macroexpand-1 '(foreign-requirements (sqlite :unix "libsqlite3.so.0" :version)))
;; Error (ERROR): A library is a name and a list of options and values: (SQLITE :UNIX "libsqlite3.so.0" :VERSION)

* (macroexpand-1 '(foreign-requirements (sqlite :unix "libsqlite3.so.0" :version "v")
                                        (sqlite :unix "libsqlite3.so" :version "v")))
;; Error (ERROR): A library is declared twice: (SQLITE SQLITE)

* (handler-case (macroexpand-1 '(foreign-requirements ("sqlite" :unix "x" :version "v")))
    (requirements-error (condition) (list :form (requirements-error-form condition))))
(:FORM ("sqlite" :UNIX "x" :VERSION "v"))
```

Every mistake was refused before any library was defined or loaded: an empty declaration, a platform CFFI doesn't know, a file name given as a symbol, a library with no files, one with no version function, an option with no value, a library declared twice, and a library named by a string instead of a symbol.

`:linux` is the refusal most worth explaining, since it's the natural thing to write, and CFFI would accept it: CFFI's platform clauses are feature expressions, tested against `*features*`, and `:linux` is a feature on Linux.  But a declaration with `:linux` says nothing about the BSDs, and this language asks for the three families every declaration should cover, `:unix`, `:darwin` and `:windows`; `:unix` covers Linux, the BSDs and macOS too, unless `:darwin` comes first, which is why the expansion puts `:darwin` before `:unix`.

<ul class="pager">
  <li class="previous"><a href="/book/2-27-14-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-27-16-shipping/">Next &raquo;</a><li>
</ul>
