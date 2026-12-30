<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-cooperative/">Cooperative Programming</a></li>
  <li class="active">Mutually Recursive Coroutines</li>
</ol>

## Exercise 2.10.20

# Mutually Recursive Coroutines

Conway's paper has an example that is still one of the clearest there is, a program that reads text and replaces every pair of asterisks with a single character, an up-arrow.  Tony Hoare made it a little harder in 1978, in the same paper as the channels of Exercise 2.9.13, by having it pack the result into lines of a fixed width as well.  Here, the reader has to look ahead by a character to know if an asterisk is the first of a pair.  The writer has to keep track of how full its line is.  If the reader is in charge, the writer is a function that's called with one character at a time, and has to remember its line in between, and if the writer is in charge, it's the reader that has to remember that it's in the middle of a pair.

As coroutines, both of them are in charge.  Each is written as though the other were a function that it calls, and calls it from as many places as it needs to.

### In the REPL

```lisp
(load "coroutines.lisp")

(defun squash (text width)
  "Return the lines, of WIDTH characters, of TEXT with ^ in place of every **."
  (let ((characters (coerce text 'list)) (reader nil) (writer nil))
    (setf reader
          (coroutine ()
            (loop
              (when (null characters) (return))
              (cond ((and (eql (first characters) #\*) (eql (second characters) #\*))
                     (yield (transfer writer #\^))
                     (setq characters (cddr characters)))
                    (t (yield (transfer writer (first characters)))
                       (setq characters (rest characters)))))
            (yield (transfer writer nil)))
          writer
          (coroutine (character)
            (let ((lines '()) (line '()))
              (loop
                (when (null character)
                  (return (reverse (if line (cons (coerce (reverse line) 'string) lines) lines))))
                (setq line (cons character line))
                (when (= (length line) width)
                  (setq lines (cons (coerce (reverse line) 'string) lines))
                  (setq line '()))
                (setq character (yield (transfer reader)))))))
    (dispatch reader)))

(squash "x**2 + 2*x*y + y**2" 6)

(squash "***" 6)

(defun ring (names turns)
  "Return who has the drive after TURNS transfers around a ring of NAMES."
  (let ((ring '()) (turn 0))
    (setf ring (loop for name in names
                     for place from 0
                     collect (let ((name name) (place place))
                               (coroutine ()
                                 (loop
                                   (when (= turn turns) (return name))
                                   (setq turn (1+ turn))
                                   (yield (transfer (nth (mod (1+ place) (length ring)) ring))))))))
    (dispatch (first ring))))

(ring '(:solomon :hideo :london) 4)

(proclaim '(optimize (debug 3)))

(load "coroutines.lisp")

(ring '(:solomon :hideo :london) 1000000)
```

### What You Should See

```lisp
* (load "coroutines.lisp")
T

* (defun squash (text width)
    "Return the lines, of WIDTH characters, of TEXT with ^ in place of every **."
    (let ((characters (coerce text 'list)) (reader nil) (writer nil))
      (setf reader
            (coroutine ()
              (loop
                (when (null characters) (return))
                (cond ((and (eql (first characters) #\*) (eql (second characters) #\*))
                       (yield (transfer writer #\^))
                       (setq characters (cddr characters)))
                      (t (yield (transfer writer (first characters)))
                         (setq characters (rest characters)))))
              (yield (transfer writer nil)))
            writer
            (coroutine (character)
              (let ((lines '()) (line '()))
                (loop
                  (when (null character)
                    (return (reverse (if line (cons (coerce (reverse line) 'string) lines) lines))))
                  (setq line (cons character line))
                  (when (= (length line) width)
                    (setq lines (cons (coerce (reverse line) 'string) lines))
                    (setq line '()))
                  (setq character (yield (transfer reader)))))))
      (dispatch reader)))
SQUASH

* (squash "x**2 + 2*x*y + y**2" 6)
("x^2 + " "2*x*y " "+ y^2")

* (squash "***" 6)
("^*")

* (defun ring (names turns)
    "Return who has the drive after TURNS transfers around a ring of NAMES."
    (let ((ring '()) (turn 0))
      (setf ring (loop for name in names
                       for place from 0
                       collect (let ((name name) (place place))
                                 (coroutine ()
                                   (loop
                                     (when (= turn turns) (return name))
                                     (setq turn (1+ turn))
                                     (yield (transfer (nth (mod (1+ place) (length ring)) ring))))))))
      (dispatch (first ring))))
RING

* (ring '(:solomon :hideo :london) 4)
:HIDEO

* (proclaim '(optimize (debug 3)))

* (load "coroutines.lisp")
T

* (ring '(:solomon :hideo :london) 1000000)
:HIDEO
```

Neither the reader nor the writer returns to the other.  The reader transfers from three different places, and goes on from whichever it was, and the writer has its loop, its line, and its lines, all in local variables.  When there are three asterisks in a row, the first two make a pair, and the third is left alone.

They refer to each other, so neither can be made first with the other already there.  `squash` binds both names before it makes either coroutine, and the closures look up the value only when they run, by which time both are set.  It's the same reason that mutually recursive functions need `labels` and not `flet`.

The ring has three coroutines that go around a million times without stopping.  Mutually recursive functions that did the same would depend on tail calls, and with `(debug 3)`, they would be out of stack long before the end.  Here, every transfer has returned to the dispatcher before the next one begins, so the millionth uses no more of the stack than the first.  The cat can keep spinning.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-19-symmetric/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-21-costs/">Next &raquo;</a><li>
</ul>
