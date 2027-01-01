# Learn Lisp The Hard Way: Style Guide

This guide describes how the book text of *Learn Lisp The Hard Way* is written, so that new exercises and chapters read in one consistent voice: the Phoeron's. It is derived from the chapters he wrote himself (Chapters 1.1, 1.2, 1.6, 1.12, the prefaces and the introduction) and from his blog, and it follows the spirit of Zed A. Shaw's *Learn Code The Hard Way* series: type the code in, see what happens, understand why.

The author's voice has changed since 2014, when he wrote those chapters.  Where Section 1 differs from them, follow Section 1: it was settled with him, passage by passage, while revising Chapter 1.26 in December 2026.

Where the existing text is inconsistent, this guide picks one convention and says so. Rules marked *(observed)* describe what the text already does; rules marked *(decided)* settle an inconsistency.

## About this guide

- **Author:** Claude (Anthropic), drafted from an analysis of the Phoeron's own writing.
- **Maintainer:** the Phoeron.

---

## 1. Voice and Tone

The book speaks to the reader directly, as an enthusiastic and knowledgeable guide who takes Lisp seriously and wants the reader to love it too.  It is a guide, not a drill sergeant. *(decided by the Phoeron)*

- **Make the reader the agent.** *(decided by the Phoeron)* Use *you* as a guided third person: where most writers would describe what a function, a package or a programmer does, describe what the reader does with it.  "You can refer to any bound symbol in the current Lisp image by using its full name", not "Any bound symbol in the image can be referred to by its full name".  This *you* carries the technical explanation; it isn't small talk about what the reader is thinking, wants or feels.
- **Don't repeat *you* within a sentence.** *(decided by the Phoeron)* Once is usually enough.  Let one *you* govern several verbs ("you only get minimal support for time zones and the file-system, and have to look outside the language for anything..."), instead of naming the reader again for each.
- **Guide; don't give orders.** *(decided by the Phoeron)* Avoid *should*, *must*, *always* and *never* as commands or proclamations, and don't close with a moral.  Say what each choice gives the reader and what it costs, and leave the decision to them.  Words like *must* are fine when they report what the Standard or a function requires, and the steps of an exercise are still plain instructions ("Create a file named `store.lisp`").
- **Avoid rhetorical questions.** *(decided by the Phoeron)* State the observation instead of asking whether the reader noticed it.
- **Write long, detailed sentences that aren't run-ons.** *(decided by the Phoeron)* Build a sentence around one main statement, and put the detail inside it.  Don't lengthen one by chaining clauses with *and*, *so* and *because*, and don't chop an explanation into short sentences or end it on a punchline.
- **Carry one thought through a paragraph.** *(decided by the Phoeron)* Each sentence follows from the one before it, in one steady voice.  Don't jump from an explanation to a piece of advice to a tip, and don't set stock phrases from the older chapters into new sentences; the voice then keeps switching, which the reader can hear.
- **Contrast the general case with the practical one.** *(decided by the Phoeron)* "In principle... In practice..." is a pattern the author uses often, but it wears thin when it's repeated: use it where the contrast is real, and no more than once in a chapter.
- **Use *we* for the shared journey through the book.** *(observed)* "We will also cover some basic aspects of packaging your Lisp code for the wild." "In most exercises, we will separate the code examples into two copies..."
- **Reserve *I* mostly for the front matter.** *(decided; amended by the Phoeron)* The prefaces, the introduction and the acknowledgements are the author's personal voice ("I wish to share my vision for the future of Lisp"). Outside the exercises, on a chapter page, a part overview or a Part Three Case Study, an occasional personal reflection is allowed where the author's own observation clarifies the material for the reader: "Some Lispers like to compare them to pointers in C and C++, but I have found that such a comparison overcomplicates a much simpler system." Treat each one as a weak observation, because it is a subjective judgement about subjective material: keep it only if it makes the material clearer, and otherwise recast it with *you* or *we*. In Part Three, use *I* in particular in the second half of each Case Study, to mark where a practitioner's expertise matters as the chapter turns from the industry's problem to the reader's Project (see Section 9). Inside exercises, stay with *you* and *we*.
- **Be confident and opinionated about Lisp.** *(observed)* The book does not hedge on Lisp's merits: "Today, Common Lisp is still setting the standard in the programming world..." Opinions are welcome in chapter introductions and front matter; exercise explanations stick to how things work.
- **Explain precisely, and lean on the Standard.** *(observed)* Explanations name the real mechanism (the Lisp reader, lexical versus dynamic scope, graphic versus non-graphic characters) and cite the ANSI Standard where it settles a question: "Only the graphic character objects are associated with a glyph---all other characters are required by the ANSI Standard to have a name."
- **Prefer current science to folk wisdom.** *(decided by the Phoeron)* When an idiom, metaphor or piece of folk wisdom in the book's own prose makes a factual claim that recent, prominent scientific research contradicts, revise it to agree with the research, and keep the image where it still works: lead can be turned into gold, but with a particle accelerator, not heat and pressure. Quotations, including Heinlein epigraphs, are never altered; if an epigraph's claim is outdated, the surrounding prose can say so.
- **Follow the result with an observation.** *(decided by the Phoeron)* After the transcript, point out the result that matters and explain it, as a statement: "Since `*name*` is now a single argument, you get the whole string back from `echo`, semicolon included".
- **Keep the warmth, skip the filler.** Contractions are fine in moderation ("you'll", "doesn't"), but don't over-use them, and avoid parenthetical asides, whether in parentheses or between dashes.
- **Call Lisp programmers *Lispers* or *Lisp programmers*; *Lisp Hacker* is an earned title.** *(decided by the Phoeron)* *Lisper* and *Lisp programmer* are interchangeable and describe anyone who programs in Lisp, the reader included. *Lisp Hacker*, capitalized, is an honorific the Lisp community awards to Lispers who have made a significant or noteworthy contribution to it, such as valuable open-source libraries, and to a lesser extent it recognizes the quality of their code and coding style. Use it only for people or groups who have earned it, never as a general name for Lisp programmers or for the reader.

Two passages from Chapter 1.26, approved by the author, serve as models of the voice.  From the chapter page:

> The ANSI Standard was finished in 1994, and it hasn't changed since---in principle, this means that you can take well-written code from that year and run it today, on any implementation that conforms to the Standard.  In practice, it also means that you only get minimal support for time zones and the file-system, and have to look outside the language for anything that has come along in the meantime, such as JSON, modern cryptography, or talking to a web server.

From Exercise 1.26.7:

> When you pass `run-program` a list instead, you bypass the shell completely---the first item in the list is the program to run, and the rest are passed to it as arguments, exactly as they are.  Since `*name*` is now a single argument, you get the whole string back from `echo`, semicolon included, and can pass any other user input to a program the same way, without the shell ever running it as a command.  When you need the features of the shell itself, such as pipes or wildcards, you have to go back to using a string, and escape any user input in it with `uiop:escape-sh-token` first---it does the same job for the shell that `quote-meta-chars` does for regular expressions.

**Before sending a draft for review, read it beside these two passages,** and check it for rhetorical questions, *should*-statements, short choppy sentences and repeated uses of *you*.

## 2. Chapter Anatomy

**Each chapter is a set of files: one chapter page, and one file for each exercise.** *(decided by the Phoeron)* The site serves every file at `/book/<file name without .md>/`, so each exercise has its own page and URL.

- **File names** follow the pattern `P-CC-EE-slug.md`: the part, the chapter in two digits, the exercise in two digits, and a short slug.  The chapter page is exercise `00`, as in `1-01-00-lisp-bootcamp.md`, and the exercises follow it, Extra Credit exercises included, as in `1-01-01-syntax-overview.md`.
- **Chapters that still keep their exercises in a single file are split when the chapter is revised or drafted.** *(decided by the Phoeron)* The new chapter page and exercise files replace the single file, every link to it is updated, and the old file is marked for the author's review rather than deleted.

The chapter page follows this frame *(observed)*.  The example is Chapter 1.7, a regular chapter with one Extra Credit exercise; the rules below say how a Midterm Project, a Term Project or an Extra Credit chapter is marked:

```markdown
<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Arrays and Vectors</li>
</ol>

## Chapter 1.7

# Arrays and Vectors

> "Quotation."
> <footer>Robert A. Heinlein, <em>Book Title</em></footer>

Two or three paragraphs introducing the chapter: why the topic matters, how it relates to earlier chapters, and what the reader will be able to do afterwards.

This chapter contains:

* [Exercise Title](/book/1-07-01-slug/)
* [Another Exercise Title](/book/1-07-02-slug/)
* Extra Credit: [Extra Credit Exercise Title](/book/1-07-14-slug/)

<ul class="pager">
  <li class="previous"><a href="/book/previous-page/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-07-01-slug/">Next &raquo;</a><li>
</ul>
```

Each exercise file follows this frame, with the body described in Section 3 *(observed)*:

```markdown
<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-07-00-arrays-vectors/">Arrays and Vectors</a></li>
  <li class="active">Exercise Title</li>
</ol>

## Exercise 1.7.1

# Exercise Title

...

<ul class="pager">
  <li class="previous"><a href="/book/1-07-00-arrays-vectors/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-07-02-slug/">Next &raquo;</a><li>
</ul>
```

- **The pager links every page in reading order:** the chapter page to its first exercise, each exercise to the next, and the last exercise to the next chapter page.
- **Parts One and Two have four kinds of chapter.** *(decided by the Phoeron)*
  - *Regular chapters* teach the language, one exercise at a time.  They are required.
  - *Midterm Projects* build one larger program, a *project*, over a chapter of exercises, halfway through each Part: Chapter 1.15 in Part One and Chapter 2.16 in Part Two.  They are required.  Chapter 1.15, the first, introduces projects and explains how they differ from exercises.  A Midterm has "--- Midterm Project" appended to its chapter heading, and "Midterm Project: " before its title in the breadcrumb and in the table of contents in `book/index.md`.
  - *Term Projects* close each Part with a review: Chapter 1.30, *Part One in Review*, and Chapter 2.30 in Part Two.  They are required.  A Term Project follows the Midterm's project format and extends it with three *Challenges*, so that a single project reviews the material of the whole Part and ties it together.  Chapter 2.30 follows the style of Chapter 1.30, as Chapter 2.16 follows Chapter 1.15.  A Term Project has "--- Term Project" appended to its chapter heading, and "Term Project: " before its title in the breadcrumb and in the table of contents.  Section 3 gives the rules for its Challenges.
  - *Extra Credit chapters* are the other practical, project-focused chapters, and they are optional.  They are currently 1.22, 1.23, 2.25, 2.26 and 2.28.  An Extra Credit chapter has "--- Extra Credit" appended to its chapter heading, and "Extra Credit: " before its title in the breadcrumb and in the table of contents.
- **Only the author decides what is Extra Credit, a Midterm Project or a Term Project.** *(decided by the Phoeron)* Never mark a chapter, exercise or other section as any of these because of its position or a pattern.  Marked exercises and sections use the Extra Credit headings in Section 3 and Section 9.
- **Nothing depends on Extra Credit material, except Extra Credit material of the same kind.** *(decided by the Phoeron)* No regular chapter, Midterm Project, Term Project or regular exercise may need anything taught only in an Extra Credit chapter or exercise.  An Extra Credit chapter may build on earlier Extra Credit chapters, and must say so in a "Before you begin" alert box on its chapter page, directly after the introduction:

```html
<div class="alert alert-info">
  <p><strong>Before you begin:</strong> This chapter builds on Chapter 1.22, <em>A Simple Web Application</em>, which is also Extra Credit.</p>
</div>
```

  An Extra Credit exercise may build on earlier Extra Credit exercises, but not on an Extra Credit chapter, except that the Extra Credit exercises in an Extra Credit chapter may build on that chapter.
- **Aim for about thirty chapters in each Part.** *(decided by the Phoeron)* This is a soft target, for balance between the Parts.  Never pad a Part with weak chapters to reach it.
- **A required chapter depends only on earlier required material.** *(decided by the Phoeron)* The Writing Plan records what each chapter requires, what its Extra Credit material requires, and which later chapters it points ahead to.  Update those entries whenever a chapter is outlined, drafted or moved.
- **Part Two puts each paradigm into Lisp with a Domain-Specific Language.** *(decided by the Phoeron)* Chapter 2.1 introduces Paradigm-Oriented Programming, and each paradigm chapter after it builds or uses a DSL that reinforces it.  Each DSL transforms its domain into Lisp without compromising the domain or the base language: it keeps the domain's own meaning, including its evaluation strategy, and leaves ordinary Common Lisp working as before.
- **Every chapter and front-matter page opens with a Robert A. Heinlein epigraph** in the blockquote-and-footer form above, with the book title in `<em>`. *(observed)* Choose a quotation that comments on the chapter's subject, often with a wry angle (Chapter 1.12 on namespaces: "Every law that was ever written opened up a new way to graft.").
- **Keep the chapter page's list of exercises in step with the exercise files.** If an exercise is added, removed or renamed, update the list and the pager links on either side of it.
- **Part Three chapters use different sections.** The same layout applies, but Case Studies, Projects, Example Implementations and Extra Credit Projects take the place of exercises, each in its own file; see Section 9. *(decided by the Phoeron)*

## 3. Exercise Anatomy

Each exercise follows this pattern *(observed; heading levels decided)*:

````markdown
## Exercise 1.12.1

# Dynamic and Lexical Scope, Revisited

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

- **Title line:** the exercise title as a level-one heading under the exercise number, in Title Case. Use "More ...", "Even More ..." and "..., Revisited" for follow-up exercises on the same topic. *(observed)*
- **Sub-headings:** `### In the REPL` and `### What You Should See`. *(decided: `###`; some older exercises use `####`.)*
- **When the code belongs in a file** rather than the REPL, say so and give the file name, then use `### In the File` *(decided)* with the code block, followed by `### What You Should See` with the REPL session that loads and runs it.
- **Project exercises end with the reader's own version.** *(decided by the Phoeron)* A chapter is a project chapter when its introduction announces a project that the reader builds alongside the example: every Midterm Project, Term Project and Extra Credit chapter.  In a project chapter, every exercise, Extra Credit exercises included, ends with `### Your Own Game`, or a similarly named heading for another kind of project, such as `### Your Own Web App` in Chapter 1.22, after the explanation: a short paragraph asking the reader to do the exercise's step for their own project.  Background exercises that give the reader nothing to do to their project, such as Exercises 1.22.1, 1.22.2 and 1.22.9, have none, and neither does an Extra Credit exercise that works on an example of its own, such as Exercise 1.22.18.  A later chapter that extends an earlier project uses that project's heading.
- **Show examples and counterexamples.** *(decided by the Phoeron)* Whenever possible, an exercise's code should show not only cases where a function or form succeeds or returns true, but also cases where it doesn't, so the reader sees the boundary of the idea. Exercise 1.4.1 tests `consp` on a list *and* on a number, a string and `nil`. Edge cases that sit on the boundary, like `nil` being both an atom and a list, deserve a mention in the explanation.  When a counterexample's real output would overwhelm the transcript (a long compiler warning, say), describe it in the prose instead of showing it. *(decided by the Phoeron)*
- **Extra Credit exercises** that go beyond the chapter use the heading `## Extra Credit Exercise 1.10.14`. *(observed)*
- **A Term Project's Challenges are multi-exercise capstones.** *(decided by the Phoeron)* Each of its three Challenges is a group of consecutive exercises that runs through one stage of the project, and each reinforces skills distinctive to programming in Common Lisp.  Guidance tapers within a Challenge: its first exercises guide the reader as closely as a Midterm does, and its last exercise is the capstone, which states the goal and how to check the result, and leaves the design and the code to the reader.  The exercises keep the chapter's single numbering, `## Exercise 1.30.N`, one file each; the chapter page groups its list of exercises under a `### Challenge One: Title` heading for each Challenge, and each exercise's introduction names its Challenge.
- **A Term Project stays within its Part.** *(decided by the Phoeron)* Its regular exercises use only the material of its Part's regular chapters and Midterm Project.  Where the project reaches the limit of that material, point forward to the later chapter that goes further instead of teaching it early.
- **Length:** aim for 150--500 words of prose plus code.  This is a soft limit, meant to keep each exercise small enough for the reader to master before moving on to the next. *(decided by the Phoeron)* When an exercise runs much longer, consider splitting it into a follow-up exercise, but an exercise may run longer when its material belongs together, as in the reference-style Exercise 1.1.7.

## 4. Code and REPL Transcripts

- **Write portable Common Lisp.** *(decided)* Use only what the ANSI Standard guarantees, plus well-known libraries loaded through Quicklisp when a chapter is explicitly about them. Where a library is distributed through ocicl or Ultralisp as well as, or instead of, Quicklisp, give the install steps for each. Exercises 1.12.17 and 2.29 introduce all three. *(decided by the Phoeron)* When behaviour is implementation-dependent (float printing, `type-of` results, prompt appearance, `inspect`), say so in the explanation rather than presenting one implementation's output as universal.
- **Every example is Common Lisp, the command line, or the reader's own program at work.** *(decided by the Phoeron)* Code blocks contain only Common Lisp, commands typed at a shell prompt, or transcripts of programs the reader writes in the exercise, including what those programs print or generate, such as HTML or Verilog.  Other languages are described in prose, never shown as code, even to compare them with Lisp.  There are two exceptions: configuration files for the reader's own tools, such as the editor settings in Exercises 1.1.9 and 1.1.10; and a chapter that says at the top that it uses another Lisp dialect, as Extra Credit Project 3.25.4 does with Lisp Machine Lisp, following the rule for other implementations in Section 9.  Diagrams (Section 5) and the templates in this guide are not examples.
- **Every code example runs when it appears.** *(decided by the Phoeron)* A code example uses only code the reader has already written or been given by that point in the book, so the reader can type it in and run it as soon as they reach it.  Don't show a program before the reader has built it, not even as a preview: describe what it will do in prose, and point to the exercise where the reader runs it.  The author may mark an exception explicitly.  A capstone's checks are not an exception: they run, and their failures are part of the exercise.
- **Hedge where the Standard allows latitude.** *(decided by the Phoeron)* When the Standard leaves a behaviour to the implementation but common practice has settled on one result, show the common result and say briefly that the Standard permits others ("in practice, you should see `CONS` everywhere").
- **Verify every transcript.** *(decided)* Every "What You Should See" block is pasted from a real session in the latest SBCL with Quicklisp, never written from memory. The main exception is a Part Three chapter that names another implementation; its transcripts come from that implementation instead (Section 9).  An Extra Credit exercise about another implementation, such as Exercise 1.21.20, does the same, and names the version under its transcript.  *(decided by the Phoeron)* Parts One and Two may have an occasional Extra Credit exercise on LispWorks, but features that only its Enterprise edition has (KnowledgeWorks, Common SQL and CORBA) are kept for Part Three, where they suit the narrative.
- **Excerpts are whole forms.** *(decided by the Phoeron)* When an example shows only part of a top-level form, keep the form's first line, such as `(defsystem "howard-records"`, and keep the parentheses balanced, so that it still reads as Lisp.  Mark whatever is left out where it was, with a comment that says so: `;; ... the other options stay the same ...`, never a bare `...`.  When the whole form is short, show all of it instead.
- **Validate every claim about the language against the Common Lisp HyperSpec.** *(decided by the Phoeron)* Any statement about what a function, macro, variable or type does, what it returns, or what the Standard requires, permits or leaves undefined must be checked against its HyperSpec entry, not written from memory or inferred from one implementation's behaviour. Where SBCL's behaviour goes beyond what the HyperSpec promises, say so, following the hedging rule above.
- **The "In the REPL" block has no prompts.** It contains exactly what the reader types, with a blank line between top-level forms. *(observed)*
- **The "What You Should See" block uses the `*` prompt.** *(observed)* Each form is preceded by `* `, followed directly by its printed output and return values, with a blank line between interactions. Continuation lines of a multi-line form are indented two extra spaces to line up under the prompt. As Exercise 1.1.2 explains, `*` stands for any Lisp's prompt.
- **Inspector and debugger input** uses `> ` for the lines the reader types inside those interfaces. *(observed)*
- **Case:** write code in lower case; output shows symbols in upper case, as the printer returns them. *(observed)*
- **Indentation** follows Exercise 1.1.7, *Style Guide*: spaces, never tabs; bodies indented two spaces from their parent form; closing parentheses gathered on the same line, never on lines of their own. *(observed)*
- **The `=>` arrow** marks return values only in explanatory examples outside the In the REPL / What You Should See pair, where it aids clarity. *(observed, Exercise 1.1.2)*
- **Errors are shown as one comment line.** *(decided by the Phoeron)* When a form signals an error, the transcript shows the prompt and form, then `;; Error (CONDITION-TYPE): message`.  CONDITION-TYPE is a standard type, never an implementation's own subclass: the type the HyperSpec names for that operator or situation, or, where it names none, the most specific standard subtype of `error` that the condition belongs to (the first in SBCL's class precedence list, if there are several).  The message is shown as SBCL reports it, minus implementation-internal details such as "when binding ...". Don't paste the debugger banner or restart list; the first exercise that signals an error explains the debugger and how to abort, and notes that the wording varies between implementations:

```lisp
* (car 5)
;; Error (TYPE-ERROR): The value 5 is not of type LIST
```

- **Exception: exercises about the debugger itself** (Exercises 1.3.3, 1.3.4, 1.19.4, 1.19.12, 1.20.2--1.20.5, 1.20.7--1.20.9 and 1.20.19) show the full debugger session, banner and all, captured from a real SBCL session in a terminal, because reading that output is the lesson. Mark what the reader types at the debugger prompt with `> ` in the In the REPL block. *(decided by the Phoeron)*
- **Typed input in prompt transcripts.** *(decided by the Phoeron)* When a form waits for the reader to type something, the prose says exactly what to type, and the What You Should See block shows the typed text where it would appear on screen, right after the prompt. Verify it by feeding the same input to SBCL from a string stream.
- **Random or time-dependent output** (`random`, `get-universal-time`, addresses in printed objects) must be flagged in the explanation: "your numbers will be different".
- **Use generic paths in transcripts.** *(decided by the Phoeron)* A transcript never shows the real paths of the computer it was made on, such as a user name or a private folder.  Show the reader's home folder as `/home/you` on Linux, `/Users/you` on macOS, and `C:\Users\you` on Windows (`C:/Users/you` where Lisp prints it), and the chapter's working folder by the name the exercise gives it, such as `cli`.  Paths that are the same for every reader, such as an implementation's own install folders, stay as they are.  Where you can, make the transcript in a folder that already has the generic path; otherwise, replacing the path is the only change allowed to output pasted from a real session.  When a path will differ on the reader's computer, say so in the explanation.
- **Comments in code** use `;;` for full-line comments and `;` for end-of-line comments. *(observed)*
- **Take example names from the chapter's epigraph source.** *(decided by the Phoeron)* When a code example needs invented names or data (variables, functions, classes, symbols, strings), draw them from the Heinlein work quoted in the chapter's epigraph: its characters, places, ships and coined words. A chapter quoting *The Moon Is a Harsh Mistress* might fill its lists with Mannie, Wyoh, Prof and Mike. The code must stay natural and idiomatic: choose the reference to suit the example, and never bend the example to suit the reference. Use plain names instead when the example follows the HyperSpec, when the point is a language mechanism best shown with symbols like `a`, `b` and `x`, or when the subject is real data or a real library, as in most Part Three projects. Use names and short coined words only, never quoted passages in strings or comments. Existing examples are themed when their chapter is revised, and their transcripts are verified again.
- **A chapter whose epigraph source has no characters gets a new epigraph.** *(decided by the Phoeron)* When the epigraph comes from a speech, an essay or a second-hand quotation, replace it with a thematically suitable epigraph taken from a removed chapter whose source has characters. If none suits the chapter, choose one from *Citizen of the Galaxy*.

## 5. Diagrams

- **Draw diagrams in Mermaid.** *(decided by the Phoeron)* Write them in a fenced ` ```mermaid ` block; the site renders them in the reader's browser, and GitHub renders them too.
- **Use them where structure matters more than prose can show:** cons-cell chains, trees, package relationships, control flow.
- **Draw cons-cells as left-to-right flowcharts**, one node per cell, labelled `car | cdr`, with `•` for a pointer to another cell:

```mermaid
flowchart LR
    c1["1 | •"] --> c2["2 | •"] --> c3["3 | NIL"]
```

- **Introduce every diagram in the prose** ("If you were to draw the list `(1 2 3)` as boxes and arrows, it would look like this:"), and keep it small enough to take in at a glance.
- **Draw graphs as SVG images.** *(decided by the Phoeron)* A graph shows numbers rather than structure: the curve of a function, the area under it, a vector, or a shape on a pair of axes.  Mermaid's charts can't shade an area, mark a point, or give both axes the same scale.
- **Draw every graph with `graphs/graphs.lisp`**, never by hand.  It reads the functions from the exercises, so the graph always matches the code.  Images are written to `static/img/`, and named after the exercise, such as `1-27-20-secants.svg`.  Link them from the root, as `/static/img/1-27-20-secants.svg`, and describe what the graph shows in the alternative text.
- **Put every graph inside a `<picture>` tag**, as `<picture>![...](/static/img/...)</picture>` on a line of its own.  *(decided by the Phoeron)* Otherwise, GitHub turns the image into a link, which takes the reader out of the book to a page with nothing on it but the image.
- **Label the lines in a graph directly**, and don't rely on colour alone to tell them apart.  Orange is for what the graph is about, blue for the steps that lead to it, and pale grey for the curve itself.
- **Treat a graph like a block of source code.** *(decided by the Phoeron)* It's a panel with its own background, a thin border and monospaced labels, so that it looks equally good on a light page and on a dark one.
- **Show a graphical program as it grows, in screenshots.** *(decided by the Phoeron)* Desktop applications (Chapter 3.4), 3D games (Chapter 3.24), and the LispOS from the moment that it draws its own characters (Chapters 3.26, 3.28 and 3.29) end each stage of their Project that changes the screen with a picture of it.
- **A screenshot comes from the program itself,** running the code of its own stage, and is never drawn or touched up by hand.  It comes after the code that makes it (Section 4).  Name the file, link it, wrap it in a `<picture>` tag and describe it in the alternative text, just as for a graph, but save it as a PNG.  Where a program looks different on each platform, say which one the picture shows, and leave out anything that belongs to the author's own computer (Section 4).

## 6. Typography and Formatting

- **Em-dashes are three hyphens with no spaces:** "This is by design---and whenever you use a symbol..." *(observed)*  An em-dash joins two full thoughts, where the second follows straight from the first; it never sets off a parenthetical phrase or a list, which take commas *(decided by the Phoeron)*. Inside HTML blocks, such as an epigraph's blockquote and footer, `&mdash;` is fine, since the browser always renders it correctly *(decided by the Phoeron)*; in Markdown text, use `---`.
- **Number ranges use two hyphens:** "John McCarthy (1927--2011)". *(observed)*
- **Two spaces after each sentence** in Markdown source. *(observed, used consistently)* The rendered page collapses them, but keep them in the source for consistency.
- **Inline code:** wrap Lisp symbols, forms and literals in backticks, in lower case (`defun`, `format`, `#\Space`). *(decided; this is the majority usage.)* Use upper case only when quoting printed output.
- **Italics** introduce a term at its first use (*scope*, *specialized vectors*) and give light emphasis. *(observed)*
- **Bold** is reserved for the labels in alert boxes, such as **Note:**. *(decided)*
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

## 9. Part Three: Case Studies and Projects

Part Three is practical work rather than language instruction. Each chapter pairs a *Case Study* of a real-world problem with a guided *Project* that has the reader solve it, followed by an *Example Implementation* that proves it can be done and gives the reader a baseline to improve on. *(decided by the Phoeron)*

### Chapter Files

A Part Three chapter follows Section 2's layout, with its sections taking the place of exercises: the chapter page, then one file for each Case Study, Project, Example Implementation and Extra Credit Project, numbered in reading order. *(decided by the Phoeron)* For Chapter 3.2:

| File | Heading |
| --- | --- |
| `3-02-00-typesetting.md` | the chapter page: `## Chapter 3.2`, title, epigraph, introduction, list of sections |
| `3-02-01-slug.md` | `## Case Study 3.2.1` |
| `3-02-02-slug.md` | `## Project 3.2.2` |
| `3-02-03-slug.md` | `## Example Implementation 3.2.3` |
| `3-02-04-slug.md` | `## Extra Credit Project 3.2.4` |

Each file has the breadcrumb and pager of an exercise file, and its title as a level-one heading under the section heading.  The chapter page lists the sections under "This chapter contains:", with links, as in Section 2.  The bodies follow this shape *(decided)*:

````markdown
## Case Study 3.2.1

# Title

The industry problem: who has it, what it costs them, and why it is hard. How it is solved today, naming the tools in use and labelling each as open source or commercial. In the second half, the author's own judgement, in the first person, on where expertise matters and what the reader's Project will take from these solutions, leading into the Project.
````

````markdown
## Project 3.2.2

# Title

### Requirements

What the finished project must do, as a short list the reader can check their work against.

### Tools

Everything the reader needs: implementation, libraries and how to install them, and any hardware.

### Building It

The guided steps, each with its own `####` sub-heading, code and explanation.
````

````markdown
## Example Implementation 3.2.3

# Title

A walkthrough of a complete, working solution to Project 3.2.2, followed by suggestions for improving it.
````

- **Every section has a number of its own.** *(decided by the Phoeron)* Sections are numbered in reading order, like exercises, and the number matches the file name: Case Study 3.N.1, Project 3.N.2, Example Implementation 3.N.3, and then any further sets and Extra Credit Projects from 3.N.4 on.  No two sections share a number.  While a chapter is still an outline on a single page, its sections already have the headings and numbers that their files will have.
- **One or more sets per chapter.** Most chapters have a single Case Study, Project and Example Implementation.  A chapter may add more sets after the first.
- **Extra Credit Projects** come after the last set, each in its own file under `## Extra Credit Project 3.20.4`, and need no Case Study of their own. *(decided by the Phoeron)* An Extra Credit Project may have its own Example Implementation file, which comes straight after it and takes the next number.
- **Alternate paths** that the reader may take instead, such as RISC-V in place of the reader's own processor in Chapter 3.30, go in a final `### Alternate Path` section inside the Project, kept short and marked optional.
- **Large Projects may be built in stages.** Within `### Building It`, use `#### Stage 1: ...`, `#### Stage 2: ...` so the reader has a working result at the end of each stage.
- **The Example Implementation comes after its Project,** never before, so readers attempt the work first.  It must run as printed, and its output follows the transcript rules in Section 4.
- **Guided steps still follow the house transcript form.** Where a step under a `####` heading has the reader type at the REPL, use `##### In the REPL` and `##### What You Should See`, or `##### In the File` for code that belongs in a file.
- **A file appears in full only once.** *(decided by the Phoeron)* A Project prints a whole file the first time the reader creates it.  When a later stage changes that file, print only the definitions that are new or changed, each in full, and say where each one goes: which file, and which definition it replaces or follows.  The same holds for style sheets, HTML, markup and system definitions, where the unit is a rule, an element or a line range, and a small change, such as one new dependency, can be described in a sentence.  Never print a whole file again just because much of it changed.

### Implementations Other Than SBCL

- **A chapter may use another implementation when its subject requires one,** such as ECL for mobile targets or LispWorks for its mobile runtimes. *(decided by the Phoeron)*
- **Say so at the top of the chapter,** directly after the introduction, in an alert box that names the implementation, the version used for the transcripts, and why it is needed:

```html
<div class="alert alert-info">
  <p><strong>Implementation:</strong> This chapter uses ECL 24.5.10, because LQML, the mobile toolkit it builds on, runs on ECL.</p>
</div>
```

- **Transcripts come from the named implementation,** under the same rules as Section 4. Output that depends on hardware, such as an FPGA board, is verified on the hardware named in the chapter's Tools section before the chapter is published.
- **Keep to portable Common Lisp where the chapter allows it,** and mark implementation-specific code as such in the explanation.

### Open-Source and Commercial Solutions

- **When both kinds of solution exist, cover both.** *(decided by the Phoeron)* Neither is presented as the only way.
- **Label every tool at its first mention in a chapter,** in bold, with its licence or terms:
  - **Open source:** McCLIM (LGPL)
  - **Commercial:** LispWorks CAPI (part of LispWorks; licensed per user)
  - **Proprietary, free of charge:** for tools that cost nothing but are not open source, such as some FPGA vendor toolchains
- **Prices and licence terms go stale.** Give them with the date they were checked, or leave them out and link to the vendor's page.
- **The Example Implementation uses the open-source option** where one exists, so every reader can run it; commercial alternatives are discussed in the Case Study and, where useful, in the improvement suggestions.
