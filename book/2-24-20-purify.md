<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-24-00-compiler/">The Compiler</a></li>
  <li class="active">Purifying Lisp Images</li>
</ol>

## Extra Credit Exercise 2.24.20

# Purifying Lisp Images


Older Lisp systems, with collectors that weren't generational, had a problem with images: every collection had to look at everything in the heap, including the thousands of functions and symbols of the Lisp system itself, which never change and never become garbage.  So before saving an image, they *purified* it: they moved everything that existed at that moment out of the collected heap, into static or read-only spaces that the collector never examined again.  CMUCL, SBCL's ancestor, had a function, `purify`, that did it, and saving an image purified it by default.

A generational collector solves the same problem a different way: the objects of the Lisp system survive collection after collection, are promoted to the oldest generation, and are seldom looked at again, without being moved anywhere special.  SBCL's `save-lisp-and-die` still has a `:purify` argument, which now means something narrower, and its documentation says what.  The current meaning is about sharing and safety, not the collector: objects that can never change are mapped from the core file as read-only memory, so they can't be changed by accident, and the operating system can share their pages between processes started from the same core.

### In the REPL

```lisp
(defun documentation-of-option (function option)
  "Return the paragraph of FUNCTION's documentation that describes OPTION, a keyword."
  (let* ((text (documentation function 'function))
         (start (search (format nil "~S" option) text))
         (end (search (format nil "~%~%-") text :start2 start)))
    (string-trim '(#\Space #\Newline) (subseq text start end))))

(documentation-of-option 'sb-ext:save-lisp-and-die :purify)

(with-input-from-string (report (with-output-to-string (*standard-output*) (room nil)))
  (loop for line = (read-line report nil)
        while line
        when (search "Read-only" line)
          return line))
```

### What You Should See

```lisp
* (defun documentation-of-option (function option)
    "Return the paragraph of FUNCTION's documentation that describes OPTION, a keyword."
    (let* ((text (documentation function 'function))
           (start (search (format nil "~S" option) text))
           (end (search (format nil "~%~%-") text :start2 start)))
      (string-trim '(#\Space #\Newline) (subseq text start end))))
DOCUMENTATION-OF-OPTION

* (documentation-of-option 'sb-ext:save-lisp-and-die :purify)
":PURIFY

    If true (the default), then some objects in the restarted core
    will be memory-mapped as read-only. Among those objects are
    numeric vectors that were determined to be compile-time constants,
    and any immutable values according to the language specification
    such as symbol names."

* (with-input-from-string (report (with-output-to-string (*standard-output*) (room nil)))
    (loop for line = (read-line report nil)
          while line
          when (search "Read-only" line)
            return line))
"Read-only space usage is:   9,790,480 bytes."
```

The documentation says what `:purify` does in this version of SBCL, and it's not what the name meant in CMUCL: some objects, among them numeric vectors the compiler found to be constants and values the language says can't be changed, such as symbol names, are mapped read-only when the core is started again.  Documentation strings of an implementation's own extensions are the most reliable account of what they do in the version you have, since names like this one outlive their original meanings.

The read-only space `room` reports is where those objects are, in the image you're running: several megabytes of SBCL's own core, mapped read-only, which the collector never has to copy and the program can't change.

<ul class="pager">
  <li class="previous"><a href="/book/2-24-19-image/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-25-00-2d-game/">Next &raquo;</a><li>
</ul>
