<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-27-00-foreign-libs/">Foreign Libraries in Lisp</a></li>
  <li class="active">Bindings Elsewhere</li>
</ol>

## Extra Credit Exercise 2.27.18

# Bindings Elsewhere


Quicklisp has bindings to hundreds of foreign libraries, and they reach their foreign code in several different ways.  Most use CFFI, written by hand, like `sqlite`'s, or generated from the C headers, like `cl-sdl2`'s, which uses `cl-autowrap` to write its binding from SDL's headers.  Some use CFFI's *groveller*, which compiles a small C program at build time to find out the sizes and constants of the system they're built on, as GSLL, the GNU Scientific Library binding, does; GSLL was last released in 2018, and it fails to load against the GSL 2.7 on the computer these transcripts were made on, which is the risk of a binding whose library moves on without it.  Others don't use an FFI at all: `cl-collider` controls the SuperCollider sound server by sending it messages over the network, in the OSC protocol, `py4cl2` talks to Python through a pipe, and Postmodern speaks PostgreSQL's protocol itself.

Each way trades one thing for another, and the table below is a Lisp list, so it can be searched.

### In the REPL

```lisp
(defparameter *bindings*
  '((sqlite "SQLite" :cffi "written by hand")
    (cl-sdl2 "SDL2" :cffi "generated from the headers with cl-autowrap")
    (gsll "the GNU Scientific Library" :cffi "with the groveller; last released in 2018")
    (cl+ssl "OpenSSL" :cffi "written by hand, loading whichever OpenSSL it finds")
    (cl-collider "SuperCollider" :network "OSC messages to the sound server")
    (py4cl2 "Python" :process "text through a pipe to a Python process")
    (burgled-batteries "Python" :embedded "libpython in the Lisp process; last released in 2016")
    (postmodern "PostgreSQL" :network "PostgreSQL's own protocol, written in Lisp"))
  "Bindings to foreign code in Quicklisp: what each reaches, how, and a note.")

(defun bindings-by (way)
  "Return the names of the bindings in *BINDINGS* that reach their foreign code in WAY."
  (mapcar #'first (remove way *bindings* :key #'third :test-not #'eq)))

(bindings-by :cffi)

(bindings-by :network)

(mapcar #'second (remove-duplicates *bindings* :key #'second :test #'string=))
```

### What You Should See

```lisp
* (defparameter *bindings*
    '((sqlite "SQLite" :cffi "written by hand")
      (cl-sdl2 "SDL2" :cffi "generated from the headers with cl-autowrap")
      (gsll "the GNU Scientific Library" :cffi "with the groveller; last released in 2018")
      (cl+ssl "OpenSSL" :cffi "written by hand, loading whichever OpenSSL it finds")
      (cl-collider "SuperCollider" :network "OSC messages to the sound server")
      (py4cl2 "Python" :process "text through a pipe to a Python process")
      (burgled-batteries "Python" :embedded "libpython in the Lisp process; last released in 2016")
      (postmodern "PostgreSQL" :network "PostgreSQL's own protocol, written in Lisp"))
    "Bindings to foreign code in Quicklisp: what each reaches, how, and a note.")
*BINDINGS*

* (defun bindings-by (way)
    "Return the names of the bindings in *BINDINGS* that reach their foreign code in WAY."
    (mapcar #'first (remove way *bindings* :key #'third :test-not #'eq)))
BINDINGS-BY

* (bindings-by :cffi)
(SQLITE CL-SDL2 GSLL CL+SSL)

* (bindings-by :network)
(CL-COLLIDER POSTMODERN)

* (mapcar #'second (remove-duplicates *bindings* :key #'second :test #'string=))
("SQLite" "SDL2" "the GNU Scientific Library" "OpenSSL" "SuperCollider"
 "Python" "PostgreSQL")
```

Four of the bindings use CFFI, two the network, and one each a process and an embedding, and between them they reach seven different pieces of foreign code, Python twice.  None of these ways is the right one for everything: CFFI is fastest and closest to the library, and shares its crashes; the network and a process keep the foreign code at arm's length, and pay for it on every call.

Choosing a binding is choosing which of those costs your program can afford, and whether the binding is maintained, which is worth checking in its repository before your program depends on it.

<ul class="pager">
  <li class="previous"><a href="/book/2-27-17-embedding/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-28-00-ffi/">Next &raquo;</a><li>
</ul>
