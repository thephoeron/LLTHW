<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-26-00-essential-libraries/">Essential Lisp Libraries</a></li>
  <li class="active">Alexandria: Writing Macros</li>
</ol>

## Exercise 1.26.5

# Alexandria: Writing Macros

In Exercise 1.11.18, you learned how to prevent variable capture in your macros by generating new symbols with `gensym`.  Alexandria has macros of its own that take care of the repetitive parts of this for you, and leave a template that is easier to read.

### In the REPL

```lisp
(ql:quickload "alexandria" :silent t)

(defmacro square-1 (form)
  "By hand."
  (let ((value (gensym "VALUE")))
    `(let ((,value ,form))
       (* ,value ,value))))

(defmacro square-2 (form)
  "With ONCE-ONLY."
  (alexandria:once-only (form)
    `(* ,form ,form)))

(square-2 (progn (print :once) 12))

(defmacro with-timing-note ((label) &body body)
  "Evaluate BODY, print LABEL and how long it took, and return its value."
  (alexandria:with-gensyms (start)
    (alexandria:once-only (label)
      `(let ((,start (get-internal-real-time)))
         (prog1 (progn ,@body)
           (format t "~A: ~D~%" ,label
                   (floor (- (get-internal-real-time) ,start)
                          internal-time-units-per-second)))))))

(with-timing-note ((format nil "Seconds"))
  (sleep 1)
  :done)

(alexandria:parse-body '("Predict when NAME will die."
                         (declare (ignore name))
                         (print :envelope)
                         1939)
                       :documentation t)
```

### What You Should See

```lisp
* (ql:quickload "alexandria" :silent t)
("alexandria")

* (defmacro square-1 (form)
    "By hand."
    (let ((value (gensym "VALUE")))
      `(let ((,value ,form))
         (* ,value ,value))))
SQUARE-1

* (defmacro square-2 (form)
    "With ONCE-ONLY."
    (alexandria:once-only (form)
      `(* ,form ,form)))
SQUARE-2

* (square-2 (progn (print :once) 12))

:ONCE
144

* (defmacro with-timing-note ((label) &body body)
    "Evaluate BODY, print LABEL and how long it took, and return its value."
    (alexandria:with-gensyms (start)
      (alexandria:once-only (label)
        `(let ((,start (get-internal-real-time)))
           (prog1 (progn ,@body)
             (format t "~A: ~D~%" ,label
                     (floor (- (get-internal-real-time) ,start)
                            internal-time-units-per-second)))))))
WITH-TIMING-NOTE

* (with-timing-note ((format nil "Seconds"))
    (sleep 1)
    :done)
Seconds: 1
:DONE

* (alexandria:parse-body '("Predict when NAME will die."
                           (declare (ignore name))
                           (print :envelope)
                           1939)
                         :documentation t)
((PRINT :ENVELOPE) 1939)
((DECLARE (IGNORE NAME)))
"Predict when NAME will die."
```

With `with-gensyms`, you can bind any number of variables to newly generated symbols in a single form.  In `with-timing-note`, the variable `start` holds one of these symbols, which becomes the name of a variable in the expansion that no other code can refer to by accident.

`once-only` solves a related problem.  When a macro inserts one of its arguments into the template more than once, the form is evaluated more than once as well, along with any side-effects it has.  By wrapping the template in `once-only`, you can write it as though this weren't an issue---the expansion evaluates the form a single time, binds the result to a generated symbol, and uses that symbol everywhere the argument appears.  This is why `:ONCE` is only printed once by the `square-2` example.  If you compare the two versions with `macroexpand-1`, you will find that they expand into the same code, apart from the names of the generated symbols.

`parse-body` is useful in any macro that defines functions.  It separates the body of a definition into three values, the forms themselves, the declarations, and the docstring, which allows you to insert code of your own ahead of the forms while keeping the declarations at the beginning, where the Standard requires them to be.

<ul class="pager">
  <li class="previous"><a href="/book/1-26-04-more-alexandria/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-26-06-uiop-files/">Next &raquo;</a><li>
</ul>
