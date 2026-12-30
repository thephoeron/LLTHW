<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Agent-Oriented Programming</li>
</ol>

## Chapter 2.15

# Agent-Oriented Programming

> TODO(epigraph): <em>Methuselah's Children</em>, "A committee is the only known form of life" (chapter unknown).
> <footer>Robert A. Heinlein, <em>Methuselah's Children</em></footer>

<!-- To be verified by the author (2026-12-30): the names taken from Methuselah's Children, written from memory: Lazarus Long, Mary Sperling, Andrew Jackson Libby, Slayton Ford, Zaccur Barstow, Justin Foote, the Howard Families, and the starship New Frontiers. The household aboard her, the family relations used in Exercise 2.15.15 (Zaccur as Lazarus's child, and Justin as Zaccur's), and the auction for a landing slot in Exercise 2.15.20 are invented for the examples. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  Agents built on large language models are left to Chapter 3.22.  Exercises 2.15.1 to 2.15.19 are regular; 2.15.20 and 2.15.21 are Extra Credit, and build only on this chapter. -->

In 1993, Yoav Shoham proposed *agent-oriented programming* as a specialization of object-oriented programming.  An object has state and methods; an *agent* is an object whose state is described in mental terms, its *beliefs*, *capabilities* and *commitments*, and which acts on its own, in a loop of perceiving its world, deciding and acting, rather than only when a method is called.  Agents talk to each other with messages whose kinds are borrowed from speech, such as *inform*, *request* and *agree*, and a system of many agents can do together what none could alone.

This chapter builds agents from the parts of earlier chapters: CLOS from Chapter 2.5 for the agents themselves, threads and queues from Chapter 2.9 for agents that run at the same time and send each other messages, and rules from Chapter 2.14 for agents that reason about what they believe.  It covers the classic designs: reactive agents that map situations to actions, the *belief-desire-intention* (BDI) model that most agent languages follow, and multi-agent systems that share out work, as the *contract net* does, with bids.  Agents built on large language models are a different story, which Chapter 3.22 tells.

The examples come from *Methuselah's Children*: the agents are Mary Sperling, Andrew Jackson Libby and Slayton Ford, who look after Lazarus Long and the Howard Families aboard the starship *New Frontiers*.  The chapter's language is called Hexapod, in honour of the committee, with its six or more legs, but every agent described in it comes with a brain of its own.  It has an `agent` form that describes an agent's beliefs and plans in one place, and checks at macroexpansion time that every plan's actions are ones the agent can perform, and that every goal it might adopt has a plan.

This chapter contains:

* [Agent-Oriented Programming](/book/2-15-01-agents/)
* [Agents as Objects](/book/2-15-02-agents-as-objects/)
* [The Agent Loop](/book/2-15-03-agent-loop/)
* [Reactive Agents](/book/2-15-04-reactive/)
* [Layers of Behaviour](/book/2-15-05-subsumption/)
* [Beliefs](/book/2-15-06-beliefs/)
* [Desires and Intentions](/book/2-15-07-desires-intentions/)
* [Plans](/book/2-15-08-plans/)
* [Commitment and Reconsideration](/book/2-15-09-commitment/)
* [Speech Acts](/book/2-15-10-speech-acts/)
* [Agents in Threads](/book/2-15-11-threads/)
* [Conversations](/book/2-15-12-conversations/)
* [The Contract Net](/book/2-15-13-contract-net/)
* [Blackboards](/book/2-15-14-blackboards/)
* [Agents That Reason](/book/2-15-15-reasoning/)
* [Hexapod: A Language of Agents](/book/2-15-16-agent-language/)
* [Checking Agents](/book/2-15-17-checking-agents/)
* [The New Frontiers](/book/2-15-18-new-frontiers/)
* [What Agents Cost](/book/2-15-19-costs/)
* Extra Credit: [Auctions](/book/2-15-20-auctions/)
* Extra Credit: [Learning from Experience](/book/2-15-21-learning/)

<ul class="pager">
  <li class="previous"><a href="/book/2-14-21-explaining/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-01-agents/">Next &raquo;</a><li>
</ul>
