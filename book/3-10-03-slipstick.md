<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-10-00-data/">Data Analysis and Statistics</a></li>
  <li class="active">Slipstick</li>
</ol>

## Example Implementation 3.10.3

# Slipstick

<!-- Figures measured on 2027-01-01, on Ubuntu 24.04 with SBCL 2.7.0 and the 2026-12-26 Quicklisp dist, on a computer with two cores; the false-finding rates are the ones in the Project's transcripts, each from a seed; the lines of code were counted with wc, and include comments and documentation.  From Claude's knowledge, not checked against a primary source, TODO(verify): CUPED (Deng, Xu, Kohavi and Walker, Microsoft, 2013) and HyperLogLog++ (Heule, Nunkesser and Hall, Google, 2013). -->

Libby's friends call him *Slipstick*, after the slide rule, which is how people did their arithmetic before calculators, and which he hardly needed.  The finished library is about 1,070 lines of Lisp, with 300 more of tests, in layers, each of which depends only on the ones below:

* **Chance and the service,** `src/chance.lisp` and `src/service.lisp`, about 90 lines: CL-ISAAC seeded the same way in every Lisp, three samplers, and a service whose true speed-up is known.
* **Describing,** `src/shapes.lisp`, about 70 lines: two more samplers, summaries and percentiles through Lisp-Stat, histograms, and the Kolmogorov-Smirnov distance for checking a sampler against a distribution.
* **Designing,** `src/population.lisp`, `src/power.lisp` and `src/design.lisp`, about 260 lines: a day of traffic, four ways of sampling it, effect sizes, sample sizes and power, a bench that warms up, three designs, and an A/B test.
* **Concluding,** `src/results.lisp` and `src/traps.lisp`, about 135 lines: intervals, verdicts and coverage, and the four traps, each sprung on data with nothing to find.
* **Streams,** `src/streams.lisp`, about 260 lines: Welford's method, reservoir sampling, a t-digest, HyperLogLog, and sketches combined across lparallel's workers.
* **Findings,** `src/report.lisp`, about 105 lines, in a system of its own: a data frame and a Vega-Lite page with Lisp-Stat, and the written findings with Margrethe's charts.
* **Resampling,** `src/resampling.lisp`, about 35 lines, from the Extra Credit Project: checks, by simulation, of when cl-falsify's bootstrap and permutation test can be trusted.

Nearly every function takes its chance from `*generator*`, or from a seed, and none of them prints anything except `histogram` and the findings, so every method can be run a thousand times in a loop, and its mistakes counted, which is what most of the REPL sessions did.

### The Traps, Counted

Each rate is from the Project's transcripts, on data where nothing had changed, so every finding was false; a method that works is wrong at the rate it promises, 5% here.

| Trap | What it did | False findings | What prevents it |
|---|---|---|---|
| One run each | Stage 1: one run of 10,000 requests a side, compared by their means | 15% of the time, the real fix lost | Many trials; compare distributions, not draws |
| Means of heavy tails | Stage 6: a normal interval for the mean of 30 stalls | missed the truth 34.5% of the time, for a promised 5% | Percentiles, logarithms, or a method that doesn't assume normality |
| A convenience sample | Stage 3: the first 1,000 requests in the log | the mean was 32% low | A random sample of the population you mean |
| Counting clustered data as independent | Stage 5: an A/B test analysed by request | 46.5% | Analyse the unit that was randomized |
| A sequential design | Stage 5: all of the old, then all of the new, as an A/A test | found a 7% speed-up every time; with the real fix, its intervals missed the truth 98.5% of the time | Randomize the order; interleave, or pair |
| Twenty metrics | Stage 7 | 64% | Holm's adjustment: 5.6% |
| Peeking every 50 requests | Stage 7 | 31% | Decide the size in advance, or use a sequential test |
| Picking the slowest | Stage 7: the five slowest of fifty endpoints, remeasured | a 7% "improvement", every time | A randomized control among the ones you picked |
| A confounded rollout | Stage 7: a fix that does nothing, mostly on faster servers | a 12% "speed-up" | Compare within the confounder, or randomize |

The same designs, done right, were wrong at the rates they promised: 4.5% for the interleaved design's intervals, 3.5% for the A/B test analysed by user, and 5.6% for twenty metrics with Holm's adjustment, all within the noise of a few hundred tries.

### What It Costs

| What | How long it takes |
|---|---|
| A sketch of 4,000,000 requests, on one core | 2.6 s |
| The same, in eight pieces on lparallel's two workers, combined | 1.4 s |
| Simulating the 4,000,000 requests alone, without a sketch | 0.8 s |
| A million percentiles, into a t-digest of compression 100 | 60 centroids, under a kilobyte of numbers |
| A million users, into HyperLogLog with 4,096 registers | 4,096 octets, 1.9% low |

Two workers take a little more than half the time of one, since the pieces are independent, and combining eight sketches costs almost nothing beside making them.  About a third of the time goes into simulating the requests, and most of the rest into the t-digest, which sorts its buffer every 500 values; HyperLogLog and Welford's method are a few arithmetic operations a value.  On a real stream, with its times arriving instead of being simulated, the sketch is what you pay for, and it's cheap enough to keep up with most services on one core.

### Suggestions for Improving It

* **Student's t and small samples.**  `z-test` and `interval-of-mean` use the normal approximation, which is fine for hundreds of measurements and too confident for ten.  Lisp-Stat's distributions library can draw from Student's t-distribution, as `r-t`, but in the version used here has no method for its cumulative distribution or its quantiles, so you'd write those: an integral, and a root-finding problem.
* **A sequential test.**  Stage 7 shows what peeking costs; a sequential probability ratio test, or the always-valid p-values of Johari and his colleagues, would let the findings be updated as the requests come in, without the cost.
* **Variance reduction.**  Big A/B testing platforms shrink their intervals by adjusting each user's metric for the same metric before the experiment started, a method called CUPED, from Microsoft; it's a regression with one variable, and Libby has everything else it needs.
* **Quantile comparisons.**  The findings compare geometric means with an interval, and percentiles only in a table.  An interval for the difference in 99th percentiles, by the bootstrap of the Extra Credit Project, would say whether the slow requests improved, with enough data.
* **Better sketches.**  The t-digest here uses the simplest of its scale functions, and merges on a fixed schedule; Dunning and Ertl's other scale functions keep the extreme tails better, and HyperLogLog++, from Google, corrects HyperLogLog's bias for small counts with a table instead of linear counting.

<ul class="pager">
  <li class="previous"><a href="/book/3-10-02-is-the-fix-real/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-10-04-resampling/">Next &raquo;</a><li>
</ul>
