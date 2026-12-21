#import "utils/template.typ": *
#import "utils/complexity-classes.typ" as class
#import "@preview/touying:0.8.1": *
#import "@preview/cetz:0.5.3"

#show: template
#set heading(numbering: none)

#import themes.simple: *
#show: simple-theme.with(aspect-ratio: "16-9")
#set text(size: 0.9em)

#set cite(style: "chicago-notes")

#let poly = $"poly"$

= A Complete Problem for $class.AvgBQP$

== Average Case Complexity

#table(
  columns: (1fr, 1fr),
  inset: 10pt,
  strong("Worst Case Complexity"), strong("Average Case Complexity"),
  [
    Decision problems (languages)\
    $L subset.eq {0,1}^*$],
  [
    Distributional problems\
    $(L, D)$ where $D = {D_n}$\
    Oftentimes, restrict to $class.PSamp$
  ],

  [
    $class.P$, $class.NP$, $class.BPP$, $class.BQP$
  ],
  [
    $class.AvgP$, $class.distNP$, $class.AvgBPP$, $class.AvgBQP$
  ],
)

---
=== Motivations

- (Practical) Many algorithms work well in practice, but have poor worst-case performance.\
- (Theoretical) Worst-case complexity is often too pessimistic, and average-case complexity can provide a more nuanced understanding of the hardness of problems.
- (Cryptography) Security of cryptographic schemes often relies on the average-case hardness of certain problems.

== $class.AvgP$

#definition[
  $A(x; delta)$ is an *errorless heuristic scheme* if
  - (Effectiveness) $A(x; delta)$ runs in time $poly(n/delta)$
  - (Usefulness) $Pr_(x ~ D_n)[A(x; delta) != L(x)] < delta$
  i.e. we can make bad inputs arbitrarily rare by increasing the running time.
]

If $exists$ an errorless heuristic scheme for $(L, D)$, then $(L, D) in class.AvgP$.

== $class.AvgBPP$/$class.AvgBQP$

#definition[
  $A(x; delta)$ is a *randomized errorless heuristic scheme* if
  - (Effectiveness) $A(x; delta)$ runs in time $poly(n/delta)$
  - (Correctness) $Pr_A[A(x; delta) in.not { L(x), bot }] <= 1/4$ for each $x$ in the support of $D_n$.
  - (Usefulness) $Pr_(x tilde D_n)[Pr_A (A(x; delta) = bot) >= 1/4] < delta$
]

If $exists$ a randomized errorless heuristic scheme for $(L, D)$, then $(L, D) in class.AvgBPP$. $class.AvgBQP$ defined analogously with quantum algorithms.

---

== $class.AvgBPP$/$class.AvgBQP$: Good and Bad Inputs

#align(center, [Probability mass under $D_n$, for any $delta in (0, 1)$])

#align(center, cetz.canvas(length: 1cm, {
  import cetz.draw: content, line, rect

  rect((0, 0), (13.3, 2.6), fill: rgb("#d6efe8"), stroke: none)
  rect((13.3, 0), (19, 2.6), fill: rgb("#fce7ca"), stroke: none)
  rect((0, 0), (19, 2.6), stroke: 0.6pt + gray)
  line((13.3, 0), (13.3, 2.6), stroke: 0.6pt + gray)
  content((6.65, 1.3), align(center, text(0.72em)[*Good inputs* \ (mass $>= 1 - delta$)]))
  content((16.15, 1.3), align(center, text(0.72em)[*Bad inputs* \ (mass $<= delta$)]))
}))

*Good region*: Most frequent output is $L(x)$ with probability $>= 1/2$, so we can amplify.\
*Bad region*: Most frequent output may be $bot$, so cannot always amplify.

(Errorless because we can never amplify the wrong answer.)

==

In worst-case complexity, we still don't know if
$ class.BQP eq.quest class.BPP eq.quest class.P. $

In average-case complexity, the analogous question is
$ class.AvgBQP eq.quest class.AvgBPP eq.quest class.AvgP. $

== Complete Problems for worst-case $class.BPP$/$class.BQP$?

=== Semantic vs Syntactic Complexity Classes

$class.P$, $class.NP$, etc... are *syntactic* complexity classes: defined by a machine model and resource bound.

$class.BPP$, $class.BQP$, etc... are *semantic* complexity class: defined by a machine model, resource bound, and _correctness condition_.

#align(center, cetz.canvas(length: 1cm, {
  import cetz.draw: content, line

  line((0, 0), (15, 0))
  line((0, -0.09), (0, 0.09))
  line((15, -0.09), (15, 0.09))
  for (x, label) in ((5, $1/2 - epsilon$), (7.5, $1/2$), (10, $1/2 + epsilon$)) {
    line((x, -0.09), (x, 0.09))
    content((x, 0.16), label, anchor: "south")
  }
  content((7.5, -0.16), $underbrace(#h(5cm), "acceptance gap" = 2 epsilon)$, anchor: "north")
}))

#align(center, [The gap can be arbitrarily small, but $epsilon > 0$ is fixed independently of input size.])

---

*Obstruction*: not possible to iterate over all machines in a semantic class.\
But for distributional classes, there is a workaround...

#pause

*Idea*: make machines with small acceptance gap very rare.

== $class.AvgP$ Distributional Reductions

#[
  #set text(size: 0.9em)
  *Language*: (deterministic) Turing-reduction from $L$ to $L'$

  *Distribution*: Dominance condition (schematically):
  $ forall y "s.t." x "depends on" y, quad D_n (x) <= poly(n/delta) D'_m (y). $

  Write $(L,D)<=_T (L', D')$.

  Since we are working with heuristic schemes, we can allow a small fraction of inputs to fail and still have a valid reduction.

  *Key property of reduction*:\
  If $(L', D') in class.AvgP$ and $(L, D) <=_T (L', D')$, then $(L, D) in class.AvgP$.
]

---

If $exists$ $(C, h)$ complete for $class.AvgBPP$, then it characterizes the hardest problems in $class.AvgBPP$ relative to $class.AvgP$.

If $(C, h) in class.AvgP$, then $class.AvgP = class.AvgBPP$.

#pause

*Problem*: right now distribution is completely unrestricted, cannot guarantee dominance condition to $h$ in reduction, size $h$ is fixed.

#pause

*Solution*: restrict to $class.PSamp$ distributions, so actually we are looking at $class.AvgP_class.PSamp$ and $class.AvgBPP_class.PSamp$.

---

=== Literature

There exists a complete problem $(C, h)$ for $class.AvgBPP_class.PSamp$.

Construction: bounded halting problem with a distribution that makes near ties rare. @Itsykson_2010

Alternative construction: classical probabilistic circuit acceptance above a threshold.

== $class.AvgBPP$ Distributional Reductions

For $class.AvgBQP$-completeness, we want to show conditional collapse to $class.AvgBPP$ (instead of $class.AvgP$ in the case of $class.AvgBPP$-completeness).

Modify reduction definition to allow reduction to have randomness, since that is still closed under $class.AvgBPP$.

If $exists$ $(K, nu)$ complete for $class.AvgBQP$, then it characterizes the hardest problems in $class.AvgBQP$ relative to $class.AvgBPP$.

=== Result

There exists a complete problem $(K, nu)$ for $class.AvgBQP_class.PSamp$.

== Steps

+ Pick a language $K$ (quantum circuit acceptance above a threshold)
+ Pick a distribution $nu$
+ (Hardness) Show that every $(L, D) in class.AvgBQP_class.PSamp$ reduces to $(K, nu)$
+ (Membership) Show that $(K, nu)$ is in $class.AvgBQP$

== Quantum Circuit Acceptance Above a Threshold

*Goal*: one complete problem $(K, nu)$ for $class.AvgBQP_class.PSamp$.

Given a quantum circuit $C$ and a threshold $t$, let $p_C$ be the probability that $C$ outputs $1$.
#align(center, [$K(C,t) = 1 quad <==> quad p_C > t.$])

*No gap promise.* Every circuit is valid. But get to choose $nu in class.PSamp$.

In worst-case complexity, we use a promise to exclude difficult instances. In average-case complexity, we use a distribution to make difficult instances rare.

== The Distribution $nu$

=== Requirements

- *Samplability*: a classical polynomial-time algorithm must sample from $nu$.
- *Membership*: $(K, nu) in class.AvgBQP_class.PSamp$, near ties ($p_C approx t$) must be rare enough for the quantum solver to meet its abstention bound.
- *Query support*: every possible query must have positive probability under $nu$, even on bad inputs.
- *Domination*: outside the exceptional inputs, each query must be at most polynomially more likely under the reduction than under $nu$.

---
=== Construction

*Classical sampler for $nu_(2N)$*: reserve $N$ bits each for $C$ and $t$.

+ *Circuit*: choose a random program $G$ and its parameters. If $G$ fails to write a valid circuit that fits in $N$ bits within $N$ steps, output all zeros.
+ *Threshold*: independently draw $t$ uniformly from $[5/16, 7/16)$. Output $(C,t)$.

*Full support*: with probability $2^(-N)$, skip both steps and output a uniform $2N$-bit string instead.

== Why Near Ties Are Rare

Fix any circuit $C$ from the generator. How often does $t$ land near $p_C$?

#align(center, cetz.canvas(length: 1cm, {
  import cetz.draw: content, line, rect

  rect((0, 0), (18, 0.6), fill: rgb("#d6efe8"), stroke: none)
  rect((10, 0), (12, 0.6), fill: rgb("#fce7ca"), stroke: none)
  for (x, label) in ((0, $5/16$), (11, $p_C$), (18, $7/16$)) {
    line((x, -0.1), (x, 0.7))
    content((x, -0.18), label, anchor: "north")
  }
  content((11, 0.78), [near ties], anchor: "south")
}))

Only $t$ is restricted to this interval. Wherever $p_C$ lies, the thresholds within $epsilon$ of it span at most $2 epsilon$.

*Quantum solver*: estimate $p_C$ by running $C$ repeatedly. Abstain only if the confidence interval contains $t$. More runs shrink that interval.

== Hardness

Given an $class.AvgBQP$ scheme $A$ and input $x$, write down two circuits:
#align(center, [$C_b (x) "accepts exactly when" A(x; delta) = b, quad b in {0,1}.$])

#align(center, cetz.canvas(length: 1cm, {
  import cetz.draw: content, line, rect

  let width = 23
  for (lo, hi, color, label) in (
    (0, 1 / 4, rgb("#fce7ca"), [*Wrong bit* \ (all supported inputs)]),
    (5 / 16, 7 / 16, rgb("#dce6fb"), [*Random $t$*]),
    (1 / 2, 1, rgb("#d6efe8"), [*Correct bit* \ (good inputs)]),
  ) {
    rect((width * lo, 0), (width * hi, 0.5), fill: color, stroke: none)
    content((width * (lo + hi) / 2, -0.2), align(center, text(0.75em, label)), anchor: "north")
  }
  line((0, 0.25), (width, 0.25))
  for (p, label) in ((0, $0$), (1 / 4, $1/4$), (5 / 16, $5/16$), (7 / 16, $7/16$), (1 / 2, $1/2$), (1, $1$)) {
    line((width * p, -0.05), (width * p, 0.55))
    content((width * p, 0.7), text(0.85em, label), anchor: "south")
  }
}))

Ask $K$ about each circuit with a fresh threshold. Return the unique bit that passes, or $bot$ if neither passes.

A “no” for $C_1$ alone doesn't imply $0$: $A$ might mostly abstain.

== Hardness: Domination Condition

Mixture of all samplable distributions such that for any distribution $D$, it has probability mass in the universal distribution $tilde 2^(-abs(G))$.

= Connection to Universal Search/Sampling?

== Levin's Universal Search

#[
  #import "@preview/lovelace:0.3.1": pseudocode-list
  #set text(size: 0.8em)
  #let comment(body) = {
    h(1fr)
    text(sym.triangle.stroked.r + sym.space + body)
  }

  #pseudocode-list[
    - *input*: A string $x in X$ and a predicate $V: X times Y -> {0,1}$.\
    - *output*: A string $y in Y$ such that $V(x,y)=1$.
    + *for* i = 1 to infinity *do*
      + $B <- 2^i$ #comment[Total runtime budget for this round]
      + *for* each program $A$ where $abs(A) <= i$ *do*
        + $omega_A <- 2^(-abs(A))$ #comment[Fraction of budget allocated to program $A$]
        + run $A$ for at most $B omega_A$ steps on input $x$
        + *if* $A(x)$ halts with output $y$ within time budget *then*
          + run $V(x,y)$ with _the remaining time budget_
          + *if* $V(x,y)$ halts and $V(x,y)=1$ *then* return $y$
  ]
]

==

#let bib = ```bib
 @article{Hutter_2002, author={Hutter, Marcus}, title={The Fastest and Shortest Algorithm for All Well-Defined Problems}, journal={International Journal of Foundations of Computer Science}, volume={13}, number={3}, pages={431–443}, year={2002}, url={https://arxiv.org/abs/cs/0206022} }

 @article{Levin_1973, author={Levin, Leonid A.}, title={Universal Sequential Search Problems}, journal={Problems of Information Transmission}, year={1973}, volume={9}, number={3}, pages={265–266}, url={https://www.mathnet.ru/eng/ppi914} }

 @book{Arora_Barak_2009, title={Computational Complexity}, author={Arora, Sanjeev and Barak, Boaz}, language={en}, year={2009}, isbn={9780521424264} }

 @article{Bogdanov_Trevisan_2021, title={Average-Case Complexity}, url={http://arxiv.org/abs/cs/0606037}, DOI={10.48550/arXiv.cs/0606037}, note={arXiv:cs/0606037}, number={arXiv:cs/0606037}, publisher={arXiv}, author={Bogdanov, Andrej and Trevisan, Luca}, year={2021}, month=aug, language={en} }

 @article{Itsykson_2010, title={Structural complexity of AvgBPP}, volume={162}, ISSN={0168-0072}, DOI={10.1016/j.apal.2010.09.006}, number={3}, journal={Annals of Pure and Applied Logic}, author={Itsykson, Dmitry}, year={2010}, month=dec, pages={213–223} }

 @article{Feynman_1982, title={Simulating physics with computers}, volume={21}, ISSN={1572-9575}, DOI={10.1007/BF02650179}, number={6}, journal={International Journal of Theoretical Physics}, author={Feynman, Richard P.}, year={1982}, month=jun, pages={467–488}, language={en} }

 @book{Roughgarden_2021, address={Cambridge}, title={Beyond the Worst-Case Analysis of Algorithms}, ISBN={978-1-108-49431-1}, url={https://www.cambridge.org/core/books/beyond-the-worstcase-analysis-of-algorithms/8A8128BBF7FC2857471E9CA52E69AC21}, DOI={10.1017/9781108637435}, publisher={Cambridge University Press}, year={2021} }
```

#set text(size: 0.72em)
#bibliography(bytes(bib.text), full: true, style: "ieee")
