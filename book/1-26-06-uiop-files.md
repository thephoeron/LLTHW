<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-26-00-essential-libraries/">Essential Lisp Libraries</a></li>
  <li class="active">UIOP: Files and Folders</li>
</ol>

## Exercise 1.26.6

# UIOP: Files and Folders

The Standard gives you functions to open, rename, and delete files, and to list the files that match a pattern, but it has nothing for copying a file, or for telling a file apart from a folder.  *UIOP*, the portability library that comes with ASDF, supplies most of what is missing, and smooths over the differences between implementations along the way.  You added it as a dependency in Exercise 1.12.13, and since it's a part of ASDF, it's available whenever ASDF is loaded.

You may also come across an older library called `cl-fad`, which covers some of the same ground.

To follow along, create a folder named `essentials` for this chapter, and start Lisp from there.

### In the REPL

```lisp
(ensure-directories-exist "office/envelopes/")

(with-open-file (out "office/envelopes/baird.txt" :direction :output
                                                  :if-exists :supersede)
  (format out "Name: Baird~%Year: 1939~%"))

(uiop:copy-file "office/envelopes/baird.txt" "office/copy.txt")

(uiop:file-exists-p "office/copy.txt")

(uiop:file-exists-p "office/envelopes/")

(uiop:directory-exists-p "office/envelopes/")

(uiop:read-file-lines "office/copy.txt")

(mapcar #'file-namestring (uiop:directory-files "office/"))

(length (uiop:subdirectories "office/"))

(uiop:collect-sub*directories "office/" t t
                              (lambda (folder)
                                (format t "~D file~:P in ~A~%"
                                        (length (uiop:directory-files folder))
                                        (first (last (pathname-directory
                                                      folder))))))

(uiop:with-temporary-file (:pathname file :stream out :direction :output)
  (write-string "Burn after reading." out)
  :close-stream
  (uiop:read-file-string file))

(uiop:delete-directory-tree (uiop:ensure-directory-pathname "office/"))
```

### What You Should See

```lisp
* (ensure-directories-exist "office/envelopes/")
"office/envelopes/"
T

* (with-open-file (out "office/envelopes/baird.txt" :direction :output
                                                    :if-exists :supersede)
    (format out "Name: Baird~%Year: 1939~%"))
NIL

* (uiop:copy-file "office/envelopes/baird.txt" "office/copy.txt")
NIL

* (uiop:file-exists-p "office/copy.txt")
#P"/home/you/essentials/office/copy.txt"

* (uiop:file-exists-p "office/envelopes/")
NIL

* (uiop:directory-exists-p "office/envelopes/")
#P"/home/you/essentials/office/envelopes/"

* (uiop:read-file-lines "office/copy.txt")
("Name: Baird" "Year: 1939")

* (mapcar #'file-namestring (uiop:directory-files "office/"))
("copy.txt")

* (length (uiop:subdirectories "office/"))
1

* (uiop:collect-sub*directories "office/" t t
                                (lambda (folder)
                                  (format t "~D file~:P in ~A~%"
                                          (length (uiop:directory-files folder))
                                          (first (last (pathname-directory
                                                        folder))))))
1 file in office
1 file in envelopes
NIL

* (uiop:with-temporary-file (:pathname file :stream out :direction :output)
    (write-string "Burn after reading." out)
    :close-stream
    (uiop:read-file-string file))
"Burn after reading."

* (uiop:delete-directory-tree (uiop:ensure-directory-pathname "office/"))
;; Error (ERROR): UIOP/FILESYSTEM:DELETE-DIRECTORY-TREE was asked to delete #P"office/" but was not provided a validation predicate
```

As you saw in Exercise 1.2.14, the name of a folder ends with a slash.  UIOP has a separate function for each case: `file-exists-p` returns the full pathname of a file, or `NIL` if all it finds is a folder, and `directory-exists-p` does the opposite.  With `probe-file`, the closest equivalent in the Standard, what you get back for a folder depends on your implementation.

`collect-sub*directories` allows you to walk through a folder and everything inside it, no matter how deeply nested.  It takes three functions, which decide whether to process a folder, whether to look inside it, and what to do with it, and you can also pass `t` for either of the first two in order to include every folder, as in this example.

With `with-temporary-file`, you get a file with a name that isn't already in use, which is deleted again at the end of the body, even if there is an error.  The forms after `:close-stream` are evaluated once the stream has been closed, so the text has already been written to the file by the time you read it back.

The error in the last example is a safety measure.  Since `delete-directory-tree` permanently deletes a folder and everything in it, it refuses to do anything until you also pass it a `:validate` function that accepts the pathname.  Once you have finished exploring, you can clean up after this exercise by evaluating the same form again with `:validate t`.

<ul class="pager">
  <li class="previous"><a href="/book/1-26-05-alexandria-macros/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-26-07-uiop-programs/">Next &raquo;</a><li>
</ul>
