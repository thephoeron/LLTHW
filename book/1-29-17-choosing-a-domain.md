<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-29-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">Write Your Own DSL: Choosing a Problem Domain</li>
</ol>

## Exercise 1.29.17

# Write Your Own DSL: Choosing a Problem Domain

In the last four exercises of this chapter, you'll design and write a DSL of your own, one step per exercise.  Each exercise works through the step on a small example first, and then asks you to do the same for your language.  This exercise has no code to type: choosing the domain is a decision, not a program.

Not every problem deserves a language.  Most of the time, a few functions do the job, and a DSL would only be one more thing for the next reader of your code to learn.  A domain is worth a language of its own when three things are true of it:

* *It has its own vocabulary.*  The people who work in it have words for its things and actions, like *fact* and *rule*, or *heading* and *paragraph*, and those words aren't Lisp's.
* *It has its own rules.*  Some combinations of those words make sense and some don't, and the domain decides which---as Datalog decides that a rule must be safe.
* *People already write about it in a notation of their own.*  A notation is a sign that the domain's ideas are stable enough to write down, and it gives you a model for your syntax to follow.

The example for these exercises is a small one.  Jubal's three secretaries, Anne, Dorcas and Miriam, take turns answering when he calls "Front!"  Which of them is on duty on which day is decided by a *rota*: a list of who takes the turns, in what order, which days nobody is on duty, and any swaps for the week.  A rota has all three marks of a domain.  It has its own vocabulary---turns, days off, swaps.  It has its own rules: you can't swap someone onto a day that nobody works, and a rota with nobody to take the turns is no rota at all.  And wherever people share shifts, rotas get written down, on cards and noticeboards.

Keep your first DSL as small as this one.  A language with three kinds of statement is enough to teach you every step, and you can always add a fourth later---once you've tested what it means.

### Your Own DSL

Choose a domain for your own DSL, and write a few sentences about it in a comment at the top of a new file in your `dsl` folder: what the domain is, what its vocabulary is, what rules it has, and where you've seen it written down.  Good first domains are small, and ones you already know well: a recipe, a board game's moves, a training plan, the steps of a build or a release, the units of measurement in a hobby of yours.  If your domain fails the three tests above, choose another; it's much cheaper to find out now than after you've written the implementation.

<ul class="pager">
  <li class="previous"><a href="/book/1-29-16-methodology/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-29-18-natural-expression/">Next &raquo;</a><li>
</ul>
