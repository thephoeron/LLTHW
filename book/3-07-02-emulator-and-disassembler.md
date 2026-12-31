<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-07-00-binary-analysis/">Binary Analysis and Emulation</a></li>
  <li class="active">An Emulator and Disassembler</li>
</ol>

## Project 3.7.2

# An Emulator and Disassembler

<!-- Every transcript below was replayed on 2026-12-31 with SBCL 2.7.0 and the 2026-12-26 Quicklisp dist, on Ubuntu 24.04 with GCC 13.3, cc65 2.19 from Ubuntu's package, and Capstone 5.0.9 built from source, as an ordinary user, each stage against a snapshot of the project as it stands at the end of that stage, Stages 1 and 2 with an empty ASDF cache, and the rest with the cache that the stage before them left, as yours will be.  Ubuntu's sim65 2.19 calls itself V2.18, both in its --version and in what cc65 writes into its output, and where this Project depends on it, it behaves as the source of the V2.19 tag does.  Klaus Dormann's functional tests were cloned from GitHub at commit 7954e2d, of 2020-01-05.  Installing Capstone 5 on macOS and Windows is TODO(verify); nothing else in this Project depends on the platform, apart from the ELF files, which are Linux's.  Object addresses, times, and the dots that Quicklisp prints while it loads, will be different on your computer. -->

In *Double Star*, the actor Lorenzo Smythe is hired to stand in for the politician John Joseph Bonforte, and he's good enough at it that the people around Bonforte can't tell them apart.  An emulator does the same thing for a processor: it reads the same octets that the processor would have read, and does the same thing with each of them, so well that a program can't tell the difference.  In this Project, you'll build one, `lorenzo`, for the MOS 6502, with a disassembler and a debugger of its own, and on the way, take apart programs for a processor that's much too complicated to emulate by hand.

You'll start with the file formats that compiled programs come in, and read an x86-64 program compiled by GCC into its sections and symbols.  Then you'll disassemble its functions through Capstone, and see why nobody decodes x86-64 by hand.  The 6502 is a different matter: it has 151 opcodes, which fit in one table, and from that table you'll build a disassembler, and then the emulator itself.  Before Lorenzo runs anything else, a test written by Klaus Dormann will run every one of the 6502's instructions on it, in every addressing mode, and stop at a known address only if all of them were right.  After that, Lorenzo will run C programs compiled with cc65, as cc65's own simulator runs them; you'll learn to recognize what two compilers leave behind in their output; and you'll finish with Penny, a debugger that shows you a program one instruction at a time.

### Requirements

* A reader for the ELF format, which takes a compiled program apart into its header, its sections and its symbols, with a hex dump of any of them
* A disassembler for x86-64, through Capstone, which uses the ELF reader's symbols to find each function
* Lorenzo, an emulator of the MOS 6502, with a disassembler of its own for the 6502's instructions, checked against cc65's da65
* Every 6502 instruction proven correct by Klaus Dormann's functional test, before anything else runs on Lorenzo
* C programs compiled with cc65 running on Lorenzo, as they run on cc65's own simulator, sim65
* Recognizing the patterns that a compiler leaves in its output: cc65's runtime and calling convention on the 6502, and GCC's function prologues at different levels of optimization on x86-64
* Penny, a debugger, with breakpoints, stepping, the registers, the code around the current instruction, and memory

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp.
* Open source: **cl-capstone** (MIT), from GrammaTech, with **Capstone** 5 (BSD 3-Clause) installed; **nibbles** (BSD 3-Clause), for reading binary formats; **bit-smasher** (MIT), for octets and hexadecimal; **FiveAM** (BSD), for the tests; and **cl-6502** (BSD), for comparison, in Stage 5.
* Outside Lisp: **cc65** (zlib), the C compiler, assembler and linker for the 6502, with its disassembler, **da65**, and its simulator, **sim65**; **GCC**, with the GNU Binutils' `readelf` and `objdump`, for an x86-64 program to take apart; and **Klaus Dormann's 6502 functional tests** (GPL-3), which you download, and which aren't copied into the project.

Every Lisp library is in Quicklisp.  You'll keep the project in `~/quicklisp/local-projects/lorenzo/`.

### Building It

#### Stage 1: Reading Binary Formats

A compiled program is a file of octets, and the first thing to know about any file of octets is how to read a number out of it.  A number that needs more than one octet can be stored with its least significant octet first, *little-endian*, as the x86 and the 6502 both store them, or with its most significant octet first, *big-endian*, as network protocols and many older processors do; the four octets `01 00 00 00` are 1 to the first, and 16,777,216 to the second.  Chapter 1.25 worked with octets and bits; **nibbles** reads 16-, 32- and 64-bit numbers out of a vector of octets in either order, with functions such as `nibbles:ub32ref/le`, which SBCL compiles into a single instruction.

The format that Linux, the BSDs and most other Unix-like systems use for programs, libraries and object files is ELF, the Executable and Linkable Format.  An ELF file starts with a header of 64 octets, for a 64-bit file, that says what kind of file it is, which processor it's for, where its program starts, and where to find its table of *section headers*.  Each section has a name and a type: `.text` holds the machine code, `.rodata` the constants, `.data` the variables, `.symtab` the symbol table, which names each function and variable with its address and size, and `.strtab` and `.shstrtab` the names themselves, as strings that end in a zero octet.  The reader that you'll write reads only what Lorenzo needs: the header's type, machine and entry point, every section header, and the symbol table, and only from 64-bit, little-endian files, which covers x86-64 and 64-bit ARM on Linux.

##### In the File

Make a folder called `lorenzo` in `~/quicklisp/local-projects/`, with folders called `src`, `tests` and `samples` inside it.  The first thing to take apart is a small C program, which counts the words in three lines of a speech.  Create `samples/speech.c`:

```c
/* speech.c: a small C program for Lorenzo's ELF reader to take apart. */

#include <stdio.h>

static const char *speeches[] = {
  "Fellow citizens of the Empire",
  "The Expansionist Party stands for",
  "Mars has the same rights as Earth",
};

int count_words (const char *text)
{
  int words = 0, inside = 0;

  for (; *text; text++) {
    if (*text == ' ')
      inside = 0;
    else if (!inside) {
      inside = 1;
      words++;
    }
  }
  return words;
}

int main (void)
{
  int total = 0;

  for (int i = 0; i < 3; i++) {
    int n = count_words (speeches[i]);
    printf ("%d: %s (%d words)\n", i + 1, speeches[i], n);
    total += n;
  }
  printf ("%d words in all\n", total);
  return 0;
}
```

Create `lorenzo.asd`:

```lisp
;;;; lorenzo.asd

(asdf:defsystem "lorenzo"
  :description "Binary analysis, and an emulator, disassembler and debugger for the MOS 6502."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("nibbles" "bit-smasher")
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "octets")
                             (:file "elf"))))
  :in-order-to ((test-op (test-op "lorenzo/tests"))))

(asdf:defsystem "lorenzo/tests"
  :description "Tests for Lorenzo."
  :depends-on ("lorenzo" "fiveam")
  :serial t
  :components ((:module "tests"
                :components ((:file "package")
                             (:file "elf"))))
  :perform (test-op (operation component)
             (declare (ignore operation component))
             (unless (uiop:symbol-call :fiveam :run!
                                       (uiop:find-symbol* :lorenzo :lorenzo/tests))
               (error "Lorenzo's tests failed."))))
```

Create `src/package.lisp`:

```lisp
;;;; src/package.lisp

(defpackage #:lorenzo
  (:use #:cl)
  (:export
   ;; Octets
   #:read-octets
   #:hexdump
   ;; ELF
   #:elf-error
   #:read-elf
   #:elf-file
   #:elf-type
   #:elf-machine
   #:elf-entry
   #:elf-sections
   #:elf-symbols
   #:section
   #:section-name
   #:section-type
   #:section-address
   #:section-offset
   #:section-size
   #:find-section
   #:section-octets
   #:elf-symbol
   #:symbol-name-of
   #:symbol-value-of
   #:symbol-size
   #:symbol-kind
   #:find-elf-symbol
   #:function-symbols))
```

Create `src/octets.lisp`, with a function that reads a whole file into a vector of octets, and a hex dump in the same format as `hexdump -C`, which **bit-smasher** turns into hexadecimal sixteen octets at a time:

```lisp
;;;; src/octets.lisp
;;;;
;;;; Reading a file as octets, and printing octets as a hex dump.

(in-package #:lorenzo)

(deftype octets ()
  "A vector of octets, as nibbles reads them."
  '(simple-array (unsigned-byte 8) (*)))

(defun read-octets (path)
  "Return the contents of the file at PATH as a vector of octets."
  (with-open-file (stream path :element-type '(unsigned-byte 8))
    (let ((octets (make-array (file-length stream) :element-type '(unsigned-byte 8))))
      (read-sequence octets stream)
      octets)))

(defun printable (octet)
  "Return the character for OCTET in a hex dump: itself if it's printable ASCII, and a dot if it isn't."
  (if (<= 32 octet 126)
      (code-char octet)
      #\.))

(defun hexdump (octets &key (start 0) (end (length octets)) (address start) (stream *standard-output*))
  "Print the octets of OCTETS from START to END on STREAM, sixteen to a line, each line starting with its ADDRESS, as hexdump -C does."
  (loop for line from start below end by 16
        for line-end = (min end (+ line 16))
        for chunk = (subseq octets line line-end)
        for hex = (bit-smasher:octets->hex chunk)
        do (format stream "~(~8,'0x~)  ~{~a~^ ~}~vt |~a|~%"
                   (+ address (- line start))
                   (loop for i from 0 below (length hex) by 2
                         collect (subseq hex i (+ i 2))
                         when (= i 14) collect "")
                   59
                   (map 'string #'printable chunk))))
```

Create `src/elf.lisp`.  Every offset in it comes from the ELF specification, the System V Application Binary Interface, and the layout is the same for every 64-bit ELF file: the section headers start at the offset in the header's `e_shoff` field, at `#x28`, and each one is 64 octets long; and each symbol is 24 octets, with its name as an offset into the string table that its section links to.

```lisp
;;;; src/elf.lisp
;;;;
;;;; A reader for 64-bit, little-endian ELF files: the header, the
;;;; section headers and their names, and the symbol table.

(in-package #:lorenzo)

(define-condition elf-error (error)
  ((path :initarg :path :reader elf-error-path)
   (reason :initarg :reason :reader elf-error-reason))
  (:report (lambda (condition stream)
             (format stream "~a isn't an ELF file that Lorenzo can read: ~a."
                     (elf-error-path condition) (elf-error-reason condition))))
  (:documentation "Signalled when a file isn't a 64-bit, little-endian ELF file."))

(defclass elf-file ()
  ((path :initarg :path :reader elf-path)
   (octets :initarg :octets :reader elf-octets)
   (type :initarg :type :reader elf-type)
   (machine :initarg :machine :reader elf-machine)
   (entry :initarg :entry :reader elf-entry)
   (sections :initarg :sections :reader elf-sections)
   (symbols :initarg :symbols :reader elf-symbols))
  (:documentation "An ELF file: its octets, the fields of its header that Lorenzo uses, its sections and its symbols."))

(defclass section ()
  ((name :initarg :name :accessor section-name)
   (name-offset :initarg :name-offset :reader section-name-offset)
   (type :initarg :type :reader section-type)
   (address :initarg :address :reader section-address)
   (offset :initarg :offset :reader section-offset)
   (size :initarg :size :reader section-size)
   (link :initarg :link :reader section-link)
   (entry-size :initarg :entry-size :reader section-entry-size))
  (:documentation "One section of an ELF file, from its section header."))

(defclass elf-symbol ()
  ((name :initarg :name :reader symbol-name-of)
   (value :initarg :value :reader symbol-value-of)
   (size :initarg :size :reader symbol-size)
   (kind :initarg :kind :reader symbol-kind))
  (:documentation "One entry of an ELF symbol table: a name, the address it stands for, its size, and its kind."))

(defmethod print-object ((section section) stream)
  (print-unreadable-object (section stream :type t)
    (format stream "~a ~(~a~) at #x~(~x~), ~d octets"
            (section-name section) (section-type section)
            (section-address section) (section-size section))))

(defmethod print-object ((symbol elf-symbol) stream)
  (print-unreadable-object (symbol stream :type t)
    (format stream "~a ~(~a~) at #x~(~x~), ~d octets"
            (symbol-name-of symbol) (symbol-kind symbol)
            (symbol-value-of symbol) (symbol-size symbol))))

(defparameter *elf-types*
  '((0 . :none) (1 . :relocatable) (2 . :executable) (3 . :shared) (4 . :core))
  "The values of the header's e_type field.  A position-independent executable is :SHARED, as it is DYN to readelf.")

(defparameter *elf-machines*
  '((3 . :x86) (40 . :arm) (62 . :x86-64) (183 . :aarch64) (243 . :risc-v))
  "Some values of the header's e_machine field.")

(defparameter *section-types*
  '((0 . :null) (1 . :progbits) (2 . :symtab) (3 . :strtab) (4 . :rela)
    (5 . :hash) (6 . :dynamic) (7 . :note) (8 . :nobits) (9 . :rel)
    (11 . :dynsym) (14 . :init-array) (15 . :fini-array)
    (#x6ffffff6 . :gnu-hash) (#x6ffffffe . :gnu-verneed) (#x6fffffff . :gnu-versym))
  "Some values of a section header's sh_type field.")

(defparameter *symbol-kinds*
  '((0 . :notype) (1 . :object) (2 . :function) (3 . :section) (4 . :file))
  "The values of the low four bits of a symbol's st_info field.")

(defun lookup (value table)
  "Return what VALUE stands for in TABLE, an association list, or VALUE itself if it isn't there."
  (or (cdr (assoc value table)) value))

(defun c-string (octets start)
  "Return the string that starts at START in OCTETS and ends before the next zero octet."
  (let ((end (position 0 octets :start start)))
    (map 'string #'code-char (subseq octets start end))))

(defun check-header (octets path)
  "Signal an ELF-ERROR unless OCTETS start with the header of a 64-bit, little-endian ELF file."
  (flet ((fail (reason)
           (error 'elf-error :path path :reason reason)))
    (unless (and (> (length octets) 64)
                 (equalp (subseq octets 0 4) #(#x7f #x45 #x4c #x46)))
      (fail "it doesn't start with the ELF magic number"))
    (unless (= (aref octets 4) 2)
      (fail "it's a 32-bit ELF file"))
    (unless (= (aref octets 5) 1)
      (fail "it's big-endian"))))

(defun read-section-header (octets offset)
  "Return the section whose 64-octet header starts at OFFSET in OCTETS, without its name."
  (make-instance 'section
                 :name nil
                 :name-offset (nibbles:ub32ref/le octets offset)
                 :type (lookup (nibbles:ub32ref/le octets (+ offset 4)) *section-types*)
                 :address (nibbles:ub64ref/le octets (+ offset 16))
                 :offset (nibbles:ub64ref/le octets (+ offset 24))
                 :size (nibbles:ub64ref/le octets (+ offset 32))
                 :link (nibbles:ub32ref/le octets (+ offset 40))
                 :entry-size (nibbles:ub64ref/le octets (+ offset 56))))

(defun read-sections (octets)
  "Return a vector of the sections in OCTETS, each named from the section header string table."
  (let* ((table-offset (nibbles:ub64ref/le octets #x28))
         (header-size (nibbles:ub16ref/le octets #x3a))
         (count (nibbles:ub16ref/le octets #x3c))
         (names-index (nibbles:ub16ref/le octets #x3e))
         (sections (coerce (loop for i from 0 below count
                                 collect (read-section-header
                                          octets (+ table-offset (* i header-size))))
                           'vector))
         (names (aref sections names-index)))
    (loop for section across sections
          do (setf (section-name section)
                   (c-string octets (+ (section-offset names)
                                       (section-name-offset section)))))
    sections))

(defun read-symbols (octets sections table)
  "Return a list of the symbols in TABLE, a symbol table section, each named from the string table that TABLE links to."
  (let ((strings (aref sections (section-link table))))
    (loop for offset from (section-offset table)
            below (+ (section-offset table) (section-size table))
              by (section-entry-size table)
          collect (make-instance 'elf-symbol
                                 :name (c-string octets (+ (section-offset strings)
                                                           (nibbles:ub32ref/le octets offset)))
                                 :kind (lookup (ldb (byte 4 0) (aref octets (+ offset 4)))
                                               *symbol-kinds*)
                                 :value (nibbles:ub64ref/le octets (+ offset 8))
                                 :size (nibbles:ub64ref/le octets (+ offset 16))))))

(defun read-elf (path)
  "Read the ELF file at PATH, and return it as an ELF-FILE."
  (let ((octets (read-octets path)))
    (check-header octets path)
    (let* ((sections (read-sections octets))
           (symtab (find :symtab sections :key #'section-type)))
      (make-instance 'elf-file
                     :path path
                     :octets octets
                     :type (lookup (nibbles:ub16ref/le octets #x10) *elf-types*)
                     :machine (lookup (nibbles:ub16ref/le octets #x12) *elf-machines*)
                     :entry (nibbles:ub64ref/le octets #x18)
                     :sections sections
                     :symbols (and symtab (read-symbols octets sections symtab))))))

(defun find-section (elf name)
  "Return the section of ELF called NAME, or NIL if there isn't one."
  (find name (elf-sections elf) :key #'section-name :test #'string=))

(defun section-octets (elf section)
  "Return the octets of SECTION, a section of ELF."
  (subseq (elf-octets elf) (section-offset section)
          (+ (section-offset section) (section-size section))))

(defun find-elf-symbol (elf name)
  "Return ELF's symbol called NAME, or NIL if there isn't one."
  (find name (elf-symbols elf) :key #'symbol-name-of :test #'string=))

(defun function-symbols (elf)
  "Return ELF's symbols for the functions defined in the file itself, in the order of their addresses."
  (sort (remove-if-not (lambda (symbol)
                         (and (eq (symbol-kind symbol) :function)
                              (plusp (symbol-value-of symbol))
                              (plusp (symbol-size symbol))))
                       (elf-symbols elf))
        #'< :key #'symbol-value-of))
```

The tests need a small helper of their own, to find the samples.  Create `tests/package.lisp`:

```lisp
;;;; tests/package.lisp

(defpackage #:lorenzo/tests
  (:use #:cl #:lorenzo #:fiveam)
  (:export #:lorenzo))

(in-package #:lorenzo/tests)

(def-suite lorenzo
  :description "All of Lorenzo's tests.")

(defun sample (name)
  "Return the pathname of NAME in Lorenzo's samples folder."
  (asdf:system-relative-pathname "lorenzo" (format nil "samples/~a" name)))
```

Create `tests/elf.lisp`:

```lisp
;;;; tests/elf.lisp

(in-package #:lorenzo/tests)

(in-suite lorenzo)

(test hexdump-format
  "A hex dump has hexdump -C's columns."
  (is (string= (format nil "00000010  4c 6f 72 65 6e 7a 6f 00                           |Lorenzo.|~%")
               (with-output-to-string (stream)
                 (hexdump (map '(vector (unsigned-byte 8)) #'char-code
                               (format nil "Lorenzo~c" (code-char 0)))
                          :address #x10 :stream stream)))))

(test not-elf
  "A file that isn't ELF is refused."
  (signals elf-error (read-elf (sample "speech.c"))))

(test read-speech
  "The ELF reader finds speech-O0's sections and functions, as readelf does."
  (let ((elf (read-elf (sample "speech-O0"))))
    (is (eq :x86-64 (elf-machine elf)))
    (is (eq :progbits (section-type (find-section elf ".text"))))
    (is (equal '("_start" "count_words" "main")
               (mapcar #'symbol-name-of (function-symbols elf))))))
```

##### On the Command Line

Compile the sample twice, without optimization and with it, from the project's folder, and run it:

```bash
$ cd samples && gcc -O0 -o speech-O0 speech.c && gcc -O2 -o speech-O2 speech.c && ./speech-O0
```

##### In the REPL

```lisp
(ql:quickload "lorenzo")

(in-package :lorenzo)

(defparameter *samples* (asdf:system-relative-pathname "lorenzo" "samples/"))

(defparameter *speech* (read-elf (merge-pathnames "speech-O0" *samples*)))

(values (elf-type *speech*) (elf-machine *speech*) (format nil "#x~(~x~)" (elf-entry *speech*)))

(subseq (elf-sections *speech*) 12 19)

(function-symbols *speech*)

(let ((rodata (find-section *speech* ".rodata")))
  (hexdump (section-octets *speech* rodata) :address (section-address rodata)))

(read-elf (merge-pathnames "speech.c" *samples*))
```

Compare what Lorenzo found with what the Binutils find in the same file:

```bash
$ readelf -S -W samples/speech-O0 | sed -n '17,23p'
$ readelf -s -W samples/speech-O0 | grep 'FUNC.*1[0-9]'
$ hexdump -C -s 0x2000 -n 48 samples/speech-O0
```

Then run the tests:

```lisp
(ql:quickload "lorenzo/tests")

(asdf:test-system "lorenzo")
```

##### What You Should See

```
$ cd samples && gcc -O0 -o speech-O0 speech.c && gcc -O2 -o speech-O2 speech.c && ./speech-O0
1: Fellow citizens of the Empire (5 words)
2: The Expansionist Party stands for (5 words)
3: Mars has the same rights as Earth (7 words)
17 words in all

* (ql:quickload "lorenzo")
To load "lorenzo":
  Load 1 ASDF system:
    lorenzo
; Loading "lorenzo"
[package nibbles].................................
[package base58]..................................
[package cl-base64]...............................
[package bit-smasher].............................
[package lorenzo].
("lorenzo")

* (in-package :lorenzo)
#<PACKAGE "LORENZO">

* (defparameter *samples* (asdf:system-relative-pathname "lorenzo" "samples/"))
*SAMPLES*

* (defparameter *speech* (read-elf (merge-pathnames "speech-O0" *samples*)))
*SPEECH*

* (values (elf-type *speech*) (elf-machine *speech*) (format nil "#x~(~x~)" (elf-entry *speech*)))
:SHARED
:X86-64
"#x1060"

* (subseq (elf-sections *speech*) 12 19)
#(#<SECTION .init progbits at #x1000, 27 octets>
  #<SECTION .plt progbits at #x1020, 32 octets>
  #<SECTION .plt.got progbits at #x1040, 16 octets>
  #<SECTION .plt.sec progbits at #x1050, 16 octets>
  #<SECTION .text progbits at #x1060, 488 octets>
  #<SECTION .fini progbits at #x1248, 13 octets>
  #<SECTION .rodata progbits at #x2000, 150 octets>)

* (function-symbols *speech*)
(#<ELF-SYMBOL _start function at #x1060, 38 octets>
 #<ELF-SYMBOL count_words function at #x1149, 86 octets>
 #<ELF-SYMBOL main function at #x119f, 169 octets>)

* (let ((rodata (find-section *speech* ".rodata")))
    (hexdump (section-octets *speech* rodata) :address (section-address rodata)))
00002000  01 00 02 00 00 00 00 00  46 65 6c 6c 6f 77 20 63  |........Fellow c|
00002010  69 74 69 7a 65 6e 73 20  6f 66 20 74 68 65 20 45  |itizens of the E|
00002020  6d 70 69 72 65 00 00 00  54 68 65 20 45 78 70 61  |mpire...The Expa|
00002030  6e 73 69 6f 6e 69 73 74  20 50 61 72 74 79 20 73  |nsionist Party s|
00002040  74 61 6e 64 73 20 66 6f  72 00 00 00 00 00 00 00  |tands for.......|
00002050  4d 61 72 73 20 68 61 73  20 74 68 65 20 73 61 6d  |Mars has the sam|
00002060  65 20 72 69 67 68 74 73  20 61 73 20 45 61 72 74  |e rights as Eart|
00002070  68 00 25 64 3a 20 25 73  20 28 25 64 20 77 6f 72  |h.%d: %s (%d wor|
00002080  64 73 29 0a 00 25 64 20  77 6f 72 64 73 20 69 6e  |ds)..%d words in|
00002090  20 61 6c 6c 0a 00                                 | all..|
NIL

$ readelf -S -W samples/speech-O0 | sed -n '17,23p'
  [12] .init             PROGBITS        0000000000001000 001000 00001b 00  AX  0   0  4
  [13] .plt              PROGBITS        0000000000001020 001020 000020 10  AX  0   0 16
  [14] .plt.got          PROGBITS        0000000000001040 001040 000010 10  AX  0   0 16
  [15] .plt.sec          PROGBITS        0000000000001050 001050 000010 10  AX  0   0 16
  [16] .text             PROGBITS        0000000000001060 001060 0001e8 00  AX  0   0 16
  [17] .fini             PROGBITS        0000000000001248 001248 00000d 00  AX  0   0  4
  [18] .rodata           PROGBITS        0000000000002000 002000 000096 00   A  0   0  8

$ readelf -s -W samples/speech-O0 | grep 'FUNC.*1[0-9]'
     4: 0000000000001090     0 FUNC    LOCAL  DEFAULT   16 deregister_tm_clones
     5: 00000000000010c0     0 FUNC    LOCAL  DEFAULT   16 register_tm_clones
     6: 0000000000001100     0 FUNC    LOCAL  DEFAULT   16 __do_global_dtors_aux
     9: 0000000000001140     0 FUNC    LOCAL  DEFAULT   16 frame_dummy
    19: 0000000000001149    86 FUNC    GLOBAL DEFAULT   16 count_words
    24: 0000000000001248     0 FUNC    GLOBAL HIDDEN    17 _fini
    31: 0000000000001060    38 FUNC    GLOBAL DEFAULT   16 _start
    33: 000000000000119f   169 FUNC    GLOBAL DEFAULT   16 main
    37: 0000000000001000     0 FUNC    GLOBAL HIDDEN    12 _init

$ hexdump -C -s 0x2000 -n 48 samples/speech-O0
00002000  01 00 02 00 00 00 00 00  46 65 6c 6c 6f 77 20 63  |........Fellow c|
00002010  69 74 69 7a 65 6e 73 20  6f 66 20 74 68 65 20 45  |itizens of the E|
00002020  6d 70 69 72 65 00 00 00  54 68 65 20 45 78 70 61  |mpire...The Expa|
00002030

* (read-elf (merge-pathnames "speech.c" *samples*))
;; Error (ELF-ERROR): /home/you/quicklisp/local-projects/lorenzo/samples/speech.c isn't an ELF file that Lorenzo can read: it doesn't start with the ELF magic number.

* (ql:quickload "lorenzo/tests")
To load "lorenzo/tests":
  Load 1 ASDF system:
    lorenzo/tests
; Loading "lorenzo/tests"
[package alexandria]..............................
[package alexandria-2]............................
[package net.didierverna.asdf-flv]................
[package trivial-backtrace].......................
[package it.bese.fiveam]..........................
[package lorenzo/tests].
("lorenzo/tests")

* (asdf:test-system "lorenzo")

Running test suite LORENZO
 Running test HEXDUMP-FORMAT .
 Running test NOT-ELF .
 Running test READ-SPEECH ...
 Did 5 checks.
    Pass: 5 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

Every section that Lorenzo found is where `readelf` says it is, with the same size, and the hex dump is the same as `hexdump`'s.  The program is `:shared`, which is what `readelf` calls `DYN`: GCC on Ubuntu builds a position-independent executable by default, which the kernel can load at any address, so its addresses, starting from `#x1000`, are offsets from wherever it's loaded.  The `.rodata` section holds the three lines of the speech, and the two format strings for `printf`, as you'd expect; you could find them with `strings` too, but now you know which section they're in, and where it's loaded.  Of the symbols, Lorenzo keeps only the functions that have a size, so the ones that GCC's start-up code adds without one, such as `frame_dummy`, are left out.

#### Stage 2: Disassembling with Capstone

The ELF reader can find a function's octets, but it can't say what they mean.  On x86-64, that's a hard question.  Its instructions are anything from 1 to 15 octets long; an instruction can start with several *prefixes*, which change its operand size, its segment or its repetition; the same opcode can mean different things depending on the octets that follow it, through the ModR/M and SIB octets that encode its operands; and there are thousands of instructions, from forty-five years of extensions.  Decoding all of it by hand is a project of its own, which is why so many tools share one disassembler.

**Capstone** is that disassembler: a C library, originally by Nguyen Anh Quynh, whose decoders for most of its architectures are generated from LLVM's own descriptions of each instruction set, and which radare2 and angr, among many other tools, build on.  **cl-capstone**, by GrammaTech, binds it for Lisp, as Chapters 2.27 and 2.28 bound other C libraries: it describes Capstone's structures with CFFI, and gives each instruction back as an object, with its operands parsed into lists, so that `mov qword ptr [rbp - 0x18], rdi` becomes `(:QWORD (:DEREF (:- :RBP 24)))` and `:RDI`.

cl-capstone's README says that it binds version 4 of Capstone, but its definition of an instruction is version 5's: the octets of the instruction take 24 places in version 5, and 16 in version 4, so with version 4 every field after them is read from the wrong place.  Ubuntu 24.04 packages Capstone 4.0.2, which you mustn't use with it; build Capstone 5 from its source instead, with CMake, which takes a minute or two:

```bash
git clone --depth 1 --branch 5.0.9 https://github.com/capstone-engine/capstone.git
cd capstone
cmake -B build -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_INSTALL_PREFIX=/usr/local
cmake --build build -j8
sudo cmake --install build
sudo ldconfig
```

If you installed `libcapstone-dev` before, remove it, so that CFFI's groveller, which reads Capstone's header files when cl-capstone is compiled, finds version 5's headers in `/usr/local/include`, and not version 4's.  On macOS and Windows, TODO(verify): which version of Capstone Homebrew and vcpkg install, and whether cl-capstone finds it there.

##### In the File

Add `"capstone"` to the main system's dependencies in `lorenzo.asd`, and `(:file "x86")` after `(:file "elf")` in both systems' components:

```lisp
(asdf:defsystem "lorenzo"
  :description "Binary analysis, and an emulator, disassembler and debugger for the MOS 6502."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("nibbles" "bit-smasher" "capstone")
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "octets")
                             (:file "elf")
                             (:file "x86"))))
  :in-order-to ((test-op (test-op "lorenzo/tests"))))
```

Add the new exports at the end of the list in `src/package.lisp`:

```lisp
   ;; x86-64, through Capstone
   #:x86-instructions
   #:disassemble-function))
```

Create `src/x86.lisp`.  `address-octets` finds the section that a function is loaded in, and turns its address into an offset in the file; Capstone does the rest.  cl-capstone parses the operands from Capstone's own text, so a register comes back as a keyword, an immediate value or an address as an integer, and a memory operand as a list; `x86-operand-text` prints all of them in lowercase, with numbers in hexadecimal.

```lisp
;;;; src/x86.lisp
;;;;
;;;; Disassembling x86-64 functions from an ELF file through Capstone.

(in-package #:lorenzo)

(defvar *x86-engine* nil
  "The Capstone engine for x86-64 code, made the first time that it's needed.")

(defun x86-engine ()
  "Return the Capstone engine for x86-64 code, making it if there isn't one yet."
  (or *x86-engine*
      (setf *x86-engine* (make-instance 'capstone:capstone-engine
                                        :architecture :x86 :mode :64))))

(defun address-octets (elf address size)
  "Return the SIZE octets of ELF that are loaded at ADDRESS, from the section that holds them."
  (let ((section (find-if (lambda (section)
                            (and (member (section-type section) '(:progbits :init-array :fini-array))
                                 (<= (section-address section) address)
                                 (<= (+ address size)
                                     (+ (section-address section) (section-size section)))))
                          (elf-sections elf))))
    (unless section
      (error "No section of ~a holds #x~x." (elf-path elf) address))
    (let ((start (+ (section-offset section) (- address (section-address section)))))
      (subseq (elf-octets elf) start (+ start size)))))

(defun x86-instructions (elf name)
  "Return a vector of the instructions in ELF's function called NAME, as Capstone disassembles them."
  (let ((symbol (or (find-elf-symbol elf name)
                    (error "~a has no function called ~a." (elf-path elf) name))))
    (capstone:disasm (x86-engine)
                     (address-octets elf (symbol-value-of symbol) (symbol-size symbol))
                     :address (symbol-value-of symbol))))

(defun x86-operand-text (operand)
  "Return OPERAND, as cl-capstone gives it, as text: numbers in hexadecimal, registers by their names, and memory operands as lists."
  (typecase operand
    (integer (format nil "~:[~;-~]#x~(~x~)" (minusp operand) (abs operand)))
    (symbol (string-downcase (symbol-name operand)))
    (string operand)
    (list (format nil "(~{~a~^ ~})" (mapcar #'x86-operand-text operand)))
    (t (princ-to-string operand))))

(defun print-x86-instruction (instruction stream)
  "Print INSTRUCTION's address, mnemonic and operands on STREAM, on one line."
  (format stream "~(~8x~)  ~(~a~)~{~^ ~a~^,~}~%"
          (capstone:address instruction)
          (capstone:mnemonic instruction)
          (mapcar #'x86-operand-text (capstone:operands instruction))))

(defun disassemble-function (elf name &key (stream *standard-output*))
  "Print the instructions of ELF's function called NAME on STREAM, one to a line."
  (loop for instruction across (x86-instructions elf name)
        do (print-x86-instruction instruction stream)))
```

Create `tests/x86.lisp`, and add `(:file "x86")` to the test system's components, as you did above:

```lisp
;;;; tests/x86.lisp

(in-package #:lorenzo/tests)

(in-suite lorenzo)

(test disassemble-count-words
  "Capstone finds count_words' first and last instructions, as objdump does."
  (let ((instructions (x86-instructions (read-elf (sample "speech-O0")) "count_words")))
    (is (eq :endbr64 (capstone:mnemonic (aref instructions 0))))
    (is (eq :ret (capstone:mnemonic (aref instructions (1- (length instructions))))))))
```

##### In the REPL

```lisp
(ql:quickload "lorenzo")

(in-package :lorenzo)

(defparameter *speech* (read-elf (asdf:system-relative-pathname "lorenzo" "samples/speech-O0")))

(capstone:version)

(disassemble-function *speech* "count_words")

(aref (x86-instructions *speech* "count_words") 3)

(capstone:operands (aref (x86-instructions *speech* "count_words") 3))

(loop for (this next) on (coerce (x86-instructions *speech* "main") 'list)
      while next
      collect (- (capstone:address next) (capstone:address this)))
```

Compare the first few instructions with `objdump`'s, in Intel's syntax, which is Capstone's too:

```bash
$ objdump -d -M intel --no-show-raw-insn samples/speech-O0 | sed -n '/<count_words>:/,/^$/p' | head -8
```

```lisp
(ql:quickload "lorenzo/tests")

(asdf:test-system "lorenzo")
```

##### What You Should See

```
* (ql:quickload "lorenzo")
To load "lorenzo":
  Load 1 ASDF system:
    lorenzo
; Loading "lorenzo"
..................................................
[package alexandria]..............................
[package alexandria-2]............................
[package babel-encodings].........................
[package babel]...................................
..................................................
[package cffi-sys]................................
[package cffi-features]...........................
[package cffi]....................................
..................................................
[package nibbles].................................
[package base58]..................................
[package cl-base64]...............................
[package bit-smasher].............................
[package global-vars].............................
[package trivial-garbage].........................
[package bordeaux-threads]........................
[package bt2].....................................
[package cl-ppcre]................................
..................................................
[package closer-mop]..............................
[package closer-common-lisp]......................
[package closer-common-lisp-user].................
[package dref-ext]................................
[package dref]....................................
[package dref-ext]................................
[package dref]....................................
[package mgl-pax-pln].............................
[package mgl-pax].................................
[package mgl-pax].................................
[package editor-hints.named-readtables]...........
[package curry-compose-reader-macros].............
[package misc-extensions.new-let].................
[package misc-extensions.mvlet]...................
[package misc-extensions.gmap]....................
[package misc-extensions.rev-fun-bind]............
[package misc-extensions.lexical-contexts]........
[package misc-extensions.define-class]............
..................................................
[package mt19937].................................
[package fset]....................................
[package fset2]...................................
[package fset-user]...............................
[package fset2-user]..............................
..................................................
..................................................
..................................................
..................................................
..................................................
..................................................
..................................................
..................................................
..................................................
..................................................
[package iterate-conditions]......................
[package iterate].................................
[package fset.iterate]............................
[package fset.iterate.test].......................
[package cl-store]................................
[package trivia.level0]...........................
[package trivia.level1]...........................
[package trivia.fail].............................
[package trivia.skip].............................
[package trivia.next].............................
[package trivia.level1.impl]......................
[package lisp-namespace]..........................
[package trivial-cltl2]...........................
[package trivia.level2]...........................
[package trivia.level2.impl]......................
..................................................
[package introspect-environment]..................
[package type-i]..................................
[package trivia.balland2006]......................
[package split-sequence]..........................
[package string-case].............................
[package org.mapcar.parse-number].................
[package trivial-file-size].......................
[package trivial-macroexpand-all].................
[package serapeum/portability]....................
[package tcr.parse-declarations-1.0]..............
[package serapeum/macro-tools]....................
[package serapeum/types]..........................
[package serapeum/unlocked].......................
[package serapeum/iter]...........................
[package serapeum/binding]........................
[package serapeum/control-flow]...................
[package serapeum/definitions]....................
[package serapeum/unlocked].......................
[package serapeum/defining-types].................
[package serapeum/conditions].....................
[package serapeum/op].............................
[package serapeum/box]............................
[package serapeum/queue]..........................
[package serapeum-user]...........................
..................................................
[package serapeum/static-let].....................
..................................................
..................................................
..................................................
..................................................
[package serapeum/vector=]........................
[package serapeum/mop]............................
[package serapeum/internal-definitions]...........
[package serapeum/dispatch-case]..................
[package serapeum/generalized-arrays].............
[package functional-trees/interval-trees].........
[package trivial-indent]..........................
[package documentation-utils].....................
[package atomics].................................
[package functional-trees]........................
..................................................
[package trivia.ppcre]............................
[package trivia.ppcre.impl].......................
[package static-vectors]..........................
[package capstone/raw]; cc -o /home/you/.cache/common-lisp/sbcl-2.7.0-linux-x64/home/you/quicklisp/dists/quicklisp/software/cl-capstone-20220331-git/grovel__grovel-tmp8VUWAF03.o -c -g -Wall -Wundef -Wsign-compare -Wpointer-arith -O3 -D_LARGEFILE_SOURCE -D_LARGEFILE64_SOURCE -D_FILE_OFFSET_BITS=64 -Wunused-parameter -fno-omit-frame-pointer -momit-leaf-frame-pointer -fPIC -I/home/you/quicklisp/dists/quicklisp/software/cffi-20261226-git/ /home/you/.cache/common-lisp/sbcl-2.7.0-linux-x64/home/you/quicklisp/dists/quicklisp/software/cl-capstone-20220331-git/grovel__grovel.c
/home/you/.cache/common-lisp/sbcl-2.7.0-linux-x64/home/you/quicklisp/dists/quicklisp/software/cl-capstone-20220331-git/grovel__grovel.c: In function ‘main’:
/home/you/.cache/common-lisp/sbcl-2.7.0-linux-x64/home/you/quicklisp/dists/quicklisp/software/cl-capstone-20220331-git/grovel__grovel.c:12:7: warning: unused variable ‘autotype_tmp’ [-Wunused-variable]
   12 |   int autotype_tmp;
      |       ^~~~~~~~~~~~
; cc -o /home/you/.cache/common-lisp/sbcl-2.7.0-linux-x64/home/you/quicklisp/dists/quicklisp/software/cl-capstone-20220331-git/grovel__grovel-tmpJUI0JWVS -g -Wl,--export-dynamic /home/you/.cache/common-lisp/sbcl-2.7.0-linux-x64/home/you/quicklisp/dists/quicklisp/software/cl-capstone-20220331-git/grovel__grovel.o
; /home/you/.cache/common-lisp/sbcl-2.7.0-linux-x64/home/you/quicklisp/dists/quicklisp/software/cl-capstone-20220331-git/grovel__grovel /home/you/.cache/common-lisp/sbcl-2.7.0-linux-x64/home/you/quicklisp/dists/quicklisp/software/cl-capstone-20220331-git/grovel__grovel.grovel-tmp.lisp
............................
[package capstone]................................
[package lorenzo].
("lorenzo")

* (in-package :lorenzo)
#<PACKAGE "LORENZO">

* (defparameter *speech* (read-elf (asdf:system-relative-pathname "lorenzo" "samples/speech-O0")))
*SPEECH*

* (capstone:version)
5
0

* (disassemble-function *speech* "count_words")
    1149  endbr64
    114d  push rbp
    114e  mov rbp, rsp
    1151  mov (qword (deref (- rbp #x18))), rdi
    1155  mov (dword (deref (- rbp #x8))), #x0
    115c  mov (dword (deref (- rbp #x4))), #x0
    1163  jmp #x118f
    1165  mov rax, (qword (deref (- rbp #x18)))
    1169  movzx eax, (byte (deref rax))
    116c  cmp al, #x20
    116e  jne #x1179
    1170  mov (dword (deref (- rbp #x4))), #x0
    1177  jmp #x118a
    1179  cmp (dword (deref (- rbp #x4))), #x0
    117d  jne #x118a
    117f  mov (dword (deref (- rbp #x4))), #x1
    1186  add (dword (deref (- rbp #x8))), #x1
    118a  add (qword (deref (- rbp #x18))), #x1
    118f  mov rax, (qword (deref (- rbp #x18)))
    1193  movzx eax, (byte (deref rax))
    1196  test al, al
    1198  jne #x1165
    119a  mov eax, (dword (deref (- rbp #x8)))
    119d  pop rbp
    119e  ret
NIL

* (aref (x86-instructions *speech* "count_words") 3)
#<CAPSTONE:CAPSTONE-INSTRUCTION/X86-64 (:MOV (:QWORD (:DEREF (:- :RBP 24)))
                                        :RDI)>

* (capstone:operands (aref (x86-instructions *speech* "count_words") 3))
((:QWORD (:DEREF (:- :RBP 24))) :RDI)

$ objdump -d -M intel --no-show-raw-insn samples/speech-O0 | sed -n '/<count_words>:/,/^$/p' | head -8
0000000000001149 <count_words>:
    1149:	endbr64
    114d:	push   rbp
    114e:	mov    rbp,rsp
    1151:	mov    QWORD PTR [rbp-0x18],rdi
    1155:	mov    DWORD PTR [rbp-0x8],0x0
    115c:	mov    DWORD PTR [rbp-0x4],0x0
    1163:	jmp    118f <count_words+0x46>

* (loop for (this next) on (coerce (x86-instructions *speech* "main") 'list)
        while next
        collect (- (capstone:address next) (capstone:address this)))
(4 1 3 4 7 7 2 3 2 8 7 4 3 5 3 3 2 8 7 4 3 3 3 2 3 7 3 5 5 3 3 4 4 2 3 2 7 3 5
 5 5 1)

* (ql:quickload "lorenzo/tests")
To load "lorenzo/tests":
  Load 1 ASDF system:
    lorenzo/tests
; Loading "lorenzo/tests"
[package net.didierverna.asdf-flv]................
[package trivial-backtrace].......................
[package it.bese.fiveam]..........................
[package lorenzo/tests]
("lorenzo/tests")

* (asdf:test-system "lorenzo")

Running test suite LORENZO
 Running test HEXDUMP-FORMAT .
 Running test NOT-ELF .
 Running test READ-SPEECH ...
 Running test DISASSEMBLE-COUNT-WORDS ..
 Did 7 checks.
    Pass: 7 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The first time that cl-capstone is compiled, CFFI's groveller writes a small C program that reads Capstone's header files, compiles it, and runs it, to find the sizes and offsets of Capstone's structures; the C compiler's warning about an unused variable in that program is harmless.  Capstone's version is 5.0, as it should be.

The instructions are the same as `objdump`'s, written as lists instead of in Intel's syntax: `(qword (deref (- rbp #x18)))` is `QWORD PTR [rbp-0x18]`, the eight octets at the address 24 below the frame pointer.  The last form subtracts each instruction's address from the next one's, which gives the length of each of `main`'s instructions: anything from one octet to eight, in just one small function.  (cl-capstone's `bytes` always gives back 16 octets, since that's the size of the vector it copies them into, whatever the instruction's length, which is why the form doesn't use it.)

cl-capstone's parsing of the operands isn't perfect: an address with a scaled index and no base register, such as `[rax*8]`, comes back as the string `"rax*8"`, and one with a base too comes back as `(deref rdx + rax)`, not `(deref (+ rdx rax))`.  That's good enough to read, and to find the targets of jumps and calls, which is all that this Project asks of it; a tool that analyses the operands as data would have to check Capstone's own structures instead, which cl-capstone also binds, through its `capstone/raw` package.

#### Stage 3: Decoding 6502 Instructions

The 6502 is a very different machine.  It was designed by Chuck Peddle and Bill Mensch and their team at MOS Technology, and sold from 1975 for a fraction of the price of its competitors, which is why it, or a version of it, ended up in the Apple II, the Commodore 64, the Atari 2600 and the Nintendo Entertainment System.  It has three 8-bit registers, the accumulator `A` and the index registers `X` and `Y`, an 8-bit stack pointer, a 16-bit program counter, and six flags in a status register; and it can address 64 KB of memory, in 256 pages of 256 octets each.

Every 6502 instruction is one opcode octet, followed by an operand of no octets, one or two, and the opcode says everything: which instruction it is, and its *addressing mode*, which says where its operand is.  There are 56 instructions, in 13 addressing modes, and the documented combinations of them come to 151 opcodes.  The other 105 octets do something on a real NMOS 6502, since its decoder is a fixed array of logic that matches patterns of bits, and some of what they do is useful enough that programs for the Commodore 64 used them; but they're undocumented, and Lorenzo, like most emulators' first versions, leaves them out.

| Mode | Example | Operand | Means |
|---|---|---|---|
| Implied | `inx` | None | The instruction says what it works on |
| Accumulator | `asl a` | None | The accumulator |
| Immediate | `lda #$05` | 1 octet | The octet itself |
| Zero page | `lda $12` | 1 octet | The octet at `$0012` |
| Zero page, X | `lda $12,x` | 1 octet | The octet at `$12 + X`, wrapping within page zero |
| Zero page, Y | `ldx $12,y` | 1 octet | The same, with `Y` |
| Relative | `bne $0209` | 1 octet | A branch, by a signed offset from the next instruction |
| Absolute | `lda $1234` | 2 octets | The octet at `$1234` |
| Absolute, X | `lda $1234,x` | 2 octets | The octet at `$1234 + X` |
| Absolute, Y | `lda $1234,y` | 2 octets | The octet at `$1234 + Y` |
| Indirect | `jmp ($1234)` | 2 octets | The address stored at `$1234`, for `JMP` only |
| Indexed indirect | `lda ($12,x)` | 1 octet | The octet at the address stored at `$12 + X` in page zero |
| Indirect indexed | `lda ($12),y` | 1 octet | The octet at the address stored at `$12`, plus `Y` |

Since the opcode says everything, the whole instruction set can be one table, and that table is the most important thing in Lorenzo, since the disassembler, the emulator and, in the Extra Credit Project, the recompiler, all work from it.  It's written here as data, a list of each mnemonic with its addressing modes and their opcodes, from which a function builds a vector of 256 entries, one for each opcode.  A macro could have defined each instruction's opcodes, function and documentation in one form, but then the table would only exist as the code that the macro wrote, and nothing could read it as data, as the next three stages do.

##### In the File

Add `(:file "opcodes")` after `(:file "x86")` in both systems' components in `lorenzo.asd`, and the new exports at the end of the list in `src/package.lisp`:

```lisp
   ;; The 6502's instructions
   #:memory
   #:make-memory
   #:load-octets
   #:read-word
   #:decode
   #:instruction-text
   #:disassemble-6502))
```

Create `src/opcodes.lisp`.  `decode` returns everything about the instruction at an address: its mnemonic, its addressing mode, its operand, and its size.  The disassembler writes each instruction as da65 does, with `$` for hexadecimal, in the 6502's own tradition, so that the two can be compared line by line.

```lisp
;;;; src/opcodes.lisp
;;;;
;;;; The MOS 6502's instruction set, as data, and a disassembler built
;;;; on it.

(in-package #:lorenzo)

(deftype memory ()
  "The 6502's 64 KB of memory, as a vector of octets."
  '(simple-array (unsigned-byte 8) (65536)))

(defun make-memory ()
  "Return 64 KB of memory, all zero."
  (make-array 65536 :element-type '(unsigned-byte 8) :initial-element 0))

(defun load-octets (memory octets address)
  "Copy OCTETS into MEMORY, starting at ADDRESS, and return MEMORY."
  (replace memory octets :start1 address)
  memory)

(defparameter *instruction-set*
  '((:adc (:immediate #x69) (:zero-page #x65) (:zero-page-x #x75) (:absolute #x6d)
          (:absolute-x #x7d) (:absolute-y #x79) (:indexed-indirect #x61) (:indirect-indexed #x71))
    (:and (:immediate #x29) (:zero-page #x25) (:zero-page-x #x35) (:absolute #x2d)
          (:absolute-x #x3d) (:absolute-y #x39) (:indexed-indirect #x21) (:indirect-indexed #x31))
    (:asl (:accumulator #x0a) (:zero-page #x06) (:zero-page-x #x16) (:absolute #x0e) (:absolute-x #x1e))
    (:bcc (:relative #x90))
    (:bcs (:relative #xb0))
    (:beq (:relative #xf0))
    (:bit (:zero-page #x24) (:absolute #x2c))
    (:bmi (:relative #x30))
    (:bne (:relative #xd0))
    (:bpl (:relative #x10))
    (:brk (:implied #x00))
    (:bvc (:relative #x50))
    (:bvs (:relative #x70))
    (:clc (:implied #x18))
    (:cld (:implied #xd8))
    (:cli (:implied #x58))
    (:clv (:implied #xb8))
    (:cmp (:immediate #xc9) (:zero-page #xc5) (:zero-page-x #xd5) (:absolute #xcd)
          (:absolute-x #xdd) (:absolute-y #xd9) (:indexed-indirect #xc1) (:indirect-indexed #xd1))
    (:cpx (:immediate #xe0) (:zero-page #xe4) (:absolute #xec))
    (:cpy (:immediate #xc0) (:zero-page #xc4) (:absolute #xcc))
    (:dec (:zero-page #xc6) (:zero-page-x #xd6) (:absolute #xce) (:absolute-x #xde))
    (:dex (:implied #xca))
    (:dey (:implied #x88))
    (:eor (:immediate #x49) (:zero-page #x45) (:zero-page-x #x55) (:absolute #x4d)
          (:absolute-x #x5d) (:absolute-y #x59) (:indexed-indirect #x41) (:indirect-indexed #x51))
    (:inc (:zero-page #xe6) (:zero-page-x #xf6) (:absolute #xee) (:absolute-x #xfe))
    (:inx (:implied #xe8))
    (:iny (:implied #xc8))
    (:jmp (:absolute #x4c) (:indirect #x6c))
    (:jsr (:absolute #x20))
    (:lda (:immediate #xa9) (:zero-page #xa5) (:zero-page-x #xb5) (:absolute #xad)
          (:absolute-x #xbd) (:absolute-y #xb9) (:indexed-indirect #xa1) (:indirect-indexed #xb1))
    (:ldx (:immediate #xa2) (:zero-page #xa6) (:zero-page-y #xb6) (:absolute #xae) (:absolute-y #xbe))
    (:ldy (:immediate #xa0) (:zero-page #xa4) (:zero-page-x #xb4) (:absolute #xac) (:absolute-x #xbc))
    (:lsr (:accumulator #x4a) (:zero-page #x46) (:zero-page-x #x56) (:absolute #x4e) (:absolute-x #x5e))
    (:nop (:implied #xea))
    (:ora (:immediate #x09) (:zero-page #x05) (:zero-page-x #x15) (:absolute #x0d)
          (:absolute-x #x1d) (:absolute-y #x19) (:indexed-indirect #x01) (:indirect-indexed #x11))
    (:pha (:implied #x48))
    (:php (:implied #x08))
    (:pla (:implied #x68))
    (:plp (:implied #x28))
    (:rol (:accumulator #x2a) (:zero-page #x26) (:zero-page-x #x36) (:absolute #x2e) (:absolute-x #x3e))
    (:ror (:accumulator #x6a) (:zero-page #x66) (:zero-page-x #x76) (:absolute #x6e) (:absolute-x #x7e))
    (:rti (:implied #x40))
    (:rts (:implied #x60))
    (:sbc (:immediate #xe9) (:zero-page #xe5) (:zero-page-x #xf5) (:absolute #xed)
          (:absolute-x #xfd) (:absolute-y #xf9) (:indexed-indirect #xe1) (:indirect-indexed #xf1))
    (:sec (:implied #x38))
    (:sed (:implied #xf8))
    (:sei (:implied #x78))
    (:sta (:zero-page #x85) (:zero-page-x #x95) (:absolute #x8d) (:absolute-x #x9d)
          (:absolute-y #x99) (:indexed-indirect #x81) (:indirect-indexed #x91))
    (:stx (:zero-page #x86) (:zero-page-y #x96) (:absolute #x8e))
    (:sty (:zero-page #x84) (:zero-page-x #x94) (:absolute #x8c))
    (:tax (:implied #xaa))
    (:tay (:implied #xa8))
    (:tsx (:implied #xba))
    (:txa (:implied #x8a))
    (:txs (:implied #x9a))
    (:tya (:implied #x98)))
  "The documented instructions of the NMOS 6502: each mnemonic, with its addressing modes and the opcode for each of them.")

(defparameter *operand-sizes*
  '((:implied . 0) (:accumulator . 0) (:immediate . 1) (:zero-page . 1)
    (:zero-page-x . 1) (:zero-page-y . 1) (:relative . 1) (:absolute . 2)
    (:absolute-x . 2) (:absolute-y . 2) (:indirect . 2)
    (:indexed-indirect . 1) (:indirect-indexed . 1))
  "The thirteen addressing modes, and how many octets of operand follow the opcode in each.")

(defun build-opcode-table ()
  "Return a vector of 256 entries, one for each opcode, each a cons of its mnemonic and its addressing mode, or NIL for an opcode that the table doesn't document."
  (let ((table (make-array 256 :initial-element nil)))
    (loop for (mnemonic . modes) in *instruction-set*
          do (loop for (mode opcode) in modes
                   do (when (aref table opcode)
                        (error "Opcode #x~2,'0x appears twice in the table." opcode))
                      (setf (aref table opcode) (cons mnemonic mode))))
    table))

(defparameter *opcodes* (build-opcode-table)
  "Each opcode's mnemonic and addressing mode, by opcode.")

(defun instruction-size (mode)
  "Return the size in octets of an instruction in addressing MODE, its opcode included."
  (1+ (cdr (assoc mode *operand-sizes*))))

(defun read-word (memory address)
  "Return the little-endian word at ADDRESS in MEMORY, wrapping around at the end of memory."
  (logior (aref memory address)
          (ash (aref memory (logand (1+ address) #xffff)) 8)))

(defun decode (memory address)
  "Decode the instruction at ADDRESS in MEMORY.  Return its mnemonic, its addressing mode, its operand, and its size, or NIL and a size of 1 for an undocumented opcode."
  (let ((entry (aref *opcodes* (aref memory address))))
    (if (null entry)
        (values nil nil nil 1)
        (destructuring-bind (mnemonic . mode) entry
          (let ((size (instruction-size mode))
                (next (logand (1+ address) #xffff)))
            (values mnemonic mode
                    (case size
                      (1 nil)
                      (2 (aref memory next))
                      (3 (read-word memory next)))
                    size))))))

(defun branch-target (address offset)
  "Return where a branch at ADDRESS goes with OFFSET, an octet that the 6502 reads as signed."
  (logand (+ address 2 (if (> offset 127) (- offset 256) offset)) #xffff))

(defun operand-text (mode operand address)
  "Return OPERAND, in addressing MODE, as da65 writes it, for an instruction at ADDRESS."
  (ecase mode
    (:implied "")
    (:accumulator "a")
    (:immediate (format nil "#$~2,'0x" operand))
    (:zero-page (format nil "$~2,'0x" operand))
    (:zero-page-x (format nil "$~2,'0x,x" operand))
    (:zero-page-y (format nil "$~2,'0x,y" operand))
    (:relative (format nil "$~4,'0x" (branch-target address operand)))
    (:absolute (format nil "$~4,'0x" operand))
    (:absolute-x (format nil "$~4,'0x,x" operand))
    (:absolute-y (format nil "$~4,'0x,y" operand))
    (:indirect (format nil "($~4,'0x)" operand))
    (:indexed-indirect (format nil "($~2,'0x,x)" operand))
    (:indirect-indexed (format nil "($~2,'0x),y" operand))))

(defun instruction-text (memory address)
  "Return the instruction at ADDRESS in MEMORY as assembly language, such as \"lda #$00\", and its size."
  (multiple-value-bind (mnemonic mode operand size) (decode memory address)
    (values (if mnemonic
                (string-right-trim " " (format nil "~(~a~) ~a"
                                               mnemonic (operand-text mode operand address)))
                (format nil ".byte $~2,'0x" (aref memory address)))
            size)))

(defun disassemble-6502 (memory start end &key (stream *standard-output*))
  "Print the instructions in MEMORY from START up to END on STREAM, one to a line, each with its address and its octets."
  (loop with address = start
        while (< address end)
        do (multiple-value-bind (text size) (instruction-text memory address)
             (format stream "~4,'0x  ~{~2,'0x~^ ~}~16t~a~%"
                     address
                     (loop for i from 0 below size
                           collect (aref memory (logand (+ address i) #xffff)))
                     text)
             (incf address size))))
```

The tests check the table's counts, and then compare every one of the 151 opcodes with da65's disassembly of the same octets.  da65 names every address that a branch or a jump goes to, as `L0209`, so `unlabel` turns those names back into addresses before comparing.  Each branch in the test goes to the instruction after it, since da65 won't put a name in the middle of an instruction, and writes the instruction's octets as data instead.  Create `tests/opcodes.lisp`:

```lisp
;;;; tests/opcodes.lisp

(in-package #:lorenzo/tests)

(in-suite lorenzo)

(test instruction-set-counts
  "The table has the 6502's 56 instructions and 151 opcodes, in 13 addressing modes."
  (let ((opcodes (remove nil (coerce lorenzo::*opcodes* 'list))))
    (is (= 56 (length lorenzo::*instruction-set*)))
    (is (= 151 (length opcodes)))
    (is (= 13 (length (remove-duplicates (mapcar #'cdr opcodes)))))))

(defun every-opcode ()
  "Return a vector of octets with each documented opcode once, in order, followed by its operand: #x34 or #x34 #x12, or zero for a branch, so that every branch goes to the next instruction, as da65 expects."
  (coerce (loop for opcode from 0 below 256
                for entry = (aref lorenzo::*opcodes* opcode)
                when entry
                  append (subseq (if (eq (cdr entry) :relative)
                                     (list opcode 0)
                                     (list opcode #x34 #x12))
                                 0 (lorenzo::instruction-size (cdr entry))))
          '(vector (unsigned-byte 8))))

(defun da65-lines (path address)
  "Run da65 on the file at PATH, loaded at ADDRESS, and return a list of (ADDRESS . TEXT) for each instruction, with its labels written as addresses."
  (loop for line in (uiop:split-string
                     (uiop:run-program (list "da65" "--comments" "4"
                                             "--start-addr" (princ-to-string address)
                                             (namestring path))
                                       :output :string)
                     :separator '(#\Newline #\Return))
        for semicolon = (position #\; line)
        when (and semicolon (plusp semicolon)
                  (digit-char-p (char line (+ semicolon 2)) 16))
          collect (cons (parse-integer line :start (+ semicolon 2) :end (+ semicolon 6) :radix 16)
                        (unlabel (subseq line 0 semicolon)))))

(defun unlabel (text)
  "Return da65's TEXT without its label, with its spaces squeezed, and with each label in it, such as L1234, written as the address $1234."
  (let* ((colon (position #\: text))
         (words (remove "" (uiop:split-string (if (and colon (char= (char text 0) #\L))
                                                  (subseq text (1+ colon))
                                                  text))
                        :test #'string=)))
    (format nil "~{~a~^ ~}"
            (mapcar (lambda (word)
                      (let ((start (position #\L word)))
                        (if (and start
                                 (<= (+ start 5) (length word))
                                 (every (lambda (char) (digit-char-p char 16))
                                        (subseq word (1+ start) (+ start 5))))
                            (concatenate 'string (subseq word 0 start) "$" (subseq word (1+ start)))
                            word)))
                    words))))

(test agrees-with-da65
  "Every documented opcode disassembles as da65 disassembles it."
  (if (not (handler-case (progn (uiop:run-program '("da65" "--version") :ignore-error-status t)
                                t)
              (error () nil)))
      (skip "da65 isn't installed.")
      (uiop:with-temporary-file (:pathname path :type "bin" :element-type '(unsigned-byte 8)
                                 :stream stream)
        (write-sequence (every-opcode) stream)
        (finish-output stream)
        (let ((memory (load-octets (make-memory) (every-opcode) #x0200)))
          (loop for (address . text) in (da65-lines path #x0200)
                do (is (string= text (instruction-text memory address))
                       "At $~4,'0x, da65 has ~s and Lorenzo ~s."
                       address text (instruction-text memory address)))))))
```

##### In the REPL

```lisp
(ql:quickload "lorenzo")

(in-package :lorenzo)

(length *instruction-set*)

(count-if-not #'null *opcodes*)

(aref *opcodes* #xb1)

(defparameter *memory*
  (load-octets (make-memory)
               #(#xa9 #x00 #xa5 #x12 #xb1 #x34 #x6c #x34 #x12 #xd0 #xfe #x0a #x4c #x00 #x02 #x02)
               #x0200))

(decode *memory* #x0206)

(disassemble-6502 *memory* #x0200 #x0210)
```

Disassemble the same octets with da65, starting at the same address:

```bash
$ printf '\xa9\x00\xa5\x12\xb1\x34\x6c\x34\x12\xd0\xfe\x0a\x4c\x00\x02\x02' > /tmp/lorenzo.bin && da65 --start-addr 0x200 /tmp/lorenzo.bin | tail -n +8
```

```lisp
(ql:quickload "lorenzo/tests")

(asdf:test-system "lorenzo")
```

##### What You Should See

```
* (ql:quickload "lorenzo")
To load "lorenzo":
  Load 1 ASDF system:
    lorenzo
; Loading "lorenzo"
..................................................
[package lorenzo]..
("lorenzo")

* (in-package :lorenzo)
#<PACKAGE "LORENZO">

* (length *instruction-set*)
56

* (count-if-not #'null *opcodes*)
151

* (aref *opcodes* #xb1)
(:LDA . :INDIRECT-INDEXED)

* (defparameter *memory*
    (load-octets (make-memory)
                 #(#xa9 #x00 #xa5 #x12 #xb1 #x34 #x6c #x34 #x12 #xd0 #xfe #x0a #x4c #x00 #x02 #x02)
                 #x0200))
*MEMORY*

* (decode *memory* #x0206)
:JMP
:INDIRECT
4660
3

* (disassemble-6502 *memory* #x0200 #x0210)
0200  A9 00     lda #$00
0202  A5 12     lda $12
0204  B1 34     lda ($34),y
0206  6C 34 12  jmp ($1234)
0209  D0 FE     bne $0209
020B  0A        asl a
020C  4C 00 02  jmp $0200
020F  02        .byte $02
NIL

$ printf '\xa9\x00\xa5\x12\xb1\x34\x6c\x34\x12\xd0\xfe\x0a\x4c\x00\x02\x02' > /tmp/lorenzo.bin && da65 --start-addr 0x200 /tmp/lorenzo.bin | tail -n +8

L1234           := $1234
L0200:  lda     #$00
        lda     $12
        lda     ($34),y
        jmp     (L1234)

L0209:  bne     L0209
        asl     a
        jmp     L0200

        .byte   $02

* (ql:quickload "lorenzo/tests")
To load "lorenzo/tests":
  Load 1 ASDF system:
    lorenzo/tests
; Loading "lorenzo/tests"
..................................................
[package lorenzo/tests].
("lorenzo/tests")

* (asdf:test-system "lorenzo")

Running test suite LORENZO
 Running test HEXDUMP-FORMAT .
 Running test NOT-ELF .
 Running test READ-SPEECH ...
 Running test DISASSEMBLE-COUNT-WORDS ..
 Running test INSTRUCTION-SET-COUNTS ...
 Running test AGREES-WITH-DA65 .......................................................................................................................................................
 Did 161 checks.
    Pass: 161 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

Lorenzo and da65 agree on every instruction, and on the one octet, `$02`, that isn't an instruction at all.  da65 names the addresses that the code goes to, as a disassembler for people should; you'll give Lorenzo's disassembler names too, in Stage 7, from the labels that cc65's linker writes.  In the tests, the 151 dots after `AGREES-WITH-DA65` are the 151 opcodes, each one disassembled the same way by both.

#### Stage 4: Emulating the CPU

An emulator is a loop: read the opcode at the program counter, work out the address that its addressing mode gives, and do what the instruction does with it.  Lorenzo keeps the 6502's state in a structure, with a slot for each register and for the 64 KB of memory, and turns the table from Stage 3 into a vector of 256 functions, one for each opcode, each of which calls the function for its addressing mode and then the function for its instruction.  The table is the same one that the disassembler uses, so the two can't disagree about what an opcode is.

A handful of the 6502's details are worth knowing before you read the code, since a program depends on every one of them:

* **The stack** is always page 1, `$0100` to `$01FF`, and the stack pointer is only the low octet of the address; it starts near the top and counts down, and wraps around within the page.  `JSR` pushes the address of its own last octet, not of the next instruction, and `RTS` adds one to the address it pulls, which matters to any program that looks at its own return address, as cc65's runtime does.
* **The flags** are carry, zero, interrupt disable, decimal, overflow and negative, with bit 5 always 1, and bit 4, the *break* flag, which only exists in the copy of the flags that `BRK` and `PHP` push onto the stack.
* **Decimal mode**: with the `D` flag set, `ADC` and `SBC` add and subtract in binary-coded decimal, two decimal digits to an octet, so `$19 + $28` is `$47`.  What an NMOS 6502 does to the flags in decimal mode was only worked out in full long after it was made, and Lorenzo follows Bruce Clark's tutorial on 6502.org, which tested it on real chips.
* **The indirect jump's bug**: `JMP ($10FF)` should read its target from `$10FF` and `$1100`, but the NMOS 6502 never carries into the high octet of the pointer, and reads `$10FF` and `$1000` instead.  The 65C02 fixed it; programs for the NMOS 6502 work around it, or depend on it.
* **Interrupts**: `BRK`, and a signal on the processor's `IRQ` pin, push the program counter and the flags, disable further interrupts, and jump to the address in `$FFFE`; a signal on the `NMI` pin, which nothing can disable, jumps to the address in `$FFFA`; and when the processor is reset, it starts at the address in `$FFFC`.  `RTI` pulls the flags and the program counter back.

##### In the File

Add `(:file "cpu")` after `(:file "opcodes")` in both systems' components in `lorenzo.asd`, and the new exports to `src/package.lisp`:

```lisp
   ;; The CPU
   #:cpu
   #:make-cpu
   #:cpu-a
   #:cpu-x
   #:cpu-y
   #:cpu-sp
   #:cpu-pc
   #:cpu-p
   #:cpu-memory
   #:cpu-instructions
   #:flags-string
   #:undocumented-opcode
   #:step-cpu
   #:reset-cpu
   #:irq
   #:nmi))
```

Create `src/cpu.lisp`.  The small functions at the top are declared `inline`, so that SBCL compiles them into the instructions' functions, instead of calling them.  Every arithmetic result is masked with `logand` to eight or sixteen bits, since the 6502's registers wrap around, and Lisp's integers don't.

```lisp
;;;; src/cpu.lisp
;;;;
;;;; Lorenzo: the 6502's registers, flags and memory, a function for each
;;;; addressing mode and each instruction, and the table that joins them
;;;; up for every opcode.

(in-package #:lorenzo)

(defstruct (cpu (:constructor make-cpu (&key (memory (make-memory)))))
  "The state of a 6502: its registers, its flags, its memory, and a count of the instructions it has run."
  (a 0 :type (unsigned-byte 8))
  (x 0 :type (unsigned-byte 8))
  (y 0 :type (unsigned-byte 8))
  (sp #xfd :type (unsigned-byte 8))
  (pc 0 :type (unsigned-byte 16))
  (p #x24 :type (unsigned-byte 8))
  (memory (make-memory) :type memory)
  (instructions 0 :type fixnum))

(defconstant +carry+ 0 "The bit of the status register for the carry flag, C.")
(defconstant +zero+ 1 "The bit of the status register for the zero flag, Z.")
(defconstant +interrupt+ 2 "The bit of the status register that disables interrupts, I.")
(defconstant +decimal+ 3 "The bit of the status register for decimal mode, D.")
(defconstant +break+ 4 "The bit that's set in a copy of the status register pushed by BRK or PHP, B.")
(defconstant +unused+ 5 "The bit of the status register that's always 1.")
(defconstant +overflow+ 6 "The bit of the status register for signed overflow, V.")
(defconstant +negative+ 7 "The bit of the status register for a negative result, N.")

(declaim (inline flag set-flag peek poke fetch fetch-word set-nz push-octet pull-octet))

(defun flag (cpu bit)
  "Return 1 if BIT of CPU's status register is set, and 0 if it isn't."
  (ldb (byte 1 bit) (cpu-p cpu)))

(defun set-flag (cpu bit value)
  "Set BIT of CPU's status register to 1 if VALUE is true or 1, and to 0 if it's NIL or 0."
  (setf (ldb (byte 1 bit) (cpu-p cpu))
        (if (or (null value) (eql value 0)) 0 1)))

(defun peek (cpu address)
  "Return the octet at ADDRESS in CPU's memory."
  (aref (cpu-memory cpu) address))

(defun poke (cpu address octet)
  "Store OCTET at ADDRESS in CPU's memory."
  (setf (aref (cpu-memory cpu) address) octet))

(defun fetch (cpu)
  "Return the octet at CPU's program counter, and move the program counter past it."
  (prog1 (peek cpu (cpu-pc cpu))
    (setf (cpu-pc cpu) (logand (1+ (cpu-pc cpu)) #xffff))))

(defun fetch-word (cpu)
  "Return the little-endian word at CPU's program counter, and move the program counter past it."
  (let ((low (fetch cpu)))
    (logior low (ash (fetch cpu) 8))))

(defun set-nz (cpu value)
  "Set CPU's N and Z flags from VALUE, an octet, and return VALUE."
  (set-flag cpu +zero+ (zerop value))
  (set-flag cpu +negative+ (logbitp 7 value))
  value)

(defun push-octet (cpu octet)
  "Push OCTET onto CPU's stack, in page 1 of memory."
  (poke cpu (+ #x100 (cpu-sp cpu)) octet)
  (setf (cpu-sp cpu) (logand (1- (cpu-sp cpu)) #xff)))

(defun pull-octet (cpu)
  "Pull an octet off CPU's stack, and return it."
  (setf (cpu-sp cpu) (logand (1+ (cpu-sp cpu)) #xff))
  (peek cpu (+ #x100 (cpu-sp cpu))))

(defun push-word (cpu word)
  "Push WORD onto CPU's stack, high octet first, as JSR and interrupts do."
  (push-octet cpu (ldb (byte 8 8) word))
  (push-octet cpu (ldb (byte 8 0) word)))

(defun pull-word (cpu)
  "Pull a word off CPU's stack, low octet first, and return it."
  (let ((low (pull-octet cpu)))
    (logior low (ash (pull-octet cpu) 8))))

;;; Addressing modes.  Each function reads its operand from the
;;; instruction stream and returns the address that the instruction
;;; works on: the operand's own address for an immediate value, a
;;; branch's target, or NIL when the instruction works on a register.

(defun zero-page-word (cpu address)
  "Return the word at ADDRESS in the zero page, whose high octet wraps around to $00."
  (logior (peek cpu address)
          (ash (peek cpu (logand (1+ address) #xff)) 8)))

(defun mode-function (mode)
  "Return the function for addressing MODE."
  (ecase mode
    ((:implied :accumulator)
     (lambda (cpu) (declare (ignore cpu)) nil))
    (:immediate
     (lambda (cpu) (prog1 (cpu-pc cpu) (fetch cpu))))
    (:zero-page
     (lambda (cpu) (fetch cpu)))
    (:zero-page-x
     (lambda (cpu) (logand (+ (fetch cpu) (cpu-x cpu)) #xff)))
    (:zero-page-y
     (lambda (cpu) (logand (+ (fetch cpu) (cpu-y cpu)) #xff)))
    (:relative
     (lambda (cpu)
       (let ((offset (fetch cpu)))
         (logand (+ (cpu-pc cpu) (if (> offset 127) (- offset 256) offset)) #xffff))))
    (:absolute
     (lambda (cpu) (fetch-word cpu)))
    (:absolute-x
     (lambda (cpu) (logand (+ (fetch-word cpu) (cpu-x cpu)) #xffff)))
    (:absolute-y
     (lambda (cpu) (logand (+ (fetch-word cpu) (cpu-y cpu)) #xffff)))
    (:indirect
     ;; The NMOS 6502 never carries into the high octet of the pointer,
     ;; so JMP ($10FF) reads its target from $10FF and $1000.
     (lambda (cpu)
       (let ((pointer (fetch-word cpu)))
         (logior (peek cpu pointer)
                 (ash (peek cpu (logior (logand pointer #xff00)
                                        (logand (1+ pointer) #xff)))
                      8)))))
    (:indexed-indirect
     (lambda (cpu) (zero-page-word cpu (logand (+ (fetch cpu) (cpu-x cpu)) #xff))))
    (:indirect-indexed
     (lambda (cpu) (logand (+ (zero-page-word cpu (fetch cpu)) (cpu-y cpu)) #xffff)))))

;;; Instructions.  Each takes the CPU and the address from its
;;; addressing mode.

(defun add-with-carry (cpu value)
  "Add VALUE and the carry to CPU's accumulator, in binary or, with the D flag set, in decimal, setting the flags as an NMOS 6502 does."
  (let* ((a (cpu-a cpu))
         (carry (flag cpu +carry+))
         (binary (+ a value carry)))
    (set-flag cpu +zero+ (zerop (logand binary #xff)))
    (if (zerop (flag cpu +decimal+))
        (progn
          (set-flag cpu +carry+ (> binary #xff))
          (set-flag cpu +overflow+ (logbitp 7 (logand (logxor a binary) (logxor value binary))))
          (set-flag cpu +negative+ (logbitp 7 binary))
          (setf (cpu-a cpu) (logand binary #xff)))
        ;; Decimal mode, as Bruce Clark's tutorial on 6502.org works it out.
        (let ((low (+ (logand a #x0f) (logand value #x0f) carry)))
          (when (>= low #x0a)
            (setf low (+ (logand (+ low #x06) #x0f) #x10)))
          (let ((sum (+ (logand a #xf0) (logand value #xf0) low)))
            (set-flag cpu +negative+ (logbitp 7 sum))
            (set-flag cpu +overflow+ (logbitp 7 (logand (logxor a sum) (logxor value sum))))
            (when (>= sum #xa0)
              (incf sum #x60))
            (set-flag cpu +carry+ (>= sum #x100))
            (setf (cpu-a cpu) (logand sum #xff)))))))

(defun subtract-with-borrow (cpu value)
  "Subtract VALUE and the borrow from CPU's accumulator, in binary or, with the D flag set, in decimal, setting the flags as an NMOS 6502 does."
  (let* ((a (cpu-a cpu))
         (carry (flag cpu +carry+))
         (binary (- a value (- 1 carry))))
    (set-flag cpu +carry+ (>= binary 0))
    (set-flag cpu +overflow+ (logbitp 7 (logand (logxor a value) (logxor a binary))))
    (set-nz cpu (logand binary #xff))
    (if (zerop (flag cpu +decimal+))
        (setf (cpu-a cpu) (logand binary #xff))
        (let ((low (- (logand a #x0f) (logand value #x0f) (- 1 carry))))
          (when (minusp low)
            (setf low (- (logand (- low #x06) #x0f) #x10)))
          (let ((difference (+ (- (logand a #xf0) (logand value #xf0)) low)))
            (when (minusp difference)
              (decf difference #x60))
            (setf (cpu-a cpu) (logand difference #xff)))))))

(defun compare (cpu register value)
  "Set CPU's flags as if VALUE had been subtracted from REGISTER, as CMP, CPX and CPY do."
  (set-flag cpu +carry+ (>= register value))
  (set-nz cpu (logand (- register value) #xff)))

(defun shift (cpu address function)
  "Apply FUNCTION, which takes an octet and the carry and returns the new octet and the new carry, to the octet at ADDRESS, or to the accumulator if ADDRESS is NIL."
  (multiple-value-bind (result carry)
      (funcall function (if address (peek cpu address) (cpu-a cpu)) (flag cpu +carry+))
    (set-flag cpu +carry+ carry)
    (set-nz cpu result)
    (if address
        (poke cpu address result)
        (setf (cpu-a cpu) result))))

(defun branch (cpu address condition)
  "Jump to ADDRESS if CONDITION is true."
  (when condition
    (setf (cpu-pc cpu) address)))

(defun interrupt (cpu vector &key (break nil))
  "Push CPU's program counter and status, with the B flag set if BREAK is true, disable interrupts, and jump through VECTOR."
  (push-word cpu (cpu-pc cpu))
  (push-octet cpu (logior (cpu-p cpu)
                          (ash 1 +unused+)
                          (if break (ash 1 +break+) 0)))
  (set-flag cpu +interrupt+ t)
  (setf (cpu-pc cpu) (read-word (cpu-memory cpu) vector)))

(defun pull-status (cpu)
  "Pull CPU's status register off its stack, which has no B flag, and whose unused bit is always 1."
  (setf (cpu-p cpu) (logior (logand (pull-octet cpu) (lognot (ash 1 +break+)) #xff)
                            (ash 1 +unused+))))

(defparameter *instruction-functions*
  (list
   :adc (lambda (cpu address) (add-with-carry cpu (peek cpu address)))
   :and (lambda (cpu address) (setf (cpu-a cpu) (set-nz cpu (logand (cpu-a cpu) (peek cpu address)))))
   :asl (lambda (cpu address)
          (shift cpu address (lambda (octet carry)
                               (declare (ignore carry))
                               (values (logand (ash octet 1) #xff) (ldb (byte 1 7) octet)))))
   :bcc (lambda (cpu address) (branch cpu address (zerop (flag cpu +carry+))))
   :bcs (lambda (cpu address) (branch cpu address (plusp (flag cpu +carry+))))
   :beq (lambda (cpu address) (branch cpu address (plusp (flag cpu +zero+))))
   :bit (lambda (cpu address)
          (let ((octet (peek cpu address)))
            (set-flag cpu +zero+ (zerop (logand (cpu-a cpu) octet)))
            (set-flag cpu +negative+ (logbitp 7 octet))
            (set-flag cpu +overflow+ (logbitp 6 octet))))
   :bmi (lambda (cpu address) (branch cpu address (plusp (flag cpu +negative+))))
   :bne (lambda (cpu address) (branch cpu address (zerop (flag cpu +zero+))))
   :bpl (lambda (cpu address) (branch cpu address (zerop (flag cpu +negative+))))
   :brk (lambda (cpu address)
          (declare (ignore address))
          ;; BRK skips the octet after it, which is often a signature.
          (setf (cpu-pc cpu) (logand (1+ (cpu-pc cpu)) #xffff))
          (interrupt cpu #xfffe :break t))
   :bvc (lambda (cpu address) (branch cpu address (zerop (flag cpu +overflow+))))
   :bvs (lambda (cpu address) (branch cpu address (plusp (flag cpu +overflow+))))
   :clc (lambda (cpu address) (declare (ignore address)) (set-flag cpu +carry+ nil))
   :cld (lambda (cpu address) (declare (ignore address)) (set-flag cpu +decimal+ nil))
   :cli (lambda (cpu address) (declare (ignore address)) (set-flag cpu +interrupt+ nil))
   :clv (lambda (cpu address) (declare (ignore address)) (set-flag cpu +overflow+ nil))
   :cmp (lambda (cpu address) (compare cpu (cpu-a cpu) (peek cpu address)))
   :cpx (lambda (cpu address) (compare cpu (cpu-x cpu) (peek cpu address)))
   :cpy (lambda (cpu address) (compare cpu (cpu-y cpu) (peek cpu address)))
   :dec (lambda (cpu address) (poke cpu address (set-nz cpu (logand (1- (peek cpu address)) #xff))))
   :dex (lambda (cpu address) (declare (ignore address)) (setf (cpu-x cpu) (set-nz cpu (logand (1- (cpu-x cpu)) #xff))))
   :dey (lambda (cpu address) (declare (ignore address)) (setf (cpu-y cpu) (set-nz cpu (logand (1- (cpu-y cpu)) #xff))))
   :eor (lambda (cpu address) (setf (cpu-a cpu) (set-nz cpu (logxor (cpu-a cpu) (peek cpu address)))))
   :inc (lambda (cpu address) (poke cpu address (set-nz cpu (logand (1+ (peek cpu address)) #xff))))
   :inx (lambda (cpu address) (declare (ignore address)) (setf (cpu-x cpu) (set-nz cpu (logand (1+ (cpu-x cpu)) #xff))))
   :iny (lambda (cpu address) (declare (ignore address)) (setf (cpu-y cpu) (set-nz cpu (logand (1+ (cpu-y cpu)) #xff))))
   :jmp (lambda (cpu address) (setf (cpu-pc cpu) address))
   :jsr (lambda (cpu address)
          ;; JSR pushes the address of its own last octet, not of the next instruction.
          (push-word cpu (logand (1- (cpu-pc cpu)) #xffff))
          (setf (cpu-pc cpu) address))
   :lda (lambda (cpu address) (setf (cpu-a cpu) (set-nz cpu (peek cpu address))))
   :ldx (lambda (cpu address) (setf (cpu-x cpu) (set-nz cpu (peek cpu address))))
   :ldy (lambda (cpu address) (setf (cpu-y cpu) (set-nz cpu (peek cpu address))))
   :lsr (lambda (cpu address)
          (shift cpu address (lambda (octet carry)
                               (declare (ignore carry))
                               (values (ash octet -1) (ldb (byte 1 0) octet)))))
   :nop (lambda (cpu address) (declare (ignore cpu address)))
   :ora (lambda (cpu address) (setf (cpu-a cpu) (set-nz cpu (logior (cpu-a cpu) (peek cpu address)))))
   :pha (lambda (cpu address) (declare (ignore address)) (push-octet cpu (cpu-a cpu)))
   :php (lambda (cpu address)
          (declare (ignore address))
          (push-octet cpu (logior (cpu-p cpu) (ash 1 +break+) (ash 1 +unused+))))
   :pla (lambda (cpu address) (declare (ignore address)) (setf (cpu-a cpu) (set-nz cpu (pull-octet cpu))))
   :plp (lambda (cpu address) (declare (ignore address)) (pull-status cpu))
   :rol (lambda (cpu address)
          (shift cpu address (lambda (octet carry)
                               (values (logior (logand (ash octet 1) #xff) carry) (ldb (byte 1 7) octet)))))
   :ror (lambda (cpu address)
          (shift cpu address (lambda (octet carry)
                               (values (logior (ash octet -1) (ash carry 7)) (ldb (byte 1 0) octet)))))
   :rti (lambda (cpu address)
          (declare (ignore address))
          (pull-status cpu)
          (setf (cpu-pc cpu) (pull-word cpu)))
   :rts (lambda (cpu address)
          (declare (ignore address))
          (setf (cpu-pc cpu) (logand (1+ (pull-word cpu)) #xffff)))
   :sbc (lambda (cpu address) (subtract-with-borrow cpu (peek cpu address)))
   :sec (lambda (cpu address) (declare (ignore address)) (set-flag cpu +carry+ t))
   :sed (lambda (cpu address) (declare (ignore address)) (set-flag cpu +decimal+ t))
   :sei (lambda (cpu address) (declare (ignore address)) (set-flag cpu +interrupt+ t))
   :sta (lambda (cpu address) (poke cpu address (cpu-a cpu)))
   :stx (lambda (cpu address) (poke cpu address (cpu-x cpu)))
   :sty (lambda (cpu address) (poke cpu address (cpu-y cpu)))
   :tax (lambda (cpu address) (declare (ignore address)) (setf (cpu-x cpu) (set-nz cpu (cpu-a cpu))))
   :tay (lambda (cpu address) (declare (ignore address)) (setf (cpu-y cpu) (set-nz cpu (cpu-a cpu))))
   :tsx (lambda (cpu address) (declare (ignore address)) (setf (cpu-x cpu) (set-nz cpu (cpu-sp cpu))))
   :txa (lambda (cpu address) (declare (ignore address)) (setf (cpu-a cpu) (set-nz cpu (cpu-x cpu))))
   ;; TXS is the only transfer that leaves the flags alone.
   :txs (lambda (cpu address) (declare (ignore address)) (setf (cpu-sp cpu) (cpu-x cpu)))
   :tya (lambda (cpu address) (declare (ignore address)) (setf (cpu-a cpu) (set-nz cpu (cpu-y cpu)))))
  "A property list of each instruction's function, by mnemonic.")

(define-condition undocumented-opcode (error)
  ((opcode :initarg :opcode :reader undocumented-opcode-opcode)
   (address :initarg :address :reader undocumented-opcode-address))
  (:report (lambda (condition stream)
             (format stream "Lorenzo doesn't run the undocumented opcode $~2,'0x, at $~4,'0x."
                     (undocumented-opcode-opcode condition)
                     (undocumented-opcode-address condition))))
  (:documentation "Signalled when the CPU reaches an opcode that isn't in the instruction set."))

(defun build-handlers ()
  "Return a vector of 256 functions, one for each opcode, that each run one instruction on a CPU whose program counter has just passed the opcode."
  (let ((handlers (make-array 256)))
    (dotimes (opcode 256 handlers)
      (let ((entry (aref *opcodes* opcode))
            (opcode opcode))
        (setf (aref handlers opcode)
              (if (null entry)
                  (lambda (cpu)
                    (error 'undocumented-opcode
                           :opcode opcode
                           :address (logand (1- (cpu-pc cpu)) #xffff)))
                  (let ((mode (mode-function (cdr entry)))
                        (instruction (getf *instruction-functions* (car entry))))
                    (lambda (cpu)
                      (funcall instruction cpu (funcall mode cpu))))))))))

(defparameter *handlers* (build-handlers)
  "The function that runs each opcode.")

(defun step-cpu (cpu)
  "Run the instruction at CPU's program counter, and return CPU."
  (incf (cpu-instructions cpu))
  (funcall (the function (svref *handlers* (fetch cpu))) cpu)
  cpu)

(defun reset-cpu (cpu)
  "Start CPU as a 6502 starts when it's reset: with interrupts disabled, and at the address in the reset vector, $FFFC."
  (setf (cpu-sp cpu) #xfd
        (cpu-p cpu) #x24
        (cpu-instructions cpu) 0
        (cpu-pc cpu) (read-word (cpu-memory cpu) #xfffc))
  cpu)

(defun irq (cpu)
  "Interrupt CPU through the IRQ vector at $FFFE, unless its I flag disables interrupts.  Return true if it was interrupted."
  (when (zerop (flag cpu +interrupt+))
    (interrupt cpu #xfffe)
    t))

(defun nmi (cpu)
  "Interrupt CPU through the NMI vector at $FFFA, which nothing can disable."
  (interrupt cpu #xfffa)
  t)

(defun flags-string (cpu)
  "Return CPU's flags as a string, such as \"Nv-bdIzc\", with a capital for each flag that's set."
  (let ((string (copy-seq "nv-bdizc")))
    (loop for bit from 7 downto 0
          for i from 0
          unless (= bit +unused+)
            do (when (logbitp bit (cpu-p cpu))
                 (setf (char string i) (char-upcase (char string i)))))
    string))

(defmethod print-object ((cpu cpu) stream)
  (print-unreadable-object (cpu stream :type t)
    (format stream "PC=$~4,'0x A=$~2,'0x X=$~2,'0x Y=$~2,'0x SP=$~2,'0x ~a"
            (cpu-pc cpu) (cpu-a cpu) (cpu-x cpu) (cpu-y cpu) (cpu-sp cpu)
            (flags-string cpu))))
```

Create `tests/cpu.lisp`, with a test for each of the details above, and add `(:file "cpu")` to the test system's components:

```lisp
;;;; tests/cpu.lisp

(in-package #:lorenzo/tests)

(in-suite lorenzo)

(defun cpu-with (octets &key (address #x0200))
  "Return a CPU with OCTETS in its memory at ADDRESS, ready to run them."
  (let ((cpu (make-cpu)))
    (load-octets (cpu-memory cpu) octets address)
    (setf (cpu-pc cpu) address)
    cpu))

(defun run-steps (cpu count)
  "Run COUNT instructions on CPU, and return CPU."
  (dotimes (i count cpu)
    (step-cpu cpu)))

(test countdown
  "LDX #5, then DEX and BNE until X is zero, takes eleven instructions."
  ;; ldx #$05 / loop: dex / bne loop
  (let ((cpu (run-steps (cpu-with #(#xa2 #x05 #xca #xd0 #xfd)) 11)))
    (is (= 0 (cpu-x cpu)))
    (is (= #x0205 (cpu-pc cpu)))
    (is (string= "nv-bdIZc" (flags-string cpu)))))

(test subroutine
  "JSR pushes the address of its own last octet, and RTS returns past it."
  ;; jsr $0206 / brk / brk / brk / rts
  (let ((cpu (cpu-with #(#x20 #x06 #x02 #x00 #x00 #x00 #x60))))
    (step-cpu cpu)
    (is (= #x0206 (cpu-pc cpu)))
    (is (= #xfb (cpu-sp cpu)))
    (is (= #x02 (aref (cpu-memory cpu) #x01fd)))
    (is (= #x02 (aref (cpu-memory cpu) #x01fc)))
    (step-cpu cpu)
    (is (= #x0203 (cpu-pc cpu)))))

(test decimal-mode
  "In decimal mode, $09 + $01 is $10, and $10 - $01 is $09."
  ;; sed / clc / lda #$09 / adc #$01 / sec / sbc #$01
  (let ((cpu (cpu-with #(#xf8 #x18 #xa9 #x09 #x69 #x01 #x38 #xe9 #x01))))
    (run-steps cpu 4)
    (is (= #x10 (cpu-a cpu)))
    (run-steps cpu 2)
    (is (= #x09 (cpu-a cpu)))))

(test indirect-jump-bug
  "JMP ($02FF) reads the high octet of its target from $0200, not $0300."
  (let ((cpu (cpu-with #(#x6c #xff #x02))))
    (setf (aref (cpu-memory cpu) #x02ff) #x34
          (aref (cpu-memory cpu) #x0300) #x56)
    (step-cpu cpu)
    (is (= #x6c34 (cpu-pc cpu)))))

(test stack-wraps
  "Pushing with the stack pointer at $00 wraps it around to $FF, within page 1."
  ;; ldx #$00 / txs / pha
  (let ((cpu (run-steps (cpu-with #(#xa2 #x00 #x9a #x48)) 3)))
    (is (= #xff (cpu-sp cpu)))))

(test break-and-return
  "BRK pushes the address after its signature octet and the status with B set, and RTI returns there."
  (let ((cpu (cpu-with #(#x00 #xff #xea))))
    (load-octets (cpu-memory cpu) #(#x00 #x03) #xfffe)
    (load-octets (cpu-memory cpu) #(#x40) #x0300)
    (step-cpu cpu)
    (is (= #x0300 (cpu-pc cpu)))
    (is (logbitp 4 (aref (cpu-memory cpu) (+ #x100 (cpu-sp cpu) 1))))
    (step-cpu cpu)
    (is (= #x0202 (cpu-pc cpu)))))

(test undocumented
  "An undocumented opcode is an error, not a guess."
  (signals undocumented-opcode (step-cpu (cpu-with #(#x02)))))
```

##### In the REPL

```lisp
(ql:quickload "lorenzo")

(in-package :lorenzo)

(defparameter *cpu* (make-cpu))

(progn
  (load-octets (cpu-memory *cpu*) #(#xa2 #x05 #xca #xd0 #xfd #x00) #x0200)
  (setf (cpu-pc *cpu*) #x0200)
  *cpu*)

(disassemble-6502 (cpu-memory *cpu*) #x0200 #x0206)

(step-cpu *cpu*)

(step-cpu *cpu*)

(step-cpu *cpu*)

(loop repeat 8 do (step-cpu *cpu*) finally (return *cpu*))

(cpu-instructions *cpu*)

(defparameter *decimal* (make-cpu))

(progn
  (load-octets (cpu-memory *decimal*) #(#xf8 #x18 #xa9 #x19 #x69 #x28) #x0200)
  (setf (cpu-pc *decimal*) #x0200)
  (loop repeat 4 do (step-cpu *decimal*) finally (return *decimal*)))

(step-cpu (make-cpu))

(step-cpu (make-cpu :memory (load-octets (make-memory) #(#x02) 0)))

(ql:quickload "lorenzo/tests")

(asdf:test-system "lorenzo")
```

##### What You Should See

```
* (ql:quickload "lorenzo")
To load "lorenzo":
  Load 1 ASDF system:
    lorenzo
; Loading "lorenzo"
..................................................
[package lorenzo].....
("lorenzo")

* (in-package :lorenzo)
#<PACKAGE "LORENZO">

* (defparameter *cpu* (make-cpu))
*CPU*

* (progn
    (load-octets (cpu-memory *cpu*) #(#xa2 #x05 #xca #xd0 #xfd #x00) #x0200)
    (setf (cpu-pc *cpu*) #x0200)
    *cpu*)
#<CPU PC=$0200 A=$00 X=$00 Y=$00 SP=$FD nv-bdIzc>

* (disassemble-6502 (cpu-memory *cpu*) #x0200 #x0206)
0200  A2 05     ldx #$05
0202  CA        dex
0203  D0 FD     bne $0202
0205  00        brk
NIL

* (step-cpu *cpu*)
#<CPU PC=$0202 A=$00 X=$05 Y=$00 SP=$FD nv-bdIzc>

* (step-cpu *cpu*)
#<CPU PC=$0203 A=$00 X=$04 Y=$00 SP=$FD nv-bdIzc>

* (step-cpu *cpu*)
#<CPU PC=$0202 A=$00 X=$04 Y=$00 SP=$FD nv-bdIzc>

* (loop repeat 8 do (step-cpu *cpu*) finally (return *cpu*))
#<CPU PC=$0205 A=$00 X=$00 Y=$00 SP=$FD nv-bdIZc>

* (cpu-instructions *cpu*)
11

* (defparameter *decimal* (make-cpu))
*DECIMAL*

* (progn
    (load-octets (cpu-memory *decimal*) #(#xf8 #x18 #xa9 #x19 #x69 #x28) #x0200)
    (setf (cpu-pc *decimal*) #x0200)
    (loop repeat 4 do (step-cpu *decimal*) finally (return *decimal*)))
#<CPU PC=$0206 A=$47 X=$00 Y=$00 SP=$FD nv-bDIzc>

* (step-cpu (make-cpu))
#<CPU PC=$0000 A=$00 X=$00 Y=$00 SP=$FA nv-bdIzc>

* (step-cpu (make-cpu :memory (load-octets (make-memory) #(#x02) 0)))
;; Error (UNDOCUMENTED-OPCODE): Lorenzo doesn't run the undocumented opcode $02, at $0000.

* (ql:quickload "lorenzo/tests")
To load "lorenzo/tests":
  Load 1 ASDF system:
    lorenzo/tests
; Loading "lorenzo/tests"
..................................................
[package lorenzo/tests].
("lorenzo/tests")

* (asdf:test-system "lorenzo")

Running test suite LORENZO
 Running test HEXDUMP-FORMAT .
 Running test NOT-ELF .
 Running test READ-SPEECH ...
 Running test DISASSEMBLE-COUNT-WORDS ..
 Running test INSTRUCTION-SET-COUNTS ...
 Running test AGREES-WITH-DA65 .......................................................................................................................................................
 Running test COUNTDOWN ...
 Running test SUBROUTINE .....
 Running test DECIMAL-MODE ..
 Running test INDIRECT-JUMP-BUG .
 Running test STACK-WRAPS .
 Running test BREAK-AND-RETURN ...
 Running test UNDOCUMENTED .
 Did 177 checks.
    Pass: 177 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The loop counts `X` down from 5 to 0, one `DEX` and one `BNE` at a time, and stops on the `BRK` at `$0205` after eleven instructions, with the `Z` flag set.  In decimal mode, `$19 + $28` is `$47`, as it should be, where binary would have given `$41`.  A CPU made with nothing in its memory runs a `BRK`, since its opcode is `$00`: it pushes three octets, which leaves the stack pointer at `$FA`, and jumps through the vector at `$FFFE`, which is zero too.  An undocumented opcode is an error, not a guess.

#### Stage 5: Proving It

The tests in Stage 4 check a few details, and every emulator's author writes tests like them.  They can't check everything: 151 opcodes, with every combination of flags going in and coming out, and every way that an address can cross a page or wrap around, is far more than anyone writes by hand.  Klaus Dormann's functional test does check them.  It's a 6502 program, of about 13 KB, which runs every documented instruction in every addressing mode, with operands chosen to set and clear every flag, and checks each result.  Whenever a check fails, it branches to itself, so the processor is trapped in a loop at the address of the failed check; if every check passes, it jumps to itself at one known address, at the end.

The test comes as assembly language for an assembler called as65, with a listing of every line and its address, and a binary that's already assembled: a 64 KB image of memory, which starts at `$0400`.  It's licensed under the GPL, version 3, so it's not copied into Lorenzo, whose licence is MIT; you clone it into your home folder, and the tests look for it there, and skip it if it isn't there.

##### In the File

Add `(:file "trap")` after `(:file "cpu")` in both systems' components in `lorenzo.asd`, and the new exports to `src/package.lisp`:

```lisp
   ;; Running until a trap
   #:run-until-trap
   #:load-image))
```

Create `src/trap.lisp`, which runs a program until it's trapped:

```lisp
;;;; src/trap.lisp
;;;;
;;;; Running a program until it traps itself in a loop, as Klaus
;;;; Dormann's functional test does when it finishes or fails.

(in-package #:lorenzo)

(defun run-until-trap (cpu &key (limit 200000000))
  "Run CPU until an instruction jumps or branches to itself, or until it has run LIMIT instructions.  Return the address of the trap, or NIL if the limit came first."
  (loop repeat limit
        do (let ((pc (cpu-pc cpu)))
             (step-cpu cpu)
             (when (= pc (cpu-pc cpu))
               (return pc)))))

(defun load-image (path &key (start #x0400))
  "Return a CPU with the 64 KB image at PATH in its memory, ready to start at START."
  (let ((cpu (make-cpu)))
    (load-octets (cpu-memory cpu) (read-octets path) 0)
    (setf (cpu-pc cpu) start)
    cpu))
```

Create `tests/trap.lisp`, and add `(:file "trap")` to the test system's components:

```lisp
;;;; tests/trap.lisp

(in-package #:lorenzo/tests)

(in-suite lorenzo)

(defparameter *functional-test*
  (merge-pathnames "6502_65C02_functional_tests/bin_files/6502_functional_test.bin"
                   (user-homedir-pathname))
  "Where Klaus Dormann's functional test is, downloaded from GitHub, and not part of Lorenzo.")

(test functional-test
  "Klaus Dormann's functional test finishes in its success trap, at $3469."
  (if (not (probe-file *functional-test*))
      (skip "Klaus Dormann's functional test isn't in ~a." *functional-test*)
      (is (= #x3469 (run-until-trap (load-image *functional-test*))))))
```

##### On the Command Line

Clone the tests into your home folder, and find the address of the success trap in the listing:

```bash
$ cd ~ && git clone --quiet https://github.com/Klaus2m5/6502_65C02_functional_tests.git && ls 6502_65C02_functional_tests/bin_files
$ grep -n -B2 'jmp \*  *;test passed' ~/6502_65C02_functional_tests/bin_files/6502_functional_test.lst
```

##### In the REPL

Run the test, then break decimal mode on purpose, by redefining `add-with-carry` to add in binary only, to see what the test does with a bug:

```lisp
(ql:quickload "lorenzo")

(in-package :lorenzo)

(defparameter *functional-test*
  (merge-pathnames "6502_65C02_functional_tests/bin_files/6502_functional_test.bin"
                   (user-homedir-pathname)))

(defparameter *cpu* (load-image *functional-test*))

(time (format t "Trapped at $~4,'0x~%" (run-until-trap *cpu*)))

*cpu*

(cpu-instructions *cpu*)

(defparameter *add-with-carry* #'add-with-carry)

(defun add-with-carry (cpu value)
  "Add VALUE and the carry to CPU's accumulator, in binary only."
  (let* ((a (cpu-a cpu))
         (binary (+ a value (flag cpu +carry+))))
    (set-flag cpu +carry+ (> binary #xff))
    (set-flag cpu +overflow+ (logbitp 7 (logand (logxor a binary) (logxor value binary))))
    (setf (cpu-a cpu) (set-nz cpu (logand binary #xff)))))

(format t "Trapped at $~4,'0x~%" (run-until-trap (load-image *functional-test*)))
```

Look up the trap's address in the listing:

```bash
$ grep -n -B8 '^3477 ' ~/6502_65C02_functional_tests/bin_files/6502_functional_test.lst
```

Put the real `add-with-carry` back, and run the test again; then run it on cl-6502, for comparison:

```lisp
(setf (fdefinition 'add-with-carry) *add-with-carry*)

(format t "Trapped at $~4,'0x~%" (run-until-trap (load-image *functional-test*)))

(ql:quickload "cl-6502")

(let ((cpu (6502:make-cpu)))
  (replace 6502::*ram* (read-octets *functional-test*))
  (setf (6502:cpu-pc cpu) #x0400)
  (time (loop for pc = (6502:cpu-pc cpu)
              for count from 1
              do (6502:step-cpu cpu (6502:get-byte pc))
              when (= pc (6502:cpu-pc cpu))
                return (format t "Trapped at $~4,'0x after ~:d instructions~%" pc count))))

(ql:quickload "lorenzo/tests")

(asdf:test-system "lorenzo")
```

##### What You Should See

```
$ cd ~ && git clone --quiet https://github.com/Klaus2m5/6502_65C02_functional_tests.git && ls 6502_65C02_functional_tests/bin_files
fatal: destination path '6502_65C02_functional_tests' already exists and is not an empty directory.

$ grep -n -B2 'jmp \*  *;test passed' ~/6502_65C02_functional_tests/bin_files/6502_functional_test.lst
180-                        ; therefore a RTS inside the success macro is not possible
181-                        success macro
182:                                jmp *           ;test passed, no errors
--
13375-                        ; -------------       
13376-                                success         ;if you get here everything went well
13377:3469 : 4c6934          >        jmp *           ;test passed, no errors

* (ql:quickload "lorenzo")
To load "lorenzo":
  Load 1 ASDF system:
    lorenzo
; Loading "lorenzo"
..................................................
[package lorenzo].....
("lorenzo")

* (in-package :lorenzo)
#<PACKAGE "LORENZO">

* (defparameter *functional-test*
    (merge-pathnames "6502_65C02_functional_tests/bin_files/6502_functional_test.bin"
                     (user-homedir-pathname)))
*FUNCTIONAL-TEST*

* (defparameter *cpu* (load-image *functional-test*))
*CPU*

* (time (format t "Trapped at $~4,'0x~%" (run-until-trap *cpu*)))
Trapped at $3469
Evaluation took:
  0.390 seconds of real time
  0.390273 seconds of total run time (0.390154 user, 0.000119 system)
  100.00% CPU
  1,053,784,368 processor cycles
  0 bytes consed
  
NIL

* *cpu*
#<CPU PC=$3469 A=$F0 X=$0E Y=$FF SP=$FF NV-bdizC>

* (cpu-instructions *cpu*)
30646177

* (defparameter *add-with-carry* #'add-with-carry)
*ADD-WITH-CARRY*

* (defun add-with-carry (cpu value)
    "Add VALUE and the carry to CPU's accumulator, in binary only."
    (let* ((a (cpu-a cpu))
           (binary (+ a value (flag cpu +carry+))))
      (set-flag cpu +carry+ (> binary #xff))
      (set-flag cpu +overflow+ (logbitp 7 (logand (logxor a binary) (logxor value binary))))
      (setf (cpu-a cpu) (set-nz cpu (logand binary #xff)))))
ADD-WITH-CARRY

* (format t "Trapped at $~4,'0x~%" (run-until-trap (load-image *functional-test*)))
Trapped at $3477
NIL

$ grep -n -B8 '^3477 ' ~/6502_65C02_functional_tests/bin_files/6502_functional_test.lst
13389-346f :                  chkdad
13390-                        ; decimal ADC / SBC zp
13391-346f : 08                       php             ;save carry for subtract
13392-3470 : a50d                     lda ad1
13393-3472 : 650e                     adc ad2         ;perform add
13394-3474 : 08                       php          
13395-3475 : c50f                     cmp adrl        ;check result
13396-                                trap_ne         ;bad result
13397:3477 : d0fe            >        bne *           ;failed not equal (non zero)

* (setf (fdefinition 'add-with-carry) *add-with-carry*)
#<FUNCTION ADD-WITH-CARRY>

* (format t "Trapped at $~4,'0x~%" (run-until-trap (load-image *functional-test*)))
Trapped at $3469
NIL

* (ql:quickload "cl-6502")
To load "cl-6502":
  Load 1 ASDF system:
    cl-6502
; Loading "cl-6502"
[package 6502]....................................
[package cl-6502]...........................
("cl-6502")

* (let ((cpu (6502:make-cpu)))
    (replace 6502::*ram* (read-octets *functional-test*))
    (setf (6502:cpu-pc cpu) #x0400)
    (time (loop for pc = (6502:cpu-pc cpu)
                for count from 1
                do (6502:step-cpu cpu (6502:get-byte pc))
                when (= pc (6502:cpu-pc cpu))
                  return (format t "Trapped at $~4,'0x after ~:d instructions~%" pc count))))
Trapped at $3477 after 26,764,029 instructions
Evaluation took:
  0.400 seconds of real time
  0.400358 seconds of total run time (0.400352 user, 0.000006 system)
  100.00% CPU
  1,080,998,996 processor cycles
  0 bytes consed
  
NIL

* (ql:quickload "lorenzo/tests")
To load "lorenzo/tests":
  Load 1 ASDF system:
    lorenzo/tests
; Loading "lorenzo/tests"
[package lorenzo/tests]..
("lorenzo/tests")

* (asdf:test-system "lorenzo")

Running test suite LORENZO
 Running test HEXDUMP-FORMAT .
 Running test NOT-ELF .
 Running test READ-SPEECH ...
 Running test DISASSEMBLE-COUNT-WORDS ..
 Running test INSTRUCTION-SET-COUNTS ...
 Running test AGREES-WITH-DA65 .......................................................................................................................................................
 Running test COUNTDOWN ...
 Running test SUBROUTINE .....
 Running test DECIMAL-MODE ..
 Running test INDIRECT-JUMP-BUG .
 Running test STACK-WRAPS .
 Running test BREAK-AND-RETURN ...
 Running test UNDOCUMENTED .
 Running test FUNCTIONAL-TEST .
 Did 178 checks.
    Pass: 178 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

Lorenzo reaches the success trap at `$3469`, after 30,646,177 instructions, in under four tenths of a second: around 80 million 6502 instructions a second, where a real 6502 at 1 MHz ran about 300,000.  With decimal mode broken, the test stops at `$3477`, and the listing shows exactly where: the check of the result of an `ADC`, in the part of the test that adds every pair of decimal numbers.  That's how the test is meant to be used.  An emulator that's wrong stops somewhere, and the address leads straight to the line of the test that failed, and to the instruction that it was testing.

cl-6502 stops at the same address, `$3477`, after nearly 27 million instructions.  That isn't a bug, but a choice: Brit Butler wrote it to emulate the processor in the NES, whose 6502 has no decimal mode, and it ignores the `D` flag, as its documentation says.  Up to that point, it runs at about 68 million instructions a second, a little more slowly than Lorenzo.  Notice, too, the comment above the check in the listing: the functional test only tests decimal mode with valid decimal operands, and ignores the `N`, `V` and `Z` flags after a decimal `ADC` or `SBC`, which the NMOS 6502 sets in its own peculiar way.  Bruce Clark's decimal test, which is in the same repository, checks those too.

#### Stage 6: Running Compiled C

A processor that passes the functional test can run real programs, and the easiest real programs to get for the 6502 are ones that you compile yourself.  **cc65** is a C compiler for the 6502, with an assembler, ca65, a linker, ld65, the disassembler da65 that you used in Stage 3, and a simulator, sim65, which runs programs compiled for its own target, `sim6502`, with no hardware around the processor at all.  Since a program with no hardware can't print anything or read anything, sim65 lets it call out to the simulator for that, at six addresses at the top of memory, from `$FFF4` to `$FFF9`: `open`, `close`, `read`, `write`, a call that gives the program its arguments, and `exit`.  When the program calls a subroutine at one of those addresses with `JSR`, the simulator does what the call asks, as an operating system would, and returns to the program as if it had run an `RTS`.

A `sim6502` program's file starts with a header of 12 octets, which cc65 documents with the simulator, and whose fields are read by sim65's `main.c`:

| Octets | Field |
|---|---|
| 0 to 4 | The signature, `sim65` in ASCII |
| 5 | The version of the header, 2 |
| 6 | The processor: 0 for the 6502, 1 for the 65C02 |
| 7 | The zero-page address of cc65's stack pointer |
| 8 and 9 | The address to load the rest of the file at |
| 10 and 11 | The address to start at |

cc65's programs don't use the 6502's stack for their variables, since it's only 256 octets.  They keep a second stack, in ordinary memory, from the top of the program's memory downwards, with a pointer to it in two octets of page zero, called `sp`; the 6502's own stack only holds return addresses.  That's why sim65's header says where `sp` is: the simulator has to read the arguments of `open`, `read` and `write` from that stack, and write the program's arguments onto it.

##### In the File

Create three C programs in `samples`.  `hello.c` prints its arguments, and returns how many there were, as its exit code:

```c
/* hello.c: Lorenzo's first C program, compiled by cc65. */

#include <stdio.h>

int main (int argc, char *argv[])
{
  int i;

  printf ("The Great Lorenzo, playing %d parts:\n", argc - 1);
  for (i = 1; i < argc; i++)
    printf ("  %s\n", argv[i]);
  return argc - 1;
}
```

`words.c` counts the words on its standard input.  Its two counters are global variables, which you'll find again in Stage 7 and watch in Stage 8:

```c
/* words.c: count the words on standard input, as speech.c does. */

#include <stdio.h>

int words, inside;

int main (void)
{
  int c;

  while ((c = getchar ()) != EOF) {
    if (c == ' ' || c == '\n')
      inside = 0;
    else if (!inside) {
      inside = 1;
      words++;
    }
  }
  printf ("%d words\n", words);
  return 0;
}
```

`sieve.c` counts the primes below 8192, fifty times over, to give Lorenzo enough work to time:

```c
/* sieve.c: count the primes below 8192, fifty times over, to give
   Lorenzo some work to be timed on. */

#include <stdio.h>
#include <string.h>

#define SIZE 8192
#define ROUNDS 50

static unsigned char composite[SIZE];

int main (void)
{
  unsigned i, j, count, round;

  for (round = 0; round < ROUNDS; round++) {
    memset (composite, 0, SIZE);
    count = 0;
    for (i = 2; i < SIZE; i++) {
      if (!composite[i]) {
        count++;
        for (j = i + i; j < SIZE; j += i)
          composite[j] = 1;
      }
    }
  }
  printf ("%u primes below %u\n", count, SIZE);
  return 0;
}
```

Add `(:file "sim65")` after `(:file "trap")` in both systems' components in `lorenzo.asd`, and the new exports to `src/package.lisp`:

```lisp
   ;; sim65's programs
   #:sim65-error
   #:load-sim65
   #:sim65-cpu
   #:start-sim65
   #:step-sim65
   #:run-sim65))
```

Create `src/sim65.lisp`.  Each of the calls out to the simulator reads its arguments as sim65 does: the last argument is in `A` and `X`, as cc65 passes an `int`, and the others are on cc65's stack, read and dropped by `pop-parameter`.  `open` is variadic, like C's, so cc65 also passes the number of octets of arguments in `Y`, which is how `pv-open` knows whether a mode was given.  `step-sim65` runs one step of a program, an instruction or a call to the simulator, so that Penny can use it in Stage 8; `run-sim65` runs a program to the end.

```lisp
;;;; src/sim65.lisp
;;;;
;;;; Running programs compiled by cc65 for its sim6502 target, as cc65's
;;;; own simulator, sim65, runs them: the file's header, and the calls
;;;; that the program makes out to the simulator, through six addresses
;;;; at the top of memory.

(in-package #:lorenzo)

(define-condition sim65-error (error)
  ((path :initarg :path :reader sim65-error-path)
   (reason :initarg :reason :reader sim65-error-reason))
  (:report (lambda (condition stream)
             (format stream "~a isn't a program that Lorenzo can run: ~a."
                     (sim65-error-path condition) (sim65-error-reason condition))))
  (:documentation "Signalled when a file isn't a 6502 program in sim65's format."))

(defconstant +paravirt-base+ #xfff4
  "The lowest of the addresses that a sim65 program calls to reach the simulator.")

(defstruct (sim65 (:constructor make-sim65 (cpu sp-address arguments input output)))
  "A sim65 program on a CPU: the zero-page address of cc65's software stack pointer, the program's arguments, and the streams for its file descriptors."
  cpu
  sp-address
  arguments
  (files (make-hash-table))
  input
  output
  (exit-code nil))

(defun load-sim65 (path)
  "Read the sim65 program at PATH into a new CPU.  Return the CPU and the zero-page address of the program's software stack pointer."
  (let ((octets (read-octets path)))
    (flet ((fail (reason)
             (error 'sim65-error :path path :reason reason)))
      (unless (and (> (length octets) 12)
                   (string= "sim65" (map 'string #'code-char (subseq octets 0 5))))
        (fail "it doesn't start with sim65's signature"))
      (unless (= 2 (aref octets 5))
        (fail (format nil "its header is version ~d, not 2" (aref octets 5))))
      (unless (= 0 (aref octets 6))
        (fail "it's for the 65C02"))
      (let ((load (nibbles:ub16ref/le octets 8))
            (reset (nibbles:ub16ref/le octets 10))
            (body (subseq octets 12))
            (cpu (make-cpu)))
        (when (> (+ load (length body)) +paravirt-base+)
          (fail "it's too large to fit below $FFF4"))
        (load-octets (cpu-memory cpu) body load)
        (load-octets (cpu-memory cpu) (vector (ldb (byte 8 0) reset) (ldb (byte 8 8) reset)) #xfffc)
        (values (reset-cpu cpu) (aref octets 7))))))

(defun ax (cpu)
  "Return the word in CPU's A and X registers, where cc65 keeps an int."
  (logior (cpu-a cpu) (ash (cpu-x cpu) 8)))

(defun (setf ax) (value cpu)
  "Store VALUE, an int, in CPU's A and X registers, as a word."
  (setf (cpu-a cpu) (ldb (byte 8 0) value)
        (cpu-x cpu) (ldb (byte 8 8) value))
  value)

(defun pop-parameter (sim increment)
  "Return the word at the top of cc65's software stack, and drop INCREMENT octets off the stack."
  (let* ((memory (cpu-memory (sim65-cpu sim)))
         (sp (read-word memory (sim65-sp-address sim))))
    (prog1 (read-word memory sp)
      (write-word memory (sim65-sp-address sim) (logand (+ sp increment) #xffff)))))

(defun write-word (memory address word)
  "Store WORD at ADDRESS in MEMORY, low octet first."
  (setf (aref memory address) (ldb (byte 8 0) word)
        (aref memory (logand (1+ address) #xffff)) (ldb (byte 8 8) word)))

(defun file-stream-for (sim descriptor)
  "Return the stream for DESCRIPTOR in SIM's program: its input, its output, the error output, or a file that it opened."
  (case descriptor
    (0 (sim65-input sim))
    (1 (sim65-output sim))
    (2 *error-output*)
    (t (gethash descriptor (sim65-files sim)))))

(defun pv-open (sim cpu)
  "Open the file named by the program, with the flags of cc65's open, and return a descriptor for it, or -1."
  (let* ((mode-size (- (cpu-y cpu) 4))
         (mode (pop-parameter sim mode-size))
         (flags (pop-parameter sim 2))
         (name (c-string (cpu-memory cpu) (pop-parameter sim 2)))
         (direction (case (logand flags #x03)
                      (1 :input)
                      (t :output)))
         (stream (ignore-errors
                  (open name :direction direction
                             :element-type '(unsigned-byte 8)
                             :if-exists (if (logtest flags #x40) :append :supersede)
                             :if-does-not-exist (if (logtest flags #x10) :create nil)))))
    (declare (ignore mode))
    (setf (ax cpu)
          (if (null stream)
              #xffff
              (let ((descriptor (loop for descriptor from 3
                                      unless (gethash descriptor (sim65-files sim))
                                        return descriptor)))
                (setf (gethash descriptor (sim65-files sim)) stream)
                descriptor)))))

(defun pv-close (sim cpu)
  "Close the file whose descriptor is in A and X, and return 0, or -1 if it isn't open."
  (let ((stream (gethash (ax cpu) (sim65-files sim))))
    (setf (ax cpu)
          (if stream
              (progn (close stream)
                     (remhash (ax cpu) (sim65-files sim))
                     0)
              #xffff))))

(defun pv-read (sim cpu)
  "Read up to the count in A and X into the program's buffer, and return how many octets were read, or -1."
  (let* ((count (ax cpu))
         (buffer (pop-parameter sim 2))
         (stream (file-stream-for sim (pop-parameter sim 2)))
         (memory (cpu-memory cpu)))
    (setf (ax cpu)
          (if (null stream)
              #xffff
              (loop for i from 0 below count
                    for item = (if (subtypep (stream-element-type stream) 'character)
                                   (let ((char (read-char stream nil nil)))
                                     (and char (char-code char)))
                                   (read-byte stream nil nil))
                    while item
                    do (setf (aref memory (logand (+ buffer i) #xffff)) item)
                    finally (return i))))))

(defun pv-write (sim cpu)
  "Write the count in A and X of octets from the program's buffer, and return the count, or -1."
  (let* ((count (ax cpu))
         (buffer (pop-parameter sim 2))
         (stream (file-stream-for sim (pop-parameter sim 2)))
         (memory (cpu-memory cpu)))
    (setf (ax cpu)
          (if (null stream)
              #xffff
              (progn
                (dotimes (i count)
                  (let ((octet (aref memory (logand (+ buffer i) #xffff))))
                    (if (subtypep (stream-element-type stream) 'character)
                        (write-char (code-char octet) stream)
                        (write-byte octet stream))))
                count)))))

(defun pv-arguments (sim cpu)
  "Copy the program's arguments onto cc65's software stack, as sim65 does, store argv where A and X point, and return argc."
  (let* ((memory (cpu-memory cpu))
         (arguments (sim65-arguments sim))
         (argv (ax cpu))
         (sp (read-word memory (sim65-sp-address sim)))
         (pointers (- sp (* 2 (1+ (length arguments))))))
    (write-word memory argv pointers)
    (setf sp pointers)
    (dolist (argument arguments)
      (decf sp (1+ (length argument)))
      (loop for char across argument
            for i from 0
            do (setf (aref memory (+ sp i)) (char-code char))
            finally (setf (aref memory (+ sp (length argument))) 0))
      (write-word memory pointers sp)
      (incf pointers 2))
    ;; sim65 ends argv with the address of the stack pointer, where C
    ;; would have a null pointer.
    (write-word memory pointers (sim65-sp-address sim))
    (write-word memory (sim65-sp-address sim) sp)
    (setf (ax cpu) (length arguments))))

(defun pv-exit (sim cpu)
  "Stop the program, with the exit code in A."
  (setf (sim65-exit-code sim) (cpu-a cpu)))

(defparameter *paravirt-calls*
  (vector #'pv-open #'pv-close #'pv-read #'pv-write #'pv-arguments #'pv-exit)
  "The function for each of the addresses from $FFF4, in order: open, close, read, write, the arguments, and exit.")

(defun start-sim65 (path &key arguments (input *standard-input*) (output *standard-output*))
  "Load the sim65 program at PATH, ready to run with ARGUMENTS, a list of strings, reading from INPUT and writing to OUTPUT, and return it."
  (multiple-value-bind (cpu sp-address) (load-sim65 path)
    (make-sim65 cpu sp-address (cons (namestring path) arguments) input output)))

(defun step-sim65 (sim)
  "Run one instruction of SIM's program, or the call it makes out to the simulator.  Return its exit code if it has exited, and NIL if it hasn't."
  (let* ((cpu (sim65-cpu sim))
         (pc (cpu-pc cpu)))
    (cond ((sim65-exit-code sim))
          ((<= +paravirt-base+ pc (+ +paravirt-base+ (length *paravirt-calls*) -1))
           (funcall (aref *paravirt-calls* (- pc +paravirt-base+)) sim cpu)
           (if (sim65-exit-code sim)
               (progn
                 (finish-output (sim65-output sim))
                 (maphash (lambda (descriptor stream)
                            (declare (ignore descriptor))
                            (close stream))
                          (sim65-files sim))
                 (sim65-exit-code sim))
               ;; Return to the caller, as RTS would.
               (progn
                 (setf (cpu-pc cpu) (logand (1+ (pull-word cpu)) #xffff))
                 nil)))
          (t
           (step-cpu cpu)
           nil))))

(defun run-sim65 (path &key arguments (input *standard-input*) (output *standard-output*)
                            (limit 1000000000))
  "Run the sim65 program at PATH, with ARGUMENTS, a list of strings, reading from INPUT and writing to OUTPUT.  Return its exit code and the number of instructions it ran, or signal an error after LIMIT instructions."
  (let ((sim (start-sim65 path :arguments arguments :input input :output output)))
    (loop repeat limit
          do (let ((exit-code (step-sim65 sim)))
               (when exit-code
                 (return-from run-sim65
                   (values exit-code (cpu-instructions (sim65-cpu sim)))))))
    (error "~a didn't exit within ~:d instructions." path limit)))
```

Create `tests/sim65.lisp`, and add `(:file "sim65")` to the test system's components.  The tests compile the samples with `cl65`, cc65's driver for the compiler, the assembler and the linker together, and skip if it isn't installed:

```lisp
;;;; tests/sim65.lisp

(in-package #:lorenzo/tests)

(in-suite lorenzo)

(defun program-available-p (name)
  "Return true if the program NAME can be run from the PATH."
  (handler-case (progn (uiop:run-program (list name "--version") :ignore-error-status t)
                       t)
    (error () nil)))

(defun compile-sample (name)
  "Compile the C file NAME in Lorenzo's samples folder with cc65, for sim65, and return the pathname of the program."
  (let ((source (sample (format nil "~a.c" name)))
        (program (merge-pathnames (format nil "lorenzo-~a.sim" name) (uiop:temporary-directory))))
    (uiop:run-program (list "cl65" "-t" "sim6502" "-O"
                            "-o" (namestring program)
                            (namestring source))
                      :error-output :string)
    (uiop:delete-file-if-exists (sample (format nil "~a.o" name)))
    program))

(test hello-arguments
  "hello.c prints its arguments, and exits with their number, as on sim65."
  (if (not (program-available-p "cl65"))
      (skip "cc65 isn't installed.")
      (let ((output (make-string-output-stream)))
        (is (= 2 (run-sim65 (compile-sample "hello")
                            :arguments '("Bonforte" "Smythe")
                            :output output)))
        (is (string= (format nil "The Great Lorenzo, playing 2 parts:~%  Bonforte~%  Smythe~%")
                     (get-output-stream-string output))))))

(test words-input
  "words.c counts the words on its standard input, whatever ends its lines."
  (if (not (program-available-p "cl65"))
      (skip "cc65 isn't installed.")
      (let ((program (compile-sample "words")))
        (dolist (newline (list (string #\Newline) (format nil "~c~c" #\Return #\Newline)))
          (let ((output (make-string-output-stream)))
            (with-input-from-string (input (format nil "Fellow citizens~aof the Empire~a" newline newline))
              (run-sim65 program :input input :output output))
            (is (string= (format nil "5 words~%") (get-output-stream-string output))))))))
```

##### On the Command Line

Compile `hello.c` for `sim6502`, look at its header, and run it on sim65:

```bash
$ cd samples && cl65 -t sim6502 -O -o hello.sim hello.c && ls -l hello.sim && rm hello.o
$ od -A x -t x1 -N 16 samples/hello.sim
$ sim65 samples/hello.sim Bonforte Smythe; echo "Exit code: $?"
```

##### In the REPL

```lisp
(ql:quickload "lorenzo")

(in-package :lorenzo)

(defparameter *samples* (asdf:system-relative-pathname "lorenzo" "samples/"))

(load-sim65 (merge-pathnames "hello.sim" *samples*))

(run-sim65 (merge-pathnames "hello.sim" *samples*) :arguments '("Bonforte" "Smythe"))
```

Compile the other two, and run `words.sim` on sim65:

```bash
$ cd samples && cl65 -t sim6502 -O -o words.sim words.c && cl65 -t sim6502 -O -o sieve.sim sieve.c && rm words.o sieve.o
$ printf 'Fellow citizens of the Empire\nMars has the same rights as Earth\n' | sim65 samples/words.sim
```

Then run it on Lorenzo, and time both on the sieve:

```lisp
(with-input-from-string (input (format nil "Fellow citizens of the Empire~%Mars has the same rights as Earth~%"))
  (run-sim65 (merge-pathnames "words.sim" *samples*) :input input))
```

```bash
$ time sim65 -c samples/sieve.sim
```

```lisp
(time (run-sim65 (merge-pathnames "sieve.sim" *samples*)))

(load-sim65 (merge-pathnames "sieve.c" *samples*))

(ql:quickload "lorenzo/tests")

(asdf:test-system "lorenzo")
```

##### What You Should See

```
$ cd samples && cl65 -t sim6502 -O -o hello.sim hello.c && ls -l hello.sim && rm hello.o
-rw-rw-r-- 1 you you 2477 Dec 31 17:52 hello.sim

$ od -A x -t x1 -N 16 samples/hello.sim
000000 73 69 6d 36 35 02 00 00 00 02 00 02 d8 a2 ff 9a
000010

$ sim65 samples/hello.sim Bonforte Smythe; echo "Exit code: $?"
The Great Lorenzo, playing 2 parts:
  Bonforte
  Smythe
Exit code: 2

* (ql:quickload "lorenzo")
To load "lorenzo":
  Load 1 ASDF system:
    lorenzo
; Loading "lorenzo"
..................................................
[package lorenzo].......
("lorenzo")

* (in-package :lorenzo)
#<PACKAGE "LORENZO">

* (defparameter *samples* (asdf:system-relative-pathname "lorenzo" "samples/"))
*SAMPLES*

* (load-sim65 (merge-pathnames "hello.sim" *samples*))
#<CPU PC=$0200 A=$00 X=$00 Y=$00 SP=$FD nv-bdIzc>
0

* (run-sim65 (merge-pathnames "hello.sim" *samples*) :arguments '("Bonforte" "Smythe"))
The Great Lorenzo, playing 2 parts:
  Bonforte
  Smythe
2
6527

$ cd samples && cl65 -t sim6502 -O -o words.sim words.c && cl65 -t sim6502 -O -o sieve.sim sieve.c && rm words.o sieve.o

$ printf 'Fellow citizens of the Empire\nMars has the same rights as Earth\n' | sim65 samples/words.sim
12 words

* (with-input-from-string (input (format nil "Fellow citizens of the Empire~%Mars has the same rights as Earth~%"))
    (run-sim65 (merge-pathnames "words.sim" *samples*) :input input))
12 words
0
12274

$ time sim65 -c samples/sieve.sim
1028 primes below 8192
206283285 cycles

real	0m0.292s
user	0m0.292s
sys	0m0.000s

* (time (run-sim65 (merge-pathnames "sieve.sim" *samples*)))
1028 primes below 8192
Evaluation took:
  0.971 seconds of real time
  0.971464 seconds of total run time (0.971464 user, 0.000000 system)
  100.00% CPU
  2,623,298,296 processor cycles
  24,208 bytes consed
  
0
57573361

* (load-sim65 (merge-pathnames "sieve.c" *samples*))
;; Error (SIM65-ERROR): /home/you/quicklisp/local-projects/lorenzo/samples/sieve.c isn't a program that Lorenzo can run: it doesn't start with sim65's signature.

* (ql:quickload "lorenzo/tests")
To load "lorenzo/tests":
  Load 1 ASDF system:
    lorenzo/tests
; Loading "lorenzo/tests"
..................................................
[package lorenzo/tests].
("lorenzo/tests")

* (asdf:test-system "lorenzo")

Running test suite LORENZO
 Running test HEXDUMP-FORMAT .
 Running test NOT-ELF .
 Running test READ-SPEECH ...
 Running test DISASSEMBLE-COUNT-WORDS ..
 Running test INSTRUCTION-SET-COUNTS ...
 Running test AGREES-WITH-DA65 .......................................................................................................................................................
 Running test COUNTDOWN ...
 Running test SUBROUTINE .....
 Running test DECIMAL-MODE ..
 Running test INDIRECT-JUMP-BUG .
 Running test STACK-WRAPS .
 Running test BREAK-AND-RETURN ...
 Running test UNDOCUMENTED .
 Running test FUNCTIONAL-TEST .
 Running test HELLO-ARGUMENTS ..
 Running test WORDS-INPUT ..
 Did 182 checks.
    Pass: 182 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The header is as the table says: `sim65`, version 2, the 6502, `sp` at `$00`, and the program loaded and started at `$0200`.  Each program prints the same on Lorenzo as on sim65, and exits with the same code, which `run-sim65` returns with the number of instructions that it ran.  sim65 is written in C, and runs the sieve's 57 million instructions, 206 million of the 6502's cycles, in under a third of a second; Lorenzo takes about three times as long, which is the price of an interpreter written for clarity, with a function call for every instruction and another for every addressing mode.  The Extra Credit Project closes that gap.

#### Stage 7: Finding Compiler Patterns

Machine code without names is hard to read, but compilers leave a great deal behind besides the code: patterns in it, which are the same in every function they compile, and, often, the names themselves, in a symbol table or a file that the linker writes.  Recognizing those patterns is most of what reading a compiled program is.

cc65's linker writes two such files when you ask it to: a *map file*, with `-m`, which lists every module that went into the program, with where its code and data are, and a *label file*, with `-Ln`, which gives the address of every name that the program exports, for the VICE emulator's monitor, one per line, as `al 000229 ._main`.  With those, Lorenzo can name every subroutine that a function calls.  And cc65's code has its own patterns, which come from its stack: a function's locals and arguments are reached through `sp`, with `ldy #n` and `lda (sp),y`; arguments are pushed by calls to small routines in its runtime library, `pushax`, `pusha` and their relatives; and the space is given back by `incsp2` and the others like it.

GCC's patterns on x86-64 are better known, and they change with optimization.  Without optimization, at `-O0`, every function starts with a *prologue*, `push rbp` and `mov rbp, rsp`, which keeps a frame pointer, and keeps every local variable in memory, at a fixed offset from it.  With optimization, at `-O2`, the frame pointer is gone, the locals live in registers, which the function saves on the stack first if it has to, small functions are inlined into their callers, and loops are rearranged and aligned with `nop` instructions.  Ubuntu's GCC adds two more things to both: an `endbr64` instruction at the start of each function, for Intel's Control-flow Enforcement Technology, and, when optimizing, `_FORTIFY_SOURCE`, which turns calls to `printf` into calls to `__printf_chk`.  And every call to a function in a shared library, such as `printf` in the C library, goes through the program's *procedure linkage table*, a small stub for each function, in the `.plt.sec` section, whose name is in the relocations in `.rela.plt`.

##### In the File

Add `(:file "patterns")` after `(:file "sim65")` in both systems' components in `lorenzo.asd`, and the new exports to `src/package.lisp`:

```lisp
   ;; Compiler patterns
   #:read-labels
   #:read-code-modules
   #:jsr-targets
   #:plt-symbols
   #:address-names
   #:function-shape))
```

The 6502's disassembler can now take names, from a hash table of names by address, so change `operand-text`, `instruction-text` and `disassemble-6502` in `src/opcodes.lisp`, and add `address-text` before them:

```lisp
(defun address-text (address digits labels)
  "Return ADDRESS as its name in LABELS, a hash table of names by address, or in hexadecimal with DIGITS digits if it has no name."
  (or (and labels (gethash address labels))
      (format nil "$~v,'0x" digits address)))

(defun operand-text (mode operand address &optional labels)
  "Return OPERAND, in addressing MODE, as da65 writes it, for an instruction at ADDRESS, with the names in LABELS, a hash table of names by address, in place of addresses that have them."
  (ecase mode
    (:implied "")
    (:accumulator "a")
    (:immediate (format nil "#$~2,'0x" operand))
    (:zero-page (address-text operand 2 labels))
    (:zero-page-x (format nil "~a,x" (address-text operand 2 labels)))
    (:zero-page-y (format nil "~a,y" (address-text operand 2 labels)))
    (:relative (address-text (branch-target address operand) 4 labels))
    (:absolute (address-text operand 4 labels))
    (:absolute-x (format nil "~a,x" (address-text operand 4 labels)))
    (:absolute-y (format nil "~a,y" (address-text operand 4 labels)))
    (:indirect (format nil "(~a)" (address-text operand 4 labels)))
    (:indexed-indirect (format nil "(~a,x)" (address-text operand 2 labels)))
    (:indirect-indexed (format nil "(~a),y" (address-text operand 2 labels)))))

(defun instruction-text (memory address &optional labels)
  "Return the instruction at ADDRESS in MEMORY as assembly language, such as \"lda #$00\", and its size, with names from LABELS, a hash table of names by address, in place of the addresses that have them."
  (multiple-value-bind (mnemonic mode operand size) (decode memory address)
    (values (if mnemonic
                (string-right-trim " " (format nil "~(~a~) ~a"
                                               mnemonic (operand-text mode operand address labels)))
                (format nil ".byte $~2,'0x" (aref memory address)))
            size)))

(defun disassemble-6502 (memory start end &key labels (stream *standard-output*))
  "Print the instructions in MEMORY from START up to END on STREAM, one to a line, each with its address and its octets, and with the names in LABELS, a hash table of names by address, before the addresses they name and in place of them in operands."
  (loop with address = start
        while (< address end)
        do (multiple-value-bind (text size) (instruction-text memory address labels)
             (when (and labels (gethash address labels))
               (format stream "~a:~%" (gethash address labels)))
             (format stream "~4,'0x  ~{~2,'0x~^ ~}~16t~a~%"
                     address
                     (loop for i from 0 below size
                           collect (aref memory (logand (+ address i) #xffff)))
                     text)
             (incf address size))))
```

The x86-64 disassembler takes names too, and gets them from the ELF file's symbols and its procedure linkage table, so change `print-x86-instruction` and `disassemble-function` in `src/x86.lisp`:

```lisp
(defun print-x86-instruction (instruction stream &optional names)
  "Print INSTRUCTION's address, mnemonic and operands on STREAM, on one line, with the name from NAMES, a hash table of names by address, after each address that has one."
  (format stream "~(~8x~)  ~(~a~)~{~^ ~a~^,~}~%"
          (capstone:address instruction)
          (capstone:mnemonic instruction)
          (mapcar (lambda (operand)
                    (if (and names (integerp operand) (gethash operand names))
                        (format nil "~a <~a>" (x86-operand-text operand) (gethash operand names))
                        (x86-operand-text operand)))
                  (capstone:operands instruction))))

(defun disassemble-function (elf name &key (names (address-names elf)) (stream *standard-output*))
  "Print the instructions of ELF's function called NAME on STREAM, one to a line, with the names in NAMES after the addresses that have them."
  (loop for instruction across (x86-instructions elf name)
        do (print-x86-instruction instruction stream names)))
```

Create `src/patterns.lisp`.  `read-code-modules` finds the code of each module in the map file, since the label file only names the start of each function, and not where it ends.  `function-shape` describes an x86-64 function by its patterns: whether it keeps a frame pointer, which registers it saves, which functions it calls, and how many of its jumps go backwards, as only a loop's do.

```lisp
;;;; src/patterns.lisp
;;;;
;;;; Names for addresses, from cc65's label files and from an ELF file's
;;;; symbols and procedure linkage table, and the patterns that
;;;; compilers leave in the code around them.

(in-package #:lorenzo)

;;; cc65 on the 6502.

(defun linker-symbol-p (name)
  "Return true if NAME, from a label file, is one of the linker's own symbols, such as __BSS_SIZE__, which name sizes and segments, not code or data."
  (and (uiop:string-prefix-p "__" name)
       (uiop:string-suffix-p name "__")))

(defun read-labels (path)
  "Read the label file that cc65's linker writes with -Ln, at PATH, and return a hash table of names by address, leaving out the linker's own symbols."
  (let ((labels (make-hash-table)))
    (dolist (line (uiop:read-file-lines path) labels)
      (let ((words (uiop:split-string (string-right-trim '(#\Return) line))))
        (when (and (= 3 (length words)) (string= "al" (first words)))
          (let ((name (string-left-trim "." (third words))))
            (unless (linker-symbol-p name)
              (setf (gethash (parse-integer (second words) :radix 16) labels) name))))))))

(defun read-code-modules (path)
  "Read the map file that cc65's linker writes with -m, at PATH, and return a list of each module that has code, as (NAME START END), with the addresses where its code starts and ends."
  (let ((lines (mapcar (lambda (line) (string-right-trim '(#\Return) line))
                       (uiop:read-file-lines path)))
        (modules '())
        (module nil)
        (code-start nil))
    ;; The segment list gives the address where the CODE segment starts.
    (dolist (line lines)
      (let ((words (remove "" (uiop:split-string line) :test #'string=)))
        (when (and (= 5 (length words))
                   (string= "CODE" (first words))
                   (digit-char-p (char (second words) 0) 16))
          (setf code-start (parse-integer (second words) :radix 16)))))
    ;; The modules list gives each module's offset and size in it.
    (dolist (line lines)
      (cond ((and (plusp (length line))
                  (char/= #\Space (char line 0))
                  (uiop:string-suffix-p line ":"))
             (setf module (string-right-trim ":" line)))
            ((and module (uiop:string-prefix-p "    CODE " line))
             (let* ((offset (parse-integer line :start (+ 5 (search "Offs=" line)) :radix 16 :junk-allowed t))
                    (size (parse-integer line :start (+ 5 (search "Size=" line)) :radix 16 :junk-allowed t))
                    (start (+ code-start offset)))
               (push (list (file-namestring module) start (+ start size)) modules)))
            ((uiop:string-prefix-p "Segment list" line)
             (return))))
    (sort modules #'< :key #'second)))

(defun jsr-targets (memory labels start end)
  "Return an association list of each subroutine that the code in MEMORY from START to END calls with JSR, named from LABELS where it can be, with the number of calls, most called first."
  (let ((counts (make-hash-table :test #'equal)))
    (loop with address = start
          while (< address end)
          do (multiple-value-bind (mnemonic mode operand size) (decode memory address)
               (declare (ignore mode))
               (when (eq mnemonic :jsr)
                 (incf (gethash (gethash operand labels (format nil "$~4,'0x" operand)) counts 0)))
               (incf address size)))
    (sort (loop for name being the hash-keys of counts using (hash-value count)
                collect (cons name count))
          #'> :key #'cdr)))

;;; GCC on x86-64.

(defun plt-symbols (elf)
  "Return a hash table of names by address for the entries of ELF's procedure linkage table, through which it calls functions in shared libraries, such as printf@plt."
  (let ((names (make-hash-table))
        (relocations (find-section elf ".rela.plt"))
        (dynsym (find-section elf ".dynsym"))
        (plt-sec (find-section elf ".plt.sec"))
        (plt (find-section elf ".plt")))
    (when (and relocations dynsym (or plt-sec plt))
      (let ((octets (elf-octets elf))
            (strings (aref (elf-sections elf) (section-link dynsym))))
        (loop for offset from (section-offset relocations)
                below (+ (section-offset relocations) (section-size relocations))
                  by 24
              for i from 0
              for symbol-index = (ash (nibbles:ub64ref/le octets (+ offset 8)) -32)
              for name-offset = (nibbles:ub32ref/le octets (+ (section-offset dynsym)
                                                              (* symbol-index 24)))
              ;; With .plt.sec, each entry is 16 octets of its own;
              ;; without it, the first 16 octets of .plt are shared code.
              for address = (if plt-sec
                                (+ (section-address plt-sec) (* 16 i))
                                (+ (section-address plt) (* 16 (1+ i))))
              do (setf (gethash address names)
                       (format nil "~a@plt" (c-string octets (+ (section-offset strings)
                                                                 name-offset)))))))
    names))

(defun address-names (elf)
  "Return a hash table of names by address for ELF's functions and its procedure linkage table."
  (let ((names (plt-symbols elf)))
    (dolist (symbol (function-symbols elf) names)
      (setf (gethash (symbol-value-of symbol) names) (symbol-name-of symbol)))))

(defun function-shape (elf name)
  "Return a property list that describes the shape of ELF's function NAME: whether it keeps a frame pointer, which registers it saves, which functions it calls, and how many of its jumps go backwards, as a loop's do."
  (let* ((instructions (x86-instructions elf name))
         (names (address-names elf))
         (mnemonics (map 'list #'capstone:mnemonic instructions))
         (body (if (eq :endbr64 (first mnemonics)) (rest mnemonics) mnemonics)))
    (list :instructions (length instructions)
          :frame-pointer (and (eq :push (first body))
                              (eq :mov (second body))
                              (equal '(:rbp :rsp)
                                     (capstone:operands
                                      (aref instructions (if (eq :endbr64 (first mnemonics)) 2 1)))))
          :saved-registers (loop for instruction across instructions
                                 for mnemonic = (capstone:mnemonic instruction)
                                 while (member mnemonic '(:endbr64 :push :mov :xor :lea :sub))
                                 when (eq mnemonic :push)
                                   ;; cl-capstone gives some registers,
                                   ;; such as r15, as strings.
                                   collect (let ((register (first (capstone:operands instruction))))
                                             (if (stringp register)
                                                 (intern (string-upcase register) :keyword)
                                                 register)))
          :calls (loop for instruction across instructions
                       when (eq :call (capstone:mnemonic instruction))
                         collect (let ((target (first (capstone:operands instruction))))
                                   (gethash target names target)))
          :backward-jumps (loop for instruction across instructions
                                for target = (first (capstone:operands instruction))
                                count (and (member (capstone:mnemonic instruction)
                                                   '(:jmp :jne :je :jle :jl :jg :jge :ja :jae :jb :jbe))
                                           (integerp target)
                                           (< target (capstone:address instruction)))))))
```

Create `tests/patterns.lisp`, and add `(:file "patterns")` to the test system's components:

```lisp
;;;; tests/patterns.lisp

(in-package #:lorenzo/tests)

(in-suite lorenzo)

(test frame-pointers
  "GCC keeps a frame pointer in count_words at -O0, and not at -O2, where it calls printf through __printf_chk."
  (let ((o0 (read-elf (sample "speech-O0")))
        (o2 (read-elf (sample "speech-O2"))))
    (is-true (getf (function-shape o0 "count_words") :frame-pointer))
    (is-false (getf (function-shape o2 "count_words") :frame-pointer))
    (is (equal '("count_words" "printf@plt" "printf@plt")
               (getf (function-shape o0 "main") :calls)))
    (is (equal '("__printf_chk@plt" "__printf_chk@plt")
               (getf (function-shape o2 "main") :calls)))))

(test cc65-runtime
  "words.c's main calls getchar and printf, and cc65's runtime for its software stack."
  (if (not (program-available-p "cl65"))
      (skip "cc65 isn't installed.")
      (let* ((directory (uiop:temporary-directory))
             (program (merge-pathnames "lorenzo-words-map.sim" directory))
             (map (merge-pathnames "lorenzo-words.map" directory))
             (labels-file (merge-pathnames "lorenzo-words.lbl" directory)))
        (uiop:run-program (list "cl65" "-t" "sim6502" "-O"
                                "-m" (namestring map) "-Ln" (namestring labels-file)
                                "-o" (namestring program)
                                (namestring (sample "words.c")))
                          :error-output :string)
        (uiop:delete-file-if-exists (sample "words.o"))
        (destructuring-bind (name start end)
            (first (read-code-modules map))
          (let ((calls (jsr-targets (cpu-memory (load-sim65 program))
                                    (read-labels labels-file) start end)))
            (is (string= "words.o" name))
            (is (assoc "_getchar" calls :test #'string=))
            (is (assoc "_printf" calls :test #'string=))
            (is (assoc "pushax" calls :test #'string=)))))))
```

##### On the Command Line

Compile `words.c` again, with a map file and a label file, and look at some of what's in them:

```bash
$ cd samples && cl65 -t sim6502 -O -m words.map -Ln words.lbl -o words.sim words.c && rm words.o
$ grep -E '_main|_getchar|_words|pushax|incsp|\.sp$' samples/words.lbl
$ sed -n '1,4p;/Segment list/,/^BSS/p' samples/words.map
```

##### In the REPL

```lisp
(ql:quickload "lorenzo")

(in-package :lorenzo)

(defparameter *samples* (asdf:system-relative-pathname "lorenzo" "samples/"))

(defparameter *words* (load-sim65 (merge-pathnames "words.sim" *samples*)))

(defparameter *labels* (read-labels (merge-pathnames "words.lbl" *samples*)))

(subseq (read-code-modules (merge-pathnames "words.map" *samples*)) 0 4)

(destructuring-bind (name start end) (first (read-code-modules (merge-pathnames "words.map" *samples*)))
  (format t "~a: $~4,'0x to $~4,'0x~%" name start end)
  (disassemble-6502 (cpu-memory *words*) start end :labels *labels*))

(destructuring-bind (name start end) (first (read-code-modules (merge-pathnames "words.map" *samples*)))
  (declare (ignore name))
  (jsr-targets (cpu-memory *words*) *labels* start end))
```

To see how close Lorenzo's disassembly is to the compiler's own output, ask cc65 for the assembly language that it wrote, before ca65 assembled it:

```bash
$ cc65 -t sim6502 -O samples/words.c && sed -n '/proc/,/endproc/p' samples/words.s && rm samples/words.s
```

Then look at GCC's output:

```lisp
(defparameter *o0* (read-elf (merge-pathnames "speech-O0" *samples*)))

(defparameter *o2* (read-elf (merge-pathnames "speech-O2" *samples*)))

(function-shape *o0* "count_words")

(function-shape *o2* "count_words")

(function-shape *o0* "main")

(function-shape *o2* "main")

(maphash (lambda (address name) (format t "#x~(~x~) ~a~%" address name)) (plt-symbols *o2*))

(disassemble-function *o2* "count_words")

(disassemble-function *o0* "main")

(ql:quickload "lorenzo/tests")

(asdf:test-system "lorenzo")
```

##### What You Should See

```
$ cd samples && cl65 -t sim6502 -O -m words.map -Ln words.lbl -o words.sim words.c && rm words.o

$ grep -E '_main|_getchar|_words|pushax|incsp|\.sp$' samples/words.lbl
al 0007DB ._getchar
al 000229 ._main
al 000C23 ._words
al 0007F3 .incsp2
al 000801 .incsp3
al 000806 .incsp6
al 0009BD .pushax
al 000000 .sp

$ sed -n '1,4p;/Segment list/,/^BSS/p' samples/words.map
Modules list:
-------------
words.o:
    CODE              Offs=000000  Size=000071  Align=00001  Fill=0000
Segment list:
-------------
Name                   Start     End    Size  Align
----------------------------------------------------
EXEHDR                000000  00000B  00000C  00001
ZEROPAGE              000000  000019  00001A  00001
STARTUP               000200  00021C  00001D  00001
ONCE                  00021D  000228  00000C  00001
CODE                  000229  000B1F  0008F7  00001
RODATA                000B20  000BD0  0000B1  00001
DATA                  000BD1  000C22  000052  00001
BSS                   000C23  000C56  000034  00001

* (ql:quickload "lorenzo")
To load "lorenzo":
  Load 1 ASDF system:
    lorenzo
; Loading "lorenzo"
..................................................
[package lorenzo].......
("lorenzo")

* (in-package :lorenzo)
#<PACKAGE "LORENZO">

* (defparameter *samples* (asdf:system-relative-pathname "lorenzo" "samples/"))
*SAMPLES*

* (defparameter *words* (load-sim65 (merge-pathnames "words.sim" *samples*)))
*WORDS*

* (defparameter *labels* (read-labels (merge-pathnames "words.lbl" *samples*)))
*LABELS*

* (subseq (read-code-modules (merge-pathnames "words.map" *samples*)) 0 4)
(("words.o" 553 666) ("sim6502.lib(_printf.o)" 666 1599)
 ("sim6502.lib(_seterrno.o)" 1599 1608) ("sim6502.lib(addysp.o)" 1608 1622))

* (destructuring-bind (name start end) (first (read-code-modules (merge-pathnames "words.map" *samples*)))
    (format t "~a: $~4,'0x to $~4,'0x~%" name start end)
    (disassemble-6502 (cpu-memory *words*) start end :labels *labels*))
words.o: $0229 to $029A
_main:
0229  20 AD 06  jsr decsp2
022C  4C 71 02  jmp $0271
022F  A0 01     ldy #$01
0231  B1 00     lda (sp),y
0233  D0 08     bne $023D
0235  88        dey
0236  B1 00     lda (sp),y
0238  C9 20     cmp #$20
023A  F0 0C     beq $0248
023C  C8        iny
023D  B1 00     lda (sp),y
023F  D0 11     bne $0252
0241  88        dey
0242  B1 00     lda (sp),y
0244  C9 0A     cmp #$0A
0246  D0 0A     bne $0252
0248  98        tya
0249  8D 25 0C  sta _inside
024C  8D 26 0C  sta $0C26
024F  4C 71 02  jmp $0271
0252  AD 25 0C  lda _inside
0255  0D 26 0C  ora $0C26
0258  D0 17     bne $0271
025A  8D 26 0C  sta $0C26
025D  A9 01     lda #$01
025F  8D 25 0C  sta _inside
0262  AD 23 0C  lda _words
0265  AE 24 0C  ldx $0C24
0268  20 E4 07  jsr incax1
026B  8D 23 0C  sta _words
026E  8E 24 0C  stx $0C24
0271  20 DB 07  jsr _getchar
0274  20 05 0A  jsr stax0sp
0277  E0 FF     cpx #$FF
0279  D0 B4     bne $022F
027B  C9 FF     cmp #$FF
027D  D0 B0     bne $022F
027F  A9 20     lda #$20
0281  A2 0B     ldx #$0B
0283  20 BD 09  jsr pushax
0286  AD 23 0C  lda _words
0289  AE 24 0C  ldx $0C24
028C  20 BD 09  jsr pushax
028F  A0 04     ldy #$04
0291  20 81 09  jsr _printf
0294  A2 00     ldx #$00
0296  8A        txa
0297  4C F3 07  jmp incsp2
NIL

* (destructuring-bind (name start end) (first (read-code-modules (merge-pathnames "words.map" *samples*)))
    (declare (ignore name))
    (jsr-targets (cpu-memory *words*) *labels* start end))
(("pushax" . 2) ("decsp2" . 1) ("incax1" . 1) ("_getchar" . 1) ("stax0sp" . 1)
 ("_printf" . 1))

$ cc65 -t sim6502 -O samples/words.c && sed -n '/proc/,/endproc/p' samples/words.s && rm samples/words.s
.proc	_main: near

.segment	"CODE"

	jsr     decsp2
	jmp     L0011
L0002:	ldy     #$01
	lda     (sp),y
	bne     L001D
	dey
	lda     (sp),y
	cmp     #$20
	beq     L000A
	iny
L001D:	lda     (sp),y
	bne     L0009
	dey
	lda     (sp),y
	cmp     #$0A
	bne     L0009
L000A:	tya
	sta     _inside
	sta     _inside+1
	jmp     L0011
L0009:	lda     _inside
	ora     _inside+1
	bne     L0011
	sta     _inside+1
	lda     #$01
	sta     _inside
	lda     _words
	ldx     _words+1
	jsr     incax1
	sta     _words
	stx     _words+1
L0011:	jsr     _getchar
	jsr     stax0sp
	cpx     #$FF
	bne     L0002
	cmp     #$FF
	bne     L0002
	lda     #<(L0017)
	ldx     #>(L0017)
	jsr     pushax
	lda     _words
	ldx     _words+1
	jsr     pushax
	ldy     #$04
	jsr     _printf
	ldx     #$00
	txa
	jmp     incsp2

.endproc

* (defparameter *o0* (read-elf (merge-pathnames "speech-O0" *samples*)))
*O0*

* (defparameter *o2* (read-elf (merge-pathnames "speech-O2" *samples*)))
*O2*

* (function-shape *o0* "count_words")
(:INSTRUCTIONS 25 :FRAME-POINTER T :SAVED-REGISTERS (:RBP) :CALLS NIL
 :BACKWARD-JUMPS 1)

* (function-shape *o2* "count_words")
(:INSTRUCTIONS 29 :FRAME-POINTER NIL :SAVED-REGISTERS NIL :CALLS NIL
 :BACKWARD-JUMPS 2)

* (function-shape *o0* "main")
(:INSTRUCTIONS 43 :FRAME-POINTER T :SAVED-REGISTERS (:RBP) :CALLS
 ("count_words" "printf@plt" "printf@plt") :BACKWARD-JUMPS 1)

* (function-shape *o2* "main")
(:INSTRUCTIONS 70 :FRAME-POINTER NIL :SAVED-REGISTERS
 (:R15 :R14 :R13 :R12 :RBP :RBX) :CALLS ("__printf_chk@plt" "__printf_chk@plt")
 :BACKWARD-JUMPS 4)

* (maphash (lambda (address name) (format t "#x~(~x~) ~a~%" address name)) (plt-symbols *o2*))
#x1050 __printf_chk@plt
NIL

* (disassemble-function *o2* "count_words")
    1230  endbr64
    1234  movzx eax, (byte (deref rdi))
    1237  test al, al
    1239  je #x1278
    123b  xor edx, edx
    123d  xor ecx, ecx
    123f  jmp #x1260
    1241  nop (dword (deref rax))
    1248  test edx, edx
    124a  jne #x1254
    124c  add ecx, #x1
    124f  mov edx, #x1
    1254  movzx eax, (byte (deref (+ rdi #x1)))
    1258  add rdi, #x1
    125c  test al, al
    125e  je #x1272
    1260  cmp al, #x20
    1262  jne #x1248
    1264  movzx eax, (byte (deref (+ rdi #x1)))
    1268  add rdi, #x1
    126c  xor edx, edx
    126e  test al, al
    1270  jne #x1260
    1272  mov eax, ecx
    1274  ret
    1275  nop (dword (deref rax))
    1278  xor ecx, ecx
    127a  mov eax, ecx
    127c  ret
NIL

* (disassemble-function *o0* "main")
    119f  endbr64
    11a3  push rbp
    11a4  mov rbp, rsp
    11a7  sub rsp, #x10
    11ab  mov (dword (deref (- rbp #xc))), #x0
    11b2  mov (dword (deref (- rbp #x8))), #x0
    11b9  jmp #x1222
    11bb  mov eax, (dword (deref (- rbp #x8)))
    11be  cdqe
    11c0  lea rdx, (deref rax*8)
    11c8  lea rax, (deref (+ rip #x2e41))
    11cf  mov rax, (qword (deref rdx + rax))
    11d3  mov rdi, rax
    11d6  call #x1149 <count_words>
    11db  mov (dword (deref (- rbp #x4))), eax
    11de  mov eax, (dword (deref (- rbp #x8)))
    11e1  cdqe
    11e3  lea rdx, (deref rax*8)
    11eb  lea rax, (deref (+ rip #x2e1e))
    11f2  mov rax, (qword (deref rdx + rax))
    11f6  mov edx, (dword (deref (- rbp #x8)))
    11f9  lea esi, (deref (+ rdx #x1))
    11fc  mov edx, (dword (deref (- rbp #x4)))
    11ff  mov ecx, edx
    1201  mov rdx, rax
    1204  lea rax, (deref (+ rip #xe67))
    120b  mov rdi, rax
    120e  mov eax, #x0
    1213  call #x1050 <printf@plt>
    1218  mov eax, (dword (deref (- rbp #x4)))
    121b  add (dword (deref (- rbp #xc))), eax
    121e  add (dword (deref (- rbp #x8))), #x1
    1222  cmp (dword (deref (- rbp #x8))), #x2
    1226  jle #x11bb
    1228  mov eax, (dword (deref (- rbp #xc)))
    122b  mov esi, eax
    122d  lea rax, (deref (+ rip #xe51))
    1234  mov rdi, rax
    1237  mov eax, #x0
    123c  call #x1050 <printf@plt>
    1241  mov eax, #x0
    1246  leave
    1247  ret
NIL

* (ql:quickload "lorenzo/tests")
To load "lorenzo/tests":
  Load 1 ASDF system:
    lorenzo/tests
; Loading "lorenzo/tests"
..................................................
[package lorenzo/tests]..
("lorenzo/tests")

* (asdf:test-system "lorenzo")

Running test suite LORENZO
 Running test HEXDUMP-FORMAT .
 Running test NOT-ELF .
 Running test READ-SPEECH ...
 Running test DISASSEMBLE-COUNT-WORDS ..
 Running test INSTRUCTION-SET-COUNTS ...
 Running test AGREES-WITH-DA65 .......................................................................................................................................................
 Running test COUNTDOWN ...
 Running test SUBROUTINE .....
 Running test DECIMAL-MODE ..
 Running test INDIRECT-JUMP-BUG .
 Running test STACK-WRAPS .
 Running test BREAK-AND-RETURN ...
 Running test UNDOCUMENTED .
 Running test FUNCTIONAL-TEST .
 Running test HELLO-ARGUMENTS ..
 Running test WORDS-INPUT ..
 Running test FRAME-POINTERS ....
 Running test CC65-RUNTIME ....
 Did 190 checks.
    Pass: 190 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

Lorenzo's disassembly of `main` is cc65's own assembly language, line for line, except where cc65 wrote a name that the label file doesn't have: its own local labels, such as `L0002`, the second octet of each `int`, such as `_words+1`, and the address of the format string, which it loads in two halves with `#<(L0017)` and `#>(L0017)`.  Every pattern from cc65's stack is there: `jsr decsp2` makes room for the local variable `c` when `main` starts; `jsr stax0sp` stores what `getchar` returned into it; `lda (sp),y` reads it back; `jsr pushax` pushes the two arguments to `printf`; `ldy #$04` tells `printf`, which is variadic, that they take four octets; and `jmp incsp2` gives back the space for `c` and returns, since `incsp2` ends with the `RTS` that `main` would have.

On x86-64, the shapes tell the story of `-O2`.  `count_words` has lost its frame pointer, and its loop has been rearranged, with two backward jumps instead of one; it's a few instructions longer than at `-O0`, but every variable is in a register.  `main` doesn't call `count_words` at all any more, since GCC inlined it, and saves six registers to keep its own variables in; and both of its calls to `printf` have become calls to `__printf_chk`.  At `-O0`, every instruction of `main` that touches a variable reaches it through `rbp`, and Lorenzo names the targets of its three calls, the first to `count_words`, and the other two through the procedure linkage table.

#### Stage 8: A Debugger View

A debugger is what you reach for when the patterns aren't enough: it runs the program for you, an instruction at a time if you like, and shows you what each one did.  Penny is a small one, for programs on Lorenzo, with the commands that every debugger has:

| Command | Does |
|---|---|
| `s` *count* | Step: run one instruction, or *count* of them, into any subroutine |
| `n` | Next: run one instruction, or a whole subroutine if it's a `JSR` |
| `c` | Continue: run until a breakpoint, a watched address changes, or the program exits |
| `b` *address* | Set a breakpoint at *address*, a name from the label file, or hexadecimal |
| `d` *address* | Delete the breakpoint or the watch at *address* |
| `w` *address* | Watch *address*, and stop whenever its octet changes |
| `m` *address* *count* | Dump *count* octets of memory, in hexadecimal, from *address* |
| `r` | Show the registers, the watches, and the code at the program counter again |
| `q` | Quit |

After every command that runs the program, Penny shows the registers and the flags, the value of every watched address, and the next six instructions, with `=>` at the program counter and `*` at each breakpoint.  Stepping over a `JSR` runs until the program counter comes back to the instruction after it, with the stack pointer back where it was, so that a recursive call to the same subroutine doesn't stop it too early.

Penny reads its commands from a stream, and prints each command after its prompt when that stream isn't a terminal, so that a session can be replayed from a string, as below, and written into a test.

##### In the File

Add `(:file "penny")` after `(:file "patterns")` in both systems' components in `lorenzo.asd`, and the new exports to `src/package.lisp`:

```lisp
   ;; Penny
   #:penny
   #:debug-sim65))
```

Create `src/penny.lisp`:

```lisp
;;;; src/penny.lisp
;;;;
;;;; Penny, a debugger for programs on Lorenzo: breakpoints, stepping
;;;; into and over subroutines, the registers and flags, the code at the
;;;; program counter, memory, and watches on addresses, shown as text
;;;; after every command.

(in-package #:lorenzo)

(defclass penny ()
  ((step-function :initarg :step-function :reader penny-step-function)
   (cpu :initarg :cpu :reader penny-cpu)
   (labels :initarg :labels :reader penny-labels)
   (breakpoints :initform '() :accessor penny-breakpoints)
   (watches :initform (make-hash-table) :reader penny-watches)
   (exit-code :initform nil :accessor penny-exit-code)
   (output :initarg :output :reader penny-output))
  (:documentation "A debugging session: the CPU, a function that runs one step of its program and returns an exit code when the program exits, the names of addresses, the breakpoints, and the watched addresses with the octets they last held."))

(defun penny-memory (penny)
  "Return the memory of PENNY's CPU."
  (cpu-memory (penny-cpu penny)))

(defun parse-address (penny text)
  "Return the address that TEXT names: a name from PENNY's labels, or a number in hexadecimal, with or without a $.  Return NIL if it's neither."
  (let ((labels (penny-labels penny)))
    (or (and labels
             (loop for address being the hash-keys of labels using (hash-value name)
                   when (string= name text)
                     return address))
        (let ((digits (string-left-trim "$" text)))
          (and (plusp (length digits))
               (every (lambda (char) (digit-char-p char 16)) digits)
               (parse-integer digits :radix 16))))))

(defun address-name (penny address)
  "Return ADDRESS as text, with its name from PENNY's labels if it has one."
  (let ((name (and (penny-labels penny) (gethash address (penny-labels penny)))))
    (if name
        (format nil "$~4,'0x (~a)" address name)
        (format nil "$~4,'0x" address))))

(defun show-code (penny &key (count 6))
  "Print COUNT instructions from the program counter of PENNY's CPU, marking the first with =>, and each breakpoint with *."
  (let ((memory (penny-memory penny))
        (stream (penny-output penny))
        (address (cpu-pc (penny-cpu penny))))
    (dotimes (i count)
      (multiple-value-bind (text size) (instruction-text memory address (penny-labels penny))
        (when (and (penny-labels penny) (gethash address (penny-labels penny)))
          (format stream "   ~a:~%" (gethash address (penny-labels penny))))
        (format stream "~a~a ~4,'0x  ~{~2,'0x~^ ~}~20t~a~%"
                (if (zerop i) "=>" "  ")
                (if (member address (penny-breakpoints penny)) "*" " ")
                address
                (loop for j from 0 below size
                      collect (aref memory (logand (+ address j) #xffff)))
                text)
        (setf address (logand (+ address size) #xffff))))))

(defun show-state (penny)
  "Print the registers and flags of PENNY's CPU, its watched addresses, and the code at its program counter."
  (let ((cpu (penny-cpu penny))
        (stream (penny-output penny)))
    (format stream "PC=$~4,'0x  A=$~2,'0x  X=$~2,'0x  Y=$~2,'0x  SP=$~2,'0x  ~a  ~:d instruction~:p~%"
            (cpu-pc cpu) (cpu-a cpu) (cpu-x cpu) (cpu-y cpu) (cpu-sp cpu)
            (flags-string cpu) (cpu-instructions cpu))
    (loop for address in (sort (loop for address being the hash-keys of (penny-watches penny)
                                     collect address)
                               #'<)
          do (format stream "Watching ~a = $~2,'0x~%"
                     (address-name penny address) (aref (penny-memory penny) address)))
    (show-code penny)))

(defun changed-watch (penny)
  "Return the first watched address whose octet has changed since it was last seen, with its old and new octets, and remember the new octets of all of them."
  (let ((changed nil))
    (maphash (lambda (address old)
               (let ((new (aref (penny-memory penny) address)))
                 (when (/= old new)
                   (unless changed
                     (setf changed (list address old new)))
                   (setf (gethash address (penny-watches penny)) new))))
             (penny-watches penny))
    (values-list changed)))

(defun penny-step (penny)
  "Run one step of PENNY's program.  Return a string that says why to stop, if the program exited, trapped itself, reached an undocumented opcode, or changed a watched address, or NIL if nothing happened."
  (let* ((cpu (penny-cpu penny))
         (pc (cpu-pc cpu)))
    (handler-case
        (let ((exit-code (funcall (penny-step-function penny) cpu)))
          (cond (exit-code
                 (setf (penny-exit-code penny) exit-code)
                 (format nil "The program exited with ~d." exit-code))
                ((= pc (cpu-pc cpu))
                 (format nil "The program is trapped in a loop at $~4,'0x." pc))
                (t
                 (multiple-value-bind (address old new) (changed-watch penny)
                   (and address
                        (format nil "~a changed from $~2,'0x to $~2,'0x."
                                (address-name penny address) old new))))))
      (undocumented-opcode (condition)
        (princ-to-string condition)))))

(defun run-to (penny done-p &key (limit 10000000))
  "Step PENNY's program until DONE-P, a function of the CPU, returns true, or a step gives a reason to stop, or a breakpoint is reached after the first step, or LIMIT steps have run.  Return the reason to stop, as a string, or NIL."
  (loop repeat limit
        for first = t then nil
        do (unless first
             (when (member (cpu-pc (penny-cpu penny)) (penny-breakpoints penny))
               (return (format nil "Breakpoint at ~a."
                               (address-name penny (cpu-pc (penny-cpu penny)))))))
           (let ((reason (penny-step penny)))
             (when reason
               (return reason)))
           (when (funcall done-p (penny-cpu penny))
             (return nil))
        finally (return (format nil "Stopped after ~:d instructions." limit))))

(defun step-over (penny)
  "Run the instruction at the program counter of PENNY's CPU, or, if it's JSR, the whole subroutine, until it returns.  Return the reason to stop, or NIL."
  (let* ((cpu (penny-cpu penny))
         (pc (cpu-pc cpu)))
    (if (eq :jsr (decode (cpu-memory cpu) pc))
        (let ((return-address (logand (+ pc 3) #xffff))
              (sp (cpu-sp cpu)))
          (run-to penny (lambda (cpu)
                          (and (= (cpu-pc cpu) return-address)
                               (>= (cpu-sp cpu) sp)))))
        (penny-step penny))))

(defun penny-command (penny line)
  "Carry out the command in LINE.  Return :QUIT to end the session, and anything else to go on."
  (let* ((words (remove "" (uiop:split-string (string-trim '(#\Space #\Tab #\Return) line))
                        :test #'string=))
         (command (first words))
         (argument (second words))
         (address (and argument (parse-address penny argument)))
         (stream (penny-output penny)))
    (flet ((report (reason)
             (when reason
               (format stream "~a~%" reason))
             (unless (penny-exit-code penny)
               (show-state penny))))
      (cond ((null command)
             (report (penny-step penny)))
            ((member command '("s" "step") :test #'string=)
             (report (loop repeat (if argument (parse-integer argument) 1)
                           for reason = (penny-step penny)
                           when reason return reason)))
            ((member command '("n" "next") :test #'string=)
             (report (step-over penny)))
            ((member command '("c" "continue") :test #'string=)
             (report (run-to penny (constantly nil))))
            ((and (member command '("b" "d" "w" "m") :test #'string=) (null address))
             (format stream "~:[Which address?~;~:*There's no address called ~a.~]~%" argument))
            ((string= command "b")
             (pushnew address (penny-breakpoints penny))
             (format stream "Breakpoint at ~a.~%" (address-name penny address)))
            ((string= command "d")
             (setf (penny-breakpoints penny) (remove address (penny-breakpoints penny)))
             (remhash address (penny-watches penny))
             (format stream "Nothing stops at ~a now.~%" (address-name penny address)))
            ((string= command "w")
             (setf (gethash address (penny-watches penny)) (aref (penny-memory penny) address))
             (format stream "Watching ~a.~%" (address-name penny address)))
            ((string= command "m")
             (let ((count (if (third words) (parse-integer (third words) :radix 16) #x40)))
               (hexdump (penny-memory penny)
                        :start address :end (min #x10000 (+ address count)) :stream stream)))
            ((member command '("r" "regs") :test #'string=)
             (show-state penny))
            ((member command '("q" "quit") :test #'string=)
             :quit)
            (t
             (format stream "Penny knows s [count], n, c, b address, d address, w address, m address [count], r and q.~%"))))))

(defun penny (cpu &key (step-function (lambda (cpu) (step-cpu cpu) nil)) labels
                       (input *standard-input*) (output *standard-output*)
                       (echo (not (interactive-stream-p input))))
  "Debug the program on CPU, reading Penny's commands from INPUT and writing to OUTPUT, with the names in LABELS, a hash table of names by address.  STEP-FUNCTION runs one step of the program, and returns its exit code when it exits.  With ECHO, each command is printed after the prompt, as it would have been typed.  Return the program's exit code, or NIL if it didn't exit."
  (let ((penny (make-instance 'penny :cpu cpu :step-function step-function
                                     :labels labels :output output)))
    (show-state penny)
    (loop
      (format output "penny> ")
      (finish-output output)
      (let ((line (read-line input nil nil)))
        (when (null line)
          (terpri output)
          (return))
        (when echo
          (format output "~a~%" (string-right-trim '(#\Return) line)))
        (when (or (eq :quit (penny-command penny line))
                  (penny-exit-code penny))
          (return))))
    (penny-exit-code penny)))

(defun debug-sim65 (path &key arguments labels-file (program-input (make-string-input-stream ""))
                              (input *standard-input*) (output *standard-output*))
  "Debug the sim65 program at PATH with Penny, with ARGUMENTS, and with the names from LABELS-FILE, a label file from cc65's linker.  The program reads from PROGRAM-INPUT, and Penny reads its commands from INPUT; both write to OUTPUT."
  (let ((sim (start-sim65 path :arguments arguments :input program-input :output output)))
    (penny (sim65-cpu sim)
           :step-function (lambda (cpu)
                            (declare (ignore cpu))
                            (step-sim65 sim))
           :labels (and labels-file (read-labels labels-file))
           :input input
           :output output)))
```

Create `tests/penny.lisp`, and add `(:file "penny")` to the test system's components:

```lisp
;;;; tests/penny.lisp

(in-package #:lorenzo/tests)

(in-suite lorenzo)

(test penny-breakpoint
  "Penny stops at a breakpoint, steps over a subroutine, and runs the program to its exit."
  ;; $0200: jsr $0206 / ldx #$07 / brk / $0206: inx / rts
  (let ((cpu (cpu-with #(#x20 #x06 #x02 #xa2 #x07 #x00 #xe8 #x60)))
        (output (make-string-output-stream)))
    (with-input-from-string (commands (format nil "n~%b 205~%c~%q~%"))
      (penny cpu :input commands :output output :echo t))
    (let ((text (get-output-stream-string output)))
      (is (search "Breakpoint at $0205." text))
      (is (= #x07 (cpu-x cpu)))
      (is (= #x0205 (cpu-pc cpu))))))

(test penny-watch
  "Penny stops when a watched address changes, as words.c counts a word."
  (if (not (program-available-p "cl65"))
      (skip "cc65 isn't installed.")
      (let* ((directory (uiop:temporary-directory))
             (program (merge-pathnames "lorenzo-words-penny.sim" directory))
             (labels-file (merge-pathnames "lorenzo-words-penny.lbl" directory))
             (output (make-string-output-stream)))
        (uiop:run-program (list "cl65" "-t" "sim6502" "-O" "-Ln" (namestring labels-file)
                                "-o" (namestring program) (namestring (sample "words.c")))
                          :error-output :string)
        (uiop:delete-file-if-exists (sample "words.o"))
        (with-input-from-string (commands (format nil "w _words~%c~%c~%c~%"))
          (is (= 0 (debug-sim65 program :labels-file labels-file
                                        :program-input (make-string-input-stream "Penny Lorenzo")
                                        :input commands :output output))))
        (let ((text (get-output-stream-string output)))
          (is (search "(_words) changed from $00 to $01." text))
          (is (search "2 words" text))))))
```

##### In the REPL

With `words.sim`, `words.lbl` and `words.map` from Stage 7 in `samples`, debug `words.sim` with a line of input: stop at `main`, step over its first call, step into `getchar`, watch the word count, and let it run.  Then debug a program of four instructions, which needs no label file, and try `r` and a command that Penny doesn't know:

```lisp
(ql:quickload "lorenzo")

(in-package :lorenzo)

(defparameter *samples* (asdf:system-relative-pathname "lorenzo" "samples/"))

(with-input-from-string (commands (format nil "b _main~%c~%n~%s 2~%w _words~%c~%c~%m _words 4~%d _words~%c~%"))
  (debug-sim65 (merge-pathnames "words.sim" *samples*)
               :labels-file (merge-pathnames "words.lbl" *samples*)
               :program-input (make-string-input-stream (format nil "Mars has the same rights~%"))
               :input commands))

(let ((cpu (make-cpu)))
  ;; $0200: jsr $0206 / ldx #$07 / brk / $0206: inx / rts
  (load-octets (cpu-memory cpu) #(#x20 #x06 #x02 #xa2 #x07 #x00 #xe8 #x60) #x0200)
  (setf (cpu-pc cpu) #x0200)
  (with-input-from-string (commands (format nil "s~%s~%r~%x~%q~%"))
    (penny cpu :input commands)))
```

You can run `debug-sim65` with Penny's commands from your own terminal too, without the `:input` argument, and type them yourself.

```lisp
(ql:quickload "lorenzo/tests")

(asdf:test-system "lorenzo")
```

##### What You Should See

```
* (ql:quickload "lorenzo")
To load "lorenzo":
  Load 1 ASDF system:
    lorenzo
; Loading "lorenzo"
..................................................
[package lorenzo].........
("lorenzo")

* (in-package :lorenzo)
#<PACKAGE "LORENZO">

* (defparameter *samples* (asdf:system-relative-pathname "lorenzo" "samples/"))
*SAMPLES*

* (with-input-from-string (commands (format nil "b _main~%c~%n~%s 2~%w _words~%c~%c~%m _words 4~%d _words~%c~%"))
    (debug-sim65 (merge-pathnames "words.sim" *samples*)
                 :labels-file (merge-pathnames "words.lbl" *samples*)
                 :program-input (make-string-input-stream (format nil "Mars has the same rights~%"))
                 :input commands))
PC=$0200  A=$00  X=$00  Y=$00  SP=$FD  nv-bdIzc  0 instructions
   startup:
=>  0200  D8        cld
    0201  A2 FF     ldx #$FF
    0203  9A        txs
    0204  A9 F0     lda #$F0
    0206  A2 FF     ldx #$FF
    0208  85 00     sta sp
penny> b _main
Breakpoint at $0229 (_main).
penny> c
Breakpoint at $0229 (_main).
PC=$0229  A=$00  X=$00  Y=$04  SP=$FD  nv-bdIzC  318 instructions
   _main:
=>* 0229  20 AD 06  jsr decsp2
    022C  4C 71 02  jmp $0271
    022F  A0 01     ldy #$01
    0231  B1 00     lda (sp),y
    0233  D0 08     bne $023D
    0235  88        dey
penny> n
PC=$022C  A=$EA  X=$00  Y=$04  SP=$FD  Nv-bdIzC  325 instructions
=>  022C  4C 71 02  jmp $0271
    022F  A0 01     ldy #$01
    0231  B1 00     lda (sp),y
    0233  D0 08     bne $023D
    0235  88        dey
    0236  B1 00     lda (sp),y
penny> s 2
PC=$07DB  A=$EA  X=$00  Y=$04  SP=$FB  Nv-bdIzC  327 instructions
   _getchar:
=>  07DB  AD E9 0B  lda _stdin
    07DE  AE EA 0B  ldx $0BEA
    07E1  4C D4 06  jmp _fgetc
   incax1:
    07E4  18        clc
    07E5  69 01     adc #$01
    07E7  90 01     bcc $07EA
penny> w _words
Watching $0C23 (_words).
penny> c
$0C23 (_words) changed from $00 to $01.
PC=$026E  A=$01  X=$00  Y=$00  SP=$FD  nv-bdIzc  487 instructions
Watching $0C23 (_words) = $01
=>  026E  8E 24 0C  stx $0C24
    0271  20 DB 07  jsr _getchar
    0274  20 05 0A  jsr stax0sp
    0277  E0 FF     cpx #$FF
    0279  D0 B4     bne $022F
    027B  C9 FF     cmp #$FF
penny> c
$0C23 (_words) changed from $01 to $02.
PC=$026E  A=$02  X=$00  Y=$00  SP=$FD  nv-bdIzc  1,243 instructions
Watching $0C23 (_words) = $02
=>  026E  8E 24 0C  stx $0C24
    0271  20 DB 07  jsr _getchar
    0274  20 05 0A  jsr stax0sp
    0277  E0 FF     cpx #$FF
    0279  D0 B4     bne $022F
    027B  C9 FF     cmp #$FF
penny> m _words 4
00000c23  02 00 01 00                                       |....|
penny> d _words
Nothing stops at $0C23 (_words) now.
penny> c
5 words
The program exited with 0.
0

* (let ((cpu (make-cpu)))
    ;; $0200: jsr $0206 / ldx #$07 / brk / $0206: inx / rts
    (load-octets (cpu-memory cpu) #(#x20 #x06 #x02 #xa2 #x07 #x00 #xe8 #x60) #x0200)
    (setf (cpu-pc cpu) #x0200)
    (with-input-from-string (commands (format nil "s~%s~%r~%x~%q~%"))
      (penny cpu :input commands)))
PC=$0200  A=$00  X=$00  Y=$00  SP=$FD  nv-bdIzc  0 instructions
=>  0200  20 06 02  jsr $0206
    0203  A2 07     ldx #$07
    0205  00        brk
    0206  E8        inx
    0207  60        rts
    0208  00        brk
penny> s
PC=$0206  A=$00  X=$00  Y=$00  SP=$FB  nv-bdIzc  1 instruction
=>  0206  E8        inx
    0207  60        rts
    0208  00        brk
    0209  00        brk
    020A  00        brk
    020B  00        brk
penny> s
PC=$0207  A=$00  X=$01  Y=$00  SP=$FB  nv-bdIzc  2 instructions
=>  0207  60        rts
    0208  00        brk
    0209  00        brk
    020A  00        brk
    020B  00        brk
    020C  00        brk
penny> r
PC=$0207  A=$00  X=$01  Y=$00  SP=$FB  nv-bdIzc  2 instructions
=>  0207  60        rts
    0208  00        brk
    0209  00        brk
    020A  00        brk
    020B  00        brk
    020C  00        brk
penny> x
Penny knows s [count], n, c, b address, d address, w address, m address [count], r and q.
penny> q
NIL

* (ql:quickload "lorenzo/tests")
To load "lorenzo/tests":
  Load 1 ASDF system:
    lorenzo/tests
; Loading "lorenzo/tests"
..................................................
[package lorenzo/tests]..
("lorenzo/tests")

* (asdf:test-system "lorenzo")

Running test suite LORENZO
 Running test HEXDUMP-FORMAT .
 Running test NOT-ELF .
 Running test READ-SPEECH ...
 Running test DISASSEMBLE-COUNT-WORDS ..
 Running test INSTRUCTION-SET-COUNTS ...
 Running test AGREES-WITH-DA65 .......................................................................................................................................................
 Running test COUNTDOWN ...
 Running test SUBROUTINE .....
 Running test DECIMAL-MODE ..
 Running test INDIRECT-JUMP-BUG .
 Running test STACK-WRAPS .
 Running test BREAK-AND-RETURN ...
 Running test UNDOCUMENTED .
 Running test FUNCTIONAL-TEST .
 Running test HELLO-ARGUMENTS ..
 Running test WORDS-INPUT ..
 Running test FRAME-POINTERS ....
 Running test CC65-RUNTIME ....
 Running test PENNY-BREAKPOINT ...
 Running test PENNY-WATCH ...
 Did 196 checks.
    Pass: 196 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The breakpoint stops the program at `_main` after 318 instructions, which were cc65's start-up code, copying data into place, setting up `sp` and calling `main`.  `n` runs the whole of `decsp2` as one step, and `s 2` follows the `JMP` and the `JSR` into `_getchar`.  With a watch on `_words`, every `c` stops just after the program changes it, at the `STX` after the `STA` that changed it, and the second stop shows the count at 2.  The dump of memory shows `_words` and `_inside`, next to each other, as two `int`s, low octet first.  When the program exits, Penny says so, and returns its exit code.

<ul class="pager">
  <li class="previous"><a href="/book/3-07-01-understanding-software/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-07-03-lorenzo/">Next &raquo;</a><li>
</ul>
