# Learn Lisp The Hard Way: Style Guide

This guide describes how the book text of *Learn Lisp The Hard Way* is written, so that new exercises and chapters read in one consistent voice: the Phoeron's. It is derived from the chapters he wrote himself (Chapters 1.1, 1.2, 1.6, 1.12, the prefaces and the introduction) and from his blog, and it follows the spirit of Zed A. Shaw's *Learn Code The Hard Way* series: type the code in, see what happens, understand why.

Where the existing text is inconsistent, this guide picks one convention and says so. Rules marked *(observed)* describe what the text already does; rules marked *(decided)* settle an inconsistency.

## About this guide

- **Author:** Claude (Anthropic), drafted from an analysis of the Phoeron's own writing.
- **Maintainer:** the Phoeron.

---

## 1. Voice and Tone

The book speaks to the reader directly, as an enthusiastic and knowledgeable guide who takes Lisp seriously and wants the reader to love it too.

- **Address the reader as *you*.** *(observed)* Exercises are written in the second person: "You can also customize your prompt, but the means of doing so are implementation-dependent."
- **Use *we* for the shared journey through the book.** *(observed)* "We will also cover some basic aspects of packaging your Lisp code for the wild." "In most exercises, we will separate the code examples into two copies..."
- **Reserve *I* for the front matter.** *(decided)* The prefaces, the introduction and the acknowledgements are the author's personal voice ("I wish to share my vision for the future of Lisp"). Inside exercises, stay with *you* and *we*.
- **Be confident and opinionated about Lisp.** *(observed)* The book does not hedge on Lisp's merits: "Today, Common Lisp is still setting the standard in the programming world..." Opinions are welcome in chapter introductions and front matter; exercise explanations stick to how things work.
- **Explain precisely, and lean on the Standard.** *(observed)* Explanations name the real mechanism (the Lisp reader, lexical versus dynamic scope, graphic versus non-graphic characters) and cite the ANSI Standard where it settles a question: "Only the graphic character objects are associated with a glyph---all other characters are required by the ANSI Standard to have a name."
- **Follow the result with a question or observation.** *(observed)* After the transcript, point out what the reader should have noticed: "Did you notice that when you enter the `#\Space` character at the REPL, it returns the graphic representation of it and not the named? That is the expected behaviour..."
- **Keep the warmth, skip the filler.** Contractions are fine in moderation ("you'll", "doesn't"), but don't over-use them, and avoid parenthetical asides. A dash-joined clause is the house way to add an aside.
- **Call Lisp programmers *Lispers* or *Lisp programmers*; *Lisp Hacker* is an earned title.** *(decided by the Phoeron)* *Lisper* and *Lisp programmer* are interchangeable and describe anyone who programs in Lisp, the reader included. *Lisp Hacker*, capitalized, is an honorific the Lisp community awards to Lispers who have made a significant or noteworthy contribution to it, such as valuable open-source libraries, and to a lesser extent it recognizes the quality of their code and coding style. Use it only for people or groups who have earned it, never as a general name for Lisp programmers or for the reader.

## 2. Chapter Anatomy

Every chapter file follows the same frame *(observed)*:

```markdown
<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Chapter Title</li>
</ol>

## Chapter 1.7 --- Extra Credit

# Arrays and Vectors

> "Quotation."
> <footer>Robert A. Heinlein, <em>Book Title</em></footer>

Two or three paragraphs introducing the chapter: why the topic matters, how it relates to earlier chapters, and what the reader will be able to do afterwards.

This chapter will contain exercises on:

* Topic One
* Topic Two

## Exercise 1.7.1

...

<ul class="pager">
  <li class="previous"><a href="/book/previous-chapter/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/next-chapter/">Next &raquo;</a><li>
</ul>
```

- **"--- Extra Credit"** is appended to the chapter heading in Part One chapters 1.3 onward, which extend the core material of 1.1 and 1.2. *(observed)*
- **Every chapter and front-matter page opens with a Robert A. Heinlein epigraph** in the blockquote-and-footer form above, with the book title in `<em>`. *(observed)* Choose a quotation that comments on the chapter's subject, often with a wry angle (Chapter 1.12 on namespaces: "Every law that was ever written opened up a new way to graft.").
- **Keep the topic list in step with the exercises.** If an exercise is added, removed or renamed, update the list.

## 3. Exercise Anatomy

Each exercise follows this pattern *(observed; heading levels decided)*:

````markdown
## Exercise 1.12.1

**Dynamic and Lexical Scope, Revisited**

One or two paragraphs introducing the idea, defining any new terms in *italics*.

### In the REPL

```lisp
(defparameter one #x01)

(let ((one 1))
  (format t "~a~%" one))
```

### What You Should See

```lisp
* (defparameter one #x01)
ONE

* (let ((one 1))
    (format t "~a~%" one))
1
NIL
```

One to three paragraphs explaining the result: what happened, why, and what to notice.
````

- **Title line:** the exercise title in bold on its own line, in Title Case. Use "More ...", "Even More ..." and "..., Revisited" for follow-up exercises on the same topic. *(observed)*
- **Sub-headings:** `### In the REPL` and `### What You Should See`. *(decided: `###`; some older exercises use `####`.)*
- **When the code belongs in a file** rather than the REPL, say so and give the file name, then use `### In the File` *(decided)* with the code block, followed by `### What You Should See` with the REPL session that loads and runs it.
- **Show examples and counterexamples.** *(decided by the Phoeron)* Whenever possible, an exercise's code should show not only cases where a function or form succeeds or returns true, but also cases where it doesn't, so the reader sees the boundary of the idea. Exercise 1.4.1 tests `consp` on a list *and* on a number, a string and `nil`. Edge cases that sit on the boundary, like `nil` being both an atom and a list, deserve a mention in the explanation.  When a counterexample's real output would overwhelm the transcript (a long compiler warning, say), describe it in the prose instead of showing it. *(decided by the Phoeron)*
- **Extra Credit exercises** that go beyond the chapter use the heading `## Extra Credit Exercise 1.12.12`. *(observed)*
- **Length:** an exercise is usually 150--500 words of prose plus code. Split anything longer into a follow-up exercise rather than letting one exercise run on. (Exercise 1.1.2 carries a note asking to be split for this reason.)

## 4. Code and REPL Transcripts

- **Write portable Common Lisp.** *(decided)* Use only what the ANSI Standard guarantees, plus well-known libraries loaded through Quicklisp when a chapter is explicitly about them. When behaviour is implementation-dependent (float printing, `type-of` results, prompt appearance, `inspect`), say so in the explanation rather than presenting one implementation's output as universal.
- **Hedge where the Standard allows latitude.** *(decided by the Phoeron)* When the Standard leaves a behaviour to the implementation but common practice has settled on one result, show the common result and say briefly that the Standard permits others ("in practice, you should see `CONS` everywhere").
- **Verify every transcript.** *(decided)* Every "What You Should See" block is pasted from a real session in the latest SBCL with Quicklisp, never written from memory.
- **Validate every claim about the language against the Common Lisp HyperSpec.** *(decided by the Phoeron)* Any statement about what a function, macro, variable or type does, what it returns, or what the Standard requires, permits or leaves undefined must be checked against its HyperSpec entry, not written from memory or inferred from one implementation's behaviour. Where SBCL's behaviour goes beyond what the HyperSpec promises, say so, following the hedging rule above.
- **The "In the REPL" block has no prompts.** It contains exactly what the reader types, with a blank line between top-level forms. *(observed)*
- **The "What You Should See" block uses the `*` prompt.** *(observed)* Each form is preceded by `* `, followed directly by its printed output and return values, with a blank line between interactions. Continuation lines of a multi-line form are indented two extra spaces to line up under the prompt. As Exercise 1.1.2 explains, `*` stands for any Lisp's prompt.
- **Inspector and debugger input** uses `> ` for the lines the reader types inside those interfaces. *(observed)*
- **Case:** write code in lower case; output shows symbols in upper case, as the printer returns them. *(observed)*
- **Indentation** follows Exercise 1.1.7, *Style Guide*: spaces, never tabs; bodies indented two spaces from their parent form; closing parentheses gathered on the same line, never on lines of their own. *(observed)*
- **The `=>` arrow** marks return values only in explanatory examples outside the In the REPL / What You Should See pair, where it aids clarity. *(observed, Exercise 1.1.2)*
- **Errors are shown as one comment line.** *(decided by the Phoeron)* When a form signals an error, the transcript shows the prompt and form, then `;; Error (CONDITION-TYPE): message`, with the message as SBCL reports it, minus implementation-internal details such as "when binding ...". Don't paste the debugger banner or restart list; the first exercise that signals an error explains the debugger and how to abort, and notes that the wording varies between implementations:

```lisp
* (car 5)
;; Error (TYPE-ERROR): The value 5 is not of type LIST
```

- **Exception: exercises about the debugger itself** (Exercises 1.3.3 and 1.3.4) show the full debugger session, banner and all, captured from a real SBCL session in a terminal, because reading that output is the lesson. Mark what the reader types at the debugger prompt with `> ` in the In the REPL block. *(decided by the Phoeron)*
- **Typed input in prompt transcripts.** *(decided by the Phoeron)* When a form waits for the reader to type something, the prose says exactly what to type, and the What You Should See block shows the typed text where it would appear on screen, right after the prompt. Verify it by feeding the same input to SBCL from a string stream.
- **Random or time-dependent output** (`random`, `get-universal-time`, addresses in printed objects) must be flagged in the explanation: "your numbers will be different".
- **Comments in code** use `;;` for full-line comments and `;` for end-of-line comments. *(observed)*

## 5. Diagrams

- **Draw diagrams in Mermaid.** *(decided by the Phoeron)* Write them in a fenced ` ```mermaid ` block; the site renders them in the reader's browser, and GitHub renders them too.
- **Use them where structure matters more than prose can show:** cons-cell chains, trees, package relationships, control flow.
- **Draw cons-cells as left-to-right flowcharts**, one node per cell, labelled `car | cdr`, with `•` for a pointer to another cell:

```mermaid
flowchart LR
    c1["1 | •"] --> c2["2 | •"] --> c3["3 | NIL"]
```

- **Introduce every diagram in the prose** ("If you were to draw the list `(1 2 3)` as boxes and arrows, it would look like this:"), and keep it small enough to take in at a glance.

## 6. Typography and Formatting

- **Em-dashes are three hyphens with no spaces:** "This is by design---and whenever you use a symbol..." *(observed)* Inside HTML blocks, such as an epigraph's blockquote and footer, `&mdash;` is fine, since the browser always renders it correctly *(decided by the Phoeron)*; in Markdown text, use `---`.
- **Number ranges use two hyphens:** "John McCarthy (1927--2011)". *(observed)*
- **Two spaces after each sentence** in Markdown source. *(observed, used consistently)* The rendered page collapses them, but keep them in the source for consistency.
- **Inline code:** wrap Lisp symbols, forms and literals in backticks, in lower case (`defun`, `format`, `#\Space`). *(decided; this is the majority usage.)* Use upper case only when quoting printed output.
- **Italics** introduce a term at its first use (*scope*, *specialized vectors*) and give light emphasis. *(observed)*
- **Bold** is reserved for exercise titles. *(decided)*
- **Semicolons** join closely related clauses, and the book uses them often. *(observed)*
- **Abbreviations:** *i.e.* and *e.g.* in italics, with periods. *(observed)*

## 7. Spelling and Terminology

- **Canadian spelling:** *-our* endings (*behaviour*, *flavour*, *colour*) with *-ize* endings (*customize*, *optimize*, *recognize*, *organize*), and *center*. *(observed, majority usage)*
- **Terms of art**, capitalized as shown *(observed)*:
  - *Common Lisp*, *Lisp*, *ANSI Standard* (or *the Standard*), *HyperSpec*
  - *S-Expression*
  - *Lisper*, *Lisp programmer* (interchangeable); *Lisp Hacker* only as the earned honorific (see Section 1)
  - *REPL* (READ-EVAL-PRINT Loop)
  - *Lisp reader*, *Lisp printer* (lower-case *reader*)
  - *cons-cell* in running text *(decided: the hyphenated lower-case form; both "cons-cell" and "Cons-Cell" appear)*
  - *Lisp-1*, *Lisp-2*
  - *Emacs*, *SLIME*, *SBCL*, *Quicklisp*, *ASDF*

## 8. What Not to Do

- Don't present a single implementation's quirks as the language's behaviour.
- Don't write output you haven't run.
- Don't pad exercises with "Note that..." asides or restate the transcript line by line; explain what is surprising or important.
- Don't use emoji, exclamation-heavy enthusiasm or internet slang in book text. A well-placed exclamation is fine, used sparingly.
- Don't name contributors or groups inside exercises; credits belong on the title page and in the acknowledgements.
