<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-30-00-review/">Part One in Review</a></li>
  <li class="active">Term Projects and Challenges</li>
</ol>

## Exercise 1.30.1

# Term Projects and Challenges

A Term Project works the way your Midterm did.  You build my project alongside your own, one step per exercise: first my step, typed in exactly as I wrote it, following the five steps of the Hard Way as usual; then the same step for your project, under the heading at the end of the exercise.  What's new are the Challenges, and the way their guidance changes as you go.

Each of this chapter's three Challenges is a stage of the project, made of several exercises.  The first exercises in a Challenge are as closely guided as anything in the Midterm: I give you the code, you type it in, and you check that your output matches mine.  Each exercise after that gives you a little more to decide for yourself.  The last exercise in each Challenge is its *capstone*, and it gives you no code at all.  It tells you what your code has to do, names the function and its arguments where the rest of the project depends on them, and gives you a list of *checks*: Lisp forms paired with the values they should return.  The design and the code are yours.

You've met checks like these before.  In Exercise 1.29.20 you wrote `run-checks`, which evaluates each form and compares its value with the answer you wrote down, and you used it to keep the promises you'd made for your own language.  The capstones use the same idea, with one change: the values they compare are often lists, so this chapter's `run-checks` compares them with `equal` instead of `eql`.  You'll type it in at the start of the first capstone, Exercise 1.30.11.  When `run-checks` returns `NIL`, every check has passed, and you're done.  Until then, it shows you each check that failed, with the answer it expected and the answer it got.

My project is a recipe and meal planner for the Lerner household: Bill, his father George, his stepmother Molly and his stepsister Peggy.  It keeps a cookbook and a pantry, knows which recipes each of them can eat, plans a week of different meals within a budget of ration points, and prints the menu and the shopping list.  By the end of the chapter, you'll be able to start a fresh Lisp, load the planner, tell it about the household and the pantry, and have it print a week's menu, with the ration points for each day, and a shopping list of only what the pantry doesn't already have.  You'll run that whole session yourself in Exercise 1.30.25.

Your project should be a planner of your own.  The simplest choice is your own household: the people you cook for, what each of them can't or won't eat, the recipes you actually make, and a budget in money or calories in place of ration points.  But anything with the same shape will do: a set of *items*, *rules* about which items suit whom, and *limits* on how they can be combined.  A planner for a club's reading list, a band's set list or a week of workouts would all work.  Whatever you choose, keep it small: a dozen items and a handful of rules are plenty, and you can grow it once the planner works.

Write down your choice now, along with your items and your rules, as you wrote down your game's theme and world in Exercise 1.15.3.  Every exercise after this one asks you to build a part of it.

<ul class="pager">
  <li class="previous"><a href="/book/1-30-00-review/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-30-02-setup/">Next &raquo;</a><li>
</ul>
