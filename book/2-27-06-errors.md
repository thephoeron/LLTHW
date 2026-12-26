<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-27-00-foreign-libs/">Foreign Libraries in Lisp</a></li>
  <li class="active">Errors from C</li>
</ol>

## Exercise 2.27.6

# Errors from C


C has no conditions.  A C function that fails usually says so in its return value, a negative number, zero or a null pointer, depending on the function, and leaves the reason in `errno`, a variable the C library keeps for each thread, holding a number that `strerror` turns into a message.  So every call to a C function that can fail has to check its return value, read `errno` immediately, before anything else can change it, and decide what to do, and the natural thing to do in Lisp is to signal a condition.

The C library's `open` opens a file, and returns a *file descriptor*, a small non-negative integer, or -1 on failure.  CFFI has no portable way to read `errno`, since how it's stored is up to each C library; SBCL's `sb-alien:get-errno` reads it right after a foreign call, and `sb-int:strerror` turns it into the message, and other implementations have their own, or the `osicat` library offers one portably.  `c-error` is a condition carrying the function's name and the error number, and `check-result` signals it when a result says the call failed.

### In the REPL

```lisp
(ql:quickload "cffi" :silent t)

(define-condition c-error (error)
  ((function-name :initarg :function :reader c-error-function
             :documentation "The name of the C function that failed.")
   (errno :initarg :errno :reader c-error-errno
          :documentation "The value of errno after the call."))
  (:report (lambda (condition stream)
             (format stream "~A failed: ~A (errno ~D)" (c-error-function condition)
                     (sb-int:strerror (c-error-errno condition)) (c-error-errno condition)))))

(defun check-result (function result &key (failed-p #'minusp))
  "Return RESULT, from the C function named FUNCTION, unless FAILED-P is true of it, and then signal
a C-ERROR with the current errno."
  (if (funcall failed-p result)
      (error 'c-error :function function :errno (sb-alien:get-errno))
      result))

(defun c-open (path)
  "Open the file at PATH for reading with C's open, and return its file descriptor."
  (check-result "open" (cffi:foreign-funcall "open" :string path :int 0 :int)))

(defun c-close (descriptor)
  "Close DESCRIPTOR with C's close."
  (check-result "close" (cffi:foreign-funcall "close" :int descriptor :int)))

(let ((descriptor (c-open "/etc/hostname")))
  (list (>= descriptor 0) (c-close descriptor)))

(handler-case (c-open "/no/such/file")
  (c-error (condition) (princ-to-string condition)))

(handler-case (c-close 9999)
  (c-error (condition) (list (c-error-function condition) (c-error-errno condition))))
```

### What You Should See

```lisp
* (ql:quickload "cffi" :silent t)
("cffi")

* (define-condition c-error (error)
    ((function-name :initarg :function :reader c-error-function
               :documentation "The name of the C function that failed.")
     (errno :initarg :errno :reader c-error-errno
            :documentation "The value of errno after the call."))
    (:report (lambda (condition stream)
               (format stream "~A failed: ~A (errno ~D)" (c-error-function condition)
                       (sb-int:strerror (c-error-errno condition)) (c-error-errno condition)))))
C-ERROR

* (defun check-result (function result &key (failed-p #'minusp))
    "Return RESULT, from the C function named FUNCTION, unless FAILED-P is true of it, and then signal
a C-ERROR with the current errno."
    (if (funcall failed-p result)
        (error 'c-error :function function :errno (sb-alien:get-errno))
        result))
CHECK-RESULT

* (defun c-open (path)
    "Open the file at PATH for reading with C's open, and return its file descriptor."
    (check-result "open" (cffi:foreign-funcall "open" :string path :int 0 :int)))
C-OPEN

* (defun c-close (descriptor)
    "Close DESCRIPTOR with C's close."
    (check-result "close" (cffi:foreign-funcall "close" :int descriptor :int)))
C-CLOSE

* (let ((descriptor (c-open "/etc/hostname")))
    (list (>= descriptor 0) (c-close descriptor)))
(T 0)

* (handler-case (c-open "/no/such/file")
    (c-error (condition) (princ-to-string condition)))
"open failed: No such file or directory (errno 2)"

* (handler-case (c-close 9999)
    (c-error (condition) (list (c-error-function condition) (c-error-errno condition))))
("close" 9)
```

Opening an existing file gave a non-negative descriptor, and closing it returned 0, which `check-result` let through.  Opening a file that doesn't exist returned -1, and `errno` said why, in the C library's own words, which `c-error` reports with the function's name.  Closing a descriptor that isn't open failed too, with a different `errno`, the one for a bad file descriptor.

`/etc/hostname` exists on most Linux systems and not on others; on macOS or Windows, try a file you know exists.  The rest of the exercise is SBCL's way of reading `errno`, which is the one part of this that isn't portable, and a binding that wants to be uses a library that hides the difference.

<ul class="pager">
  <li class="previous"><a href="/book/2-27-05-callbacks/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-27-07-sqlite-open/">Next &raquo;</a><li>
</ul>
