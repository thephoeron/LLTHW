<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-23):</strong> Chapter 1.21 has been written as one file per exercise, starting at <code>1-21-00-regex.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Regular Expressions and Pattern Matching</li>
</ol>

## Chapter 1.21

# Regular Expressions and Pattern Matching

> "Paymasters come in only two sizes: one sort shows you where the book says that you can't have what you've got coming to you; the second sort digs through the book until he finds a paragraph that lets you have what you need even if you don't rate it."
> <footer>Robert A. Heinlein, <em>The Door into Summer</em></footer>

<!-- To be verified by the author (2026-12-23): this epigraph's wording, and the names the examples will take from the book (Dan, Pete, Ricky, Miles, Belle, Hired Girl and Flexible Frank), have not been checked against it. -->

<!-- Outline revised on 2026-12-23. Two claims in the old introduction are corrected below. Regular expressions don't originate from Perl: Stephen Kleene described them in 1951, and Ken Thompson put them in a text editor in 1968. And CL-PPCRE isn't twice as fast as Perl today: on five simple patterns over 1.2 MB of text, with SBCL 2.6.11 and Perl 5.38.2, Perl was faster on three, and the other two were about even. Optima is replaced by Trivia, its successor, because Optima's repository was archived in 2018. -->

Regular Expressions and Pattern Matching are important features in any programming language; but surprisingly few come with robust support for high-level pattern matching out of the box.  Lisp comes with all the low-level building blocks necessary for high-level pattern matching, but high-level pattern matching was not included in the ANSI Standard.

The gold-standard of pattern matching on text is Perl's Regular Expressions---and they are fully integrated with the Perl language so they can be used in-line everywhere.  Perl didn't invent them, though.  The mathematician Stephen Kleene described them in 1951, and Ken Thompson built them into a text editor in 1968, long before there was a Perl.  The main complaint about regular expressions is that they quickly become dense and unreadable.  So many other strategies for pattern matching exist, which aim to increase legibility.

The de-facto implementation of Perl-compatible regular expressions for Common Lisp is CL-PPCRE.  It's written entirely in Common Lisp, and it's fast enough for nearly anything you'll ask of it.  It can also do something that most engines can't: a regular expression doesn't have to be a string.  In Lisp, it can be a list, which you can read, take apart, and put together like any other list.

In this chapter, we will take a tour of writing Perl-compatible regular expressions with the CL-PPCRE library, and then introduce two more Lispy approaches to pattern matching: Trivia, for matching the shape of your data, and ESRAP, for writing whole grammars.

This chapter will contain exercises on:

* Patterns without a Library
* Your First Regular Expression
* Regular Expression Syntax
* More Regular Expression Syntax
* String Escapes
* Getting the Parts You Want
* Finding Every Match
* Splitting and Replacing
* Regular Expressions as S-Expressions
* Scanners
* When Regular Expressions Go Wrong
* Matching Data with Trivia
* More Trivia
* A Command Parser
* Your First Grammar with ESRAP
* Grammars That Return Values
* Recursive Grammars

Extra Credit exercises on:

* Writing Your Own Matcher
* Regex Literals with CL-INTERPOL
* The LispWorks Parser Generator

## Exercise 1.21.1

**Patterns without a Library**

What the Standard already gives you: `search`, `position-if`, `mismatch` and `destructuring-bind`.  A hand-written function that finds a date in a line of text, and how quickly it gets out of hand.  A pattern as a description of what you want, in place of instructions for finding it.

## Exercise 1.21.2

**Your First Regular Expression**

Loading `cl-ppcre`; `scan` and its four return values; `scan-to-strings`.  Ordinary characters match themselves, and a regex matches anywhere in the string unless you tie it down with `^` and `$`.

## Exercise 1.21.3

**Regular Expression Syntax**

Character classes, ranges and negation; `.`, `\d`, `\w` and `\s`; the quantifiers `*`, `+`, `?` and `{n,m}`; `\b`.  Each one shown with a string that matches, and one that just misses.

## Exercise 1.21.4

**More Regular Expression Syntax**

Groups and alternation; greedy and non-greedy quantifiers; matching without case; the `x` modifier, for spreading a long regex over several lines with comments.

## Exercise 1.21.5

**String Escapes**

Why a backslash in a regex needs two in a Lisp string, pointing back to Exercise 1.2.2, and how to check what the regex engine really sees.  `quote-meta-chars`, for text that should be matched exactly.  Counterexample: a search box that breaks, or worse, when somebody types a parenthesis into it.

## Exercise 1.21.6

**Getting the Parts You Want**

Registers, and `register-groups-bind`, which binds them to variables and can pass each through a function such as `parse-integer`.  A group that takes no part in the match gives `NIL`.

## Exercise 1.21.7

**Finding Every Match**

`do-matches-as-strings`, `do-register-groups`, `all-matches-as-strings` and `count-matches`; putting the results in a hash table, as in Exercise 1.14.8.

## Exercise 1.21.8

**Splitting and Replacing**

`split`, compared with the `split-string` of Exercise 1.3.10; `regex-replace-all`, with registers in the replacement, and with a function that works out the replacement.

## Exercise 1.21.9

**Regular Expressions as S-Expressions**

`parse-string` turns a regex into a list, and every function in `cl-ppcre` accepts that list in place of the string.  Building a regex with backquote out of smaller, named parts, and `define-parse-tree-synonym`.  Text inside a parse tree is always matched exactly, so the problem in Exercise 1.21.5 can't happen.

## Exercise 1.21.10

**Scanners**

`create-scanner` returns a closure, as in Chapter 1.10: the regex is compiled into Lisp functions.  When to make one ahead of time, and measuring the difference with `time`, as in Exercise 1.20.10.

## Exercise 1.21.11

**When Regular Expressions Go Wrong**

A regex that takes longer and longer to fail, from nested quantifiers, and how to rewrite it.  What no regular expression can do, in the original sense of the word: match parentheses nested to any depth.  Checking input that comes from strangers, and testing a regex with FiveAM, on the strings that it should refuse as well as those it should accept.

## Exercise 1.21.12

**Matching Data with Trivia**

From text to lists: `trivia` and its `match`, with patterns that look like the data they match.  Constants, variables, `list`, `list*` and `cons` patterns, and `_`.  Next to `destructuring-bind` from Exercise 1.9.15, which signals an error when the shape is wrong, instead of trying the next clause.

## Exercise 1.21.13

**More Trivia**

`guard`, `or` and `and` patterns; `plist`, `alist` and `vector` patterns; `ematch`, which signals an error when nothing matches, as `ecase` does.

## Exercise 1.21.14

**A Command Parser**

Regex and data patterns together: `split` turns what a player types into words, and `match` turns the words into an action, including "pick up the medkit" and "take medkit" for the same thing.  Compared with the text adventure's `define-command`, and tested as in Exercise 1.20.15.

## Exercise 1.21.15

**Your First Grammar with ESRAP**

A grammar is a set of patterns with names, which can use each other.  `esrap`'s `defrule` and `parse`; sequences, choices and repetition, written as S-expressions; what the raw result looks like.

## Exercise 1.21.16

**Grammars That Return Values**

`:text`, `:function`, `:lambda` and `:destructure`, for turning what was matched into the numbers, lists and symbols that your program wants.  A small format for amounts of money and dates, parsed into plists.

## Exercise 1.21.17

**Recursive Grammars**

A rule that uses itself, and so does what a regex can't: arithmetic with nested parentheses, turned into Lisp forms that `eval` can run.  Handling `esrap`'s parse error, with the place where it went wrong, using Chapter 1.19.  A look ahead to Domain-Specific Languages in Chapter 1.29.

## Extra Credit Exercise 1.21.18

**Writing Your Own Matcher**

Regular expressions written as S-expressions, and a matcher for them in a page of Lisp, using Brzozowski's derivatives: what's left of the pattern after it has read one character?  Where the word *regular* comes from, and why this matcher can never run away as the one in Exercise 1.21.11 does.

## Extra Credit Exercise 1.21.19

**Regex Literals with CL-INTERPOL**

Changing how Lisp reads strings, so that a regex needs only one backslash.  Turning the syntax on with `named-readtables`, for one file only, and why that matters.  This takes the place of CL21, which isn't in Quicklisp or Ultralisp.

## Extra Credit Exercise 1.21.20

**The LispWorks Parser Generator**

Only for LispWorks, which comes with a parser generator of its own, `defparser`, in its `parsergen` module.  The arithmetic of Exercise 1.21.17 again, written for it: a grammar of rules with a Lisp form for each, and a lexer, a function that hands the parser one token at a time.  How this differs from `esrap`: the parser is built ahead of time, it reads tokens and not characters, and it accepts rules that call themselves on the left.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-20-slime-debugging/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-22-00-simple-web-app/">Next &raquo;</a><li>
</ul>
