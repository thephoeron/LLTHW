<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-02-00-typesetting/">Typesetting</a></li>
  <li class="active">Mathematics with MathML Core</li>
</ol>

## Extra Credit Project 3.2.4

# Mathematics with MathML Core

<!-- Every transcript below was replayed on 2026-12-31, as in Project 3.2.2, against a snapshot of the fork and the report at the end of this Project, with DejaVu Math TeX Gyre from the DejaVu 2.37 release.  The MATH table's layout, and the order of its MathConstants, were checked against Microsoft's OpenType specification on 2026-12-31. -->

Mathematics needs a layout of its own.  A fraction stacks one expression on another, centred on a line that sits at a fixed height above the baseline, the *math axis*; a subscript is smaller, and lower, by amounts that depend on the font; a sum in a displayed equation is larger than in a line of text, with its limits above and below it rather than beside it; and parentheses stretch to the height of whatever they enclose.  cl-typesetting's `math.lisp` has display formulas, fractions, superscripts and subscripts, and its `to-do.txt` asks for a complete math mode, with TeX's and MathML's syntaxes.

MathML Core, a W3C Candidate Recommendation, is the part of MathML that browsers implement: a small set of elements, such as `mi` for an identifier, `mn` for a number, `mo` for an operator, `mfrac`, `msub`, `msup`, `munderover`, `msqrt` and `mtable`, with a layout described precisely enough that two engines can set the same equation the same way.  It takes most of its measurements from the font: an OpenType font made for mathematics has a `MATH` table, whose *MathConstants* give the height of the math axis, the thickness of a fraction's rule, how far to raise a superscript, and some fifty more, all in the font's own units.  DejaVu Math TeX Gyre, which is in the DejaVu release you downloaded in Stage 5 of the Project, has one.

In this Project, you'll read MathML from the report's HTML, lay out each `math` element as a single box, which sits in a line like a word, or in a block of its own when it's displayed, and keep the MathML in the EPUB, where e-readers that understand it lay it out themselves.

### Requirements

* Reads MathML Core's elements from the HTML, inline and displayed
* Lays out identifiers, numbers, operators, fractions, scripts, sums and integrals with limits, roots, matrices and fences that stretch, with MathML Core's spacing around operators
* Takes its measurements from the math font's OpenType MATH table, read from the font file
* Numbers displayed equations with CSS counters, so that cross-references can point to them
* Keeps the MathML in the EPUB, in MathML's namespace, and says so in the package document

### Tools

The same as Project 3.2.2's, with the DejaVu Math TeX Gyre font.

### Building It

#### Reading the MATH Table

zpb-ttf reads a TrueType font's outlines and metrics, but not its `MATH` table, so you'll read the table yourself, with the binary streams of Chapter 1.25.  A font file starts with a *table directory*: the number of tables, at byte 4, and from byte 12, sixteen bytes for each table, its four-letter tag, a checksum, its offset from the start of the file, and its length, all big-endian.  The `MATH` table starts with a version and three offsets, the first of which is to MathConstants; MathConstants starts with two percentages and two heights, and then fifty-one *MathValueRecords*, each a signed 16-bit value followed by an offset to a device table, which only matters at small sizes on screen, and which you'll skip.  The `head` table gives the font's units per em, at byte 18.

A displayed equation is laid out by `layout-element`, a generic function with a method for each element, `eql`-specialized on its tag as a keyword, so that adding an element is adding a method.  Each method returns a `math-layout`, which holds the width of what it laid out, how far it rises above its baseline and falls below it, and a list of *ops*, text and rules to draw, relative to the left end of its baseline; putting a layout inside another moves its ops.  A `math-box` holds the finished layout as one of cl-typesetting's boxes, and its `stroke` method draws the ops, so that the rest of the typesetter, from line breaking to pagination, treats an equation like any other box.

##### In the File

In `css/`, create `mathml.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

;;; Mathematics, following MathML Core: each math element is laid out
;;; into a single box, which sits in a line like a word, or in a block
;;; of its own when its display is block.  Spacing and positions come
;;; from the OpenType MATH table of the math font.

(in-package :typeset-css)

;;; Reading the MATH table

(defun read-u16 (stream)
  "Read a big-endian unsigned 16-bit integer from STREAM."
  (let ((high (read-byte stream)) (low (read-byte stream)))
    (+ (* high 256) low)))

(defun read-s16 (stream)
  "Read a big-endian signed 16-bit integer from STREAM."
  (let ((value (read-u16 stream)))
    (if (>= value 32768) (- value 65536) value)))

(defun read-u32 (stream)
  "Read a big-endian unsigned 32-bit integer from STREAM."
  (+ (* (read-u16 stream) 65536) (read-u16 stream)))

(defun table-offsets (stream)
  "Read the table directory of the font file open on STREAM, and return
an alist of each table's tag and offset."
  (file-position stream 4)
  (let ((count (read-u16 stream)))
    (file-position stream 12)
    (loop repeat count
          collect (let ((tag (map 'string #'code-char
                                  (loop repeat 4 collect (read-byte stream)))))
                    (read-u32 stream)
                    (prog1 (cons tag (read-u32 stream))
                      (read-u32 stream))))))

(defparameter *math-constant-names*
  '(:math-leading :axis-height :accent-base-height :flattened-accent-base-height
    :subscript-shift-down :subscript-top-max :subscript-baseline-drop-min
    :superscript-shift-up :superscript-shift-up-cramped :superscript-bottom-min
    :superscript-baseline-drop-max :sub-superscript-gap-min
    :superscript-bottom-max-with-subscript :space-after-script
    :upper-limit-gap-min :upper-limit-baseline-rise-min
    :lower-limit-gap-min :lower-limit-baseline-drop-min
    :stack-top-shift-up :stack-top-display-style-shift-up
    :stack-bottom-shift-down :stack-bottom-display-style-shift-down
    :stack-gap-min :stack-display-style-gap-min
    :stretch-stack-top-shift-up :stretch-stack-bottom-shift-down
    :stretch-stack-gap-above-min :stretch-stack-gap-below-min
    :fraction-numerator-shift-up :fraction-numerator-display-style-shift-up
    :fraction-denominator-shift-down :fraction-denominator-display-style-shift-down
    :fraction-numerator-gap-min :fraction-num-display-style-gap-min
    :fraction-rule-thickness
    :fraction-denominator-gap-min :fraction-denom-display-style-gap-min
    :skewed-fraction-horizontal-gap :skewed-fraction-vertical-gap
    :overbar-vertical-gap :overbar-rule-thickness :overbar-extra-ascender
    :underbar-vertical-gap :underbar-rule-thickness :underbar-extra-descender
    :radical-vertical-gap :radical-display-style-vertical-gap
    :radical-rule-thickness :radical-extra-ascender
    :radical-kern-before-degree :radical-kern-after-degree)
  "The MathValueRecords of the MATH table's MathConstants, in order.")

(defun read-math-constants (pathname)
  "Read the MathConstants of the OpenType MATH table in the font at
PATHNAME.  Return a hash table of each constant, by keyword, as a
fraction of the em, or NIL if the font has no MATH table."
  (with-open-file (stream pathname :element-type '(unsigned-byte 8))
    (let* ((tables (table-offsets stream))
           (head (cdr (assoc "head" tables :test #'string=)))
           (math (cdr (assoc "MATH" tables :test #'string=))))
      (when math
        (file-position stream (+ head 18))
        (let ((units-per-em (read-u16 stream))
              (constants (make-hash-table)))
          (file-position stream (+ math 4))
          (file-position stream (+ math (read-u16 stream)))
          (setf (gethash :script-percent-scale-down constants) (/ (read-s16 stream) 100)
                (gethash :script-script-percent-scale-down constants) (/ (read-s16 stream) 100)
                (gethash :delimited-sub-formula-min-height constants) (/ (read-u16 stream) units-per-em)
                (gethash :display-operator-min-height constants) (/ (read-u16 stream) units-per-em))
          (dolist (name *math-constant-names*)
            (setf (gethash name constants) (/ (read-s16 stream) units-per-em))
            (read-u16 stream))
          (setf (gethash :radical-degree-bottom-raise-percent constants) (/ (read-s16 stream) 100))
          constants)))))

(defvar *math-constants* nil
  "The MATH table constants of the current math font.")

(defparameter *default-math-constants*
  '(:script-percent-scale-down 7/10 :axis-height 1/4 :superscript-shift-up 2/5
    :subscript-shift-down 1/5 :fraction-numerator-shift-up 2/5
    :fraction-numerator-display-style-shift-up 7/10 :fraction-denominator-shift-down 7/20
    :fraction-denominator-display-style-shift-down 7/10 :fraction-rule-thickness 1/25
    :fraction-numerator-gap-min 1/25 :fraction-num-display-style-gap-min 3/25
    :fraction-denominator-gap-min 1/25 :fraction-denom-display-style-gap-min 3/25
    :radical-vertical-gap 1/20 :radical-display-style-vertical-gap 3/20
    :radical-rule-thickness 1/25 :radical-extra-ascender 1/25
    :upper-limit-gap-min 1/5 :lower-limit-gap-min 1/6 :space-after-script 1/20)
  "Rough values to use when the math font has no MATH table, as fractions of the em.")

(defun math-constant (name size)
  "The math constant NAME for text SIZE points, in points (or, for the
percentages, as a fraction)."
  (let ((value (or (and *math-constants* (gethash name *math-constants*))
                   (getf *default-math-constants* name 0))))
    (if (member name '(:script-percent-scale-down :script-script-percent-scale-down
                       :radical-degree-bottom-raise-percent))
        value
        (* value size))))

;;; Layouts

(defstruct (math-layout (:constructor make-math-layout (width ascent descent ops)))
  "A laid-out piece of mathematics: its WIDTH, how far it rises above
its baseline (ASCENT) and falls below it (DESCENT), and the OPS that
draw it, relative to the left end of its baseline: (:TEXT X Y STRING
FONT SIZE) and (:RULE X Y WIDTH HEIGHT)."
  width ascent descent ops)

(defun shift-layout (layout dx dy)
  "The ops of LAYOUT, moved DX to the right and DY up."
  (mapcar (lambda (op)
            (destructuring-bind (kind x y &rest rest) op
              (list* kind (+ x dx) (+ y dy) rest)))
          (math-layout-ops layout)))

(defvar *math-font* nil "The font the current piece of mathematics is set in.")
(defvar *math-size* 12 "The size of the current piece of mathematics, in points.")
(defvar *display-style* nil "True if the mathematics is set in display style.")

(defparameter *operator-spacing*
  (let ((table (make-hash-table :test 'equal)))
    (dolist (op '("=" "<" ">" "≤" "≥" "≠" "→" "←" "≈" "∼" "∈" "⊂"))
      (setf (gethash op table) '(5/18 5/18)))
    (dolist (op '("+" "−" "×" "·" "±" "∓" "∪" "∩"))
      (setf (gethash op table) '(4/18 4/18)))
    (dolist (op '("," ";"))
      (setf (gethash op table) '(0 3/18)))
    (dolist (op '("∑" "∏" "∫" "∮"))
      (setf (gethash op table) '(3/18 3/18)))
    table)
  "The space before and after each operator, in ems, from MathML Core's
operator dictionary, cut down to common operators.  Others get none.")

(defparameter *large-operators* '("∑" "∏" "∫" "∮")
  "The operators that are set larger in display style.")

(defparameter *fences* '("(" ")" "[" "]" "{" "}" "|" "‖")
  "The operators that stretch to the height of what they enclose.")

(defun text-layout (string &key (font *math-font*) (size *math-size*))
  "Lay out STRING in FONT at SIZE."
  (let ((width 0) (ascent 0) (descent 0))
    (loop for char across string
          do (multiple-value-bind (char-width char-ascent char-descent)
                 (pdf:get-char-size char font size)
               (incf width char-width)
               (setf ascent (max ascent char-ascent)
                     descent (max descent (- char-descent)))))
    (make-math-layout width ascent descent (list (list :text 0 0 string font size)))))

(defun row-layout (layouts &optional (gaps '()))
  "Lay out LAYOUTS side by side, on a common baseline, with GAPS, a list
of (BEFORE . AFTER) widths, around each."
  (let ((x 0) (ascent 0) (descent 0) (ops '()))
    (loop for layout in layouts
          for gap = (or (pop gaps) '(0 . 0))
          do (incf x (car gap))
             (setf ops (append ops (shift-layout layout x 0)))
             (incf x (+ (math-layout-width layout) (cdr gap)))
             (setf ascent (max ascent (math-layout-ascent layout))
                   descent (max descent (math-layout-descent layout))))
    (make-math-layout x ascent descent ops)))

(defun element-children (node)
  "The element children of NODE."
  (remove-if-not (lambda (child) (typep child 'plump:element))
                 (coerce (plump:children node) 'list)))

(defun node-tag (node)
  "NODE's tag name, in lower case."
  (string-downcase (plump:tag-name node)))

(defun math-text (node)
  "The text of NODE, a token element, trimmed, with a hyphen made a minus sign."
  (substitute (code-char #x2212) #\- (string-trim '(#\Space #\Tab #\Newline) (plump:text node))))

(defmacro with-script-size (() &body body)
  "Lay out BODY at the size of a script: smaller, and never in display style."
  `(let ((*math-size* (* *math-size* (math-constant :script-percent-scale-down *math-size*)))
         (*display-style* nil))
     ,@body))

(defgeneric layout-element (tag node)
  (:documentation "Lay out NODE, a MathML element whose tag name is TAG, a keyword."))

(defun layout-node (node)
  "Lay out NODE, a MathML element."
  (layout-element (intern (string-upcase (node-tag node)) :keyword) node))

(defmethod layout-element ((tag t) node)
  ;; Unknown elements, such as semantics, are laid out like mrow.
  (layout-children node))

(defun layout-children (node)
  "Lay out NODE's children in a row, stretching fences at either end."
  (let* ((children (element-children node))
         (fence-p (lambda (child)
                    (and (string= (node-tag child) "mo")
                         (member (math-text child) *fences* :test #'string=))))
         (open (when (and children (funcall fence-p (first children))) (first children)))
         (close (when (and (rest children) (funcall fence-p (car (last children))))
                  (car (last children))))
         (inner (row-layout (mapcar #'layout-node
                                    (remove-if (lambda (child) (or (eq child open) (eq child close)))
                                               children))
                            (mapcar #'operator-gap
                                    (remove-if (lambda (child) (or (eq child open) (eq child close)))
                                               children)))))
    (if (or open close)
        (row-layout (append (when open (list (stretched-fence (math-text open) inner)))
                            (list inner)
                            (when close (list (stretched-fence (math-text close) inner)))))
        inner)))

(defun operator-gap (node)
  "The space around NODE, as (BEFORE . AFTER), if it's an operator."
  (if (string= (node-tag node) "mo")
      (destructuring-bind (&optional (before 0) (after 0))
          (gethash (math-text node) *operator-spacing*)
        (cons (* before *math-size*) (* after *math-size*)))
      '(0 . 0)))

(defun stretched-fence (string inner)
  "Lay out the fence STRING scaled to cover INNER, centred on the math axis."
  (let* ((axis (math-constant :axis-height *math-size*))
         (half (max (- (math-layout-ascent inner) axis) (+ (math-layout-descent inner) axis)))
         (natural (text-layout string))
         (natural-height (+ (math-layout-ascent natural) (math-layout-descent natural)))
         (scale (max 1 (/ (* 2 half) natural-height)))
         (layout (text-layout string :size (* *math-size* scale)))
         (shift (- axis (/ (- (math-layout-ascent layout) (math-layout-descent layout)) 2))))
    (make-math-layout (math-layout-width layout)
                      (+ (math-layout-ascent layout) shift)
                      (- (math-layout-descent layout) shift)
                      (shift-layout layout 0 shift))))

(defmethod layout-element ((tag (eql :math)) node)
  (layout-children node))

(defmethod layout-element ((tag (eql :mrow)) node)
  (layout-children node))

(defmethod layout-element ((tag (eql :mn)) node)
  (text-layout (math-text node)))

(defmethod layout-element ((tag (eql :mtext)) node)
  (text-layout (math-text node)))

(defmethod layout-element ((tag (eql :mi)) node)
  ;; A single-character identifier is italic, as MathML Core's
  ;; math-auto text transform makes it.
  (let ((text (math-text node)))
    (text-layout text :font (if (= (length text) 1)
                                (or (math-italic-font) *math-font*)
                                *math-font*))))

(defvar *math-italic-font* nil "The italic font for single-letter identifiers, if any.")

(defun math-italic-font ()
  "The font for single-letter identifiers."
  *math-italic-font*)

(defmethod layout-element ((tag (eql :mo)) node)
  (let ((text (math-text node)))
    (if (and *display-style* (member text *large-operators* :test #'string=))
        (let* ((layout (text-layout text :size (* 1.6 *math-size*)))
               (axis (math-constant :axis-height *math-size*))
               (shift (- axis (/ (- (math-layout-ascent layout) (math-layout-descent layout)) 2))))
          (make-math-layout (math-layout-width layout)
                            (+ (math-layout-ascent layout) shift)
                            (- (math-layout-descent layout) shift)
                            (shift-layout layout 0 shift)))
        (text-layout text))))

(defmethod layout-element ((tag (eql :mspace)) node)
  (make-math-layout (or (length-points (first (value-tokens (component-values
                                                             (tokenize (or (plump:attribute node "width") "0")))))
                                       *math-size*)
                        0)
                    0 0 '()))

(defmethod layout-element ((tag (eql :mfrac)) node)
  (destructuring-bind (numerator denominator) (element-children node)
    (let* ((display *display-style*)
           (num (if display
                    (let ((*display-style* nil)) (layout-node numerator))
                    (with-script-size () (layout-node numerator))))
           (den (if display
                    (let ((*display-style* nil)) (layout-node denominator))
                    (with-script-size () (layout-node denominator))))
           (size *math-size*)
           (axis (math-constant :axis-height size))
           (rule (math-constant :fraction-rule-thickness size))
           (num-shift (max (math-constant (if display :fraction-numerator-display-style-shift-up
                                              :fraction-numerator-shift-up)
                                          size)
                           (+ axis (/ rule 2)
                              (math-constant (if display :fraction-num-display-style-gap-min
                                                 :fraction-numerator-gap-min)
                                             size)
                              (math-layout-descent num))))
           (den-shift (max (math-constant (if display :fraction-denominator-display-style-shift-down
                                              :fraction-denominator-shift-down)
                                          size)
                           (+ (- axis) (/ rule 2)
                              (math-constant (if display :fraction-denom-display-style-gap-min
                                                 :fraction-denominator-gap-min)
                                             size)
                              (math-layout-ascent den))))
           (width (+ (max (math-layout-width num) (math-layout-width den)) (* 0.2 size))))
      (make-math-layout width
                        (+ num-shift (math-layout-ascent num))
                        (+ den-shift (math-layout-descent den))
                        (append (shift-layout num (/ (- width (math-layout-width num)) 2) num-shift)
                                (shift-layout den (/ (- width (math-layout-width den)) 2) (- den-shift))
                                (list (list :rule 0 (- axis (/ rule 2)) width rule)))))))

(defun scripts-layout (base sub sup)
  "Lay out BASE with SUB and SUP, either of which may be NIL, as subscript and superscript."
  (let* ((size *math-size*)
         (sub-layout (when sub (with-script-size () (layout-node sub))))
         (sup-layout (when sup (with-script-size () (layout-node sup))))
         (sup-shift (max (math-constant :superscript-shift-up size)
                         (- (math-layout-ascent base) (* 0.3 size))))
         (sub-shift (max (math-constant :subscript-shift-down size)
                         (+ (math-layout-descent base) (* 0.1 size))))
         (x (math-layout-width base))
         (width (+ x (max (if sub-layout (math-layout-width sub-layout) 0)
                          (if sup-layout (math-layout-width sup-layout) 0))
                   (math-constant :space-after-script size))))
    (make-math-layout width
                      (max (math-layout-ascent base)
                           (if sup-layout (+ sup-shift (math-layout-ascent sup-layout)) 0))
                      (max (math-layout-descent base)
                           (if sub-layout (+ sub-shift (math-layout-descent sub-layout)) 0))
                      (append (math-layout-ops base)
                              (when sup-layout (shift-layout sup-layout x sup-shift))
                              (when sub-layout (shift-layout sub-layout x (- sub-shift)))))))

(defmethod layout-element ((tag (eql :msup)) node)
  (destructuring-bind (base sup) (element-children node)
    (scripts-layout (layout-node base) nil sup)))

(defmethod layout-element ((tag (eql :msub)) node)
  (destructuring-bind (base sub) (element-children node)
    (scripts-layout (layout-node base) sub nil)))

(defmethod layout-element ((tag (eql :msubsup)) node)
  (destructuring-bind (base sub sup) (element-children node)
    (scripts-layout (layout-node base) sub sup)))

(defun limits-layout (base under over)
  "Lay out BASE with UNDER and OVER, either of which may be NIL, centred
below and above it."
  (let* ((size *math-size*)
         (under-layout (when under (with-script-size () (layout-node under))))
         (over-layout (when over (with-script-size () (layout-node over))))
         (width (max (math-layout-width base)
                     (if under-layout (math-layout-width under-layout) 0)
                     (if over-layout (math-layout-width over-layout) 0)))
         (over-shift (when over-layout
                       (+ (math-layout-ascent base) (math-constant :upper-limit-gap-min size)
                          (math-layout-descent over-layout))))
         (under-shift (when under-layout
                        (+ (math-layout-descent base) (math-constant :lower-limit-gap-min size)
                           (math-layout-ascent under-layout)))))
    (flet ((centre (layout) (/ (- width (math-layout-width layout)) 2)))
      (make-math-layout width
                        (if over-layout
                            (+ over-shift (math-layout-ascent over-layout))
                            (math-layout-ascent base))
                        (if under-layout
                            (+ under-shift (math-layout-descent under-layout))
                            (math-layout-descent base))
                        (append (shift-layout base (centre base) 0)
                                (when over-layout
                                  (shift-layout over-layout (centre over-layout) over-shift))
                                (when under-layout
                                  (shift-layout under-layout (centre under-layout) (- under-shift))))))))

(defun limits-or-scripts (base under over)
  "In display style, put UNDER and OVER below and above BASE; otherwise,
as MathML Core's movable limits do, beside it as scripts."
  (if *display-style*
      (limits-layout (layout-node base) under over)
      (scripts-layout (layout-node base) under over)))

(defmethod layout-element ((tag (eql :munderover)) node)
  (destructuring-bind (base under over) (element-children node)
    (limits-or-scripts base under over)))

(defmethod layout-element ((tag (eql :munder)) node)
  (destructuring-bind (base under) (element-children node)
    (limits-or-scripts base under nil)))

(defmethod layout-element ((tag (eql :mover)) node)
  (destructuring-bind (base over) (element-children node)
    (limits-or-scripts base nil over)))

(defun radical-layout (inner index)
  "Lay out a radical sign over INNER, with INDEX, a layout or NIL, as its degree."
  (let* ((size *math-size*)
         (rule (math-constant :radical-rule-thickness size))
         (gap (math-constant (if *display-style* :radical-display-style-vertical-gap
                                 :radical-vertical-gap)
                             size))
         (height (+ (math-layout-ascent inner) gap rule))
         (sign (text-layout (string (code-char #x221A))))
         (sign-height (+ (math-layout-ascent sign) (math-layout-descent sign)))
         (scale (max 1 (/ (+ height (math-layout-descent inner)) sign-height)))
         (sign (text-layout (string (code-char #x221A)) :size (* size scale)))
         (sign-shift (- height (math-layout-ascent sign)))
         (index-width (if index (math-layout-width index) 0))
         (x (+ index-width (math-layout-width sign))))
    (make-math-layout (+ x (math-layout-width inner))
                      (+ height (math-constant :radical-extra-ascender size))
                      (max (math-layout-descent inner) (- (math-layout-descent sign) sign-shift))
                      (append (when index
                                (shift-layout index 0 (* 0.6 height)))
                              (shift-layout sign index-width sign-shift)
                              (list (list :rule x (- height rule) (math-layout-width inner) rule))
                              (shift-layout inner x 0)))))

(defmethod layout-element ((tag (eql :msqrt)) node)
  (radical-layout (layout-children node) nil))

(defmethod layout-element ((tag (eql :mroot)) node)
  (destructuring-bind (base index) (element-children node)
    (radical-layout (layout-node base)
                    (let ((*math-size* (* *math-size* 0.6))) (layout-node index)))))

(defmethod layout-element ((tag (eql :mtable)) node)
  (let* ((rows (mapcar (lambda (row) (mapcar #'layout-node (element-children row)))
                       (element-children node)))
         (columns (reduce #'max rows :key #'length))
         (column-gap *math-size*)
         (row-gap (* 0.3 *math-size*))
         (widths (loop for column below columns
                       collect (reduce #'max rows
                                       :key (lambda (row)
                                              (let ((cell (nth column row)))
                                                (if cell (math-layout-width cell) 0))))))
         (height (+ (loop for row in rows
                          sum (+ (reduce #'max row :key #'math-layout-ascent)
                                 (reduce #'max row :key #'math-layout-descent)))
                    (* row-gap (1- (length rows)))))
         (top (+ (/ height 2) (math-constant :axis-height *math-size*)))
         (ops '())
         (y top))
    (dolist (row rows)
      (let ((ascent (reduce #'max row :key #'math-layout-ascent))
            (descent (reduce #'max row :key #'math-layout-descent)))
        (decf y ascent)
        (loop for cell in row
              for width in widths
              for x = 0 then (+ x previous column-gap)
              for previous = width
              do (setf ops (append ops (shift-layout cell (+ x (/ (- width (math-layout-width cell)) 2))
                                                     y))))
        (decf y (+ descent row-gap))))
    (make-math-layout (+ (reduce #'+ widths) (* column-gap (1- columns)))
                      top (- height top) ops)))

(defmethod layout-element ((tag (eql :mtr)) node)
  (layout-children node))

(defmethod layout-element ((tag (eql :mtd)) node)
  (layout-children node))

;;; Math boxes

(defclass math-box (typeset::box)
  ((ops :initarg :ops :reader math-box-ops
        :documentation "What to draw, relative to the left end of the box's baseline.")
   (color :initarg :color :initform '(0 0 0) :reader math-box-color
          :documentation "The colour to draw in."))
  (:documentation "A box holding a laid-out piece of mathematics, which sits in a line."))

(defvar *math-constants-cache* (make-hash-table :test 'equal)
  "The MATH constants of each math font file read so far.")

(defun font-file-constants (font)
  "The MATH constants of FONT, if it came from an @font-face rule whose
file has a MATH table."
  (let ((face (find font *font-faces* :key #'face-font)))
    (when (and face (face-source face))
      (let ((key (namestring (face-source face))))
        (multiple-value-bind (constants found) (gethash key *math-constants-cache*)
          (if found
              constants
              (setf (gethash key *math-constants-cache*)
                    (read-math-constants (face-source face)))))))))

(defun make-math-box (node style)
  "Lay out NODE, a math element with the computed STYLE, into a math box."
  (let* ((*math-font* (resolve-font style))
         (*math-italic-font* (let ((mi (first (plump:get-elements-by-tag-name node "mi"))))
                               (when mi
                                 (resolve-font (compute-style mi style *stylesheets*)))))
         (*math-size* (style-value style "font-size"))
         (*math-constants* (font-file-constants *math-font*))
         (*display-style* (string-equal (plump:attribute node "display") "block"))
         (layout (layout-element :math node))
         ;; Where the text's baseline falls in its line, as cl-typesetting
         ;; places it, so that the box lines up with the text around it.
         (text-baseline (+ typeset::*font-size*
                           (pdf:get-font-descender typeset::*font* typeset::*font-size*)))
         (baseline (max (math-layout-ascent layout) text-baseline))
         (bottom (max (math-layout-descent layout) (- typeset::*leading* text-baseline))))
    (make-instance 'math-box
                   :dx (math-layout-width layout)
                   :dy (+ baseline bottom)
                   :baseline baseline
                   :ops (math-layout-ops layout))))

(defmethod typeset::stroke ((box math-box) x y)
  ;; Y is the baseline of the line the box is in.
  (dolist (op (math-box-ops box))
    (ecase (first op)
      (:text
       (destructuring-bind (dx dy string font size) (rest op)
         (pdf:in-text-mode
           (pdf:move-text (+ x dx) (+ y dy))
           (pdf:set-font font size)
           (pdf:draw-text string))))
      (:rule
       (destructuring-bind (dx dy width height) (rest op)
         (pdf:basic-rect (+ x dx) (+ y dy) width height)
         (pdf:fill-path))))))
```

`read-math-constants` returns every constant as a fraction of the em, so that `math-constant` can scale it to any size; when the math font has no `MATH` table, such as one of the standard fonts in a test, it falls back to rough values of its own.  `*operator-spacing*` holds the space before and after the most common operators, in eighteenths of an em, as MathML Core's operator dictionary gives them: relations such as `=` get the most, binary operators such as `+` less, and punctuation only after.  A fence, such as a parenthesis, is stretched by scaling the character, centred on the math axis, which is the simplest thing that works; a math font has larger versions of each fence, and pieces to build taller ones from, in the `MATH` table's *MathVariants*, which is how a browser does it, and which you can read the same way.

The math font comes from CSS, so the user agent's style sheet sets `font-family: math` on every `math` element, and makes a displayed one a centred block.  In `css/cascade.lisp`, replace `*user-agent-css*`:

```lisp
(defparameter *user-agent-css*
  "html, body, div, p, h1, h2, h3, h4, h5, h6, ul, ol, li, blockquote, pre,
   section, article, header, footer, nav, aside, figure, figcaption, table,
   dl, dt, dd, address, hr, main { display: block }
   li { display: list-item }
   head, script, style, title, meta, link { display: none }
   p { margin-top: 1em; margin-bottom: 1em }
   h1 { font-size: 2em; margin-top: 0.67em; margin-bottom: 0.67em; font-weight: bold }
   h2 { font-size: 1.5em; margin-top: 0.83em; margin-bottom: 0.83em; font-weight: bold }
   h3 { font-size: 1.17em; margin-top: 1em; margin-bottom: 1em; font-weight: bold }
   h4, h5, h6 { margin-top: 1.33em; margin-bottom: 1.33em; font-weight: bold }
   b, strong { font-weight: bold }
   i, em, cite, var, dfn { font-style: italic }
   code, kbd, samp, pre { font-family: monospace }
   blockquote, figure { margin-left: 40px; margin-right: 40px; margin-top: 1em; margin-bottom: 1em }
   ul, ol { margin-top: 1em; margin-bottom: 1em; padding-left: 40px;
            counter-reset: list-item }
   ul { list-style-type: disc }
   ol { list-style-type: decimal }
   h1, h2, h3, h4, h5, h6 { break-after: avoid }
   pre { white-space: pre }
   *::footnote-call { content: counter(footnote); vertical-align: super; font-size: 0.7em }
   *::footnote-marker { content: counter(footnote) '. ' }
   math { font-family: math }
   mi { font-style: italic }
   math[display='block'] { display: block; text-align: center; margin-top: 1em; margin-bottom: 1em }
   @page { size: A4; margin: 0.75in }"
  "The defaults that every document starts from, following the HTML
standard's rendering section, cut down to what this typesetter needs.")
```

The `MATH` table is read from the font's file, so every font face has to remember where it came from.  In `css/fonts.lisp`, replace `font-face` and `read-font-face`:

```lisp
(defclass font-face ()
  ((family :initarg :family :reader face-family
           :documentation "The family name that font-family uses to find the face.")
   (weight :initarg :weight :reader face-weight
           :documentation "The face's weight, :NORMAL or :BOLD.")
   (slant :initarg :slant :reader face-slant
          :documentation "The face's style, :NORMAL or :ITALIC.")
   (font :initarg :font :reader face-font
         :documentation "The cl-pdf font.")
   (source :initarg :source :initform nil :reader face-source
           :documentation "The pathname of the font's file."))
  (:documentation "One font that an @font-face rule makes available."))

(defun read-font-face (at-rule base)
  "Make a font face from AT-RULE, an @font-face rule in a style sheet
whose url()s are relative to BASE."
  (let ((descriptors (parse-declarations (at-rule-block at-rule))))
    (flet ((descriptor (name)
             (let ((found (find name descriptors :key #'declaration-name :test #'string=)))
               (when found (declaration-value found)))))
      (let ((family (descriptor "font-family"))
            (source (font-face-source (descriptor "src") base))
            (weight (descriptor "font-weight"))
            (slant (descriptor "font-style")))
        (when (and family source)
          (make-instance 'font-face
                         :family (let ((token (first (value-tokens family))))
                                   (if (eq (token-type token) :string)
                                       (token-value token)
                                       (format nil "~{~A~^ ~}"
                                               (mapcar #'token-value (value-tokens family)))))
                         :weight (if (and weight
                                          (let ((token (first (value-tokens weight))))
                                            (or (eq (ident-value weight) :bold)
                                                (and (eq (token-type token) :number)
                                                     (>= (token-value token) 600)))))
                                     :bold :normal)
                         :slant (if (member (ident-value slant) '(:italic :oblique)) :italic :normal)
                         :font (load-font-file source)
                         :source source))))))
```

In `css/flow.lisp`, replace `add-inline` and `block-children`, so that a `math` element becomes a math box, inline, or in a block of its own when its `display` is `block`:

```lisp
(defun add-inline (node style)
  "Add the text of NODE, an inline element or text node inside a
block, whose parent has the computed STYLE.  An element with an id
leaves an anchor where it starts, and a math element becomes a math box."
  (cond ((plump:text-node-p node)
         (call-with-hyphenation style (lambda () (add-text (plump:text node) style))))
        ((element-p node)
         (let ((own-style (compute-style node style *stylesheets*)))
           (cond ((eq (style-value own-style "display") :none))
                 ((eq (style-value own-style "float") :footnote)
                  (add-footnote node own-style)
                  (use-text-style (text-style-for style)))
                 ((string-equal (plump:tag-name node) "math")
                  (when *pending-space*
                    (typeset:put-string " ")
                    (setf *pending-space* nil))
                  (typeset::add-box (make-math-box node own-style)))
                 (t
                  (when (plump:attribute node "id")
                    (typeset::add-box (make-instance 'id-anchor :id (plump:attribute node "id"))))
                  (update-counters own-style)
                  (record-anchor-counters node)
                  (use-text-style (text-style-for own-style))
                  (let ((typeset::*offset* (+ typeset::*offset* (baseline-offset own-style))))
                    (add-generated node own-style :before)
                    (loop for child across (plump:children node)
                          do (add-inline child own-style))
                    (add-generated node own-style :after))
                  (use-text-style (text-style-for style))))))))

(defun block-children (node style)
  "Return the blocks that NODE, a block element with STYLE, makes: one
block of its own if it holds only inline content, or the blocks of its
children, between markers (:START STYLE NODE) and (:END STYLE NODE).
If it has more than one column, its children's blocks go inside a
marker (:COLUMNS STYLE NODE BLOCKS) instead.  A math element whose
display is block makes a block holding its math box."
  (update-counters style)
  (record-anchor-counters node)
  (cond ((string-equal (plump:tag-name node) "math")
         (list (make-block style (list node) node)))
        ((not (has-block-children-p node style))
         (list (make-block style (coerce (plump:children node) 'list) node)))
        ((> (style-value style "column-count") 1)
         (list (list :start style node)
               (list :columns style node (collect-blocks node style))
               (list :end style node)))
        (t
         (append (list (list :start style node))
                 (collect-blocks node style)
                 (list (list :end style node))))))
```

#### Numbered Equations

An equation is numbered the same way as a section, with a counter, and a cross-reference to it, such as "equation (2)", needs `target-counter()` to give the value of that counter where the equation is, not only the page.  So the typesetter remembers the value of every counter at each element with an `id`, as it reads the document, in the same way as it remembers each anchor's page.  In `css/generated.lisp`, add `*anchor-counters*` and `record-anchor-counters` after `*anchor-pages*`, and replace `content-pieces`:

```lisp
(defvar *anchor-counters* (make-hash-table :test 'equal)
  "The values of the counters at each element with an id, by id, as a
hash table of each counter's value by name.")

(defun record-anchor-counters (node)
  "Remember the values of the counters at NODE, if it has an id."
  (let ((id (plump:attribute node "id")))
    (when id
      (let ((values (make-hash-table :test 'equal)))
        (maphash (lambda (name value) (setf (gethash name values) value)) *counters*)
        (setf (gethash id *anchor-counters*) values)))))

(defun content-pieces (values node &key (counter #'counter-value) (string (constantly "")))
  "Turn VALUES, the value of a content or string-set property, into a
list of strings and leaders, each leader a cons (:LEADER . PATTERN).
NODE is the element the value belongs to.  COUNTER is a function that
returns the value of a counter by name, and STRING one that returns the
value of a named string."
  (let ((pieces '()))
    (dolist (value values (nreverse pieces))
      (cond ((and (token-p value) (eq (token-type value) :string))
             (push (token-value value) pieces))
            ((css-function-p value)
             (let ((arguments (function-arguments value)))
               (flet ((argument (n)
                        (let ((token (first (nth n arguments))))
                          (when (token-p token) (token-value token))))
                      (counter-style (n)
                        (let ((token (first (nth n arguments))))
                          (if token
                              (intern (string-upcase (token-value token)) :keyword)
                              :decimal))))
                 (let ((name (css-function-name value)))
                   (cond ((string= name "counter")
                          (push (format-counter (funcall counter (argument 0)) (counter-style 1))
                                pieces))
                         ((string= name "string")
                          (push (funcall string (argument 0)) pieces))
                         ((string= name "content")
                          (push (element-text node) pieces))
                         ((string= name "attr")
                          (push (or (plump:attribute node (argument 0)) "") pieces))
                         ((string= name "target-counter")
                          (let* ((id (target-id (first (first arguments)) node))
                                 (counter-name (token-value (first (second arguments))))
                                 (value (if (string= counter-name "page")
                                            (gethash id *anchor-pages*)
                                            (let ((counters (gethash id *anchor-counters*)))
                                              (when counters (gethash counter-name counters))))))
                            (push (if value (format-counter value (counter-style 2)) "?") pieces)))
                         ((string= name "target-text")
                          (let ((target (find-element-by-id (target-id (first (first arguments)) node))))
                            (push (if target (element-text target) "") pieces)))
                         ((string= name "leader")
                          (let ((pattern (argument 0)))
                            (push (cons :leader
                                        (cond ((null pattern) ".")
                                              ((string-equal pattern "dotted") ".")
                                              ((string-equal pattern "solid") "_")
                                              ((string-equal pattern "space") " ")
                                              (t pattern)))
                                  pieces))))))))))))
```

In `css/pages.lisp`, replace `layout-pages`, which binds `*anchor-counters*` for the whole layout:

```lisp
(defun layout-pages (html bibliography)
  "Lay out HTML, a string, styled with the current style sheets, citing
works from BIBLIOGRAPHY, and return its pages and the computed style of
its root.
Lay it out again, up to *MAXIMUM-PASSES* times, until the page of every
anchor is the same as on the pass before, so that the table of
contents, cross-references and index are right."
  (let ((*anchor-pages* (make-hash-table :test 'equal))
        (*anchor-counters* (make-hash-table :test 'equal)))
    (loop for pass from 1
          do (let* ((*document* (prepare-document (plump:parse html) bibliography))
                    (root-style (compute-style (html-element *document*) nil *stylesheets*))
                    (pages (paginate (vertical-list (document-blocks *document*))))
                    (anchors (anchor-pages pages)))
               (when (or (= pass *maximum-passes*)
                         (equalp anchors *anchor-pages*))
                 (return (values pages root-style)))
               (setf *anchor-pages* anchors)))))
```

#### MathML in the EPUB

EPUB 3.3 allows MathML in its content documents, as long as every `math` element is in MathML's namespace, and the package document marks each content document that holds MathML with the `mathml` property, so that a reading system knows to expect it.  In `book/epub.lisp`, replace `prepare-xhtml`, `package-document` and `write-epub`:

```lisp
(defun prepare-xhtml (document language css-names)
  "Make DOCUMENT's html element an XHTML one, in LANGUAGE, linking to
the style sheets CSS-NAMES, and put its math elements in MathML's namespace."
  (let ((html (typeset-css::html-element document)))
    (setf (plump:attribute html "xmlns") "http://www.w3.org/1999/xhtml"
          (plump:attribute html "xmlns:epub") "http://www.idpf.org/2007/ops"
          (plump:attribute html "xml:lang") language
          (plump:attribute html "lang") language)
    (loop for math across (clss:select "math" document)
          do (setf (plump:attribute math "xmlns") "http://www.w3.org/1998/Math/MathML"))
    (loop for link across (clss:select "link[rel=stylesheet]" document)
          do (plump:remove-child link))
    (let ((head (aref (clss:select "head" document) 0)))
      (dolist (name css-names)
        (make-child head "link" "rel" "stylesheet" "type" "text/css" "href" name))))
  document)

(defun package-document (&key title language identifier creator modified css-names font-names
                           mathml)
  "The EPUB package document, which names the publication's metadata,
lists every file in it, and gives the order the content is read in.  MATHML
is true if the content holds MathML."
  (with-output-to-string (stream)
    (format stream "<?xml version=\"1.0\" encoding=\"UTF-8\"?>
<package xmlns=\"http://www.idpf.org/2007/opf\" version=\"3.0\" unique-identifier=\"pub-id\" xml:lang=\"~A\">
<metadata xmlns:dc=\"http://purl.org/dc/elements/1.1/\">
<dc:identifier id=\"pub-id\">~A</dc:identifier>
<dc:title>~A</dc:title>
<dc:language>~A</dc:language>
~@[<dc:creator>~A</dc:creator>~%~]<meta property=\"dcterms:modified\">~A</meta>
</metadata>
<manifest>
<item id=\"nav\" href=\"nav.xhtml\" media-type=\"application/xhtml+xml\" properties=\"nav\"/>
<item id=\"content\" href=\"content.xhtml\" media-type=\"application/xhtml+xml\"~:[~; properties=\"mathml\"~]/>~%"
            language (plump:encode-entities identifier) (plump:encode-entities title)
            language (when creator (plump:encode-entities creator)) modified mathml)
    (loop for name in css-names
          for i from 1
          do (format stream "<item id=\"css-~D\" href=\"~A\" media-type=\"text/css\"/>~%" i name))
    (loop for name in font-names
          for i from 1
          do (format stream "<item id=\"font-~D\" href=\"~A\" media-type=\"font/ttf\"/>~%" i name))
    (format stream "</manifest>
<spine>
<itemref idref=\"content\"/>
</spine>
</package>~%")))

(defun write-epub (html css-files file &key title (language "en") identifier creator
                                            bibliography (modified (utc-timestamp)))
  "Write HTML, a string, styled with CSS-FILES, to FILE as an EPUB 3.3
publication called TITLE, in LANGUAGE, with the unique IDENTIFIER, such
as a urn:uuid: or an ISBN, by CREATOR, citing works from BIBLIOGRAPHY."
  (let* ((document (plump:parse html))
         (css-names (mapcar #'file-namestring css-files))
         (fonts (remove-duplicates (loop for css-file in css-files append (font-files css-file))
                                   :key #'car :test #'string=))
         (zip (make-instance 'zippy:zip-file)))
    (typeset-css::build-contents document)
    (typeset-css::build-citations document bibliography)
    (epub-footnotes document)
    (epub-index document)
    (prepare-xhtml document language css-names)
    ;; The mimetype file must come first, stored, not compressed.
    (add-entry zip "mimetype" (babel:string-to-octets "application/epub+zip" :encoding :ascii)
               :compression :store)
    (add-entry zip "META-INF/container.xml" (utf-8 *container-document*))
    (add-entry zip "OEBPS/content.opf"
               (utf-8 (package-document :title title :language language :identifier identifier
                                        :creator creator :modified modified
                                        :css-names css-names :font-names (mapcar #'car fonts)
                                        :mathml (plusp (length (clss:select "math" document))))))
    (add-entry zip "OEBPS/nav.xhtml" (utf-8 (navigation-document document title language)))
    (add-entry zip "OEBPS/content.xhtml" (utf-8 (xhtml-string document)))
    (loop for css-file in css-files
          for name in css-names
          do (add-entry zip (format nil "OEBPS/~A" name) css-file))
    (loop for (url . pathname) in fonts
          do (add-entry zip (format nil "OEBPS/~A" url) pathname))
    (zippy:compress-zip zip file :if-exists :supersede)
    file))
```

In `cl-typesetting.asd`, add `(:file "mathml")` to the components of `cl-typesetting/css`, after `references`, and to those of `cl-typesetting/tests`, after `book`.  Copy `DejaVuMathTeXGyre.ttf` into your fork's `tests/fonts/`, and in `tests/`, create `mathml.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

(in-package :typeset-tests)

(in-suite typesetting)

(defparameter *math-font-file*
  (asdf:system-relative-pathname "cl-typesetting" "tests/fonts/DejaVuMathTeXGyre.ttf")
  "A font with an OpenType MATH table, for the tests that need one.")

(test math-constants
  "The MATH table's constants are read as fractions of the em."
  (if (probe-file *math-font-file*)
      (let ((constants (typeset-css::read-math-constants *math-font-file*)))
        (is (= 4/5 (gethash :script-percent-scale-down constants)))
        (is (< 0.2 (gethash :axis-height constants) 0.3)))
      (skip "Copy DejaVuMathTeXGyre.ttf into tests/fonts/ to run this test.")))

(defun math-layout (mathml &key display (font (pdf:get-font "Times-Roman")))
  "Lay out MATHML, a string holding one math element, in FONT at 10 points."
  (let ((typeset-css::*math-font* font)
        (typeset-css::*math-italic-font* nil)
        (typeset-css::*math-size* 10)
        (typeset-css::*math-constants* nil)
        (typeset-css::*display-style* display))
    (typeset-css::layout-node (aref (clss:select "math" (plump:parse mathml)) 0))))

(test fractions
  "A fraction puts its numerator above the math axis and its denominator below."
  (let* ((layout (math-layout "<math><mfrac><mn>1</mn><mn>2</mn></mfrac></math>"))
         (texts (remove :rule (typeset-css::math-layout-ops layout) :key #'first)))
    (is (plusp (third (first texts))))
    (is (minusp (third (second texts))))
    (is (= 1 (count :rule (typeset-css::math-layout-ops layout) :key #'first)))))

(test scripts
  "A superscript is raised and set smaller."
  (let* ((ops (typeset-css::math-layout-ops
               (math-layout "<math><msup><mi>x</mi><mn>2</mn></msup></math>")))
         (sup (second ops)))
    (is (plusp (third sup)))
    (is (< (sixth sup) 10))))

(test limits
  "Limits go above and below an operator in display style, and beside it inline."
  (if (probe-file *math-font-file*)
      (let ((mathml "<math><munderover><mo>∑</mo><mi>i</mi><mi>n</mi></munderover></math>")
            (font (typeset-css::load-font-file *math-font-file*)))
        (flet ((limits (layout)
                 (rest (typeset-css::math-layout-ops layout))))
          ;; In display style, the limits are far above and below the
          ;; operator's baseline; inline, they're scripts, close to it,
          ;; and both start where the operator ends.
          (is (every (lambda (op) (> (abs (third op)) 10))
                     (limits (math-layout mathml :display t :font font))))
          (let ((scripts (limits (math-layout mathml :font font))))
            (is (every (lambda (op) (< (abs (third op)) 10)) scripts))
            (is (= (second (first scripts)) (second (second scripts)))))))
      (skip "Copy DejaVuMathTeXGyre.ttf into tests/fonts/ to run this test.")))

(test tables
  "A table lines its cells up in columns."
  (let* ((layout (math-layout "<math><mtable><mtr><mtd><mn>1</mn></mtd><mtd><mn>0</mn></mtd></mtr>
                                <mtr><mtd><mn>0</mn></mtd><mtd><mn>1</mn></mtd></mtr></mtable></math>"))
         (xs (mapcar #'second (typeset-css::math-layout-ops layout))))
    (is (= 2 (length (remove-duplicates xs :test #'=))))))

(test equation-references
  "target-counter() can find the number of an equation."
  (let* ((typeset-css::*stylesheets*
             (typeset-css::load-stylesheets
              (list "body { counter-reset: equation }
                     .eq { counter-increment: equation }
                     a.r::after { content: '(' target-counter(attr(href), equation) ')' }")))
           (typeset-css::*font-faces* '())
           (typeset-css::*page-rules* (typeset-css::document-page-rules typeset-css::*stylesheets*))
           (pages (typeset-css::layout-pages
                   "<html><body><p>See <a class='r' href='#e'></a>.</p>
                    <div class='eq'><math display='block'><mi>a</mi></math></div>
                    <div class='eq' id='e'><math display='block'><mi>b</mi></math></div></body></html>"
                   '())))
      (is (string= "See (2)." (first (page-lines (first pages)))))))
```

#### Mathematics in the Report

The report's Measurements section can say what its table shows, as a formula, and its Focusing and Control section how the fields of several coils add up; the figures in the table change a little, in their last digits, to fit the formula exactly.

##### In the File

Copy `DejaVuMathTeXGyre.ttf` into `~/ledbetter/fonts/`.  In `report.md`, replace the second paragraph of Focusing and Control with these:

```markdown
The answer came from an old idea: the field can be shaped by the arrangement of the coils that produce it, much as a beam of light can be shaped by a lens.  A pair of {{coils}} set at the right angle to each other produces a field that is strong along one line and weak everywhere else [@calhoun-coils].  With more coils, their fields simply add, so that the field of <math><mi>n</mi></math> coils is

<div class="equation" id="eq-coils"><math display="block"><mi>F</mi><mo>=</mo><munderover><mo>∑</mo><mrow><mi>i</mi><mo>=</mo><mn>1</mn></mrow><mi>n</mi></munderover><msub><mi>F</mi><mi>i</mi></msub></math></div>

where <math><msub><mi>F</mi><mi>i</mi></msub></math> is the field of the <math><mi>i</mi></math>th coil alone.  With a third coil, the line can be moved without moving the apparatus.  The present apparatus can direct the field at a point some distance away, choose the form it takes there, and change either in less time than it takes to describe.
```

Replace the table's figures:

```markdown
<figure class="table">
<pre>
Distance (ft)   Power 50%   Power 100%
      5            0.48        0.96
     10            0.46        0.92
     20            0.43        0.86
     40            0.38        0.75
</pre>
<figcaption>Table 1.  Strength of the focused field, relative to its strength at the apparatus.</figcaption>
```

And replace the paragraph after the table with these:

```markdown
The figures fit a simple formula closely.  If <math><mi>P</mi></math> is the fraction of full power, and <math><mi>d</mi></math> the distance, the strength is

<div class="equation" id="eq-strength"><math display="block"><mi>S</mi><mo>=</mo><mfrac><mi>P</mi><mrow><mn>1</mn><mo>+</mo><mi>d</mi><mo>/</mo><msub><mi>d</mi><mn>0</mn></msub></mrow></mfrac></math></div>

where <math><msub><mi>d</mi><mn>0</mn></msub></math>, the distance at which the strength halves, is about 120 feet for the focused field.

The strength of the field at a given distance depends on the {{power supplied|power supply}} to the apparatus, and rises with it almost exactly in proportion, up to the limit of the present supply.  Doubling the power doubles the strength of the field at every distance the laboratory has measured, as equation <a class="equation-ref" href="#eq-strength"></a> says.  How far that proportion holds beyond the present supply is not known, and the laboratory has no way of finding out without a larger supply than the Citadel can provide.
```

At the end of `report.css`, add the math font and the rules for equations:

```css
@font-face {
  font-family: "DejaVu Math TeX Gyre";
  src: url("fonts/DejaVuMathTeXGyre.ttf");
}

/* Mathematics */

math {
  font-family: "DejaVu Math TeX Gyre", math;
}

mi {
  font-family: "DejaVu Serif", serif;
}

body {
  counter-reset: equation;
}

.equation {
  counter-increment: equation;
}

@media print {
  .equation math::before {
    content: leader(" ");
  }

  .equation math::after {
    content: leader(" ") "(" counter(equation) ")";
  }

  a.equation-ref::after {
    content: "(" target-counter(attr(href), equation) ")";
  }
}

.equation + p {
  text-indent: 0;
}
```

Every identifier is set in DejaVu Serif, and a single letter in its italic, as MathML Core sets it, since cl-pdf can only reach the characters in Unicode's Basic Multilingual Plane, and the mathematical italic letters that a math font has for identifiers are outside it.  The equation number goes after a leader of spaces, which pushes it to the right margin, and only in print, inside `@media print`, since an e-reader sets the equation by itself.

##### In the REPL

```lisp
(load "publish.lisp")

(setf tt-book:*epubcheck-command*
      (list "java" "-jar" (namestring (merge-pathnames "epubcheck-5.4.0/epubcheck.jar"
                                                       (user-homedir-pathname)))))

(tt-css::read-math-constants "fonts/DejaVuMathTeXGyre.ttf")

(let ((constants (tt-css::read-math-constants "fonts/DejaVuMathTeXGyre.ttf")))
  (list (gethash :axis-height constants)
        (gethash :script-percent-scale-down constants)
        (gethash :fraction-rule-thickness constants)))
```

##### What You Should See

```lisp
* (load "publish.lisp")
To load "cl-typesetting/book":
  Load 1 ASDF system:
    cl-typesetting/book
; Loading "cl-typesetting/book"
..................................................
[package iterate-conditions]......................
[package iterate].................................
[package zpb-ttf].................................
[package pdf].....................................
[package typeset].................................
[package cl-typesetting-hyphen]...................
[package array-utils].............................
[package trivial-indent]..........................
[package documentation-utils].....................
[package plump-lexer].............................
[package plump-dom]...............................
[package plump-parser]............................
[package plump]...................................
[package clss]....................................
[package typeset-css].............................
[package alexandria]..............................
[package alexandria-2]............................
[package trivial-with-current-source-form]........
[package esrap]...................................
[package split-sequence]..........................
[package 3bmd-grammar]............................
[package 3bmd-ext]................................
[package 3bmd]....................................
..................................................
[package cl-ppcre]................................
..................................................
[package babel-encodings].........................
[package babel]...................................
..................................................
[package cffi-sys]................................
[package cffi-features]...........................
[package cffi]....................................
..................................................
[package org.shirakumo.file-attributes]...........
[package pathname-utils]..........................
[package org.shirakumo.filesystem-utils]..........
[package nibbles].................................
[package mmap]....................................
[package 3bz].....................................
..................................................
[package impl-specific-gray]......................
[package trivial-gray-streams]....................
[package salza2]..................................
[package org.shirakumo.zippy].....................
..................................................
[package typeset-book]...
T

* (setf tt-book:*epubcheck-command*
        (list "java" "-jar" (namestring (merge-pathnames "epubcheck-5.4.0/epubcheck.jar"
                                                         (user-homedir-pathname)))))
("java" "-jar" "/home/you/epubcheck-5.4.0/epubcheck.jar")

* (tt-css::read-math-constants "fonts/DejaVuMathTeXGyre.ttf")
#<HASH-TABLE :TEST EQL :COUNT 56 {12086BB3D3}>

* (let ((constants (tt-css::read-math-constants "fonts/DejaVuMathTeXGyre.ttf")))
    (list (gethash :axis-height constants)
          (gethash :script-percent-scale-down constants)
          (gethash :fraction-rule-thickness constants)))
(11/40 4/5 8/125)
```

DejaVu Math TeX Gyre's math axis is 11/40 of an em above the baseline, its scripts are set at 4/5 of the size of the text around them, and its fraction rules are 8/125 of an em thick, which is about 0.6 points at the report's 9.5-point type.

```lisp
(tt-book:publish *report*)

(asdf:test-system "cl-typesetting")
```

##### What You Should See

```lisp
* (tt-book:publish *report*)
NIL
T
"Validating using EPUB version 3.4 rules.
No errors or warnings detected.
Messages: 0 fatals / 0 errors / 0 warnings / 0 infos

EPUBCheck completed
"

* (asdf:test-system "cl-typesetting")

Running test suite TYPESETTING
 Running test NO-TEXT-IS-LOST .
 Running test FIRST-FIT-BREAKS .
 Running test OPTIMAL-KEEPS-TEXT .
 Running test OPTIMAL-IS-MORE-EVEN .
 Running test TOKENS ...
 Running test COMMENTS-AND-LINE-ENDINGS ..
 Running test DECLARATIONS ..
 Running test SPECIFICITY ..
 Running test CASCADE ...
 Running test INHERITANCE-AND-UNITS ....
 Running test BLOCKS ..
 Running test HYPHENATION-MODES ...
 Running test HYPHENATION-EXCEPTIONS .
 Running test LANGUAGES-BY-TAG ....
 Running test HYPHENATE-LIMIT-LINES ..
 Running test LIGATURES ...
 Running test NO-LIGATURE-ACROSS-A-HYPHENATION-POINT .
 Running test FONT-FACES ..
 Running test SMALL-CAPS .
 Running test TRUETYPE-DESCENDERS .
 Running test PAGE-SIZES .....
 Running test PAGE-SELECTORS ....
 Running test MARGIN-BOXES .
 Running test COUNTER-STYLES .
 Running test NAMED-PAGES-AND-PAGE-NUMBERS ...
 Running test NAMED-STRINGS .
 Running test GENERATED-CONTENT .
 Running test WIDOWS-AND-ORPHANS ...
 Running test FORCED-BREAKS ...
 Running test HEADINGS-STAY-WITH-WHAT-FOLLOWS ......
 Running test FOOTNOTES ...
 Running test TOP-FLOATS ..
 Running test BALANCED-COLUMNS .
 Running test PREFORMATTED-TEXT ..
 Running test TARGET-COUNTER-AND-LEADERS ...
 Running test PAGE-RANGES .
 Running test CONTENTS .
 Running test CITATIONS ..
 Running test INDEX-TERMS .
 Running test REFERENCES-SETTLE ..
 Running test MEDIA-QUERIES .
 Running test MARKUP-EXTENSIONS ....
 Running test FENCED-DIVS ..
 Running test FILL-TEMPLATE ..
 Running test EPUB-CONTAINER .....
 Running test PRINT-CHECKS ..
 Running test MARGIN-BOX-FONTS-ARE-CHECKED .
 Running test EPUB-CHECK-WITHOUT-EPUBCHECK ..
 Running test MATH-CONSTANTS ..
 Running test FRACTIONS ...
 Running test SCRIPTS ..
 Running test LIMITS ...
 Running test TABLES .
 Running test EQUATION-REFERENCES .
 Did 117 checks.
    Pass: 117 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

Open the PDF, and find the two equations, numbered (1) and (2), and the reference to equation (2) in the text after it.  Then open the EPUB in an e-reader that supports MathML, and compare its equations with yours.

<ul class="pager">
  <li class="previous"><a href="/book/3-02-03-ledbetter-report/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-02-05-tex-notation/">Next &raquo;</a><li>
</ul>
