<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-25-00-2d-game/">Extra Credit: Write a 2D Game</a></li>
  <li class="active">Checking Sprites at Macroexpansion Time</li>
</ol>

## Exercise 2.25.6

# Checking Sprites at Macroexpansion Time


A sprite written as text can go wrong in ways a picture can't: a row one character short, which would shift every row after it; a character that isn't in the palette, usually a typing mistake; a colour the palette names that doesn't exist.  Each of those would draw something wrong, silently, and since `sprite` builds its sprite at macroexpansion time, it can refuse at macroexpansion time instead, before the game is ever run, and name the row at fault.

`check-sprite` walks the palette and the rows, and signals a `sprite-error` for the first problem it finds; `build-sprite` calls it before building anything, so the check applies to sprites made at run time, from data, as well as to the ones written with `sprite`.

Add to the end of `sprites.lisp`:

```lisp
(define-condition sprite-error (error)
  ((form :initarg :form :reader sprite-error-form
         :documentation "The part of the sprite that's wrong.")
   (problem :initarg :problem :reader sprite-error-problem
            :documentation "What's wrong with it."))
  (:report (lambda (condition stream)
             (format stream "~A: ~S" (sprite-error-problem condition) (sprite-error-form condition)))))

(defun check-sprite (palette rows)
  "Check PALETTE, a list of (character colour-name), and ROWS, a list of strings, signalling a
SPRITE-ERROR for the first problem found."
  (flet ((complain (form problem) (error 'sprite-error :form form :problem problem)))
    (unless (and (listp palette) (every (lambda (entry) (and (consp entry) (characterp (first entry)))) palette))
      (complain palette "The palette is a list of a character and a colour for each"))
    (dolist (entry palette)
      (unless (or (eq (second entry) :none) (assoc (second entry) *colours*))
        (complain entry "Not a colour, or :NONE")))
    (when (null rows)
      (complain rows "A sprite needs at least one row"))
    (dolist (row rows)
      (unless (stringp row)
        (complain row "A row is a string")))
    (dolist (row rows)
      (unless (= (length row) (length (first rows)))
        (complain row "Every row must be as long as the first"))
      (loop for character across row
            unless (assoc character palette)
              do (complain row (format nil "The character ~S isn't in the palette" character))))))
```

Replace `build-sprite` in `sprites.lisp` with:

```lisp
(defun build-sprite (palette rows)
  "Return a sprite drawn by ROWS, strings of characters each standing for the colour PALETTE gives
it, after checking them."
  (check-sprite palette rows)
  (make-sprite :width (length (first rows)) :height (length rows)
               :pixels (coerce (loop for row in rows
                                     append (loop for character across row
                                                  collect (let ((colour (second (assoc character palette))))
                                                            (and (not (eq colour :none))
                                                                 (rest (assoc colour *colours*))))))
                               'simple-vector)))
```

### In the REPL

```lisp
(load "sprites.lisp")

(macroexpand-1 '(sprite ((#\. :none) (#\y :yellow)) ".y." "yy" ".y."))

(macroexpand-1 '(sprite ((#\. :none) (#\y :yellow)) ".y." "yxy" ".y."))

(macroexpand-1 '(sprite ((#\. :none) (#\y :mauve)) ".y."))

(macroexpand-1 '(sprite (#\. :none) ".y."))

(macroexpand-1 '(sprite ((#\. :none))))

(handler-case (build-sprite '((#\o :orange)) '("oo" "o"))
  (sprite-error (condition) (list :form (sprite-error-form condition))))

(build-sprite '((#\o :orange)) '("oo" "oo"))
```

### What You Should See

```lisp
* (load "sprites.lisp")
T

* (macroexpand-1 '(sprite ((#\. :none) (#\y :yellow)) ".y." "yy" ".y."))
;; Error (ERROR): Every row must be as long as the first: "yy"

* (macroexpand-1 '(sprite ((#\. :none) (#\y :yellow)) ".y." "yxy" ".y."))
;; Error (ERROR): The character #\x isn't in the palette: "yxy"

* (macroexpand-1 '(sprite ((#\. :none) (#\y :mauve)) ".y."))
;; Error (ERROR): Not a colour, or :NONE: (#\y :MAUVE)

* (macroexpand-1 '(sprite (#\. :none) ".y."))
;; Error (ERROR): The palette is a list of a character and a colour for each: (#\. :NONE)

* (macroexpand-1 '(sprite ((#\. :none))))
;; Error (ERROR): A sprite needs at least one row: NIL

* (handler-case (build-sprite '((#\o :orange)) '("oo" "o"))
    (sprite-error (condition) (list :form (sprite-error-form condition))))
(:FORM "o")

* (build-sprite '((#\o :orange)) '("oo" "oo"))
#<SPRITE 2x2>
```

Each mistake was reported at macroexpansion time, naming the part at fault: a row shorter than the first, a character missing from the palette, a colour that doesn't exist, a palette that isn't a list of pairs, and a sprite with no rows at all.  `build-sprite`, called at run time, signalled the same condition, which a program reading sprites from a file can catch, and the correct sprite built as before.

Checking at macroexpansion time is the reason `sprite` is a macro rather than a function that builds a sprite from its arguments.  A function would find the same mistakes, but only when the code that calls it runs, which in a game might be the moment the player first walks into the room with the broken sprite in it.

<ul class="pager">
  <li class="previous"><a href="/book/2-25-05-sprites/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-25-07-art/">Next &raquo;</a><li>
</ul>
