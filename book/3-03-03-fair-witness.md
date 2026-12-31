<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-03-00-literate-programming/">Literate Programming</a></li>
  <li class="active">The Fair Witness</li>
</ol>

## Example Implementation 3.3.3

# The Fair Witness

At the end of Project 3.3.2, the Fair Witness is about a hundred lines of Lisp, written five ways, and the one you chose to finish is a folder in `~/quicklisp/local-projects/`:

```
fair-witness/
  fair-witness.asd      the library's system, with the md component class, and the tests' system
  fair-witness.md       the library, as an essay in Markdown, with its example
  tests.md              the tests, as an essay of their own, and the test of the example
  doc/publish.lisp      the documentation, described as a book for the fork from Chapter 3.2
  doc/template.html     the title page and contents
  doc/book.css          the documentation's style, for every output
  doc/print.css         its pages, for print only
  doc/fonts/            the DejaVu fonts it embeds
```

### How the Essay Reads

The library's essay, `fair-witness.md`, is in five parts, and each part is one idea, with the code that carries it out:

1. **The Fair Witness.**  What the library is for, in terms of the Fair Witnesses of *Stranger in a Strange Land*, who report what they saw and nothing more, and an example of the whole library at work, which the tests check.
2. **Observations.**  The `observation` class, whose slots have readers and no writers, and its `print-object` method, so that a list of observations can be read at the REPL.
3. **The Record.**  A vector that only grows, with `make-record` and `observe`, and the reason it never changes an observation: a witness who later sees something different has made a second observation.
4. **Testimony.**  `testify`, which answers a question with the observations themselves, or with nothing, and `statement`, which puts an observation the way a Fair Witness would, qualified by the side it was seen from.
5. **What the Record Can't Say.**  `unobserved-sides` and `disagreements`, which describe the limits of what was observed, without guessing beyond them.

The tests' essay, `tests.md`, follows the same order, and ends with the one test that's about the essay rather than the code: every `example` block in `fair-witness.md` is run, and has to give the value that the document shows.

### How It Meets the Requirements

* **A small library, written as a literate program.**  The essay comes first, and the code is in the middle of it, in the order that explains it best, from Stage 3.
* **Typeset documentation and loadable code from the same source.**  ASDF compiles `fair-witness.md` through Papyrus's readtable, and `publish` typesets the same file as a PDF and an EPUB, from Stage 7.
* **Works in the REPL workflow.**  Any code block can be sent from your editor to a running image, and `ql:quickload` loads the whole document, from any folder.
* **Tests in the essay, run by `asdf:test-system`.**  From Stage 6:

```lisp
* (asdf:load-asd (truename "fair-witness.asd"))
#<ASDF/FIND-SYSTEM:DEFINE-OP >
#<ASDF/PLAN:SEQUENTIAL-PLAN {12032EC583}>

* (asdf:test-system "fair-witness")

Running test suite FAIR-WITNESS
 Running test THE-RECORD-ONLY-GROWS ..
 Running test TESTIMONY-IS-ONLY-WHAT-WAS-SEEN ....
 Running test STATEMENTS-ARE-QUALIFIED .
 Running test UNOBSERVED-SIDES .
 Running test DISAGREEMENTS ..
 Running test EXAMPLES-RUN-AS-PRINTED .
 Did 11 checks.
    Pass: 11 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

* **The same library in each of the five forms.**  In `~/fair-witness/`, from Stages 1 to 5.

### The Five Forms Side by Side

| | CLWEB | Erudite | Papyrus | literate-lisp | MGL-PAX |
|---|---|---|---|---|---|
| Source | A web, `.clw` | Lisp, essay in comments | Markdown | Org | Lisp, documentation in docstrings |
| Lines, for the same library | 151 | 148 | 165 | 188, with one test | 130 |
| Essay in its own order | Yes, with named sections | No, the code's order | Only as far as load order allows | Only as far as load order allows | No: sections list definitions |
| Loads without tangling | Yes, with `load-web` | Yes, it's Lisp | Yes | Yes | Yes, it's Lisp |
| A missing parenthesis is reported at | The tangled file's line, after `tangle-file` | The form's line | The header's last line | The form's line | The form's line |
| Tests in the same document, loaded only on request | Not in this Project | No | No | Yes, under a heading that only loads with a feature | Its transcripts, checked whenever it documents |
| Documentation as | TeX | Markdown, LaTeX or Sphinx | Markdown, as written | Org's own export | Markdown or HTML |

No form wins on every row, and the choice depends on what you're writing.  For a library whose readers need its reference documentation, MGL-PAX's sections and checked transcripts are hard to beat.  For a program whose clearest explanation doesn't follow the order the compiler needs, only CLWEB's named sections let you write it that way.  And for an essay that has to be both the library and a document that anyone can read on GitHub, or publish as a book, a Markdown document read by a readtable is the shortest path between the two, which is why it's the form you finished.

### Improving It

The library and its documentation work, but there's plenty left to do with both.  Here are some places to start, roughly from the smallest change to the largest:

* **Shorten the long lines.**  Two docstrings wrap on the printed page; rewrap them under seventy characters, and the code reads as it does in your editor.
* **Index the definitions.**  Mark each definition's name for the index, as the Ledbetter Report marked its terms in Chapter 3.2, and the documentation gets an index like CLWEB's.
* **Cross-references between sections.**  Link each use of a function in the essay to the section that defines it, with `target-counter()`, so that the printed page says where to look.
* **Check every code block, not only the examples.**  A test can read each `lisp` block back from the document, and check that the image's definitions are the ones the essay shows, so that a definition changed at the REPL, and never written back into the essay, is caught.
* **Read one block at a time,** with errors at the right line, and tests in the same document as the code, by writing your own reader, which is Extra Credit Project 3.3.4.
* **Editor support.**  Jump from a definition in the running image to its block in the essay, and back, as your editor does for a Lisp file; literate-lisp's polymode support for Emacs shows what that can look like.

<ul class="pager">
  <li class="previous"><a href="/book/3-03-02-literate-lisp-library/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-03-04-literate-reader/">Next &raquo;</a><li>
</ul>
