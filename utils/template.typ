#import "@preview/theorion:0.6.0": *
#import "@preview/hydra:0.6.3": hydra
#import "@preview/lovelace:0.3.1": pseudocode-list
#import cosmos.clouds: *

// Custom Theorion environments
#let (algorithm-counter, algorithm-box, algorithm, show-algorithm) = make-frame(
  "algorithm",
  "Algorithm",
  counter: theorem-counter,
  inherited-levels: 2,
  inherited-from: heading,
  render: (prefix: none, title: "", full-title: auto, body) => [#box(
      stroke: 1pt,
      inset: 1em,
      width: 100%,
      radius: 0.5em,
    )[
      #strong[#full-title]
      #v(-1em)
      #line(length: 100%, stroke: 0.5pt)
      #v(-1.5em)
      #pseudocode-list(body)
    ]
  ],
)

#let template(doc) = [
  #set text(
    font: "New Computer Modern",
    size: 11pt,
  )
  #set par(
    justify: true,
    leading: 0.8em,
    spacing: 1.5em,
  )
  #set heading(numbering: "1.1.1")
  #set page(
    paper: "a4",
    margin: 1in,
    numbering: "1",
    header: context {
      if counter(page).get().first() > 1 {
        [
          _#align(left, hydra(1))_
          #line(length: 100%, stroke: 0.5pt)
        ]
      }
    },
  )

  #set math.equation(numbering: it => {
    let count = counter(heading).get().first()
    numbering("(1.1)", count, it)
  })
  #show math.equation: it => {
    if it.block and not it.has("label") and it.numbering != none [
      #counter(math.equation).update(v => v - 1)
      #math.equation(it.body, block: true, numbering: none)
    ] else {
      it
    }
  }
  #show outline.entry.where(level: 1): strong
  #show outline.entry.where(level: 1): set outline.entry(fill: [])

  #show: show-theorion
  #show: show-algorithm
  #set-inherited-levels(1)

  // Complexity class configurations
  #show sym.lt.eq: math.scripts

  #set cite(style: "alphanumeric")

  #doc
]

