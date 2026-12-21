#import "utils/template.typ": *
#import "utils/complexity-classes.typ" as class
#import "@preview/touying:0.8.1": *

#show: template
#set heading(numbering: none)

#import themes.simple: *
#show: simple-theme.with(aspect-ratio: "16-9")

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
    $(L, D)$ where $D = {D_n}$
  ],

  [
    $class.P$, $class.NP$, $class.BPP$, $class.BQP$
  ],
  [
    $class.AvgP$, $class.distNP$, $class.AvgBPP$, $class.AvgBQP$
  ],
)

== $class.AvgP$

#definition[
  $A(x; delta)$ is an *errorless heuristic scheme* if
  - (Effectiveness) $A(x; delta)$ runs in time $poly(n/delta)$
  - (Usefulness) $Pr_(x ~ D_n)[A(x; delta) != L(x)] <= delta$
  i.e. we can make bad inputs arbitrarily rare by increasing the running time.
]

If $exists$ an errorless heuristic scheme for $(L, D)$, then $(L, D) in class.AvgP$.

== $class.AvgBPP$

#definition[
  $A(x; delta)$ is a *bounded-error heuristic scheme* if
  - (Effectiveness) $A(x; delta)$ runs in time $poly(n/delta)$
  - (Correctness) $Pr_(x ~ D_n)[A(x; delta) != L(x)] <= 1/4$
  - (Usefulness) $Pr_(x tilde D_n)[Pr_A (A(x; delta) = bot) >= 1/4)] <= delta$
]

If $exists$ a bounded-error heuristic scheme for $(L, D)$, then $(L, D) in class.AvgBPP$.

---



= Question: is $class.AvgBPP$ more powerful than $class.AvgP$?

== Complete Problems for $class.BPP$?

=== Semantic vs Syntactic Complexity Classes

== Completeness for Distributional Classes

== Levin's Universal Search

== Distributional Dominance
