<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-30-00-review/">Term Project: Part Two in Review</a></li>
  <li class="active">Making Peace with the HyperSpec</li>
</ol>

## Exercise 2.30.21

# Making Peace with the HyperSpec


There's one last challenge before you move on to the industry-themed practical challenges of Part Three, and that's to make your peace with the Common Lisp HyperSpec, and even learn to love it.  The HyperSpec is the de facto specification of the Common Lisp language, freely available to the public, LispWorks' hypertext edition of the ANSI standard, ANSI X3.226-1994, made with ANSI's permission.  If you'd prefer to use the official ANSI standard as your reference over the HyperSpec, I don't think anyone in the Lisp community would fault you.

Lisp as a language gets a lot of flak from outsiders and newcomers, simply because the HyperSpec looks like it hasn't been updated since the 1990s---and it hasn't needed to be, since the standard it describes hasn't changed.  Given that the HyperSpec is best viewed beside your code, in your editor or a browser next to it, so you can get right at the text of each definition, it doesn't much matter what it looks like.  What matters is that, aside from the ANSI standard itself, it is the most complete reference manual to the language available.  And it's free.

What the HyperSpec is not, however, is a tutorial---*this* book has been your tutorial.  The last tutorial you need is how to use the HyperSpec, and the best way to start is with the parts of it you already use.  This exercise reads the watch bill's source, form by form, as Lisp reads it, and counts every symbol from the `COMMON-LISP` package it finds, sorting them by what the HyperSpec calls each: a special operator, a macro, a function, a variable, or a type or other symbol.  Each of those is an entry in the HyperSpec's Symbol Index, at `https://www.lispworks.com/documentation/HyperSpec/Front/X_AllSym.htm`.

### In the REPL

```lisp
(ql:quickload "watch-bill" :silent t)

(defun project-files (system)
  "Return the source files of SYSTEM's components, in order."
  (mapcar #'asdf:component-pathname
          (remove-if-not (lambda (component) (typep component 'asdf:cl-source-file))
                         (asdf:component-children (asdf:find-system system)))))

(defun common-lisp-symbols (files)
  "Return an alist of each symbol of the COMMON-LISP package used in FILES and the number of times it appears, most used first."
  (let ((counts (make-hash-table))
        (*package* (find-package :watch-bill)))
    (labels ((walk (form)
               (cond ((and (symbolp form) (eq (symbol-package form) (find-package :common-lisp)))
                      (incf (gethash form counts 0)))
                     ((consp form)
                      (loop for tail = form then (cdr tail)
                            while (consp tail)
                            do (walk (car tail))
                            finally (when tail (walk tail)))))))
      (dolist (file files)
        (with-open-file (in file)
          (loop for form = (read in nil in)
                until (eq form in)
                do (walk form)))))
      (sort (loop for symbol being the hash-keys of counts using (hash-value count)
                  collect (cons symbol count))
            #'> :key #'cdr)))

(defun kind-of-symbol (symbol)
  "Return what the HyperSpec calls SYMBOL, most specifically."
  (cond ((special-operator-p symbol) :special-operator)
        ((macro-function symbol) :macro)
        ((fboundp symbol) :function)
        ((boundp symbol) :variable)
        (t :type-or-other)))

(defparameter *used* (common-lisp-symbols (project-files "watch-bill")))

(length *used*)

(subseq *used* 0 12)

(loop for kind in '(:special-operator :macro :function :variable :type-or-other)
      collect (list kind (count kind *used* :key (lambda (entry) (kind-of-symbol (car entry))))))

(length (let ((symbols '())) (do-external-symbols (symbol :common-lisp symbols) (push symbol symbols))))
```

### What You Should See

```lisp
* (ql:quickload "watch-bill" :silent t)
("watch-bill")

* (defun project-files (system)
    "Return the source files of SYSTEM's components, in order."
    (mapcar #'asdf:component-pathname
            (remove-if-not (lambda (component) (typep component 'asdf:cl-source-file))
                           (asdf:component-children (asdf:find-system system)))))
PROJECT-FILES

* (defun common-lisp-symbols (files)
    "Return an alist of each symbol of the COMMON-LISP package used in FILES and the number of times it appears, most used first."
    (let ((counts (make-hash-table))
          (*package* (find-package :watch-bill)))
      (labels ((walk (form)
                 (cond ((and (symbolp form) (eq (symbol-package form) (find-package :common-lisp)))
                        (incf (gethash form counts 0)))
                       ((consp form)
                        (loop for tail = form then (cdr tail)
                              while (consp tail)
                              do (walk (car tail))
                              finally (when tail (walk tail)))))))
        (dolist (file files)
          (with-open-file (in file)
            (loop for form = (read in nil in)
                  until (eq form in)
                  do (walk form)))))
        (sort (loop for symbol being the hash-keys of counts using (hash-value count)
                    collect (cons symbol count))
              #'> :key #'cdr)))
COMMON-LISP-SYMBOLS

* (defun kind-of-symbol (symbol)
    "Return what the HyperSpec calls SYMBOL, most specifically."
    (cond ((special-operator-p symbol) :special-operator)
          ((macro-function symbol) :macro)
          ((fboundp symbol) :function)
          ((boundp symbol) :variable)
          (t :type-or-other)))
KIND-OF-SYMBOL

* (defparameter *used* (common-lisp-symbols (project-files "watch-bill")))
*USED*

* (length *used*)
147

* (subseq *used* 0 12)
((QUOTE . 82) (DEFUN . 75) (NIL . 64) (LET . 49) (LOOP . 46) (FUNCTION . 43)
 (MEMBER . 42) (SETF . 33) (FIRST . 32) (LAMBDA . 30) (VALUES . 24) (* . 20))

* (loop for kind in '(:special-operator :macro :function :variable :type-or-other)
        collect (list kind (count kind *used* :key (lambda (entry) (kind-of-symbol (car entry))))))
((:SPECIAL-OPERATOR 11) (:MACRO 35) (:FUNCTION 85) (:VARIABLE 3)
 (:TYPE-OR-OTHER 13))

* (length (let ((symbols '())) (do-external-symbols (symbol :common-lisp symbols) (push symbol symbols))))
978
```

The watch bill, a dozen of Part Two's paradigms in a few hundred lines of your own code and three files adopted from earlier chapters, uses 147 of Common Lisp's 978 symbols.  Its most used is `quote`, which the reader writes for every `'` in the source, then `defun`, `nil`, `let` and `loop`, and `function`, which the reader writes for every `#'`; then `member`, which the source uses both as a function and in every `member` type, `setf`, `first`, `lambda`, `values` and `*`.  85 of the 147 are functions and 35 are macros; 11 are special operators, the few forms, like `let`, `if` and `function`, that the language is built from, which Chapter 2.24's compiler treats as primitives; 3 are variables, and 13 are types, declarations, lambda-list keywords and the like.  Most of `loop`'s keywords, `for`, `collect` and the rest, aren't symbols of the `COMMON-LISP` package at all, as the HyperSpec's section on `loop` explains: they're compared by name, so they can be read in any package, and most of them don't appear here.  The few that share a name with a symbol of the language, like `do`, `when`, `count` and `return`, are read as that symbol, and counted as what it is elsewhere.

The final challenge before you move on to Part Three is this, and it's the challenge this chapter has always ended with:

* Read through all the chapters of the HyperSpec three times, carefully, making notes for yourself as you go.
* Study all the symbols in the Common Lisp language, starting with the ones your own programs use, noting their class and type, and other interesting features about them.
* Review the formal definitions of all the symbols until, from memory, you can write down on paper the semantics of every one.

Only once you've fully internalized the Common Lisp HyperSpec can you proudly boast that you're a Lisp Hacker; and then you can move on to Part Three.

### Your Own Schedule

Run the same count on your own project, and read the HyperSpec's entry for every symbol it uses that you couldn't define from memory.  Start with the ones it uses most.

<ul class="pager">
  <li class="previous"><a href="/book/2-30-20-packaging/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-30-22-fresh-image/">Next &raquo;</a><li>
</ul>
