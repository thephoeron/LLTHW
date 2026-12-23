<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-29-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">A Tour of Problem Domains</li>
</ol>

## Exercise 1.29.4

# A Tour of Problem Domains

Before you build a DSL of your own, it helps to see where Lispers have built them before.  This exercise has no code to type; it's a short tour of four domains, each with a notation of its own, and of what an S-Expression version of that notation has to keep.  You'll meet most of them again later in the book.

*Logic programming.*  Logicians write facts and rules: *Mike is Jill's water brother*; *if X is Y's water brother, then Y is X's*.  A logic programming language keeps exactly those two kinds of statement, plus variables that stand for anyone, and leaves the work of drawing conclusions to the language.  The S-Expression version is barely different from the logician's: a fact becomes a list, `(water-brother mike jill)`, and a rule becomes a list of lists.  What has to survive is the meaning---which conclusions follow from which statements---and that's where all the work is.  You'll build the smallest such language, Datalog, in the rest of this chapter, and a fuller one in Chapter 3.18.

*Graphics.*  A drawing is shapes, positions, colours and transformations: a circle here, the same circle moved and scaled over there.  Graphics languages describe a *scene* as a tree of those things, and the S-Expression version is the same tree, written as nested lists.  What has to survive is the nesting: a transformation applies to everything inside it, which is exactly how nested lists already behave.  Chapter 3.8 is about rendering graphics.

*Markup and typesetting.*  A document is text with structure: headings, paragraphs, emphasis, tables.  Markup languages wrap the text in named tags, and an S-Expression version wraps it in named lists instead.  What has to survive is the difference between the text and the tags around it, and the rule that tags nest without overlapping---which, again, lists give you for free.  Chapter 3.2 finishes a typesetting library, and Chapter 3.3 writes programs as documents.

*Assembly languages and byte-code.*  A machine's instructions are a sequence of operations on registers and memory, each with a fixed format, and assembly language gives each one a short name.  An S-Expression assembler writes each instruction as a list, `(add r1 r2)`, so that Lisp code can generate instructions, check them, and compute addresses and jumps for you.  What has to survive is the exact set of instructions and their formats; the assembler's job is to refuse anything the machine can't do.  Chapter 3.7 writes a disassembler and an emulator, and Chapter 3.24 goes down to the hardware itself, described in Lisp.

Notice what these four have in common.  In each one, the S-Expression version keeps the domain's ideas and throws away its punctuation.  The hard part is never the parentheses---the Lisp reader handles those---but deciding what the ideas *are*, and what a program in the language should mean.  Keep that in mind when you start on Datalog in the next exercise.

<ul class="pager">
  <li class="previous"><a href="/book/1-29-03-dsls-as-macros/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-29-05-datalog/">Next &raquo;</a><li>
</ul>
